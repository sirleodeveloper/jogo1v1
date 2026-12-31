shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// Luz no ar. Uma teia em volta do sol; em cada vertice, caminha na tela do sol ate' ali e mede quanto ceu aberto ha' no caminho.
// O raio so' existe onde ha' fresta de verdade na mata, no portal ou na copa, e corre inteiro desde o sol: nunca comeca no meio do ar.
// A teia fica atras dos lutadores (z = -1.5): corpo, espada e capim da frente passam na frente dela, como na vida.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D gaps : repeat_disable, filter_linear_mipmap; // R mata ao longe, G camadas de perto (tools/real/raios.py)
uniform float power = 1.0;
const vec3 REF = vec3(0.0, 1.6, 8.6); // camera das fotos do fundo
varying vec3 glow;

float open_at(vec3 cam, vec3 d, float lod) {
	if (d.z > -0.05) return 1.0;
	vec2 far = ((cam + d * ((cam.z + 34.0) / -d.z)).xy - REF.xy) / (REF.z + 34.0);
	vec2 near = ((cam + d * ((cam.z + 9.0) / -d.z)).xy - REF.xy) / (REF.z + 9.0);
	const vec2 K = vec2(1.0 / 2.24, -1.0 / 0.70);
	return textureLod(gaps, (far + vec2(1.12, -0.32)) * K, lod).r * mix(0.25, 1.0, textureLod(gaps, (near + vec2(1.12, -0.32)) * K, lod).g);
}

void vertex() {
	float a = VERTEX.x; // volta em torno do sol
	float r = VERTEX.y; // distancia do sol, em tangentes
	vec3 s = (VIEW_MATRIX * vec4(DISC, 0.0)).xyz;
	vec2 c = s.xy / -s.z;
	vec2 way = vec2(cos(a), sin(a));
	vec3 v = vec3(c + way * r, -1.0);
	vec3 cam = CAMERA_POSITION_WORLD;
	vec3 dir = (INV_VIEW_MATRIX * vec4(v, 0.0)).xyz;
	float t = min((cam.z + 1.5) / max(-dir.z, 0.05), 40.0);
	vec3 at = cam + dir * t;
	float g = 0.008 * exp(-r * 1.5) + 0.085 * exp(-r * 3.6) + 0.40 * exp(-r * 20.0) + 2.4 * exp(-r * r * 2600.0);
#ifndef LITE
	const int N = 14;
	float sum = 0.0;
	float all = 0.0001;
	float reach = min(r, 0.75); // so' o ceu perto do sol e' claro o bastante para riscar o ar
	for (int i = 0; i < N; i++) {
		float u = (float(i) + 0.5) / float(N);
		float q = reach * u;
		float w = exp(-q * 5.0);
		vec3 d = (INV_VIEW_MATRIX * vec4(c + way * q, -1.0, 0.0)).xyz;
		sum += open_at(cam, d, 1.0 + 2.0 * u) * w;
		all += w;
	}
	float lit = smoothstep(0.12, 0.92, sum / all);
	// o ar tem mais e menos poeira, em manchas largas que andam devagar
	float fog = 0.72 + 0.56 * textureLod(brush, vec2(at.x * 0.035 - real_wind * 0.0050, at.y * 0.05 + 0.2), 4.0).r;
	g += lit * fog * mix(0.70, 1.0, clamp(MIST * 0.6, 0.0, 1.0)) * (0.20 * exp(-r * 2.3) + 0.022 * exp(-r * 0.8)) * smoothstep(0.0, 0.10, r);
#endif
	glow = AIR_SUN * 0.87 * g * real_disc.w * power * smoothstep(-0.05, 1.5, at.y) * step(0.05, -s.z);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at, 1.0);
}

void fragment() {
	// ruido minimo: esconde os degraus do degrade
	float n = fract(52.9829 * fract(dot(FRAGCOORD.xy, vec2(0.06711, 0.00584))));
	ALBEDO = glow * (0.985 + 0.03 * n);
	ALPHA = 1.0;
}

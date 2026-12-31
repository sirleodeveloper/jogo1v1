shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Ceu, nuvens, serra e mata num desenho opaco so'. O ceu e' calculado: claro no horizonte, fundo no alto, quente em volta do sol.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap; // R nuvem solta, G luz dela, B ceu encoberto
uniform sampler2D hills : repeat_disable, filter_linear_mipmap; // relevo da serra
uniform sampler2D tex : source_color, repeat_disable, filter_linear_mipmap;
uniform vec2 band = vec2(0.0, 1.0); // faixa da foto que a mata ocupa
uniform vec3 ref_cam = vec3(0.0, 1.6, 8.6);
uniform float hills_k = 1.0; // 0 = sem serra
uniform float sway_k = 1.0; // 0 = montanha, nada balanca
uniform float fog = 0.0; // nevoa deitada no horizonte
uniform float fog_y = 0.457;
uniform float deep = 0.0; // garganta: a nevoa enche o vao entre as pedras
uniform float rain = 0.0; // cortinas de chuva ao longe
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform float white = 0.0; // serra nevada
varying vec2 uv_far;
varying vec2 uv_cloud;
varying vec3 v_sky; // ceu limpo
varying vec3 v_grey; // ceu encoberto
varying vec3 v_puff; // luz do sol na nuvem solta
varying vec3 v_far; // ar na distancia da serra
varying vec3 v_wood;
varying float v_low; // rente ao horizonte a nuvem some no ar
// Tudo que muda devagar pela tela sai pronto do vertice (a folha tem 64 x 24 divisoes); por ponto ficam so' as leituras.
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 c = CAMERA_POSITION_WORLD;
	// o mesmo raio de visao, levado ate' o plano da serra (z = -90)
	vec2 hit = c.xy + (w.xy - c.xy) * ((c.z + 90.0) / (c.z - w.z));
	vec2 tf = (hit - ref_cam.xy) / (ref_cam.z + 90.0);
	uv_far = vec2((tf.x + 1.12) / 2.24, ((0.32 - tf.y) / 0.70 - 0.21) / 0.305);
	vec3 d = normalize(w - c);
	float s = max(dot(d, DISC), 0.0);
	float s2 = s * s;
	float s8 = s2 * s2 * s2 * s2;
	float el = max(d.y, 0.0);
	v_sky = mix(real_hor.rgb, real_zen.rgb, 1.0 - exp(-el * 5.0)) + AIR_SUN * (s8 * 0.30 + pow(s, 60.0) * 0.45) * (1.0 - COVER * 0.85);
	v_grey = mix(real_hor.rgb, real_zen.rgb, 0.35);
	v_puff = real_hor.rgb * -0.10 + SUN_C * (0.10 + 0.10 * s8);
	uv_cloud = vec2(atan(d.x, -d.z) * 0.3183 + real_wind * 0.00028, 1.0 - d.y * 2.5);
	v_low = real_env.y * smoothstep(0.02, 0.10, el);
	v_far = mix(AIR_C, AIR_SUN, s8 * 0.75);
	v_wood = 4.0 * mix(vec3(1.0), vec3(0.66, 0.70, 0.77), smoothstep(1.0, 0.55, s)) * (SUN_C * 0.10 + SKY_C * 0.75) / vec3(0.805, 0.745, 0.734);
}
void fragment() {
	// cada copa balanca devagar no seu tempo; o morro fica parado
	float up = smoothstep(0.46, 0.20, UV.y);
	vec2 sway = vec2(sin(real_wind * 0.8 + UV.x * 55.0) * 0.00055 + sin(real_wind * 2.6 + UV.y * 160.0 + UV.x * 210.0) * 0.00020, sin(real_wind * 2.1 + UV.x * 260.0) * 0.00025) * up * sway_k;
	vec4 b = texture(tex, vec2(UV.x + sway.x, clamp((UV.y + sway.y - band.x) / (band.y - band.x), 0.002, 0.998)));
	// a mata foi fotografada a' tarde: aqui recebe a luz da hora e o ar da distancia
	vec3 c = mix(b.rgb * v_wood, v_far, clamp((MIST - 1.0) * 0.28, 0.0, 0.4));
	if (b.a < 0.99) {
		vec4 m = textureLod(hills, clamp(uv_far, vec2(0.002), vec2(0.998)), 0.0);
		vec3 back = v_far * mix(1.10, 0.92, uv_far.y) * (0.35 + 1.30 * m.r);
		back = mix(back, back * 1.05 + (SKY_C * 0.28 + SUN_C * 0.030) * smoothstep(0.30, 0.75, m.r), white);
		if (m.a * hills_k < 0.99) {
			vec3 k = textureLod(clouds, uv_cloud, 0.0).rgb;
			// nuvem: escura por baixo, acesa na beira que olha para o sol
			vec3 sky = mix(v_sky, real_hor.rgb * 0.72 + v_puff * smoothstep(0.25, 0.85, k.g), k.r * v_low);
			sky = mix(sky, v_grey * (0.45 + 1.15 * k.b), COVER * 0.92);
			back = mix(sky, back, m.a * hills_k);
		}
		back = mix(back, v_far * 1.04, smoothstep(0.02, 0.40, UV.y) * deep);
		c = mix(back, c, b.a);
	}
	if (fog > 0.0) c = mix(c, v_far, clamp(exp(-max(fog_y - UV.y, 0.0) * fog) * (0.75 + 0.2 * sin(UV.x * 9.0 + real_wind * 0.03) * sin(UV.x * 23.0 - real_wind * 0.05)), 0.0, 1.0));
	if (rain > 0.0) { // riscos finos que descem e cortinas largas que atravessam: so' no fundo, sem outra camada na tela
		float st = textureLod(brush, vec2(UV.x * 34.0 + UV.y * 1.6, UV.y * 0.55 - real_wind * 0.62), 0.0).r + textureLod(brush, vec2(UV.x * 21.0 + UV.y * 1.1 + 0.4, UV.y * 0.40 - real_wind * 0.45), 0.0).g;
		float veil = textureLod(brush, vec2(UV.x * 0.55 + UV.y * 0.12 - real_wind * 0.020, UV.y * 0.08), 2.0).r;
		veil = smoothstep(0.32, 0.68, veil);
		c = mix(c, v_far * 1.10, rain * (0.05 + 0.20 * veil + 0.24 * smoothstep(1.05, 1.45, st) * (0.35 + 0.65 * veil)));
	}
	ALBEDO = c;
}

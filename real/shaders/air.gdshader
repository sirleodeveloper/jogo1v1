shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// Luz volumetrica: em cada vertice de uma teia em volta do sol, caminha pelo ar e soma o que esta' aceso.
// As copas e os lutadores cortam os raios de verdade. A teia nasce no sol, entao os raios caem alinhados com ela; por ponto nao ha' conta.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec4 men[2]; // quadril de cada lutador, w = altura
varying vec3 glow;

// Colunas de luz entre as copas: o desenho so' muda atravessado ao rumo do sol, entao cada coluna aponta para ele.
// lod acompanha o passo da caminhada: o que e' mais fino que o passo vira media, e nada pisca.
float shaft(vec3 p, vec2 sd, float tn, float lod) {
	float along = dot(p.xz, sd);
	vec2 k = vec2(p.x * -sd.y + p.z * sd.x, p.y - along * tn);
	float n = textureLod(brush, k * 0.09 + vec2(0.10 + real_wind * 0.0011, 0.30 + real_wind * 0.0004), lod).r;
	float l = smoothstep(0.485, 0.595, n);
	for (int i = 0; i < 2; i++) {
		vec2 q = men[i].xz - p.xz;
		float to = dot(q, sd); // quanto falta, rumo ao sol, ate' o corpo
		float side = abs(q.x * -sd.y + q.y * sd.x);
		l *= 1.0 - 0.9 * smoothstep(0.0, 0.25, to) * smoothstep(0.42, 0.16, side) * smoothstep(men[i].w + 0.10, men[i].w - 0.15, p.y + to * tn) * smoothstep(7.0, 2.0, to);
	}
	return l;
}

void vertex() {
	float a = VERTEX.x; // volta em torno do sol
	float r = VERTEX.y; // distancia do sol, em tangentes
	vec3 s = (VIEW_MATRIX * vec4(DISC, 0.0)).xyz;
	vec2 p = s.xy / -s.z + vec2(cos(a), sin(a)) * r;
	float dist = 0.5;
	vec3 v = vec3(p, -1.0);
	vec3 cam = CAMERA_POSITION_WORLD;
	vec3 dir = (INV_VIEW_MATRIX * vec4(v, 0.0)).xyz;
	float yy = cam.y + dir.y * 16.0;
	float g = (0.008 * exp(-r * 1.5) + 0.085 * exp(-r * 3.6) + 0.40 * exp(-r * 20.0) + 2.4 * exp(-r * r * 2600.0)) * smoothstep(-0.3, 0.9, yy);
#ifndef LITE
	// caminho pelo ar ate' o chao ou ate' a mata
	float end = dir.y < -0.001 ? min(24.0, (cam.y - 0.03) / -dir.y) : 24.0;
	float sum = 0.0;
	float all = 0.001;
	float flat_ = length(DISC.xz);
	vec2 sd = DISC.xz / flat_;
	float tn = DISC.y / flat_;
	float across = r / sqrt(1.0 + r * r) * length(dir);
	const int N = 18;
	for (int i = 0; i < N; i++) {
		float u = (float(i) + 0.5) / float(N);
		float t = 1.6 + (end - 1.6) * u * u;
		vec3 q = cam + dir * t;
		float fog = (0.34 + 0.95 * textureLod(brush, vec2(q.x * 0.050 - real_wind * 0.0060, q.z * 0.05 + q.y * 0.09), 2.0).r) * mix(0.75, 1.0, MIST * 0.8);
		float dens = fog * (0.30 + 0.70 * exp(-max(q.y, 0.0) * 0.30)) * 2.0 * u / float(N) * (end - 1.6) * smoothstep(1.8, 5.2, t); // rente a lente o raio nao risca o lutador
		float lod = max(3.0, log2(max(2.0 * u / float(N) * (end - 1.6) * across * 0.09 * 512.0, 1.0)));
		sum += shaft(q, sd, tn, lod) * dens;
		all += dens;
	}
	// para o lado do sol o ar espalha muito mais
	float lit = sum / all;
	g += all * smoothstep(0.10, 0.85, lit) * (0.0400 * exp(-r * 1.9) + 0.0030) * smoothstep(0.0, 0.10, r);
#endif
	glow = AIR_SUN * 0.87 * g * real_disc.w;
	POSITION = PROJECTION_MATRIX * vec4(v * dist, 1.0);
}

void fragment() {
	// ruido minimo: esconde os degraus do degrade
	float n = fract(52.9829 * fract(dot(FRAGCOORD.xy, vec2(0.06711, 0.00584))));
	ALBEDO = glow * (0.985 + 0.03 * n);
	ALPHA = 1.0;
}

// Luz dos lutadores calculada no proprio material: nenhuma luz da engine, uma passada so.
// Planos facetados, bordas de pincel e contraluz da cor do ceu.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 key_dir = vec3(0.2, 0.5, -0.8);  // de onde vem a luz (mundo)
uniform vec3 form_dir = vec3(-0.5, 0.6, 0.6); // a mesma luz trazida para a frente: modela rosto e corpo
uniform vec3 key_col = vec3(0.9, 0.6, 0.4);
uniform vec3 amb_top = vec3(0.4, 0.4, 0.45);
uniform vec3 amb_low = vec3(0.16, 0.14, 0.14);
uniform vec3 fill_col = vec3(0.25, 0.22, 0.22); // luz fraca vinda da camera: deixa ler o rosto e as maos
uniform vec3 haze = vec3(0.3);
uniform float haze_k = 0.05;
uniform float facet = 0.55;
uniform float lift = 1.0;
uniform float sober = 0.62;
uniform float layer = 0.0; // peca de fora: ganha a disputa de profundidade com a de dentro
varying vec3 lpos;
varying vec3 lnor;
varying float ao;

vec3 paint(vec3 p, vec3 n) { // uma leitura so, pelo eixo dominante
	vec3 a = abs(n);
	vec2 q = a.x > a.y && a.x > a.z ? p.zy : (a.y > a.z ? p.xz : p.xy);
	return texture(brush, q, 0.8).rgb;
}
vec3 planes(vec3 n, vec3 v) { // v = posicao na visao: normal real do triangulo
	vec3 f = normalize(cross(dFdx(v), dFdy(v)));
	if (dot(f, n) < 0.0) f = -f;
	return normalize(mix(n, f, facet));
}
// O proprio corpo faz sombra em si: cada osso e' uma capsula. x = luz direta que chega, y = luz do ceu que chega.
uniform vec4 cap_a[11]; // ponta e raio, no mundo
uniform vec4 cap_b[11];
uniform int caps = 0;
varying vec2 occ;
vec2 body_shade(vec3 p, vec3 n) {
	vec2 o = vec2(1.0);
	for (int i = 0; i < caps; i++) {
		vec3 pa = p - cap_a[i].xyz;
		vec3 ba = cap_b[i].xyz - cap_a[i].xyz;
		float bb = max(dot(ba, ba), 1e-5);
		float bp = dot(ba, pa);
		float h = clamp(bp / bb, 0.0, 1.0);
		vec3 d = pa - ba * h;
		float dist = length(d);
		float r = mix(cap_a[i].w, cap_b[i].w, h);
		float other = smoothstep(r * 1.25, r * 1.95, dist); // a propria pele do membro nao se escurece
		if (other <= 0.0) continue;
		o.y *= 1.0 - other * clamp(0.25 - dot(n, d) / dist, 0.0, 1.0) * min(1.0, r * r * 2.2 / (dist * dist));
		float lb = dot(form_dir, ba);
		float lp = dot(form_dir, pa);
		float s = clamp((bp - lb * lp) / max(bb - lb * lb, 1e-4), 0.0, 1.0);
		float t = max(0.0, s * lb - lp);
		float dd = length(pa + form_dir * t - ba * s);
		float w = 0.018 + 0.10 * t; // a borda amolece com a distancia
		float rs = mix(cap_a[i].w, cap_b[i].w, s);
		o.x *= 1.0 - other * smoothstep(0.02, 0.09, t) * smoothstep(rs + w, rs - w, dd) * 0.92;
	}
	return o;
}
#define SHADE_BODY occ = caps > 0 ? body_shade((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, normalize(mat3(MODEL_MATRIX) * NORMAL)) : vec2(1.0);
// Luz pintada com volume: claro, meio-tom e nucleo de sombra com passagem larga, ceu por cima, reflexo do chao por baixo,
// contraluz do sol atras. O corpo pesa: escurece onde um membro cobre o outro e perto do chao.
vec3 lit(vec3 c, vec3 nw, vec3 vw, vec3 wp, float b, float gloss) {
	c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, sober); // cor apagada, de pano usado
	c = c * 0.94 + 0.012; // nem o preto e' preto: ar e poeira do lugar
	float s = (b - 0.5) * 0.10;
	float k = dot(nw, form_dir) + s;
	float cave = smoothstep(0.05, 0.85, ao) * occ.y;
	float day = (smoothstep(-0.05, 0.42, k) * 0.62 + smoothstep(0.35, 0.95, k) * 0.62) * occ.x * mix(0.30, 1.0, smoothstep(0.30, 0.80, ao));
	float sky = smoothstep(-0.7, 0.9, nw.y);
	vec3 l = mix(amb_low * 1.25, amb_top, sky) * mix(0.30, 1.0, cave) * 0.92;
	l += fill_col * 0.42 * mix(0.35, 1.0, cave) * (0.35 + 0.65 * clamp(dot(nw, vw), 0.0, 1.0));
	l += amb_low * 0.8 * smoothstep(0.1, -0.7, nw.y) * smoothstep(1.3, 0.1, wp.y);
	l += key_col * day * 1.10;
	l *= mix(0.58, 1.0, smoothstep(-0.05, 0.75, wp.y));
	float e = 1.0 - clamp(dot(nw, vw), 0.0, 1.0);
	float back = smoothstep(-0.10, 0.45, dot(nw, key_dir));
	float r = smoothstep(0.52, 0.86, e + s) * back * mix(0.4, 1.0, cave);
	vec3 o = c * l * lift * mix(1.0, 0.62, smoothstep(0.62, 0.95, e) * (1.0 - back));
	o += (c * 0.9 + 0.030) * key_col * r * (0.80 + gloss);
	o /= 1.0 + 0.62 * dot(o, vec3(0.3, 0.55, 0.15)); // os claros nunca estouram
	return mix(o, haze, haze_k);
}
#define NW normalize(mat3(INV_VIEW_MATRIX) * NORMAL)
#define VW normalize(mat3(INV_VIEW_MATRIX) * VIEW)
#define WP (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz
#define FRONT_LAYER { vec4 e = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); POSITION = PROJECTION_MATRIX * vec4(e.xyz * (1.0 - 0.0008 * layer), 1.0); }

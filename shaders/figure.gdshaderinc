// Luz dos lutadores calculada no proprio material: nenhuma luz da engine, uma passada so.
// Planos facetados, bordas de pincel e contraluz da cor do ceu.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 key_dir = vec3(0.2, 0.5, -0.8);  // de onde vem a luz (mundo)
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
	return texture(brush, q).rgb;
}
vec3 planes(vec3 n, vec3 v) { // v = posicao na visao: normal real do triangulo
	vec3 f = normalize(cross(dFdx(v), dFdy(v)));
	if (dot(f, n) < 0.0) f = -f;
	return normalize(mix(n, f, facet));
}
vec3 lit(vec3 c, vec3 nw, vec3 vw, vec3 wp, float b, float gloss) {
	c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, sober); // cor apagada, de pano usado
	float s = (b - 0.5) * 0.30;
	float k = dot(nw, key_dir) + s;
	vec3 l = mix(amb_low, amb_top, smoothstep(-0.7, 0.9, nw.y + s * 0.6));
	l += key_col * (smoothstep(0.02, 0.22, k) * 0.42 + smoothstep(0.42, 0.62, k) * 0.58);
	l += fill_col * smoothstep(-0.15, 0.85, dot(nw, normalize(vec3(-0.35, 0.45, 0.8))) + s);
	l *= mix(0.42, 1.0, ao) * mix(0.62, 1.0, smoothstep(0.0, 0.75, wp.y));
	float e = 1.0 - clamp(dot(nw, vw), 0.0, 1.0);
	float r = smoothstep(0.55, 0.86, e + s * 0.5) * smoothstep(-0.35, 0.45, dot(nw, key_dir));
	vec3 o = c * l * lift + (c * 0.6 + 0.05) * key_col * r * (0.75 + gloss);
	return mix(o, haze, haze_k);
}
#define NW normalize(mat3(INV_VIEW_MATRIX) * NORMAL)
#define VW normalize(mat3(INV_VIEW_MATRIX) * VIEW)
#define WP (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz
#define FRONT_LAYER { vec4 e = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); POSITION = PROJECTION_MATRIX * vec4(e.xyz * (1.0 - 0.0016 * layer), 1.0); }

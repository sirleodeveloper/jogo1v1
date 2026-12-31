// Luz dos lutadores: um sol so' (com a sombra das copas) e a luz que volta do chao, do capim e do ceu.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D copa : repeat_enable, filter_linear;
uniform sampler2D land : repeat_disable, filter_linear;
varying vec2 v_leaf; // x = sol entre as copas, y = altura do chao (embaixo chega menos ceu)
vec2 body_vertex(vec3 w) { return vec2(leaves(copa, w), smoothstep(-0.05, 0.75, w.y)); }
// relevo do pano aplicado na mao, para valer tambem na luz indireta
vec3 bumped(vec3 n, vec3 t, vec3 b, vec3 m, float k) {
	vec2 q = m.xy * 2.0 - 1.0;
	return normalize(mix(n, normalize(t * q.x + b * q.y + n * sqrt(max(0.0, 1.0 - dot(q, q)))), k));
}
// brilho do sol (GGX) para metal, laca, couro e pano
vec3 glint(vec3 n, vec3 l, vec3 v, float fosco, vec3 f0) {
	float nl = max(dot(n, l), 0.0);
	vec3 h = normalize(l + v);
	float r2 = max(fosco * fosco, 0.03);
	float nh = max(dot(n, h), 0.0);
	float q = nh * nh * (r2 * r2 - 1.0) + 1.0;
	float g = r2 * r2 / max(q * q, 0.00001) * 0.25 / max(mix(r2, 1.0, nl * 0.5 + max(dot(n, v), 0.0) * 0.5), 0.05);
	float k = 1.0 - max(dot(l, h), 0.0);
	return min(g, 30.0) * (f0 + (1.0 - f0) * k * k * k * k * k * (1.0 - fosco * 0.6)) * nl;
}
// o que o metal e a laca refletem do lugar
vec3 body_mirror(vec3 n_view, vec3 view, mat4 inv_view, float fosco, vec3 f0, float ao) {
	vec3 r = (inv_view * vec4(reflect(-view, n_view), 0.0)).xyz;
	float k = 1.0 - max(dot(n_view, view), 0.0);
	vec3 f = f0 + (max(vec3(1.0 - fosco), f0) - f0) * k * k * k * k * k;
	return mirror(r, fosco, v_leaf.x) * f * ao;
}
vec3 body_ambient(vec3 n_view, mat4 inv_view, float ao) {
	vec3 n = (inv_view * vec4(n_view, 0.0)).xyz;
	vec3 c = bounce(n, v_leaf.x) * 1.5;
	// ceu aberto por cima da camera: da' forma ao corpo sem segunda luz de verdade
	c += vec3(0.95, 0.97, 1.02) * 1.15 * max(dot(n, vec3(0.488, 0.390, 0.781)), 0.0);
	// clarao do sol, do ceu em volta dele e do capim aceso: vem de um lado largo, por tras
	float g = max(dot(n, vec3(-0.822, 0.424, -0.380)) * 0.85 + 0.15, 0.0);
	c += vec3(1.0, 0.70, 0.44) * 3.4 * g * g * mix(0.40, 1.0, v_leaf.x);
	return c * ao * mix(0.62, 1.0, v_leaf.y);
}

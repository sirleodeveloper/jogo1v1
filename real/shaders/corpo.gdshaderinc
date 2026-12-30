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

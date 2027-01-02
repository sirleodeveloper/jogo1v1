// Luz dos lutadores: um sol so' (com a sombra das copas) e a luz que volta do chao, do capim e do ceu.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D copa : repeat_enable, filter_linear_mipmap;
#include "res://real/shaders/sonda.gdshaderinc"
uniform float gi_row = 0.0; // de quem e' o corpo que tapa: o outro
uniform vec3 gi_c : source_color = vec3(0.2); // cor da roupa dele
uniform sampler2D land : repeat_disable, filter_linear;
varying vec4 v_leaf; // x = sol entre as copas, y = altura do chao (embaixo chega menos ceu), z = quanto o outro tapa deste lado, w = claridade do chao em volta
vec4 body_vertex(vec3 w, vec3 n) {
	vec2 u = leaf_uv(w); // a beira da sombra chega ao corpo mais larga que ao chao: ninguem acende de uma vez
	float s = leaves_at(copa, u) * 0.5 + leaves_lod(copa, u, 2.5) * 0.5;
	vec2 g = vec2(0.0, s);
	if (gi_on > 0.5) { g = probe(w, n, gi_row); }
	return vec4(s, smoothstep(-0.05, 0.75, w.y), g);
}
// relevo do pano aplicado na mao, para valer tambem na luz indireta
vec3 bumped(vec3 n, vec3 t, vec3 b, vec3 m, float k) {
	vec2 q = m.xy * 2.0 - 1.0;
	return normalize(mix(n, normalize(t * q.x + b * q.y + n * sqrt(max(0.0, 1.0 - dot(q, q)))), k));
}
// amassado e trama juntos: a trama anda por cima da dobra
vec3 pleat(vec3 n, vec3 t, vec3 b, vec3 m, float k, vec2 f, float kf) {
	vec2 q = (m.xy * 2.0 - 1.0) * k + (f * 2.0 - 1.0) * kf * 0.95;
	return normalize(t * q.x + b * q.y + n);
}
// cor da terra do lugar (sem a luz) e quanto dela sobe pelo corpo. h = altura em repouso
vec3 soil() { return EARTH_C / max(max(EARTH_C.r, EARTH_C.g), 0.02) * 0.30; }
float dusty(float h, float n) { return smoothstep(0.62, 0.02, h + (n - 0.5) * 0.45) * 0.62; }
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
	vec3 c = mirror(r, fosco, v_leaf.x);
	c = mix(c, vec3(dot(c, vec3(0.3, 0.6, 0.1))), 0.72); // ferro gasto devolve claridade, nao o azul do ceu
	return c * f * ao * mix(0.62, 1.0, v_leaf.y);
}
vec3 body_ambient(vec3 n_view, mat4 inv_view, float ao) {
	vec3 n = (inv_view * vec4(n_view, 0.0)).xyz;
	// a mesma conta do capim ao lado: o lado da camera esta' na sombra e so' recebe ceu aberto
	vec3 c = bounce(n, v_leaf.w) * 1.12;
	c += real_hor.rgb * 0.42 * max(dot(n, vec3(0.45, 0.60, 0.66)), 0.0);
	// clarao do sol e do capim aceso: vem de um lado largo, por tras
	float g = max(dot(n, vec3(DISC.x * 1.65, 0.424, DISC.z * 0.445)) * 0.85 + 0.15, 0.0);
	c += SUN_C * 0.66 * g * g * mix(0.40, 1.0, v_leaf.x);
	c *= (1.0 - 0.72 * v_leaf.z) * mix(0.62, 1.0, v_leaf.y);
	c += gi_c * (SKY_C * 0.55 + SUN_C * 0.30 * v_leaf.w) * v_leaf.z; // a roupa do outro devolve luz da cor dela
	return c * ao;
}

// Roupa e pele na chuva. x = encharcado (0..1), y = agua que escorre agora, z = gotas paradas
vec3 soaking(sampler2D b, vec3 p, float up, float height) {
	float n = texture(b, p.xy * 1.3 + p.zz * 0.9).g;
	// primeiro o que olha para o ceu (ombro, cabeca, topo da manga) e a barra que varre o mato
	float s = clamp(0.62 + 0.38 * up + 0.45 * smoothstep(0.55, 0.05, height) + (n - 0.5) * 0.9, 0.0, 1.0);
	vec2 u = vec2(p.x * 11.0 + p.z * 13.0, p.y * 0.55);
	float r = texture(b, u + vec2(0.0, real_wind * 0.16)).r * texture(b, u * vec2(0.5, 1.7) + vec2(0.37, real_wind * 0.27)).g;
	float t = smoothstep(0.30, 0.46, r) * (1.0 - 0.6 * max(up, 0.0));
	float g = smoothstep(0.70, 0.80, texture(b, p.xy * 21.0 + p.zz * 17.0).b);
	return vec3(s, t, g) * WETNESS;
}
// pelicula de agua: reflete o ceu nas dobras viradas para cima. O reflexo e' do lugar, nao do motor.
vec3 film(vec3 n_view, vec3 view, mat4 inv_view, float fosco, float k, float ao) {
	vec3 r = (inv_view * vec4(reflect(-view, n_view), 0.0)).xyz;
	float f = 1.0 - max(dot(n_view, view), 0.0);
	float f2 = f * f;
	float m = (0.010 + 0.060 * smoothstep(0.15, 0.85, r.y) + 0.60 * f2 * f2 * f) * k * ao;
	if (m < 0.016) { return vec3(0.0); } // de frente quase nao reflete: nao vale a conta
	return mirror(r, fosco, 1.0) * (m - 0.016 * smoothstep(0.05, 0.016, m));
}

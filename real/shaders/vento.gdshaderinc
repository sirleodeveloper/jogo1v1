// Um vento so' para todo o capim: onda larga que atravessa o campo e balanca de um lado ao outro, sem tremer.
uniform sampler2D flow : repeat_disable, filter_linear; // empurrao dos lutadores (flow.gd)
// devolve quanto a planta inclina em x e z, em fracao da altura. lag atrasa a ponta em relacao a base.
vec2 breeze(sampler2D b, vec2 xz, float slow, float own, float lag) {
	// duas camadas: a rajada larga que atravessa o campo e, por cima, lufadas menores e mais rapidas
	float big = textureLod(b, vec2(xz.x * 0.018 - real_wind * 0.020, xz.y * 0.032 + real_wind * 0.003), 3.0).r;
	float small = textureLod(b, vec2(xz.x * 0.055 - real_wind * 0.047, xz.y * 0.080 - real_wind * 0.009), 3.0).r;
	float gust = smoothstep(0.34, 0.66, big * 0.70 + small * 0.30) * gale();
	float ph = xz.x * 0.55 + xz.y * 0.24 - real_wind * slow + own * 1.1 - lag;
	float amp = 0.095 + 0.23 * gust;
	float side = sin(ph) + 0.28 * sin(ph * 0.53 + 1.9);
	return vec2(0.02 + 0.06 * gust + amp * side, amp * 0.42 * sin(ph * 0.71 + own * 2.0));
}
// no alto do terreno venta mais; na baixada a planta fica abrigada
float open_air(float y) { return mix(0.82, 1.20, smoothstep(-0.10, 0.70, y)); }
vec2 shove(vec2 xz) { return textureLod(flow, (xz + vec2(7.0, 3.5)) / vec2(14.0, 7.0), 0.0).rg; }
// dobra sem esticar: o que vai para o lado desce na altura
vec3 lean(vec2 d, float up, float h) {
	float l = length(d);
	d *= min(1.0, 1.15 / max(l, 0.001));
	l = min(l, 1.15);
	float k = up * up;
	return vec3(d.x * h * k, -0.46 * l * l * h * k, d.y * h * k);
}

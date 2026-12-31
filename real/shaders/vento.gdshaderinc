// Um vento so' para todo o capim: onda larga que atravessa o campo e balanca de um lado ao outro, sem tremer.
uniform sampler2D flow : repeat_disable, filter_linear; // empurrao dos lutadores (flow.gd)
// devolve quanto a planta inclina em x e z, em fracao da altura. lag atrasa a ponta em relacao a base.
vec2 breeze(sampler2D b, vec2 xz, float slow, float own, float lag) {
	// duas camadas: a frente de vento larga, que varre o campo a uns 4 m/s, e por cima lufadas menores
	float big = textureLod(b, vec2(xz.x * 0.024 - real_wind * 0.092, xz.y * 0.014 + real_wind * 0.004), 3.0).r;
	float small = textureLod(b, vec2(xz.x * 0.070 - real_wind * 0.150, xz.y * 0.055 - real_wind * 0.011), 3.0).r;
	float gust = smoothstep(0.36, 0.64, big * 0.74 + small * 0.26) * gale();
	// todo o capim deita junto quando a frente passa e levanta atras dela; cada planta so' treme um pouco no seu tempo
	float ph = xz.x * 0.55 + xz.y * 0.24 - real_wind * slow * 1.25 + own * 1.1 - lag;
	float amp = 0.060 + 0.120 * gust;
	float side = sin(ph) + 0.28 * sin(ph * 0.53 + 1.9);
	return vec2(0.03 + 0.40 * gust * (1.0 - 0.30 * lag * (1.0 - gust)) + amp * side, amp * 0.45 * sin(ph * 0.71 + own * 2.0));
}
// capim pisado (canal G do mapa de corte)
vec2 cut_uv(vec2 xz) { return (xz + vec2(6.4, 2.6)) / vec2(12.8, 5.2); }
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

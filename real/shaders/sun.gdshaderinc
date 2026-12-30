// Sombra de nuvem: manchas largas de sol que atravessam o campo. Longe da luta, para casar com a sombra de verdade.
global uniform float real_wind;
float cloud(sampler2D b, vec2 xz) {
	float n = textureLod(b, xz * 0.016 + vec2(real_wind * 0.006, real_wind * 0.0015), 3.0).r;
	float c = smoothstep(0.42, 0.56, n);
	return mix(1.0, mix(0.16, 1.0, c), smoothstep(-2.4, -4.6, xz.y));
}

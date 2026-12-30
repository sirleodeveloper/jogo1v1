shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
// teto da caverna: rocha quase no escuro, com um resto de claridade das luzes distantes perto do horizonte
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 top : source_color = vec3(0.03, 0.03, 0.04);
uniform vec3 mid : source_color = vec3(0.09, 0.08, 0.08);
uniform vec3 low : source_color = vec3(0.20, 0.15, 0.11);
uniform vec2 town = vec2(0.6, 0.72); // de onde vem a claridade
void fragment() {
	vec2 u = UV;
	vec3 b = texture(brush, u * vec2(3.0, 1.6)).rgb;
	vec3 b2 = texture(brush, u * vec2(8.0, 5.0) + 0.3).rgb;
	float y = u.y + (b.r - 0.5) * 0.10 + (b2.g - 0.5) * 0.03;
	vec3 c = mix(top, mid, smoothstep(0.25, 0.62, y));
	c = mix(c, low, smoothstep(0.55, 0.80, y));
	float ridge = texture(brush, vec2(u.x * 3.0 + b2.r * 0.03, u.y * 5.0 + b.g * 0.12)).b;
	c *= 0.80 + 0.28 * smoothstep(0.30, 0.72, ridge);
	c += low * 0.75 * exp(-length((u - town) * vec2(2.2, 3.6)) * 3.2) * (0.7 + b2.r * 0.5);
	// rocha pendurada do teto, em duas distâncias
	for (int k = 0; k < 2; k++) {
		float fk = float(k);
		float x = u.x * (46.0 - fk * 17.0) + fk * 5.3 + (b2.g - 0.5) * 0.10;
		float id = floor(x);
		float r = fract(sin(id * 91.7 + fk * 13.0) * 4375.5);
		float r2 = fract(sin(id * 37.1 + fk * 7.0) * 9137.3);
		float t = abs(fract(x) - 0.3 - r2 * 0.4) * 2.0;
		float tip = 0.50 - fk * 0.05 + 0.03 * sin(u.x * 17.0 + fk) + r * r * 0.15 * pow(max(0.0, 1.0 - t), 1.7) + (b.r - 0.5) * 0.02;
		c = mix(c, mix(top, mid, 0.42 - fk * 0.34) * (0.75 + 0.5 * b2.g), smoothstep(0.004, -0.004, u.y - tip));
	}
	ALBEDO = c;
}

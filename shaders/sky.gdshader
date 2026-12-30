shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
// céu pintado: degradê, nuvens em pinceladas largas, sol ou lua, estrelas
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 top : source_color = vec3(0.3, 0.4, 0.6);
uniform vec3 mid : source_color = vec3(0.6, 0.6, 0.6);
uniform vec3 low : source_color = vec3(0.9, 0.7, 0.5);
uniform vec3 cloud : source_color = vec3(0.9, 0.8, 0.7);
uniform vec3 disc : source_color = vec3(1.0, 0.9, 0.7);
uniform vec3 orb = vec3(0.6, 0.6, 0.010); // onde fica o sol ou a lua (UV) e o raio
uniform float cover = 0.5;
uniform float stars = 0.0;
void fragment() {
	vec2 u = UV;
	float y = (u.y - 0.44) / 0.30; // 0 no alto da tela, 1 no horizonte
	vec3 b = texture(brush, u * vec2(2.2, 1.7)).rgb;
	vec3 b2 = texture(brush, u * vec2(7.0, 6.0) + 0.3).rgb;
	float yy = y + (b.r - 0.5) * 0.22 + (b2.g - 0.5) * 0.06;
	vec3 c = mix(top, mid, smoothstep(0.0, 0.62, yy));
	c = mix(c, low, smoothstep(0.45, 1.0, yy));
	vec2 d = (u - orb.xy) * vec2(190.0 / 80.0, 1.0);
	float r = length(d);
	if (stars > 0.0) {
		vec2 g = u * vec2(230.0, 97.0);
		vec2 id = floor(g);
		float h = fract(sin(dot(id, vec2(127.1, 311.7))) * 43758.5);
		vec2 o = vec2(fract(h * 71.3), fract(h * 137.7)) * 0.7 + 0.15;
		c += vec3(0.75, 0.80, 0.90) * step(0.90, h) * smoothstep(0.13, 0.02, length(fract(g) - o)) * stars * (1.0 - smoothstep(0.3, 0.9, y));
	}
	c += disc * (exp(-r * 9.0) * 0.30 + exp(-r * 30.0) * 0.25);
	c = mix(c, disc * (0.92 + 0.16 * b2.r), smoothstep(orb.z, orb.z * 0.88, r + (b2.g - 0.5) * 0.002));
	// nuvens: faixas esticadas, mais finas perto do horizonte
	float s = mix(1.0, 2.6, clamp(y, 0.0, 1.0));
	float n = texture(brush, vec2(u.x * 1.6 + TIME * 0.0004, u.y * 2.6 * s)).b * 0.55 + texture(brush, vec2(u.x * 4.1 - 0.2 + TIME * 0.0007, u.y * 7.5 * s)).r * 0.30 + b2.b * 0.15;
	float k = smoothstep(1.0 - cover, 1.0 - cover + 0.16, n);
	float under = texture(brush, vec2(u.x * 1.6 + TIME * 0.0004, u.y * 2.6 * s - 0.035)).b;
	vec3 cc = mix(cloud, mix(mid, top, 0.55), smoothstep(0.35, 0.62, under) * 0.75);
	cc += disc * exp(-r * 6.0) * 0.35;
	c = mix(c, cc, k * 0.85);
	ALBEDO = c;
}

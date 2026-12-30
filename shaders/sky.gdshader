shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 top : source_color = vec3(0.3, 0.4, 0.6);
uniform vec3 mid : source_color = vec3(0.9, 0.6, 0.45);
uniform vec3 low : source_color = vec3(1.0, 0.85, 0.6);
uniform vec3 cloud : source_color = vec3(1.0, 0.75, 0.6);
uniform vec2 sun = vec2(0.62, 0.62);
uniform float sun_size = 0.03;
uniform vec3 sun_color : source_color = vec3(1.0, 0.95, 0.8);
uniform float cloud_amount = 0.5;
void fragment() {
	vec2 u = UV;
	float asp = 2.4;
	vec3 b = texture(brush, u * vec2(3.0, 1.6)).rgb;
	vec3 b2 = texture(brush, u * vec2(7.0, 3.0) + 0.3).rgb;
	float y = u.y + (b.r - 0.5) * 0.05;
	vec3 c = mix(top, mid, smoothstep(0.05, 0.55, y));
	c = mix(c, low, smoothstep(0.45, 0.80, y));
	float n = texture(brush, u * vec2(1.3, 2.6) + vec2(TIME * 0.0012, 0.0)).b * 0.65 + texture(brush, u * vec2(3.1, 6.5) + vec2(TIME * 0.002, 0.2)).b * 0.35;
	n += (b.r - 0.5) * 0.22 + (b2.g - 0.5) * 0.10;
	float cl = smoothstep(0.62 - cloud_amount * 0.25, 0.74 - cloud_amount * 0.2, n) * smoothstep(0.78, 0.35, u.y);
	c = mix(c, cloud, cl * 0.75);
	c = mix(c, cloud * 1.12, cl * smoothstep(0.70, 0.80, n) * 0.6);
	float d = length((u - sun) * vec2(asp, 1.0)) + (b2.g - 0.5) * 0.004;
	c += sun_color * exp(-d * 5.5) * 0.38;
	c = mix(c, sun_color * 1.15, 1.0 - smoothstep(sun_size, sun_size + 0.004, d));
	ALBEDO = c;
}

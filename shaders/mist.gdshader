shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// Lencol de nevoa, nuvem ou neve soprada que atravessa a cena devagar.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(0.8);
uniform float power = 0.5;
uniform vec2 drift = vec2(0.02, 0.0);
uniform vec2 grain = vec2(0.35, 0.8);
uniform float thin = 0.42;
void fragment() {
	vec2 q = vec2(UV.x * grain.x * 4.0, UV.y * grain.y);
	float a = textureLod(brush, q * 0.55 - drift * TIME, 3.6).r;
	float b = textureLod(brush, q * 1.25 - drift * TIME * 1.7 + 0.4, 3.2).r;
	float n = a * 0.65 + b * 0.35;
	float edge = smoothstep(0.0, 0.45, UV.y) * (1.0 - smoothstep(0.55, 1.0, UV.y)) * smoothstep(0.0, 0.12, UV.x) * (1.0 - smoothstep(0.88, 1.0, UV.x));
	ALBEDO = tint * (0.90 + 0.2 * a);
	ALPHA = power * edge * smoothstep(thin, thin + 0.30, n);
}

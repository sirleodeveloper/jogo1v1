shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(1.0, 0.96, 0.88);
void fragment() {
	float b = texture(brush, vec2(UV.y * 0.9, UV.x * 0.35)).r;
	float a = COLOR.a * smoothstep(0.05, 0.75, UV.y);
	ALPHA = clamp(a * smoothstep(0.75 - a, 1.05 - a * 0.6, b + 0.35), 0.0, 1.0) * 0.46;
	ALBEDO = color_a;
}

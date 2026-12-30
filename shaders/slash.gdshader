shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float b = texture(brush, UV * vec2(0.4, 0.2)).g;
	float w = (1.0 - p.x * p.x) * 0.55;
	ALBEDO = mix(vec3(0.30, 0.03, 0.04), vec3(0.55, 0.08, 0.07), b);
	ALPHA = 1.0 - smoothstep(w - 0.12, w, abs(p.y) + (b - 0.5) * 0.5);
}

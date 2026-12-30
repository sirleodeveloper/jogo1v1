shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// borrão de movimento da ponta: um arco fino e apagado, sem brilho
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(0.62, 0.61, 0.60);
void fragment() {
	float b = texture(brush, vec2(UV.y * 0.6, UV.x * 0.25)).r;
	ALPHA = clamp(COLOR.a * UV.y * (0.55 + b * 0.6), 0.0, 1.0) * 0.26;
	ALBEDO = color_a;
}

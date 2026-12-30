shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// borrao de movimento da ponta: fino, apagado, sem brilho
uniform vec3 color_a : source_color = vec3(0.50, 0.50, 0.50);
void fragment() {
	ALPHA = clamp(COLOR.a * UV.y, 0.0, 1.0) * 0.20;
	ALBEDO = color_a;
}

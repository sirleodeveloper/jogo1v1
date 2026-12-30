shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// Clarao do sol baixo: halo largo e quente que vaza por cima das arvores.
uniform vec3 color : source_color = vec3(1.0, 0.72, 0.44);
uniform float power = 0.6;
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float f = clamp(1.0 - d, 0.0, 1.0);
	float g = pow(f, 3.0) * 0.55 + pow(f, 14.0) * 1.6 + pow(f, 60.0) * 6.0;
	ALBEDO = color * g * power * (0.96 + 0.04 * sin(TIME * 0.7));
	ALPHA = 1.0;
}

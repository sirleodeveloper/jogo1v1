shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// Tudo que e' pequeno e solto: fagulha, sangue, poeira, folha, cinza. Um material para todos.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float n = texture(brush, UV * 0.13 + COLOR.gb).r;
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * smoothstep(1.0, 0.55, r + (n - 0.5) * 0.7);
}

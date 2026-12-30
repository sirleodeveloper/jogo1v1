shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// borrao de movimento da ponta: fino, apagado, sem brilho
uniform vec3 color_a : source_color = vec3(0.50, 0.50, 0.50);
uniform vec4 lo[12]; // ponto de dentro e força
uniform vec4 hi[12]; // ponta
varying float k;
void vertex() {
	int i = int(UV.x + 0.5);
	vec4 p = UV.y > 0.5 ? hi[i] : lo[i];
	VERTEX = p.xyz;
	k = p.w;
}
void fragment() {
	ALPHA = clamp(k * UV.y, 0.0, 1.0) * 0.20;
	ALBEDO = color_a;
}

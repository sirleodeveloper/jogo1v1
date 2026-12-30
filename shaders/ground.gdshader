shader_type spatial;
render_mode unshaded, world_vertex_coords, fog_disabled, shadows_disabled;
// Terra por baixo do capim vivo.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 low_c : source_color = vec3(0.1);
uniform vec3 haze_c : source_color = vec3(0.5);
uniform vec2 haze_z = vec2(9.0, 30.0);
uniform float haze_max = 0.7;
varying vec3 wp;
void vertex() { wp = VERTEX; }
void fragment() {
	float n = texture(brush, wp.xz * 0.21).r;
	ALBEDO = mix(low_c * (0.62 + 0.5 * n), haze_c, haze_max * smoothstep(haze_z.x, haze_z.y, -VERTEX.z));
}

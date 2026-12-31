shader_type spatial;
render_mode ambient_light_disabled, fog_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
#include "res://real/shaders/corpo.gdshaderinc"
void vertex() { v_leaf = body_vertex((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz); }
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	if (distance(UV, vec2(0.935, 0.93)) < 0.075) discard; // lente transparente do modelo
	ALBEDO = c * 0.50;
	ROUGHNESS = 0.55;
	SPECULAR = 0.06;
	EMISSION = ALBEDO * body_ambient(NORMAL, INV_VIEW_MATRIX, 0.55) + body_mirror(NORMAL, VIEW, INV_VIEW_MATRIX, 0.12, vec3(0.025), 0.6);
}
void light() { DIFFUSE_LIGHT += max(dot(NORMAL, LIGHT), 0.0) * 0.6 * ATTENUATION * v_leaf.x * LIGHT_COLOR / PI; }

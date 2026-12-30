shader_type spatial;
render_mode cull_disabled, specular_disabled, depth_draw_opaque;
#include "toon.gdshaderinc"
uniform sampler2D leaf : filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(0.8, 0.4, 0.15);
uniform vec3 color_b : source_color = vec3(0.5, 0.2, 0.12);
uniform float sway = 0.04;
uniform float tuft = 0.0;
varying float vr;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float k = tuft > 0.5 ? (1.0 - UV.y) : 1.0;
	VERTEX.x += sin(TIME * 1.3 + w.x * 0.8 + w.z * 0.6) * sway * k;
	VERTEX.y += sin(TIME * 1.7 + w.x * 1.1) * sway * 0.4 * k;
	vr = INSTANCE_CUSTOM.x;
}
void fragment() {
	vec4 t = texture(leaf, UV);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	ALBEDO = mix(color_b, color_a, clamp(t.r * 0.9 + vr * 0.5 - 0.1, 0.0, 1.0)) * (0.75 + t.r * 0.5);
	ROUGHNESS = clamp(t.r, 0.05, 1.0);
	if (!FRONT_FACING) NORMAL = -NORMAL;
	GI_APPLY;
}
#include "toon_light.gdshaderinc"

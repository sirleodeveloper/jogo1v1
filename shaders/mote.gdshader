shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;
#include "toon.gdshaderinc"
// folhas e poeira no ar: só aparecem quando uma luz as alcança
uniform vec3 color_a : source_color = vec3(1.0);
uniform float leaf = 0.0;
uniform float glow_mul = 1.0;
void vertex() {
	float a = INSTANCE_CUSTOM.x;
	mat4 w = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	w = w * mat4(vec4(cos(a), -sin(a), 0.0, 0.0), vec4(sin(a), cos(a), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * w;
}
void fragment() {
	ALBEDO = color_a;
	if (leaf < 0.5) ALPHA = smoothstep(1.0, 0.2, length(UV * 2.0 - 1.0)) * 0.7;
	NORMAL = VIEW;
	GI_APPLY;
}
void light() { DIFFUSE_LIGHT += LIGHT_COLOR / PI * ATTENUATION * 0.55 * glow_mul; }

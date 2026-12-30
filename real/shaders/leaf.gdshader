shader_type spatial;
render_mode cull_disabled, specular_disabled, fog_disabled, ambient_light_disabled;
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D copa : repeat_enable, filter_linear;
varying float v_l;
// Folha caida: ponta, nervura e luz que atravessa.
varying vec3 col;
void vertex() { col = mix(vec3(0.17, 0.040, 0.018), vec3(0.24, 0.13, 0.045), INSTANCE_CUSTOM.x) * mix(0.55, 1.2, INSTANCE_CUSTOM.y); v_l = leaves(copa, (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz); }
void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float a = atan(q.y, q.x);
	if (length(q) > 0.42 + 0.50 * abs(cos(a * 2.5))) discard;
	ALBEDO = col * mix(0.65, 1.0, smoothstep(0.0, 0.10, abs(q.y)));
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * bounce(vec3(0.0, 1.0, 0.0), v_l);
}
void light() { DIFFUSE_LIGHT += (max(dot(NORMAL, LIGHT), 0.0) + 0.25 * max(dot(-NORMAL, LIGHT), 0.0)) * ATTENUATION * v_l * LIGHT_COLOR / PI; }

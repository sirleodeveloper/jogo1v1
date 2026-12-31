shader_type spatial;
render_mode ambient_light_disabled, fog_disabled;
// Katana: aco polido que espelha o ceu e o campo; cabo de cordao fosco.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_n : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_m : filter_linear_mipmap_anisotropic;
uniform sampler2D brush : source_color, repeat_enable, filter_linear_mipmap;
uniform float blood = 0.0;
uniform float tip = 0.76;
#include "res://real/shaders/corpo.gdshaderinc"
varying vec3 lp;
void vertex() {
	lp = VERTEX;
	v_leaf = body_vertex((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
}
void fragment() {
	vec3 m = texture(tex_m, UV).rgb;
	vec3 c = texture(tex, UV).rgb;
	float blade = smoothstep(0.02, 0.06, lp.y);
	c = mix(c, min(c * 1.2 + 0.03, vec3(0.58)), blade);
	vec3 b = texture(brush, lp.xy * vec2(7.0, 2.6)).rgb;
	float g = blade * smoothstep(1.0 - blood, 1.25 - blood, b.r * 0.7 + 0.35 * lp.y) * step(0.01, blood);
	ALBEDO = mix(c, vec3(0.050, 0.004, 0.004), g);
	METALLIC = mix(m.b, 0.0, g);
	ROUGHNESS = mix(mix(m.g, m.g * 0.42 + 0.06, blade), 0.25, g);
	if (WETNESS > 0.01) { // gotas que seguram na lamina
		float g2 = smoothstep(0.62, 0.74, texture(brush, lp.xy * vec2(24.0, 9.0) + lp.zz * 9.0).b) * WETNESS;
		ROUGHNESS = mix(ROUGHNESS, 0.08, g2);
		ALBEDO = mix(ALBEDO, ALBEDO * 1.35, g2);
	}
	NORMAL = bumped(NORMAL, TANGENT, BINORMAL, texture(tex_n, UV).rgb, 1.0);
	EMISSION = ALBEDO * body_ambient(NORMAL, INV_VIEW_MATRIX, m.r) * (1.0 - METALLIC);
	EMISSION += body_mirror(NORMAL, VIEW, INV_VIEW_MATRIX, ROUGHNESS, mix(vec3(0.04), ALBEDO, METALLIC), m.r);
}
void light() {
	float a = ATTENUATION * v_leaf.x;
	DIFFUSE_LIGHT += max(dot(NORMAL, LIGHT), 0.0) * (1.0 - METALLIC) * a * LIGHT_COLOR / PI;
	SPECULAR_LIGHT += glint(NORMAL, LIGHT, VIEW, ROUGHNESS, mix(vec3(0.04), ALBEDO, METALLIC)) * a * LIGHT_COLOR / PI;
}

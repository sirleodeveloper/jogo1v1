shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Terreno em volta, quase todo coberto pelo mato: luz pronta, duas leituras por ponto.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D land : repeat_disable, filter_linear_mipmap;
uniform sampler2D b_c : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D copa : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
varying vec3 v_sun;
varying vec3 v_sky;
varying vec4 v_air;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_sun = SUN_C * max(dot(NORMAL, SUN), 0.0) * cloud(brush, wp.xz) * mix(1.0, leaves(copa, wp), smoothstep(-7.0, -4.0, wp.z));
	v_sky = bounce(NORMAL, 0.6) * 0.95;
	v_air = haze(wp, CAMERA_POSITION_WORLD);
}
void fragment() {
	vec4 g = texture(land, (wp.xz + vec2(24.0, 30.0)) / vec2(48.0, 36.0));
	vec3 cb = texture(b_c, wp.xz * 0.40).rgb;
	vec3 c = mix(vec3(0.205, 0.148, 0.100), cb * vec3(0.56, 0.52, 0.43), smoothstep(0.30, 0.70, g.r)) * (0.55 + 0.75 * g.g);
	ALBEDO = mix(c * (v_sun * g.b + v_sky * g.a), v_air.rgb, v_air.a);
}

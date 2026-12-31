shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// Lencol de nevoa rente a agua: corre devagar, rasga e fecha.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform float power = 0.5;
uniform float seed_ = 0.0;
uniform float scale = 0.05;
varying vec3 tint;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float s = max(dot(normalize(wp - CAMERA_POSITION_WORLD), DISC), 0.0);
	tint = mix(AIR_C * 1.08, AIR_SUN, pow(s, 6.0) * 0.8);
}
void fragment() {
	float a = textureLod(brush, vec2(wp.x * scale + real_wind * 0.0045 + seed_, wp.y * scale * 2.2 + seed_ * 3.1), 3.0).r;
	float b = textureLod(brush, vec2(wp.x * scale * 0.37 - real_wind * 0.0020 + seed_ * 1.7, seed_ + wp.y * scale), 3.0).r;
	float n = smoothstep(0.30, 0.72, a * 0.55 + b * 0.45);
	float y = 1.0 - UV.y;
	ALBEDO = tint;
	ALPHA = power * clamp(MIST * 0.75, 0.4, 1.3) * smoothstep(1.0, 0.15, y + (1.0 - n) * 0.55) * (0.35 + 0.65 * n) * smoothstep(0.0, 0.12, UV.x) * smoothstep(1.0, 0.88, UV.x) * smoothstep(0.0, 0.10, y);
}

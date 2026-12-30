shader_type spatial;
render_mode unshaded;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(0.25, 0.35, 0.42);
uniform vec3 color_b : source_color = vec3(0.7, 0.62, 0.58);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float b = texture(brush, wp.xz * vec2(0.035, 0.16) + vec2(TIME * 0.006, TIME * 0.012)).r;
	float b2 = texture(brush, wp.xz * vec2(0.09, 0.42) - vec2(TIME * 0.010, 0.0)).g;
	float n = b * 0.6 + b2 * 0.4;
	vec3 c = mix(color_a, color_b, smoothstep(0.42, 0.66, n) * 0.55 + clamp(-wp.z / 90.0, 0.0, 0.6));
	ALBEDO = c;
}

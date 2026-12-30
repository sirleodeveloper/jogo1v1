shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(0.3);
uniform vec3 color_b : source_color = vec3(0.6);
uniform float grain = 0.10;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 b = texture(brush, wp.xy * vec2(0.05, 0.09)).rgb;
	vec3 b2 = texture(brush, wp.xy * 0.21).rgb;
	vec3 c = mix(color_b, color_a, smoothstep(0.0, 1.0, UV.y + (b.r - 0.5) * 0.35));
	ALBEDO = c * (1.0 + (b.r - 0.5) * grain * 2.0 + (b2.g - 0.5) * grain);
}

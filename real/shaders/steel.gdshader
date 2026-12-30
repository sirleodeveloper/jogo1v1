shader_type spatial;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_n : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_m : filter_linear_mipmap_anisotropic;
uniform sampler2D brush : source_color, repeat_enable, filter_linear_mipmap;
uniform float blood = 0.0;
uniform float tip = 0.76;
varying vec3 lp;
void vertex() { lp = VERTEX; }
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
	NORMAL_MAP = texture(tex_n, UV).rgb;
	AO = m.r;
}

shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
#include "figure.gdshaderinc"
uniform sampler2D face : filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(0.86, 0.62, 0.48);
uniform vec3 lip_color : source_color = vec3(0.72, 0.36, 0.33);
uniform vec3 brow_color : source_color = vec3(0.16, 0.10, 0.08);
uniform float is_face = 0.0;
uniform sampler2D beard_tex : filter_linear_mipmap, hint_default_black;
uniform float beard = 0.0;
uniform float glove = 0.0;
uniform vec3 glove_color : source_color = vec3(0.2, 0.16, 0.15);
uniform float blood = 0.0; // rosto e maos sujos de sangue
void vertex() { lpos = VERTEX; lnor = NORMAL; ao = UV2.y; }
void fragment() {
	vec3 n0 = normalize(lnor);
	vec3 b = texture(brush, is_face > 0.5 ? UV * vec2(1.1, 1.3) : lpos.xy * 6.0).rgb;
	vec3 b2 = texture(brush, is_face > 0.5 ? UV * 3.1 + 0.2 : lpos.zy * 15.0).rgb;
	vec3 c = color_a * (0.86 + (b.r - 0.5) * 0.26 + (b2.g - 0.5) * 0.14);
	if (is_face > 0.5 && UV.x > 0.0 && UV.x < 1.0 && UV.y > 0.0 && UV.y < 1.0) {
		vec3 m = texture(face, UV).rgb;
		c = mix(c, c * vec3(1.06, 0.80, 0.76), m.b * 0.5);
		c = mix(c, c * lip_color * 1.35, m.r * 0.55);
		c = mix(c, brow_color, m.g * 0.90);
		c = mix(c, mix(c, brow_color, 0.75), clamp(texture(beard_tex, UV).r * (0.7 + b2.g * 0.6), 0.0, 1.0) * beard);
	}
	c = mix(c, glove_color * (0.8 + b.r * 0.4), glove * smoothstep(0.3, 0.4, COLOR.r));
	if (blood > 0.0) c = mix(c, vec3(0.13, 0.012, 0.010), smoothstep(1.02 - blood * 0.50, 1.08 - blood * 0.50, b2.r * 0.6 + b.g * 0.6) * 0.92);
	NORMAL = normalize(mix(NORMAL, planes(NORMAL, VERTEX), is_face > 0.5 ? 0.35 : 0.8));
	ALBEDO = lit(c, NW, VW, WP, b.r, 0.0);
}

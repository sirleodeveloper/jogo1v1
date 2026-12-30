shader_type spatial;
render_mode specular_disabled;
#include "toon.gdshaderinc"
uniform sampler2D face : filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(0.86, 0.62, 0.48);
uniform vec3 lip_color : source_color = vec3(0.72, 0.36, 0.33);
uniform vec3 brow_color : source_color = vec3(0.16, 0.10, 0.08);
uniform float is_face = 0.0;
uniform sampler2D beard_tex : filter_linear_mipmap, hint_default_black;
uniform float beard = 0.0; // 0 sem barba .. 1 cerrada
uniform float glove = 0.0;
uniform vec3 glove_color : source_color = vec3(0.2, 0.16, 0.15);
void vertex() { lpos = VERTEX; lnor = NORMAL; }
void fragment() {
	vec3 b = tri_brush(lpos * 7.0, lnor);
	vec3 b2 = tri_brush(lpos * 19.0 + 0.2, lnor);
	vec3 c = color_a;
	c *= 1.0 + (b.r - 0.5) * 0.16 + (b2.g - 0.5) * 0.10;
	c = mix(c, c * vec3(1.08, 0.94, 0.88), b.b * 0.6);
	if (is_face > 0.5 && UV.x > 0.0 && UV.x < 1.0 && UV.y > 0.0 && UV.y < 1.0) {
		vec3 m = texture(face, UV).rgb;
		c = mix(c, c * vec3(1.12, 0.74, 0.70), m.b * 0.6);
		c = mix(c, c * lip_color * 1.45, m.r * 0.75);
		c = mix(c, brow_color, m.g * 0.88);
		c = mix(c, mix(c, brow_color, 0.75), clamp(texture(beard_tex, UV).r * (0.7 + b2.g * 0.6), 0.0, 1.0) * beard);
	}
	c = mix(c, glove_color * (0.8 + b.r * 0.4), glove * smoothstep(0.3, 0.4, COLOR.r));
	ALBEDO = c;
	ROUGHNESS = clamp(b.r, 0.05, 1.0);
	GI_APPLY;
}
#include "toon_light.gdshaderinc"

shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "toon.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.16, 0.10, 0.08);
void vertex() { lpos = VERTEX; lnor = NORMAL; }
void fragment() {
	vec3 b = texture(brush, vec2(UV.x * 0.9, UV.y * 0.18)).rgb;
	vec3 c = color_a * (0.62 + COLOR.b * 0.75);
	c *= 1.0 + (b.g - 0.5) * 0.7;
	c += color_a * smoothstep(0.62, 0.95, COLOR.b) * 0.30;
	ALBEDO = c;
	ROUGHNESS = clamp(b.g, 0.05, 1.0);
	GI_APPLY;
}
#include "toon_light.gdshaderinc"

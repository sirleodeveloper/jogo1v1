shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled, shadows_disabled;
#include "figure.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.16, 0.10, 0.08);
void vertex() { lpos = VERTEX; lnor = NORMAL; ao = 0.55 + 0.45 * COLOR.b; }
void fragment() {
	vec3 b = texture(brush, vec2(UV.x * 0.9, UV.y * 0.18)).rgb;
	vec3 c = color_a * (0.55 + COLOR.b * 0.55) * (0.75 + b.g * 0.5);
	if (dot(NORMAL, VIEW) < 0.0) NORMAL = -NORMAL;
	NORMAL = planes(NORMAL, VERTEX);
	ALBEDO = lit(c, NW, VW, WP, b.g, 0.0);
}

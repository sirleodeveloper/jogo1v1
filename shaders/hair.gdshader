shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled, shadows_disabled;
#include "figure.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.16, 0.10, 0.08);
void vertex() { lpos = VERTEX; lnor = NORMAL; ao = 0.55 + 0.45 * COLOR.b; SHADE_BODY }
void fragment() {
	float a = texture(brush, vec2(UV.x * 0.07, UV.y * 0.05)).g;
	float d = texture(brush, vec2(UV.x * 0.21 + 0.3, UV.y * 0.09)).r;
	float strand = smoothstep(0.30, 0.70, a * 0.55 + d * 0.45); // riscos de pincel no sentido do fio
	vec3 c = (color_a * 1.15 + 0.010) * (0.50 + COLOR.b * 0.60) * mix(0.84, 1.08, strand);
	if (dot(NORMAL, VIEW) < 0.0) NORMAL = -NORMAL;
	NORMAL = normalize(mix(NORMAL, planes(NORMAL, VERTEX), 0.35));
	ALBEDO = lit(c, NW, VW, WP, 0.5, 0.25);
}

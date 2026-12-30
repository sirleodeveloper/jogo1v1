shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
#include "figure.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.12, 0.08, 0.06);
void vertex() { lpos = VERTEX; lnor = NORMAL; ao = 0.7; }
void fragment() {
	float r = length(UV - 0.5);
	vec3 c = mix(vec3(0.42, 0.38, 0.35), color_a, smoothstep(0.215, 0.19, r));
	c = mix(c, vec3(0.008), smoothstep(0.10, 0.085, r));
	ALBEDO = lit(c, NW, VW, WP, 0.5, 0.0);
}

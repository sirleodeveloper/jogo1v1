shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
#include "figure.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.12, 0.08, 0.06);
void vertex() { lpos = VERTEX; lnor = NORMAL; ao = 0.7; }
void fragment() {
	vec2 q = UV - 0.5;
	float r = length(q);
	vec3 c = mix(vec3(0.60, 0.55, 0.50), color_a * (0.8 + 2.2 * smoothstep(0.02, 0.16, q.y)), smoothstep(0.205, 0.19, r));
	c = mix(c, vec3(0.006), smoothstep(0.095, 0.085, r) + smoothstep(0.165, 0.19, r) * smoothstep(0.215, 0.20, r) * 0.7);
	c *= mix(0.35, 1.0, smoothstep(-0.20, -0.03, q.y)); // sombra da palpebra
	vec3 o = lit(c, NW, VW, WP, 0.5, 0.0);
	ALBEDO = o + key_col * 0.35 * smoothstep(0.036, 0.026, length(q - vec2(-0.07 * sign(form_dir.x) * -1.0, -0.075)));
}

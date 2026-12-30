shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "toon.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.8, 0.82, 0.85);
uniform float heat = 0.0;
void vertex() { lpos = VERTEX; lnor = NORMAL; }
void fragment() {
	vec3 b = texture(brush, vec2(lpos.x * 6.0, lpos.y * 1.6)).rgb;
	vec3 c = color_a * (0.72 + 0.12 * COLOR.g);
	c = mix(c, color_a * 1.25, smoothstep(0.35, 0.6, COLOR.r + (b.g - 0.5) * 0.35));
	c *= 1.0 + (b.r - 0.5) * 0.25;
	ALBEDO = c;
	float gl = smoothstep(0.55, 0.95, abs(dot(reflect(-VIEW, NORMAL), normalize((VIEW_MATRIX * vec4(0.3, 0.8, 0.5, 0.0)).xyz))));
	EMISSION = color_a * (gl * 0.22 + 0.05) + vec3(1.0, 0.8, 0.5) * heat;
	ROUGHNESS = clamp(b.r, 0.05, 1.0);
	GI_APPLY;
}
#include "toon_light.gdshaderinc"

shader_type spatial;
render_mode specular_disabled;
#include "toon.gdshaderinc"
uniform vec3 iris : source_color = vec3(0.36, 0.22, 0.12);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	vec3 c = mix(vec3(0.84, 0.80, 0.77), vec3(0.62, 0.50, 0.48), smoothstep(0.5, 1.0, r));
	vec3 ir = iris * (0.75 + 0.9 * smoothstep(0.1, 0.5, r)) * (1.0 + 0.5 * p.y);
	ir = mix(ir, iris * 0.25, smoothstep(0.40, 0.48, r));
	c = mix(ir, c, smoothstep(0.47, 0.52, r));
	c = mix(vec3(0.03), c, smoothstep(0.18, 0.22, r));
	c = mix(c, vec3(1.0), 1.0 - smoothstep(0.07, 0.10, length(p - vec2(-0.16, -0.18))));
	c *= mix(0.55, 1.0, smoothstep(-0.55, -0.1, p.y));
	ALBEDO = c;
	ROUGHNESS = 0.5;
	GI_APPLY;
}
#include "toon_light.gdshaderinc"

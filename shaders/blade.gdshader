shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "toon.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.8, 0.82, 0.85);
// COLOR: r = perto do fio, g = face das costas, b = sulco central
void vertex() { lpos = VERTEX; lnor = NORMAL; }
void fragment() {
	if (dot(NORMAL, VIEW) < 0.0) NORMAL = -NORMAL; // o lado visível sempre recebe a luz
	vec3 b = texture(brush, vec2(lpos.x * 6.0, lpos.y * 1.6)).rgb;
	vec3 b2 = texture(brush, vec2(lpos.x * 2.0, lpos.y * 7.0)).rgb;
	vec3 c = color_a * (0.60 + 0.10 * COLOR.g);
	c = mix(c, color_a * 1.10, smoothstep(0.45, 0.72, COLOR.r + (b.g - 0.5) * 0.25));
	c *= mix(1.0, 0.55, smoothstep(0.60, 0.70, COLOR.b));
	c *= 1.0 + (b.r - 0.5) * 0.25 + (b2.g - 0.5) * 0.16;
	ALBEDO = c;
	// reflexo de aço polido: só quando a lâmina pega a luz, sem brilho próprio
	float gl = smoothstep(0.80, 0.98, abs(dot(reflect(-VIEW, NORMAL), normalize((VIEW_MATRIX * vec4(0.3, 0.8, 0.5, 0.0)).xyz))));
	EMISSION = color_a * gl * 0.10;
	ROUGHNESS = clamp(b.r, 0.05, 1.0);
	GI_APPLY;
}
#include "toon_light.gdshaderinc"

shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "toon.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.4, 0.3, 0.3);
uniform vec3 color_b : source_color = vec3(0.4, 0.3, 0.3); // mangas
uniform vec3 color_c : source_color = vec3(0.2, 0.2, 0.2); // barras
uniform vec3 color_in : source_color = vec3(0.8, 0.8, 0.8); // abertura da frente
uniform float open_front = 0.0; // 0 fechada .. 1 aberta
uniform float pattern = 0.0; // 1 xadrez, 2 listras
uniform float brush_scale = 3.0;
uniform vec3 glow : source_color = vec3(0.0); // janela ou placa acesa por dentro
void vertex() { lpos = VERTEX; lnor = NORMAL; }
void fragment() {
	vec3 b = tri_brush(lpos * brush_scale, lnor);
	vec3 b2 = tri_brush(lpos * brush_scale * 2.7 + 0.37, lnor);
	vec3 c = mix(color_a, color_b, smoothstep(0.45, 0.55, COLOR.g));
	if (pattern > 0.5 && pattern < 1.5) {
		vec3 q = lpos * 34.0;
		float s = step(0.55, sin(q.y)) + step(0.55, sin(q.x + q.z));
		c = mix(c, color_c, s * 0.38);
	} else if (pattern > 1.5) {
		c = mix(c, color_c, step(0.4, sin(lpos.y * 90.0)) * 0.7);
	}
	c = mix(c, color_c, smoothstep(0.45, 0.55, COLOR.b + (b2.g - 0.5) * 0.1));
	if (open_front > 0.01) {
		float w = 0.012 + open_front * (0.045 + 0.10 * clamp(lpos.y - 1.12, 0.0, 0.4)) + (b.g - 0.5) * 0.004;
		float d = abs(lpos.x) - w;
		float f = step(0.4, COLOR.r);
		c = mix(c, color_c * 0.85, f * (1.0 - smoothstep(0.012, 0.014, d)));
		c = mix(c, color_in, f * (1.0 - smoothstep(-0.001, 0.001, d)));
	}
	c *= 1.0 + (b.r - 0.5) * 0.34 + (b2.g - 0.5) * 0.18;
	c = mix(c, c * vec3(1.10, 0.98, 0.86), b.b * 0.5);
	ALBEDO = c;
	ROUGHNESS = clamp(b.r, 0.05, 1.0);
	if (!FRONT_FACING) { NORMAL = -NORMAL; ALBEDO *= 0.6; }
	EMISSION = glow * (0.45 + b.r * 0.4 + 0.5 * smoothstep(-0.4, 0.6, lpos.y));
	GI_APPLY;
}
#include "toon_light.gdshaderinc"

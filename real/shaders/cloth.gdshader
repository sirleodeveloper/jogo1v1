shader_type spatial;
render_mode cull_disabled;
// Pano, couro, laca e ferro com luz de verdade. UV em metros; UV2 e COLOR.b guardam a posicao em repouso (para os cortes).
uniform sampler2D brush : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D tex_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_m : repeat_enable, filter_linear_mipmap_anisotropic; // R variacao, G rugosidade, B oclusao
uniform vec3 color_a : source_color = vec3(0.2);
uniform vec3 color_b : source_color = vec3(0.2); // desbotado / segunda cor
uniform vec3 dirt : source_color = vec3(0.14, 0.11, 0.08);
uniform vec2 scale = vec2(3.0);
uniform float bump = 1.0;
uniform float rough = 1.0;
uniform float metal = 0.0;
uniform float spec = 0.3;
uniform float fuzz = 0.3;
uniform float lace = 0.0; // 1 = lamina com cordoes
uniform float wear = 0.4; // quina gasta
uniform float hem = 0.0;  // barra suja
uniform float hem_h = 0.35;
uniform float stripe = 0.0;
uniform float through = 0.0; // luz que atravessa
#include "res://shaders/wounds.gdshaderinc"

void fragment() {
	vec3 p = vec3(UV2, COLOR.b - 0.5);
	vec2 uv = UV * scale;
	vec3 m = texture(tex_m, uv).rgb;
	vec3 b = texture(brush, p.xy * 0.9 + p.zz * 0.6).rgb;
#ifdef LITE
	vec3 b2 = b.gbr;
#else
	vec3 b2 = texture(brush, p.xy * 4.3 + p.zz * 3.1).rgb;
#endif
	float g = (COLOR.g - 0.5) * 2.0;
	vec3 c = mix(color_a, color_b, smoothstep(0.35, 0.75, b.r * 0.6 + b2.g * 0.4));
	float r = m.g * rough;
	float mt = metal;
	float sp = spec;
	float fz = fuzz;
	if (lace > 0.5) {
		c = mix(color_b, color_a, step(0.05, m.r)) * mix(0.75, 1.15, m.r);
		fz *= step(0.05, m.r);
		sp = mix(0.6, 0.2, step(0.05, m.r));
	} else {
		c *= mix(0.72, 1.28, m.r);
	}
	if (stripe > 0.0) {
		float s = fract(UV.x * 34.0);
		c = mix(c, c * 0.62, stripe * smoothstep(0.10, 0.14, abs(s - 0.5)) * smoothstep(0.24, 0.20, abs(s - 0.5)));
	}
	// quina gasta clareia, vao junta poeira
	float edge = smoothstep(0.10, 0.75, g + (b2.r - 0.5) * 0.5);
	c = mix(c, mix(c * 1.9 + 0.02, vec3(0.42, 0.40, 0.37), metal), edge * wear);
	r = mix(r, r * 0.7, edge * wear * metal);
	c = mix(c, dirt, clamp(-g, 0.0, 1.0) * 0.30 + (1.0 - COLOR.r) * 0.12);
	float d = smoothstep(hem + hem_h, hem, p.y + (b.g - 0.5) * 0.22) * (0.55 + 0.45 * b2.r);
	c = mix(c, dirt, d * 0.75);
	r = mix(r, 0.95, d * 0.6);
	mt *= 1.0 - d * 0.7;
	vec3 w = wounds(c, p, b, b2);
	float wet = clamp(length(w - c) * 6.0, 0.0, 1.0);
	ALBEDO = w * mix(0.45, 1.0, COLOR.r);
	r = mix(r, 0.32, wet * 0.8);
	ROUGHNESS = clamp(r, 0.12, 1.0);
	METALLIC = mt * (1.0 - wet);
	SPECULAR = mix(sp, 0.5, wet);
#ifndef LITE
	NORMAL_MAP = texture(tex_n, uv).rgb;
	NORMAL_MAP_DEPTH = bump;
#endif
	AO = COLOR.r * mix(1.0, m.b, 0.7);
	AO_LIGHT_AFFECT = 0.35;
	RIM = fz * (1.0 - wet);
	RIM_TINT = 0.7;
	BACKLIGHT = c * through;
}

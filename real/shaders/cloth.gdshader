shader_type spatial;
#ifdef SHINE
render_mode cull_disabled, fog_disabled;
#else
render_mode cull_disabled, fog_disabled, ambient_light_disabled;
#endif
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
#include "res://real/shaders/corpo.gdshaderinc"
varying float v_fz;

void vertex() { v_leaf = body_vertex((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz); }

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
	NORMAL = bumped(NORMAL, TANGENT, BINORMAL, texture(tex_n, uv).rgb, bump * 1.15);
#endif
	float ao = COLOR.r * mix(1.0, m.b, 0.7);
	v_fz = fz * (1.0 - wet);
#ifdef SHINE
	AO = ao;
#else
	vec3 amb = body_ambient(NORMAL, INV_VIEW_MATRIX, ao);
	// felpa: o contorno do pano pega a luz do ceu
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = amb * (ALBEDO + (ALBEDO * 0.7 + 0.010) * v_fz * rim * rim);
#endif
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float a = ATTENUATION * v_leaf.x;
	float d = max(nl, 0.0) * (1.0 - METALLIC);
	d += through * clamp(-nl, 0.0, 1.0) * 0.8;
	DIFFUSE_LIGHT += d * a * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float nv = max(dot(NORMAL, VIEW), 0.0);
	float r2 = max(ROUGHNESS * ROUGHNESS, 0.02);
	float nh = max(dot(NORMAL, h), 0.0);
	float q = nh * nh * (r2 * r2 - 1.0) + 1.0;
	float g = r2 * r2 / (q * q) * 0.25 / max(mix(r2, 1.0, max(nl, 0.0) * 0.5 + nv * 0.5), 0.05);
	vec3 f0 = mix(vec3(0.08 * SPECULAR_AMOUNT), ALBEDO, METALLIC);
	vec3 f = f0 + (1.0 - f0) * pow(1.0 - max(dot(LIGHT, h), 0.0), 5.0) * (1.0 - ROUGHNESS * 0.6);
	SPECULAR_LIGHT += min(g, 30.0) * f * max(nl, 0.0) * a * LIGHT_COLOR / PI;
	// felpa do pano acesa pelo sol de tras
	SPECULAR_LIGHT += v_fz * ALBEDO * pow(1.0 - nv, 3.0) * smoothstep(-0.3, 0.5, nl) * a * LIGHT_COLOR * 0.9;
}

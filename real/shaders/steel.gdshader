shader_type spatial;
render_mode ambient_light_disabled, fog_disabled;
// Katana: aco polido que espelha o ceu e o campo; cabo de cordao fosco.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_n : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_m : filter_linear_mipmap_anisotropic;
uniform sampler2D brush : source_color, repeat_enable, filter_linear_mipmap;
uniform float blood = 0.0;
uniform float tip = 0.76;
uniform vec3 wrap : source_color = vec3(0.1); // cor do cordao do cabo
uniform float wrap_k = 0.0;
uniform int finish = 0; // 0 polida, 1 tempera ondulada, 2 sulco, 3 escurecida, 4 antiga
#include "res://real/shaders/corpo.gdshaderinc"
varying vec3 lp;
void vertex() {
	lp = VERTEX;
	v_leaf = body_vertex((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz));
}
void fragment() {
	vec3 m = texture(tex_m, UV).rgb;
	vec3 c = texture(tex, UV).rgb;
	// COLOR: r = do fio (0) ao dorso (1); g = cabo 0, guarda 0.5, lamina 1
	float blade = smoothstep(0.7, 0.95, COLOR.g);
	c = mix(c, min(c * 1.2 + 0.03, vec3(0.58)), blade);
	float lum = dot(c, vec3(0.33));
	c = mix(c, wrap * clamp(lum * 14.0, 0.25, 2.4) + vec3(0.12) * smoothstep(0.16, 0.30, lum), wrap_k * step(COLOR.g, 0.1));
	float acr = COLOR.r;
	float ham = 0.0;
	if (finish == 1) {
		float l = 0.36 + 0.07 * sin(lp.y * 150.0) + 0.05 * sin(lp.y * 61.0 + 1.3) + 0.03 * sin(lp.y * 331.0);
		ham = smoothstep(l + 0.05, l - 0.05, acr) * blade;
		float line = smoothstep(0.07, 0.0, abs(acr - l)) * blade;
		c = mix(c, c * 0.62, blade * (1.0 - ham) * 0.7);
		c = mix(c, vec3(0.62, 0.63, 0.64), max(ham * 0.55, line * 0.8));
		m.g = mix(m.g, 0.85, ham * 0.7);
	}
	float bohi = 0.0;
	if (finish == 2) {
		bohi = smoothstep(0.58, 0.62, acr) * smoothstep(0.84, 0.80, acr) * blade * smoothstep(tip - 0.17, tip - 0.19, lp.y);
		c *= 1.0 - 0.62 * bohi;
		m.r *= 1.0 - 0.45 * bohi;
	}
	if (finish == 3) {
		c = mix(c, c * vec3(0.20, 0.21, 0.23), blade * smoothstep(0.06, 0.24, acr));
		m.g = mix(m.g, 0.8, blade * 0.5);
	}
	vec3 b = texture(brush, lp.xy * vec2(7.0, 2.6)).rgb;
	if (finish == 4) {
		float ru = smoothstep(0.42, 0.72, b.g * 0.6 + texture(brush, lp.xy * vec2(23.0, 9.0) + 0.3).r * 0.4) * blade;
		c = mix(c * mix(1.0, 0.7, blade), vec3(0.085, 0.045, 0.026), ru * 0.8);
		m.g = mix(m.g, 1.6, ru);
		m.b *= 1.0 - 0.75 * ru;
	}
	float g = blade * smoothstep(1.0 - blood, 1.25 - blood, b.r * 0.7 + 0.35 * lp.y) * step(0.01, blood);
	ALBEDO = mix(c, vec3(0.050, 0.004, 0.004), g);
	METALLIC = mix(m.b, 0.0, g);
	ROUGHNESS = mix(mix(m.g, m.g * 0.42 + 0.06, blade), 0.25, g);
	if (WETNESS > 0.01) { // gotas que seguram na lamina
		float g2 = smoothstep(0.62, 0.74, texture(brush, lp.xy * vec2(24.0, 9.0) + lp.zz * 9.0).b) * WETNESS;
		ROUGHNESS = mix(ROUGHNESS, 0.08, g2);
		ALBEDO = mix(ALBEDO, ALBEDO * 1.35, g2);
	}
	NORMAL = bumped(NORMAL, TANGENT, BINORMAL, texture(tex_n, UV).rgb, 1.0);
	EMISSION = ALBEDO * body_ambient(NORMAL, INV_VIEW_MATRIX, m.r) * (1.0 - METALLIC);
	EMISSION += body_mirror(NORMAL, VIEW, INV_VIEW_MATRIX, ROUGHNESS, mix(vec3(0.04), ALBEDO, METALLIC), m.r);
}
void light() {
	float a = ATTENUATION * v_leaf.x;
	DIFFUSE_LIGHT += max(dot(NORMAL, LIGHT), 0.0) * (1.0 - METALLIC) * a * LIGHT_COLOR / PI;
	SPECULAR_LIGHT += glint(NORMAL, LIGHT, VIEW, ROUGHNESS, mix(vec3(0.04), ALBEDO, METALLIC)) * a * LIGHT_COLOR / PI;
}

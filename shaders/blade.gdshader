shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled, shadows_disabled;
#include "figure.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.8, 0.82, 0.85);
uniform float blood = 0.0; // sangue do rival na lamina
uniform float tip = 0.9;
uniform sampler2D carve : filter_linear_mipmap, repeat_disable; // gravura
uniform float carved = 0.0;
uniform vec3 ink : source_color = vec3(0.08);
// COLOR: r = perto do fio, g = face das costas, b = sulco central
void vertex() { lpos = VERTEX; lnor = NORMAL; ao = 1.0; occ = vec2(1.0); }
void fragment() {
	if (dot(NORMAL, VIEW) < 0.0) NORMAL = -NORMAL;
	vec3 b = texture(brush, vec2(lpos.x * 6.0, lpos.y * 1.6)).rgb;
	vec3 b2 = texture(brush, vec2(lpos.x * 9.0, lpos.y * 4.0)).rgb;
	vec3 nw = NW;
	// aco escuro: devolve o ceu quando vira para cima e a contraluz quando vira para ela
	float up = smoothstep(-0.7, 0.9, nw.y + (b.r - 0.5) * 0.3);
	vec3 r = reflect(-VW, nw);
	float g = smoothstep(0.35, 0.95, dot(r, key_dir));
	vec3 l = mix(amb_low * 1.2, amb_top * 1.5, up) + fill_col * 0.7 + key_col * g * 0.9;
	vec3 c = color_a * color_a * (0.50 + 0.10 * COLOR.g);
	c = mix(c, color_a * 0.92, smoothstep(0.45, 0.72, COLOR.r + (b.g - 0.5) * 0.12));
	c *= mix(1.0, 0.5, smoothstep(0.60, 0.70, COLOR.b)) * (0.92 + b.r * 0.14);
	if (carved > 0.5) {
		vec2 q = vec2((UV2.x - 0.05) / 0.62, UV2.y);
		float e = texture(carve, q).r * step(0.0, q.x) * step(q.x, 1.0);
		float h = texture(carve, q + vec2(0.0, 0.05)).r * step(0.0, q.x) * step(q.x, 1.0);
		c = mix(c, ink * 0.75, e * 0.92);
		c += color_a * 0.55 * clamp(h - e, 0.0, 1.0); // borda do sulco apanha luz
	}
	float s = blood * smoothstep(tip * 0.30, tip * 0.75, lpos.y + (b.g - 0.5) * 0.35);
	c = mix(c, vec3(0.15, 0.012, 0.010), smoothstep(0.42, 0.56, s + (b2.r - 0.5) * 0.5));
	ALBEDO = mix(c * l, haze, haze_k);
}

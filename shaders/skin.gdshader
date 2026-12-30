shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
#include "figure.gdshaderinc"
uniform sampler2D face : filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(0.86, 0.62, 0.48);
uniform vec3 lip_color : source_color = vec3(0.72, 0.36, 0.33);
uniform vec3 brow_color : source_color = vec3(0.16, 0.10, 0.08);
uniform float is_face = 0.0;
uniform sampler2D beard_tex : filter_linear_mipmap, hint_default_black;
uniform float beard = 0.0;
uniform float glove = 0.0;
uniform vec3 glove_color : source_color = vec3(0.2, 0.16, 0.15);
uniform int mark = 0; // 1 corte no olho, 2 corte na face, 3 faixa pintada, 4 listras, 5 sardas
uniform vec3 mark_color : source_color = vec3(0.10, 0.09, 0.09);
uniform float blood = 0.0; // rosto e maos sujos de sangue
float seg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; float t = clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0); return length(p - a - d * t) / (0.45 + 0.55 * sin(3.1416 * clamp(t * 0.9 + 0.05, 0.0, 1.0))); }
void vertex() { lpos = VERTEX; lnor = NORMAL; ao = UV2.y; SHADE_BODY }
void fragment() {
	bool head = is_face > 0.5;
	vec3 b = texture(brush, head ? UV * vec2(1.1, 1.3) : lpos.xy * 5.0).rgb;
	vec3 b2 = texture(brush, head ? UV * 2.7 + 0.2 : lpos.zy * 11.0).rgb;
	vec3 c = color_a * (0.80 + (b.r - 0.5) * 0.09 + (b2.g - 0.5) * 0.02);
	float ink = COLOR.b; // 0,5 neutro: vinco escurece e avermelha, aresta clareia
	c = mix(c, c * vec3(0.52, 0.34, 0.30), smoothstep(0.42, 0.12, ink) * 0.85);
	c = mix(c, c * 1.10 + 0.006, smoothstep(0.58, 0.85, ink) * 0.6);
	if (head && UV.x > 0.0 && UV.x < 1.0 && UV.y > 0.0 && UV.y < 1.0) {
		vec3 m = texture(face, UV).rgb;
		c = mix(c, c * vec3(1.08, 0.80, 0.74), m.b * 0.55);
		c = mix(c, c * lip_color * 1.30, m.r * 0.62);
		c = mix(c, mix(c, brow_color, 0.45 + 0.50 * smoothstep(0.6, 0.9, beard)), clamp(texture(beard_tex, UV).r * (0.75 + b2.g * 0.4), 0.0, 1.0) * beard);
		c = mix(c, brow_color, m.g * 0.96);
		vec2 q = vec2(UV.y - 0.412, UV.x); // x: lado do rosto, y: testa -> queixo
		q += (b2.rg - 0.5) * 0.004;
		if (mark == 1 || mark == 2) {
			float e = mark == 1 ? seg(q, vec2(0.050, 0.812), vec2(0.040, 0.902)) : min(seg(q, vec2(0.088, 0.872), vec2(0.026, 0.908)), seg(q, vec2(0.070, 0.868), vec2(0.056, 0.900)) * 1.3);
			c = mix(c, c * vec3(0.80, 0.50, 0.46), 1.0 - smoothstep(0.0016, 0.0052, e));
			c = mix(c, c * 1.35 + 0.03, (1.0 - smoothstep(0.0004, 0.0014, e)) * 0.8);
		} else if (mark == 3) {
			float e = smoothstep(0.836, 0.842, q.y) * (1.0 - smoothstep(0.866, 0.873, q.y)) * (1.0 - smoothstep(0.105, 0.125, abs(q.x)));
			c = mix(c, mark_color, e * smoothstep(0.15, 0.50, b.g + b2.b * 0.4) * 0.88);
		} else if (mark == 4) {
			float e = 0.0;
			for (int i = 0; i < 3; i++) e = max(e, 1.0 - smoothstep(0.0022, 0.0040, seg(vec2(abs(q.x), q.y), vec2(0.042, 0.878 + 0.0135 * float(i)), vec2(0.092, 0.866 + 0.0155 * float(i)))));
			c = mix(c, mark_color, e * smoothstep(0.10, 0.45, b.g + b2.b * 0.4) * 0.88);
		} else if (mark == 5) {
			vec2 g = q * vec2(150.0, 210.0); vec2 id = floor(g); float h = fract(sin(dot(id, vec2(12.99, 78.23))) * 43758.5);
			float e = (1.0 - smoothstep(0.10, 0.34, length(fract(g) - 0.5 - (h - 0.5) * 0.4))) * step(0.52, h);
			c = mix(c, c * vec3(0.62, 0.46, 0.38), e * smoothstep(0.850, 0.866, q.y) * (1.0 - smoothstep(0.888, 0.905, q.y)) * (1.0 - smoothstep(0.05, 0.11, abs(q.x))) * 0.75);
		}
	}
	c = mix(c, glove_color * (0.8 + b.r * 0.4) * mix(0.6, 1.1, smoothstep(0.2, 0.6, COLOR.b)), glove * smoothstep(0.3, 0.4, COLOR.r));
	if (blood > 0.0) c = mix(c, vec3(0.13, 0.012, 0.010), smoothstep(1.02 - blood * 0.50, 1.08 - blood * 0.50, b2.r * 0.6 + b.g * 0.6) * 0.92);
	c = mix(c * vec3(0.98, 0.84, 0.78), c, smoothstep(-0.05, 0.45, dot(NW, form_dir)) * occ.x); // a sombra na pele e' quente
	ALBEDO = lit(c * 1.18, NW, VW, WP, b.r, 0.0); // o rosto conta a luta: um pouco mais de luz
}

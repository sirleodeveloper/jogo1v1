shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled, shadows_disabled;
#include "figure.gdshaderinc"
#include "wounds.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.4, 0.3, 0.3);
uniform vec3 color_b : source_color = vec3(0.4, 0.3, 0.3); // mangas
uniform vec3 color_c : source_color = vec3(0.2, 0.2, 0.2); // barras
uniform vec3 color_in : source_color = vec3(0.8, 0.8, 0.8); // abertura da frente
uniform float open_front = 0.0;
// 2 faixas, 3 malha de aneis, 4 acolchoado, 5 couro, 6 aco, 7 la, 9 palha trancada
uniform float pattern = 0.0;
uniform float brush_scale = 3.0;
uniform float mask = 1.0; // 0 = arma, sem mascara pintada nos vertices
uniform float rest_uv = 0.0; // 1 = posicao em repouso em UV e UV2.x, oclusao em UV2.y
uniform vec3 sway = vec3(0.0);
uniform float sway_top = 0.0;
uniform float sway_len = 1.0;
uniform float cut_y = -9.0;
uniform float limp = 0.0; // caido: o pano solto escorre e nunca atravessa o chao
void vertex() {
	lpos = rest_uv > 0.5 ? vec3(UV, UV2.x) : VERTEX;
	ao = rest_uv > 0.5 ? UV2.y : 1.0;
	lnor = NORMAL;
	if (sway_top > 0.0) {
		float k = clamp((sway_top - lpos.y) / sway_len, 0.0, 1.0);
		VERTEX += sway * k * k * (1.0 + 0.35 * sin(lpos.x * 9.0 + lpos.y * 5.0 + TIME * 2.6));
		VERTEX.y += dot(sway, sway) * k * 0.6 - limp * k * 0.16;
	}
	if (limp > 0.0) VERTEX.y = max(VERTEX.y, 0.006 + 0.010 * fract(lpos.x * 7.0 + lpos.y * 3.0));
	SHADE_BODY
	FRONT_LAYER
}
void fragment() {
	if (lpos.y < cut_y) discard;
	vec3 n0 = normalize(lnor);
	vec3 b = paint(lpos * brush_scale * 0.8, n0);
	vec3 b2 = paint(lpos * brush_scale * 2.9 + 0.37, n0);
	vec3 vc = COLOR.rgb * mask;
	vec3 c = mix(color_a, color_b, smoothstep(0.45, 0.55, vc.g));
	float u = abs(lnor.x) > abs(lnor.z) ? lpos.z : lpos.x;
	float gloss = 0.0;
	if (pattern > 1.5 && pattern < 2.5) {
		c = mix(c, color_c, mix(smoothstep(0.1, 0.7, sin(lpos.y * 90.0 + u * 22.0)), 0.37, clamp(fwidth(lpos.y) * 70.0, 0.0, 1.0)) * 0.45);
	} else if (pattern > 2.5 && pattern < 3.5) {
		vec2 q = vec2(u * 105.0, lpos.y * 130.0);
		q.x += step(1.0, mod(q.y, 2.0)) * 0.5;
		float ring = smoothstep(0.26, 0.12, abs(length(fract(q) - 0.5) - 0.34));
		float far = smoothstep(0.07, 0.22, fwidth(q.x) + fwidth(q.y)); // o anel some antes de virar chuvisco
		c *= mix(0.42 + 0.95 * ring, 0.80 + 0.05 * sin(lpos.y * 95.0), far) * 0.66;
		gloss = 0.15;
	} else if (pattern > 3.5 && pattern < 4.5) {
		c *= 0.66 + 0.42 * smoothstep(1.0, 0.55, abs(fract(u * 21.0) - 0.5) * 2.0);
	} else if (pattern > 4.5 && pattern < 5.5) {
		c *= 0.90 + 0.18 * b2.g;
	} else if (pattern > 5.5 && pattern < 6.5) {
		c *= 0.36 + 0.34 * smoothstep(-0.5, 0.8, NW.y);
		c = mix(c, c * vec3(0.62, 0.50, 0.42), smoothstep(0.45, 0.75, b2.g) * 0.4); // ferrugem e uso
		gloss = 0.25;
	} else if (pattern > 8.5) {
		float a = atan(lpos.x, lpos.z);
		float far = clamp(fwidth(lpos.y) * 160.0, 0.0, 1.0); // de longe a trama vira um tom so
		c *= mix(0.60 + 0.34 * smoothstep(-0.6, 0.6, sin(a * 74.0)) + 0.16 * step(0.0, sin(lpos.y * 520.0)) , 0.80, far);
	}
	c = mix(c, color_c, smoothstep(0.45, 0.55, vc.b + (b2.g - 0.5) * 0.1));
	if (open_front > 0.01) {
		float w = 0.012 + open_front * (0.045 + 0.10 * clamp(lpos.y - 1.12, 0.0, 0.4)) + (b.g - 0.5) * 0.004;
		float d = abs(lpos.x) - w;
		float f = step(0.4, vc.r);
		c = mix(c, color_c * 0.85, f * (1.0 - smoothstep(0.012, 0.014, d)));
		c = mix(c, color_in, f * (1.0 - smoothstep(-0.001, 0.001, d)));
	}
	c *= 0.93 + b.r * 0.14 + (b2.g - 0.5) * 0.03; // pinceladas
	c *= mix(1.0, 0.70, smoothstep(0.55, 0.05, lpos.y) * mask * rest_uv); // barro e poeira embaixo
	c = wounds(c, lpos, b, b2);
	if (dot(NORMAL, VIEW) < 0.0) NORMAL = -NORMAL;
	if (!FRONT_FACING) c *= 0.55;
	if (rest_uv < 0.5) NORMAL = planes(NORMAL, VERTEX); // o boneco ja vem com os planos na malha
	ALBEDO = lit(c, NW, VW, WP, b.r, gloss);
}

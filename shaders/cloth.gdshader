shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "toon.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.4, 0.3, 0.3);
uniform vec3 color_b : source_color = vec3(0.4, 0.3, 0.3); // mangas
uniform vec3 color_c : source_color = vec3(0.2, 0.2, 0.2); // barras
uniform vec3 color_in : source_color = vec3(0.8, 0.8, 0.8); // abertura da frente
uniform float open_front = 0.0; // 0 fechada .. 1 aberta
// 1 pedra em blocos, 2 faixas, 3 malha de anéis, 4 acolchoado, 5 couro, 6 aço, 7 lã, 8 telha, 9 enxaimel
uniform float pattern = 0.0;
uniform float brush_scale = 3.0;
uniform vec3 glow : source_color = vec3(0.0); // janela acesa por dentro
uniform float mask = 1.0; // 0 = peça de cenário ou arma, sem máscara pintada nos vértices
uniform float rest_uv = 0.0; // 1 = a trama usa a posição em repouso guardada em UV e UV2
uniform vec3 sway = vec3(0.0); // pano que balança: para onde a barra vai
uniform float sway_top = 0.0;
uniform float sway_len = 1.0;
uniform float cut_y = -9.0; // a peça de baixo some onde a saia da túnica começa
void vertex() {
	lpos = rest_uv > 0.5 ? vec3(UV, UV2.x) : VERTEX;
	lnor = NORMAL;
	if (sway_top > 0.0) {
		float k = clamp((sway_top - lpos.y) / sway_len, 0.0, 1.0);
		float w = 1.0 + 0.35 * sin(lpos.x * 9.0 + lpos.y * 5.0 + TIME * 2.6);
		VERTEX += sway * k * k * w;
		VERTEX.y += dot(sway, sway) * k * 0.6;
	}
}
void fragment() {
	if (lpos.y < cut_y) discard;
	vec3 b = tri_brush(lpos * brush_scale, lnor);
	vec3 b2 = tri_brush(lpos * brush_scale * 2.7 + 0.37, lnor);
	vec3 vc = COLOR.rgb * mask;
	vec3 c = mix(color_a, color_b, smoothstep(0.45, 0.55, vc.g));
	float grain = 1.0;
	vec3 an = abs(lnor);
	float u = an.x > an.z ? lpos.z : lpos.x;
	if (pattern > 0.5 && pattern < 1.5) {
		vec2 q = (an.y > 0.75 ? lpos.xz : vec2(u, lpos.y)) * vec2(1.9, 3.4) + (b2.rg - 0.5) * 0.10;
		float row = floor(q.y);
		q.x += row * 0.5 + fract(sin(row * 7.1) * 43.0) * 0.4;
		vec2 id = vec2(floor(q.x), row);
		float r = fract(sin(dot(id, vec2(12.9, 78.2))) * 43758.5);
		vec2 f = min(fract(q), 1.0 - fract(q)) / vec2(1.9, 3.4);
		c *= 0.80 + r * 0.40;
		c = mix(color_c, c, smoothstep(0.006, 0.030, min(f.x, f.y)));
	} else if (pattern > 1.5 && pattern < 2.5) {
		c = mix(c, color_c, step(0.4, sin(lpos.y * 90.0 + u * 22.0)) * 0.55);
	} else if (pattern > 2.5 && pattern < 3.5) {
		vec2 q = vec2(u * 105.0, lpos.y * 130.0);
		q.x += step(1.0, mod(q.y, 2.0)) * 0.5;
		vec2 f = fract(q) - 0.5;
		float ring = smoothstep(0.26, 0.12, abs(length(f) - 0.34));
		float far = clamp(fwidth(q.y) * 0.9, 0.0, 1.0);
		c *= mix(0.42 + 0.95 * ring * (0.7 + f.y), 0.86 + 0.14 * sin(lpos.y * 95.0), far);
		grain = 0.6;
	} else if (pattern > 3.5 && pattern < 4.5) {
		float v = abs(fract(u * 21.0) - 0.5) * 2.0;
		float h = abs(fract(lpos.y * 7.0) - 0.5) * 2.0;
		c *= 0.62 + 0.46 * smoothstep(1.0, 0.55, v);
		c *= 0.82 + 0.18 * smoothstep(1.0, 0.86, h);
	} else if (pattern > 4.5 && pattern < 5.5) {
		vec3 b3 = tri_brush(lpos * brush_scale * 7.0, lnor);
		c *= 0.90 + 0.22 * b3.g + 0.10 * smoothstep(0.4, 0.7, b2.b);
	} else if (pattern > 5.5 && pattern < 6.5) {
		// aço: céu em cima, chão embaixo, riscos de uso
		vec3 n = normalize(mat3(INV_VIEW_MATRIX) * NORMAL);
		c *= 0.52 + 0.62 * smoothstep(-0.5, 0.75, n.y) + 0.35 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		c = mix(c, c * vec3(0.72, 0.60, 0.50), smoothstep(0.58, 0.72, b2.g) * 0.5);
		grain = 0.7;
	} else if (pattern > 6.5 && pattern < 7.5) {
		float far = clamp(fwidth(lpos.y) * 260.0, 0.0, 1.0);
		c *= 1.0 + mix(0.12 * sin(lpos.y * 420.0) * sin(u * 420.0), 0.0, far);
		c *= 0.90 + 0.18 * smoothstep(0.3, 0.7, b2.r);
	} else if (pattern > 7.5 && pattern < 8.5) {
		vec2 q = vec2(u * 3.6, lpos.y * 5.2);
		q.x += floor(q.y) * 0.5;
		float r = fract(sin(dot(floor(q), vec2(12.9, 78.2))) * 43758.5);
		c *= (0.70 + 0.5 * r) * (0.55 + 0.45 * smoothstep(0.0, 0.35, fract(q.y)));
	}
	c = mix(c, color_c, smoothstep(0.45, 0.55, vc.b + (b2.g - 0.5) * 0.1));
	if (open_front > 0.01) {
		float w = 0.012 + open_front * (0.045 + 0.10 * clamp(lpos.y - 1.12, 0.0, 0.4)) + (b.g - 0.5) * 0.004;
		float d = abs(lpos.x) - w;
		float f = step(0.4, vc.r);
		c = mix(c, color_c * 0.85, f * (1.0 - smoothstep(0.012, 0.014, d)));
		c = mix(c, color_in, f * (1.0 - smoothstep(-0.001, 0.001, d)));
	}
	c *= 1.0 + ((b.r - 0.5) * 0.34 + (b2.g - 0.5) * 0.18) * grain;
	c = mix(c, c * vec3(1.10, 0.98, 0.86), b.b * 0.5);
	ALBEDO = c;
	ROUGHNESS = clamp(b.r, 0.05, 1.0);
	if (!FRONT_FACING) { NORMAL = -NORMAL; ALBEDO *= 0.6; }
	EMISSION = glow * (0.45 + b.r * 0.4 + 0.5 * smoothstep(-0.4, 0.6, lpos.y));
	GI_APPLY;
}
#include "toon_light.gdshaderinc"

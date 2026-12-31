shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Ultima etapa da imagem. O 3D chega aqui ja' com MSAA, mas o motor mistura as bordas ANTES de ajustar o brilho: pessoa escura contra ceu claro
// volta a serrilhar. Por isso a borda e' alisada de novo aqui, na imagem pronta (procura o degrau e desliza a leitura para dentro dele), e so' entao
// cresce para a tela com Catmull-Rom, que nao borra como a bilinear.

float lum(sampler2D t, vec2 p) { return dot(textureLod(t, p, 0.0).rgb, vec3(0.299, 0.587, 0.114)); }

vec2 slide(sampler2D t, vec2 uv, vec2 px) {
	vec2 p = (floor(uv / px) + 0.5) * px;
	float m = lum(t, p);
	float n = lum(t, p + vec2(0.0, -px.y));
	float s = lum(t, p + vec2(0.0, px.y));
	float w = lum(t, p + vec2(-px.x, 0.0));
	float e = lum(t, p + vec2(px.x, 0.0));
	float hi = max(m, max(max(n, s), max(w, e)));
	float lo = min(m, min(min(n, s), min(w, e)));
	float r = hi - lo;
	if (r < max(0.040, hi * 0.110)) return vec2(0.0);
	float nw = lum(t, p - px);
	float se = lum(t, p + px);
	float ne = lum(t, p + vec2(px.x, -px.y));
	float sw = lum(t, p + vec2(-px.x, px.y));
	bool flat_ = abs(nw + sw - 2.0 * w) + 2.0 * abs(n + s - 2.0 * m) + abs(ne + se - 2.0 * e) >= abs(nw + ne - 2.0 * n) + 2.0 * abs(w + e - 2.0 * m) + abs(sw + se - 2.0 * s); // borda deitada
	float a = flat_ ? n : w;
	float b = flat_ ? s : e;
	float ga = abs(a - m);
	float gb = abs(b - m);
	vec2 side = flat_ ? vec2(0.0, px.y) : vec2(px.x, 0.0);
	vec2 go = flat_ ? vec2(px.x, 0.0) : vec2(0.0, px.y);
	float mid = 0.5 * (m + b);
	if (ga >= gb) {
		side = -side;
		mid = 0.5 * (m + a);
	}
	float g = 0.25 * max(ga, gb);
	vec2 q = p + side * 0.5;
	float d0 = 0.0;
	float d1 = 0.0;
	float l0 = 0.0;
	float l1 = 0.0;
	bool f0 = false;
	bool f1 = false;
	float far = 1.0;
	for (int i = 0; i < 7; i++) { // anda pela borda ate' o degrau acabar, dos dois lados
		if (!f0) {
			d0 = far;
			l0 = lum(t, q - go * d0) - mid;
			f0 = abs(l0) >= g;
		}
		if (!f1) {
			d1 = far;
			l1 = lum(t, q + go * d1) - mid;
			f1 = abs(l1) >= g;
		}
		if (f0 && f1) break;
		far += i < 3 ? 1.0 : 2.0;
	}
	float near = min(d0, d1);
	bool good = ((d0 < d1 ? l0 : l1) < 0.0) != (m - mid < 0.0);
	float k = good ? 0.5 - near / (d0 + d1) : 0.0;
	// ponto solto (fio de cabelo, capim): mistura um pouco com a volta
	float c = clamp(abs((2.0 * (n + s + w + e) + nw + ne + sw + se) / 12.0 - m) / r, 0.0, 1.0);
	c = c * c * (3.0 - 2.0 * c);
	return side * max(k, c * c * 0.70);
}

vec3 grow(sampler2D t, vec2 uv, vec2 px, out float edge) {
	vec2 p = uv / px;
	vec2 c = floor(p - 0.5) + 0.5;
	vec2 f = p - c;
	vec2 w0 = f * (-0.5 + f * (1.0 - 0.5 * f));
	vec2 w1 = 1.0 + f * f * (-2.5 + 1.5 * f);
	vec2 w2 = f * (0.5 + f * (2.0 - 1.5 * f));
	vec2 w3 = f * f * (-0.5 + 0.5 * f);
	vec2 w12 = w1 + w2;
	vec2 t0 = (c - 1.0) * px;
	vec2 t3 = (c + 2.0) * px;
	vec2 t12 = (c + w2 / w12) * px;
	vec3 m = textureLod(t, t12, 0.0).rgb;
	vec3 a = textureLod(t, vec2(t12.x, t0.y), 0.0).rgb;
	vec3 b = textureLod(t, vec2(t0.x, t12.y), 0.0).rgb;
	vec3 d = textureLod(t, vec2(t3.x, t12.y), 0.0).rgb;
	vec3 e = textureLod(t, vec2(t12.x, t3.y), 0.0).rgb;
	vec3 y = vec3(0.299, 0.587, 0.114);
	vec4 v = vec4(dot(a, y), dot(b, y), dot(d, y), dot(e, y));
	float v0 = dot(m, y);
	float top = max(v0, max(max(v.x, v.y), max(v.z, v.w)));
	edge = (top - min(v0, min(min(v.x, v.y), min(v.z, v.w)))) - max(0.034, top * 0.095);
	float ka = w12.x * w0.y;
	float kb = w0.x * w12.y;
	float kd = w3.x * w12.y;
	float ke = w12.x * w3.y;
	float km = w12.x * w12.y;
	vec3 o = (m * km + a * ka + b * kb + d * kd + e * ke) / (km + ka + kb + kd + ke);
	// sem halo: nunca mais claro nem mais escuro que os vizinhos
	return clamp(o, min(m, min(min(a, b), min(d, e))), max(m, max(max(a, b), max(d, e))));
}

void fragment() {
	// as leituras que ampliam ja' dizem se ha' degrau aqui: a maior parte da tela (ceu, chao, pano) nao tem e para por ai'
	float edge;
	vec3 c = grow(TEXTURE, UV, TEXTURE_PIXEL_SIZE, edge);
	if (edge > 0.0) {
		vec2 s = slide(TEXTURE, UV, TEXTURE_PIXEL_SIZE);
		if (dot(s, s) > 0.0) c = grow(TEXTURE, UV + s, TEXTURE_PIXEL_SIZE, edge);
	}
	COLOR = vec4(c, 1.0);
}

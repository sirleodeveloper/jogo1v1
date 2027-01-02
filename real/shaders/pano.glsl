#[compute]
#version 450
// Pano dos lutadores: pontos presos ao corpo em cima e soltos embaixo, com peso, vento e colisao nas pernas e bracos.
// Uma grade 40 x 20 por peca (perna da hakama, manga). A saida e' so' a diferenca para a pele dos ossos:
// se nada for calculado, sobra zero e a roupa fica como a animacao de ossos deixa.
layout(local_size_x = 64) in;

const int W = 40;
const int H = 20;
const int BONES = 48;
const int CAPS = 12;

struct Rest { vec4 p; vec4 b; vec4 w; vec4 q; vec4 b2; vec4 w2; }; // b/w: ossos da malha; b2/w2: ossos que o pano procura (a canela mora dentro)
struct Body {
	mat4 now[BONES];
	mat4 old[BONES];
	vec4 a0[CAPS]; // capsulas em repouso: ponta + raio
	vec4 b0[CAPS]; // outra ponta + perna dona (0 E, 1 D, -1 nenhuma)
	vec4 a1[CAPS]; // agora
	vec4 b1[CAPS];
	vec4 a2[CAPS]; // quadro anterior
	vec4 b2[CAPS];
	mat4 inv; // mundo -> lutador
	vec4 wind; // xyz vento, w tempo
	vec4 misc; // x chao, y pecas, z recomeca, w ligado
	vec4 stuff[2]; // tecido da saia e da manga: x quanto o ar leva, y dureza da dobra, z atrito da trama, w corte que puxa de volta
};
layout(set = 0, binding = 0, std430) restrict readonly buffer R { Rest rest[]; };
layout(set = 0, binding = 1, std430) restrict readonly buffer B { Body body[2]; };
layout(set = 0, binding = 2, std430) restrict buffer P0 { vec4 pa[]; };
layout(set = 0, binding = 3, std430) restrict buffer P1 { vec4 pb[]; };
layout(set = 0, binding = 4, std430) restrict buffer V0 { vec4 vel[]; }; // na previsao guarda a posicao antiga
layout(set = 0, binding = 5, rgba16f) uniform restrict writeonly image2D out_off;
layout(set = 0, binding = 6, rgba16f) uniform restrict writeonly image2D out_rot;
layout(set = 0, binding = 7, std430) restrict buffer G0 { vec4 aims[]; }; // alvo de cada ponto neste passo, calculado uma vez
layout(push_constant, std430) uniform K { int mode; float h; float f; int count; } k;

const int PER = W * H * 4;

vec3 skin(int f, int i, float t) {
	Rest r = rest[i];
	vec4 p = vec4(r.p.xyz, 1.0);
	vec3 o = vec3(0.0);
	for (int j = 0; j < 4; j++) {
		int n = int(r.b[j]);
		o += r.w[j] * mix((body[f].old[n] * p).xyz, (body[f].now[n] * p).xyz, t);
	}
	return o;
}
vec3 aim(int f, int i, float t) {
	Rest r = rest[i];
	vec4 p = vec4(r.p.xyz, 1.0);
	vec3 o = vec3(0.0);
	for (int j = 0; j < 4; j++) {
		if (r.w2[j] < 0.002) continue;
		int n = int(r.b2[j]);
		o += r.w2[j] * mix((body[f].old[n] * p).xyz, (body[f].now[n] * p).xyz, t);
	}
	return o;
}
bool even() { return k.mode == 1 || k.mode == 5; } // 5 e 6: iguais a 1 e 2, com o corpo como obstaculo
vec3 get(int i) { return even() ? pa[i].xyz : pb[i].xyz; }

void pull(int i, int j, vec3 x, inout vec3 d, inout float n, float stiff) {
	vec3 e = get(j) - x;
	float l = length(e);
	float l0 = distance(rest[i].p.xyz, rest[j].p.xyz);
	if (l < 1e-5 || l0 < 1e-5) return;
	// puxar e' firme, encolher e' mole: pano dobra, nao empurra
	float c = l - l0;
	float s = c > 0.0 ? stiff : stiff * 0.8;
	float wi = 1.0 - rest[i].p.w;
	float wj = 1.0 - rest[j].p.w;
	d += e / l * c * s * wi / max(wi + wj, 1e-4);
	n += stiff;
}

void main() {
	int id = int(gl_GlobalInvocationID.x);
	if (id >= k.count) return;
	int f = id / PER;
	int loc = id - f * PER;
	int patch_ = loc / (W * H);
	if (body[f].misc.w < 0.5 || patch_ >= int(body[f].misc.y)) {
		if (k.mode == 3) {
			int u = loc % W;
			ivec2 at = ivec2(patch_ * (W + 1) + u, f * H + (loc / W) % H);
			imageStore(out_off, at, vec4(0.0));
			imageStore(out_rot, at, vec4(0.0, 0.0, 0.0, 1.0));
			if (u == 0) { imageStore(out_off, at + ivec2(W, 0), vec4(0.0)); imageStore(out_rot, at + ivec2(W, 0), vec4(0.0, 0.0, 0.0, 1.0)); }
		}
		return;
	}
	int base = id - loc % (W * H);
	int u = loc % W;
	int v = (loc / W) % H;
	float pin = rest[id].p.w;
	vec4 stuff = body[f].stuff[patch_ / 2];

	if (k.mode == 0) { // previsao: peso, ar e vento
		vec3 goal = aim(f, id, k.f);
		aims[id] = vec4(goal, 0.0);
		if (body[f].misc.z > 0.5) {
			pa[id] = vec4(goal, 0.0);
			vel[id] = vec4(0.0);
			return;
		}
		vec3 x = pa[id].xyz;
		vec3 s = vel[id].xyz;
		// o ar segura o pano; quem corre leva o pano para tras
		vec3 du = pa[base + v * W + (u + 1) % W].xyz - pa[base + v * W + (u + W - 1) % W].xyz;
		vec3 dv = pa[base + min(v + 1, H - 1) * W + u].xyz - pa[base + max(v - 1, 0) * W + u].xyz;
		vec3 n = cross(du, dv);
		n /= max(length(n), 1e-6);
		float t = body[f].wind.w;
		float gust = 0.55 + 0.45 * sin(t * 1.9 + x.x * 1.6) * sin(t * 0.83 + x.z * 2.1 + 1.0) + 0.25 * sin(t * 5.3 + x.y * 7.0 + x.x * 4.0);
		vec3 rel = body[f].wind.xyz * gust - s;
		vec3 a = vec3(0.0, -9.8, 0.0) + (n * dot(n, rel) * 3.2 + rel * 0.55) * stuff.x; // pano leve boia, malha de ferro nem liga
		s += a * k.h;
		// o pano e' costurado num corpo que anda: a velocidade solta e' medida contra a do corpo, e tem teto
		vec3 own = (goal - aim(f, id, max(0.0, k.f - 0.34))) / max(k.h * 1.333, 1e-4) * step(0.3, k.f);
		vec3 loose = s - own * 0.5;
		float sp = length(loose);
		s = own * 0.5 + loose * min(1.0, 3.4 / max(sp, 1e-4));
		vec3 y = x + s * k.h;
		// o corte da roupa puxa de volta por TEMPO, nunca por passo: na camera lenta os passos sao curtos e o pano endurecia.
		// Em cima ele acompanha o corpo; na barra manda o peso.
		float down = float(v) / float(H - 1);
		float hold = patch_ < 2 ? mix(3.0, 0.22, smoothstep(0.08, 0.65, down)) : mix(6.0, 0.25, smoothstep(0.05, 0.60, down));
		y += (goal - y) * (1.0 - exp(-hold * stuff.w * k.h));
		vel[id] = vec4(x, 0.0);
		pa[id] = vec4(mix(y, goal, pin), 0.0);
		return;
	}

	if (even() || k.mode == 2 || k.mode == 6) {
		vec3 x = get(id);
		vec3 goal = aims[id].xyz;
		if (pin > 0.995) {
			if (even()) pb[id] = vec4(goal, 0.0); else pa[id] = vec4(goal, 0.0);
			return;
		}
		int l = base + v * W;
		int ur = (u + 1) % W, ul = (u + W - 1) % W;
		vec3 d = vec3(0.0);
		float n = 0.0;
		pull(id, l + ur, x, d, n, 1.0);
		pull(id, l + ul, x, d, n, 1.0);
		if (v > 0) {
			pull(id, l - W + u, x, d, n, 1.0);
			pull(id, l - W + ur, x, d, n, 0.35);
			pull(id, l - W + ul, x, d, n, 0.35);
		}
		if (v < H - 1) {
			pull(id, l + W + u, x, d, n, 1.0);
			pull(id, l + W + ur, x, d, n, 0.35);
			pull(id, l + W + ul, x, d, n, 0.35);
		}
		// dobra: guarda a prega
		pull(id, l + (u + 2) % W, x, d, n, stuff.y * 1.2);
		pull(id, l + (u + W - 2) % W, x, d, n, stuff.y * 1.2);
		if (v > 1) pull(id, l - 2 * W + u, x, d, n, stuff.y);
		if (v < H - 2) pull(id, l + 2 * W + u, x, d, n, stuff.y);
		x += d / max(n, 1.0) * 1.7;
		// fio inteirico ate' o cos: nao estica com o tranco
		int top = base + int(rest[id].q.y) * W + u;
		vec3 q = x - get(top);
		float far = rest[id].q.x * 1.03;
		float lq = length(q);
		if (rest[id].q.x > 0.001 && lq > far) x -= q * (1.0 - far / lq);
		// corpo por dentro
		for (int c = 0; c < CAPS && k.mode > 4; c++) {
			float r = body[f].a0[c].w;
			if (r <= 0.0) continue;
			if (c < 4) r *= rest[id].q.w; // perna vestida por baixo da saia
			vec3 A0 = body[f].a0[c].xyz, B0 = body[f].b0[c].xyz;
			vec3 p0 = rest[id].p.xyz;
			float t0 = clamp(dot(p0 - A0, B0 - A0) / max(dot(B0 - A0, B0 - A0), 1e-6), 0.0, 1.0);
			r = min(r, distance(p0, mix(A0, B0, t0)) - 0.003); // nunca mais grosso que o vao que o pano tinha
			if (r <= 0.0) continue;
			vec3 A = mix(body[f].a2[c].xyz, body[f].a1[c].xyz, k.f), Bb = mix(body[f].b2[c].xyz, body[f].b1[c].xyz, k.f);
			float t = clamp(dot(x - A, Bb - A) / max(dot(Bb - A, Bb - A), 1e-6), 0.0, 1.0);
			vec3 m = mix(A, Bb, t);
			vec3 e = x - m;
			float len = length(e);
			if (int(body[f].b0[c].w) == patch_ || (c < 4 && rest[id].q.z > 0.5 && int(rest[id].q.z) == 1 + c / 2)) { // a perna mora dentro do seu tubo: se o pano passou para o lado errado, volta
				vec3 o = goal - m;
				o -= (Bb - A) * dot(o, Bb - A) / max(dot(Bb - A, Bb - A), 1e-6);
				float lo = length(o);
				if (lo > 0.02 && dot(e, o) < -0.15 * len * lo) { // perto: poe na pele; longe (a perna saiu do tubo): traz de volta sem tranco
					if (len < r * 1.6) { e = o; len = lo; x = m + o / lo * r; }
					else { x = mix(x, goal, 0.45); e = x - m; len = length(e); }
				}
			}
			if (len < r) {
				x = m + e / max(len, 1e-5) * r;
			}
		}
		x.y = max(x.y, body[f].misc.x + 0.012);
		// rede de seguranca: o pano nunca se perde do corpo
		vec3 g = x - goal;
		float lim = 0.03 + rest[id].q.x * (patch_ < 2 ? 0.42 : 0.75);
		float lg = length(g);
		if (lg > lim) x = goal + g * lim / lg;
		x = mix(x, goal, pin * pin * 0.6);
		if (even()) pb[id] = vec4(x, 0.0); else pa[id] = vec4(x, 0.0);
		return;
	}

	if (k.mode == 4) { // velocidade nova, um pouco alisada pela trama
		vec3 x = pa[id].xyz;
		vec3 s = (x - vel[id].xyz) / k.h;
		if (any(isnan(s)) || any(isinf(s))) { s = vec3(0.0); pa[id] = aims[id]; }
		vel[id] = vec4(s * exp(-stuff.z * k.h), 0.0);
		return;
	}

	// saida: quanto o ponto saiu do lugar dos ossos e quanto a superficie girou
	int uu = base + v * W + (u + 1) % W, ul = base + v * W + (u + W - 1) % W;
	int vd = base + min(v + 1, H - 1) * W + u, vu = base + max(v - 1, 0) * W + u;
	vec3 goal = skin(f, id, 1.0);
	vec3 su = pa[uu].xyz - pa[ul].xyz, sv = pa[vd].xyz - pa[vu].xyz;
	vec3 tu = skin(f, uu, 1.0) - skin(f, ul, 1.0), tv = skin(f, vd, 1.0) - skin(f, vu, 1.0);
	mat3 inv = mat3(body[f].inv);
	vec3 off = inv * (pa[id].xyz - goal);
	vec3 n1 = inv * cross(su, sv), n0 = inv * cross(tu, tv);
	vec4 q = vec4(0.0, 0.0, 0.0, 1.0);
	float l1 = length(n1), l0 = length(n0);
	if (l1 > 1e-7 && l0 > 1e-7) {
		n1 /= l1;
		n0 /= l0;
		q = vec4(cross(n0, n1), 1.0 + dot(n0, n1));
		float lq = length(q);
		q = lq > 1e-3 ? q / lq : vec4(0.0, 0.0, 0.0, 1.0);
	}
	if (any(isnan(off)) || any(isinf(off)) || length(off) > 1.2) off = vec3(0.0);
	if (any(isnan(q))) q = vec4(0.0, 0.0, 0.0, 1.0);
	float press = clamp(1.0 - l1 / max(l0, 1e-7), -1.0, 1.0); // pano amassado
	ivec2 at = ivec2(patch_ * (W + 1) + u, f * H + v);
	imageStore(out_off, at, vec4(off, press));
	imageStore(out_rot, at, q);
	if (u == 0) {
		imageStore(out_off, at + ivec2(W, 0), vec4(off, press));
		imageStore(out_rot, at + ivec2(W, 0), q);
	}
}

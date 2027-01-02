#[compute]
#version 450
// Luz indireta ao vivo em volta da luta: uma grade de sondas que anda com os dois (a ideia do DDGI, feita para celular).
// Passo 0: quanto sol chega a cada palmo do chao (copas e sombra dos corpos). Passo 1: o que cada sonda recebe:
// quanto cada lutador tapa do lugar e por que lado (harmonicos de 1a ordem), e a claridade do chao em volta, ja' espalhada.
// Sem raio sorteado: a mesma cena da' sempre o mesmo valor, entao a luz nunca cintila.
layout(local_size_x = 64) in;
const int BONES = 48;
const int CAPS = 12;
const int NX = 32, NZ = 6, NY = 5;
const int GX = 64, GZ = 24;
const float CELL = 0.20;
struct Body {
	mat4 now[BONES];
	mat4 old[BONES];
	vec4 a0[CAPS];
	vec4 b0[CAPS];
	vec4 a1[CAPS];
	vec4 b1[CAPS];
	vec4 a2[CAPS];
	vec4 b2[CAPS];
	mat4 inv;
	vec4 wind;
	vec4 misc;
	vec4 stuff[2];
};
layout(set = 0, binding = 0, std430) restrict readonly buffer B { Body body[2]; };
layout(set = 0, binding = 1, std430) restrict buffer G { float sunlit[]; };
layout(set = 0, binding = 2, rgba16f) uniform restrict writeonly image2D out_gi;
layout(set = 0, binding = 3) uniform sampler2D copa;
layout(push_constant, std430) uniform K { vec4 sun; vec4 at; } k; // sun.xyz + passo | centro x, centro z, chao, quantos lutadores

// pernas vestidas ocupam mais que o osso
float thick(int f, int c) { return abs(body[f].a0[c].w) * (c < 4 ? 1.45 : (c == 4 ? 1.25 : 1.2)); }

float leaf(vec2 g) {
	vec2 u = g / 13.0 + vec2(0.57, 0.60);
	vec3 c = textureLod(copa, u, 2.0).rgb;
	return mix(0.14, 1.0, smoothstep(0.18, 0.88, mix(c.r, c.g, 0.35)));
}

float shade(vec3 o, vec3 d, vec3 a, vec3 b, float r) {
	vec3 ba = b - a, oa = o - a;
	float od = dot(oa, d), db = dot(d, ba), bb = max(dot(ba, ba), 1e-5), ob = dot(oa, ba);
	float h = clamp((ob - od * db) / max(bb - db * db, 1e-5), 0.0, 1.0);
	float t = max(db * h - od, 0.0);
	float l = length(oa + d * t - ba * h);
	return smoothstep(r * 0.5, r * 1.2 + 0.05 + t * 0.10, l);
}

void main() {
	int id = int(gl_GlobalInvocationID.x);
	int men = int(k.at.w);
	if (k.sun.w < 0.5) {
		if (id >= GX * GZ) return;
		vec2 g = k.at.xy + (vec2(float(id % GX), float(id / GX)) + 0.5 - vec2(GX, GZ) * 0.5) * CELL;
		float s = leaf(g);
		vec3 o = vec3(g.x, k.at.z + 0.02, g.y);
		for (int f = 0; f < men; f++)
			for (int c = 0; c < CAPS; c++) {
				float r = thick(f, c);
				if (r > 0.0) s *= shade(o, k.sun.xyz, body[f].a1[c].xyz, body[f].b1[c].xyz, r);
			}
		sunlit[id] = s;
		return;
	}
	if (id == 0) imageStore(out_gi, ivec2(0, NZ * (NY * 2 + 1)), vec4(k.at.xyz, 1.0));
	int all = NX * NZ * (NY * 2 + 1);
	if (id >= all) return;
	int x = id % NX, row = id / NX;
	int z = row % NZ, slab = row / NZ;
	vec3 p = vec3(k.at.x + (float(x) - 15.5) * 0.32, 0.0, k.at.y + (float(z) - 2.5) * 0.40);
	if (slab == NY * 2) { // claridade do chao em volta, como se ve a meio metro dele
		float s = 0.0, n = 0.0;
		vec2 c = (p.xz - k.at.xy) / CELL + vec2(GX, GZ) * 0.5 - 0.5;
		for (int i = -3; i <= 3; i++)
			for (int j = -3; j <= 3; j++) {
				vec2 d = vec2(float(i), float(j)) * 1.5;
				ivec2 q = clamp(ivec2(round(c + d)), ivec2(0), ivec2(GX - 1, GZ - 1));
				float dd = dot(d, d) * CELL * CELL;
				float w = 0.25 / ((0.25 + dd) * (0.25 + dd));
				s += sunlit[q.y * GX + q.x] * w;
				n += w;
			}
		imageStore(out_gi, ivec2(x, row), vec4(s / n));
		return;
	}
	int f = slab / NY;
	p.y = k.at.z + 0.10 + float(slab % NY) * 0.45;
	vec4 sh = vec4(0.0);
	if (f < men)
		for (int c = 0; c < CAPS; c++) {
			float r = thick(f, c);
			if (r <= 0.0) continue;
			vec3 a = body[f].a1[c].xyz, ab = body[f].b1[c].xyz - a;
			vec3 d = a + ab * clamp(dot(p - a, ab) / max(dot(ab, ab), 1e-5), 0.0, 1.0) - p;
			float l = max(length(d), 1e-3);
			float far = max(l, 0.24); // mais perto que a malha das sondas nao da' para saber
			float w = min(0.9, (r * r + r * min(length(ab), 1.5 * far) * 0.64) / (far * far));
			w *= smoothstep(3.0, 1.6, l);
			sh += vec4(d / l * 0.5 * smoothstep(0.0, 0.2, l), 0.25) * w;
		}
	sh /= 1.0 + 0.9 * sh.w; // capsulas que se cobrem nao tapam duas vezes
	imageStore(out_gi, ivec2(x, row), sh);
}

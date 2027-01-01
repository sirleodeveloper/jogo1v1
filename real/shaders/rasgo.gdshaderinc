// Pano rasgado de verdade: abertura com borda desfiada, o que esta' por baixo visto com profundidade, e a carne aberta la' dentro.
// Nao ha' furo na malha: o fundo e' achado andando a vista para dentro do pano (ver real/rig.gd, _paint_cuts).
#include "res://shaders/wounds.gdshaderinc"
uniform vec4 cut_n[6];  // para fora do corpo, w = meia largura da abertura
uniform vec4 cut_k[6];  // x = quanto a lamina repuxa o pano (+ para fora, - para dentro), y = semente (+10: ha' outro pano por baixo), z = meia largura da carne aberta, w = vincos em volta
uniform vec3 skin_c : source_color = vec3(0.45, 0.30, 0.22);
uniform vec3 under_c : source_color = vec3(0.42, 0.39, 0.33);
uniform float raw = 1.0; // quanto a fibra partida clareia
uniform float fray = 1.0; // 1 pano que desfia, 0 couro cortado liso

float wave_(float x) { return abs(fract(x) - 0.5) * 2.0; }
// distancia ate' a borda da abertura: negativa dentro. side = de que lado do corte, x = -1..1 no comprido
float rip(int i, vec3 p, float jag, out float x, out float side, out float off) {
	vec3 d = p - cut_p[i].xyz;
	vec3 ax = cut_d[i].xyz;
	float l = cut_d[i].w;
	float a = dot(d, ax);
	x = a / l;
	vec3 o = d - ax * a;
	float h = dot(o, cut_n[i].xyz);
	o -= cut_n[i].xyz * h;
	off = length(o);
	side = dot(o, cross(cut_n[i].xyz, ax)) < 0.0 ? -1.0 : 1.0;
	float e = a * 31.0 + cut_k[i].y * 7.0 + side * 3.7;
	float j = mix(1.0, 0.42 + 0.50 * wave_(e) + 0.34 * wave_(e * 2.63 + 0.3) + 0.16 * wave_(e * 7.1), jag);
	float s = off - cut_n[i].w * sqrt(max(0.0, 1.0 - x * x)) * j;
	s = max(s, (abs(x) - 1.0) * l);
	return abs(h) > 0.10 ? 1.0 : s;
}

// O pano na beira do corte levanta; com a lamina dentro, afunda ou arma em volta dela.
float torn_lift(vec3 p) {
	float y = 0.0;
	for (int i = 0; i < cuts; i++) {
		float x; float side; float off;
		float s = rip(i, p, 0.0, x, side, off);
		if (s < 0.9) {
			float q = max(s, 0.0) / 0.022;
			y += cut_n[i].w * 0.30 * exp(-q * q) * (1.0 - 0.5 * fray * step(0.0, -s));
			vec3 d = p - cut_p[i].xyz;
			y += cut_k[i].x * exp(-dot(d, d) / 0.0040);
		}
	}
	return y;
}

struct Torn { vec3 c; float hole; float wet; float h; };

// c: cor do pano | dp: para onde a vista anda, em metros do molde, ao entrar 1 m no corpo | weave: trama
Torn torn(vec3 c, vec3 p, vec3 dp, vec3 b, vec3 b2, float weave, float px) {
	const vec3 wet = vec3(0.105, 0.010, 0.010);
	Torn t;
	float dye = clamp(0.18 + 2.6 * dot(c, vec3(0.3, 0.6, 0.1)), 0.18, 1.0); // em pano escuro o sangue e' so' um molhado mais escuro
	t.hole = 0.0; t.wet = 0.0; t.h = 0.0;
	for (int i = 0; i < cuts; i++) {
		vec3 d0 = p - cut_p[i].xyz;
		float r = cut_p[i].w;
		float w = cut_n[i].w;
		float reach = cut_d[i].w + r * 2.6 + 0.05;
		if (dot(d0, d0) > reach * reach) { continue; }
		float x; float side; float off;
		float s = rip(i, p, 1.0, x, side, off);
		// sangue que encharca e escorre
		float down = d0.y < 0.0 ? 0.42 : 1.35;
		float xc = clamp(x, -1.0, 1.0);
		float soak = length(vec3(d0.x, d0.y * down, d0.z) - cut_d[i].xyz * (xc * cut_d[i].w * 0.7)) + (b.r - 0.5) * 0.10 + (b2.g - 0.5) * 0.015;
		float k = smoothstep(r, r * 0.50, soak) * 0.90;
		c = mix(c * exp(-k * vec3(2.9, 6.5, 6.5)), wet * (0.8 + b2.r * 0.5) * dye, k * k); // pano claro passa por vermelho fundo, nunca por cor-de-rosa
		t.wet = max(t.wet, k);
		if (s > 0.5) { continue; }
		// beira: fibra partida clara, depois uma sombra onde o pano dobra; vincos puxados pela lamina
		float lip = smoothstep(0.0045, 0.0010, s);
		c = mix(c, c * (1.0 + 0.9 * raw) + 0.030 * raw * (1.0 - k), lip * (0.45 + 0.55 * b2.g));
		c *= 1.0 - 0.45 * smoothstep(0.016, 0.006, s) * (1.0 - lip);
		t.h += w * 0.22 * exp(-max(s, 0.0) / 0.007);
		if (cut_k[i].w > 0.0) {
			vec3 o = d0 - cut_n[i].xyz * dot(d0, cut_n[i].xyz);
			float an = atan(dot(o, cross(cut_n[i].xyz, cut_d[i].xyz)), dot(o, cut_d[i].xyz));
			float rr = length(o);
			float cr = pow(wave_(an * 1.4324 + cut_k[i].y + b.g * 0.35), 2.0) * smoothstep(0.004, 0.022, rr) * smoothstep(0.125, 0.030, rr);
			t.h += cr * 0.0075 * cut_k[i].w;
			c *= 1.0 - (1.0 - wave_(an * 1.4324 + cut_k[i].y + b.g * 0.35)) * 0.45 * cut_k[i].w * smoothstep(0.110, 0.020, rr);
		}
		// fios que sobraram atravessando a abertura
		float a = dot(d0, cut_d[i].xyz);
		float cell = floor(a * 620.0);
		float rn = fract(sin(cell * 12.9898 + side * 4.1 + cut_k[i].y) * 43758.5453);
		float line = smoothstep(0.62, 0.30, abs(fract(a * 620.0) - 0.5) + px * 300.0);
		float thread = step(0.58, rn) * line * step(-s, 0.004 + 0.016 * fract(rn * 17.3)) * fray;
		float hole = smoothstep(px, -px, s) * (1.0 - thread * 0.85);
		if (hole > 0.001) {
			// o fundo fica 9 a 16 mm para dentro
			float un = step(5.0, cut_k[i].y);
			float deep = 0.009 + w * 0.16;
			vec3 q = p + dp * deep;
			float x2; float side2; float off2;
			float lid = rip(i, q + vec3(0.0, 0.007, 0.0), 1.0, x2, side2, off2); // o pano faz sombra de cima
			rip(i, q, 0.0, x2, side2, off2);
			float taper = sqrt(max(0.0, 1.0 - x2 * x2 * 1.15));
			vec3 in_c = mix(skin_c * (0.85 + 0.30 * b2.r), under_c * mix(0.70, 1.25, weave), un);
			float fw = cut_k[i].z * taper * (0.80 + 0.45 * b2.g);
			float blood = smoothstep(fw + 0.009 + 0.022 * b.r, fw + 0.001, off2 + (b2.b - 0.5) * 0.016);
			in_c = mix(in_c, vec3(0.150, 0.012, 0.010) * (0.75 + 0.6 * b2.r), blood * 0.93);
			if (un > 0.5) { in_c = mix(in_c, under_c * 0.9, smoothstep(0.0030, 0.0008, abs(off2 - fw * 1.35)) * 0.20); }
			vec3 flesh = mix(vec3(0.30, 0.030, 0.024), vec3(0.055, 0.005, 0.005), smoothstep(0.75, 0.15, off2 / max(fw, 0.0005)));
			flesh = mix(flesh, vec3(0.46, 0.17, 0.11), smoothstep(0.20, 0.02, abs(off2 / max(fw, 0.0005) - 0.86)) * 0.55); // labio do corte
			in_c = mix(in_c, flesh * (0.75 + 0.5 * b2.b), smoothstep(fw + px * 0.5, fw - px * 0.5 - 0.0008, off2));
			in_c *= mix(0.22, 1.0, smoothstep(0.002, -0.010, lid));
			c = mix(c, in_c, hole);
			t.hole = max(t.hole, hole);
			t.wet = mix(t.wet, max(blood, 0.0), hole);
		}
	}
	t.c = c;
	return t;
}

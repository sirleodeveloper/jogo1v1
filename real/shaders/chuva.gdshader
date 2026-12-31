shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never, world_vertex_coords;
// Chuva num desenho so'. VERTEX = sorte 0..1, UV = canto, UV2.y = sorte.
// UV2.x: 0 fio que cai, 1 respingo no chao, 2 respingo no corpo, 3 goteira da roupa, 4 gota perto da lente, 5 nevoa de respingo rente ao chao.
#include "res://real/shaders/luz.gdshaderinc"
uniform vec4 body[4]; // ombros e cabeca dos lutadores: ponto e raio
uniform vec4 drip[12]; // de onde a agua escorre: barra da manga, aba do elmo, barra da calca, ponta da espada
uniform float bolt = 0.0; // relampago acende os fios
varying vec4 tint;
varying float kind;
varying float v_life;
varying float v_own;
vec2 hash2(float a, float b) { return fract(sin(vec2(a * 12.98 + b * 311.7, a * 78.23 + b * 183.3)) * 43758.545); }
void vertex() {
	kind = UV2.x;
	float own = UV2.y;
	v_own = own;
	vec3 cam = CAMERA_POSITION_WORLD;
	vec3 w;
	float a;
	vec2 q = UV * 2.0 - 1.0;
	float wind = 0.10 + 0.20 * gale();
	float dot_ = 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y); // um ponto da tela a 1 m
	v_life = 0.0;
	if (kind < 0.5 || (kind > 3.5 && kind < 4.5)) {
		bool near = kind > 3.5;
		// a mesma exposicao de filme para todos: a gota anda 1/45 s enquanto a lente esta' aberta
		float size = near ? own : pow(own, 2.5); // muitas miudas, poucas grossas; a grossa cai mais depressa
		float z = near ? mix(cam.z - 1.1, cam.z - 2.6, VERTEX.z) : mix(4.0, -15.0, pow(VERTEX.z, 0.8));
		float d = cam.z - z;
		float fall = mix(6.6, 9.4, size);
		float h = 6.4;
		float y = h * (1.0 - fract(VERTEX.y + real_wind * fall / h));
		float turn = floor(VERTEX.y + real_wind * fall / h);
		float x0 = cam.x + (hash2(turn + VERTEX.x * 91.0, own).x - 0.5) * d * 1.6;
		float lean = wind * mix(1.35, 0.85, size) + (hash2(own * 71.0, VERTEX.x).x - 0.5) * 0.05;
		w = vec3(x0 - (y - 1.5) * lean, y - 0.3, z);
		vec3 dir = normalize(vec3(-lean, 1.0, 0.0));
		float len = fall / 32.0 * mix(0.55, 1.0, size);
		// nunca mais fino que dois pontos da tela: o fio miudo fica transparente, nao serrilhado
		float real = mix(0.0011, 0.0024, size) + (near ? 0.0045 : 0.0);
		float wide = max(real, dot_ * d * 1.1);
		float veil = smoothstep(-0.55, 0.9, sin(x0 * 0.50 + z * 0.8 - real_wind * 1.5) * 0.6 + sin(x0 * 0.19 - z * 0.37 - real_wind * 0.8 + 1.0) * 0.5);
		w += dir * q.y * len + vec3(q.x * wide, 0.0, 0.0);
		a = mix(0.36, 0.70, size) * mix(0.30, 1.15, veil) * min(1.0, real / wide * 1.5);
		a *= near ? 0.17 : smoothstep(1.4, 5.0, d);
	} else if (kind > 4.5) { // pancada de chuva levanta uma fumacinha de agua rente ao chao
		float z = mix(2.4, -7.0, VERTEX.z);
		float x0 = cam.x * 0.6 + (VERTEX.x - 0.5) * 17.0 + sin(real_wind * 0.13 + own * 40.0) * 0.7;
		w = vec3(x0 + q.x * 1.5, (UV.y) * 0.42 - 0.03, z);
		a = 0.15 * (0.35 + 0.65 * gale()) * (0.6 + 0.4 * sin(real_wind * 0.9 + own * 30.0));
	} else if (kind > 2.5) { // goteira: incha na barra, solta e cai
		int n = int(fract(own * 7.77) * 11.999);
		vec4 o = drip[n];
		float beat = real_wind * mix(0.7, 1.5, fract(own * 3.1)) + own * 23.0;
		float t = fract(beat);
		vec2 r = hash2(floor(beat), own) - 0.5;
		float s = max(t - 0.35, 0.0) * 0.75;
		float drop = 4.9 * s * s;
		vec3 c = o.xyz + vec3(r.x, 0.0, r.y) * o.w * 2.0 - vec3(0.0, drop, 0.0);
		float thin = max(0.0022, dot_ * (cam.z - c.z) * 1.1);
		w = c + vec3(q.x * thin, q.y * (0.004 + 9.8 * s / 90.0 * 0.5), 0.0);
		a = step(0.0, c.y) * min(1.0, 0.0030 / thin) * smoothstep(0.0, 0.3, t) * step(0.001, o.w) * 0.9;
	} else {
		float beat = real_wind * mix(2.6, 4.2, own) + own * 17.0;
		v_life = fract(beat);
		vec2 r = hash2(floor(beat), own);
		vec3 c;
		if (kind < 1.5) {
			c = vec3((r.x - 0.5) * 13.0 + cam.x * 0.7, 0.004, mix(2.8, -5.0, r.y * r.y * 0.6 + r.y * 0.4));
			c.y += step(0.45, fract(own * 9.7)) * 0.22 * fract(r.x * 37.0); // muitas batem na planta antes do chao
		} else {
			vec4 b = body[int(fract(own * 5.31) * 3.999)];
			c = b.xyz + vec3((r.x - 0.5) * 2.0 * b.w, (0.5 - r.x) * (0.5 - r.x) * -1.2 * b.w, b.w * 0.45);
		}
		float s = (kind < 1.5 ? 0.060 : 0.036) * mix(0.5, 1.25, fract(own * 3.3));
		w = c + vec3(q.x * s, (q.y * 0.5 + 0.5) * s, 0.0);
		a = 0.55 * (1.0 - v_life);
	}
	vec4 air = haze(w, cam);
	// a gota e' uma lente: mostra o ceu claro de cabeca para baixo, nunca um branco proprio
	tint = vec4(mix(SKY_C * 0.55 + real_hor.rgb * 0.62, air.rgb, air.a * 0.6) * (1.0 + bolt * 0.8), a);
	VERTEX = w; // world_vertex_coords: sem inverter matriz por ponto
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float k;
	if (kind < 0.5 || (kind > 3.5 && kind < 4.5)) {
		float x = 1.0 - q.x * q.x;
		k = x * smoothstep(1.0, -0.1, q.y) * smoothstep(-1.0, -0.8, q.y); // cabeca firme embaixo, rastro que some
	} else if (kind > 4.5) {
		k = (1.0 - q.x * q.x) * smoothstep(0.0, 0.25, UV.y) * smoothstep(1.0, 0.25, UV.y);
	} else if (kind > 2.5) {
		k = (1.0 - q.x * q.x) * (1.0 - q.y * q.y);
	} else { // coroa: gotinhas que pulam em arco e um anel baixo
		float y = q.y * 0.5 + 0.5;
		float t = v_life;
		k = 0.0;
		for (int i = 0; i < 3; i++) {
			float f = fract(v_own * (7.0 + float(i) * 5.3));
			vec2 p = vec2((float(i) - 1.0 + f * 0.7 - 0.35) * 0.85 * t, (2.6 + 1.2 * f) * t * (1.0 - t));
			k += smoothstep(0.10, 0.02, length(vec2(q.x - p.x, y - p.y)));
		}
		k += 0.45 * smoothstep(0.10, 0.0, abs(length(vec2(q.x, y * 5.0)) - t * 0.8)) * step(t, 0.7);
	}
	ALBEDO = tint.rgb;
	ALPHA = clamp(tint.a * k, 0.0, 1.0);
}

shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// Chuva num desenho so'. VERTEX = sorte 0..1, UV = canto, UV2.x = 0 risco que cai, 1 respingo no chao, 2 respingo no corpo; UV2.y = sorte.
#include "res://real/shaders/luz.gdshaderinc"
uniform vec4 body[4]; // ombros e cabeca dos lutadores: ponto e raio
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
	float wind = 0.13 + 0.16 * gale();
	if (kind < 0.5) {
		// perto o risco e' comprido e fraco, longe e' fio fino; em cortinas que passam com o vento
		float z = mix(4.4, -13.0, VERTEX.z);
		float d = cam.z - z;
		float fall = mix(8.5, 11.0, own);
		float h = 6.2;
		float y = h * (1.0 - fract(VERTEX.y + real_wind * fall / h));
		float x0 = cam.x + (VERTEX.x - 0.5) * d * 1.5;
		w = vec3(x0 + (y - 1.5) * -wind, y - 0.25, z);
		vec3 dir = normalize(vec3(-wind, 1.0, 0.0));
		float px = d / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
		float wide = max(0.0012, px * 2.6);
		float veil = 0.5 + 0.5 * sin(x0 * 0.55 + z * 0.8 - real_wind * 1.7) * sin(x0 * 0.21 - z * 0.37 - real_wind * 0.9 + 1.0);
		w += dir * q.y * mix(0.16, 0.36, own) + vec3(1.0, 0.0, 0.0) * q.x * wide;
		a = mix(0.13, 0.46, own * own) * mix(0.35, 1.25, veil) * smoothstep(1.0, 4.5, d) * min(1.0, 0.0022 / wide + 0.30);
		v_life = 0.0;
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
		float s = (kind < 1.5 ? 0.055 : 0.042) * mix(0.6, 1.25, fract(own * 3.3));
		w = c + vec3(q.x * s, (q.y * 0.5 + 0.5) * s, 0.0);
		a = 0.62 * (1.0 - v_life);
	}
	vec4 air = haze(w, cam);
	tint = vec4(mix(SKY_C * 0.90 + real_hor.rgb * 0.40, air.rgb, air.a * 0.5), a);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float k;
	if (kind < 0.5) k = (1.0 - abs(q.x)) * smoothstep(1.0, 0.0, abs(q.y));
	else { // tres gotinhas que pulam em arco e um anel baixo
		float y = q.y * 0.5 + 0.5;
		float t = v_life;
		k = 0.0;
		for (int i = 0; i < 3; i++) {
			float f = fract(v_own * (7.0 + float(i) * 5.3));
			vec2 p = vec2((float(i) - 1.0 + f * 0.7 - 0.35) * 0.85 * t, (2.6 + 1.2 * f) * t * (1.0 - t));
			k += smoothstep(0.11, 0.03, length(vec2(q.x - p.x, y - p.y)));
		}
		k += 0.55 * smoothstep(0.10, 0.0, abs(length(vec2(q.x, y * 5.0)) - t * 0.8)) * step(t, 0.7);
	}
	ALBEDO = tint.rgb;
	ALPHA = clamp(tint.a * k, 0.0, 1.0);
}

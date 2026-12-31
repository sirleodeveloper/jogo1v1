shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// Chuva num desenho so'. VERTEX = sorte 0..1, UV = canto, UV2.x = 0 risco que cai, 1 respingo no chao; UV2.y = sorte.
#include "res://real/shaders/luz.gdshaderinc"
varying vec4 tint;
varying float kind;
void vertex() {
	kind = UV2.x;
	float own = UV2.y;
	vec3 cam = CAMERA_POSITION_WORLD;
	vec3 w;
	float a;
	vec2 q = UV * 2.0 - 1.0;
	float wind = 0.10 + 0.07 * gale();
	if (kind < 0.5) {
		// a queda acelera a impressao de profundidade: perto o risco e' comprido e fraco, longe e' fio
		float z = mix(4.6, -9.0, VERTEX.z);
		float d = cam.z - z;
		float fall = mix(7.5, 9.5, own);
		float h = 5.2;
		float y = h * (1.0 - fract(VERTEX.y + real_wind * fall / h));
		w = vec3(cam.x + (VERTEX.x - 0.5) * d * 1.5 + (y - 1.5) * -wind, y - 0.25, z);
		vec3 dir = normalize(vec3(-wind, 1.0, 0.0));
		float px = d / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
		float wide = max(0.0017, px * 1.5);
		w += dir * q.y * mix(0.13, 0.26, own) + vec3(1.0, 0.0, 0.0) * q.x * wide;
		a = mix(0.26, 0.55, own) * smoothstep(1.0, 4.0, d) * min(1.0, 0.0026 / wide + 0.12);
	} else {
		float life = fract(real_wind * mix(2.2, 3.4, own) + own * 17.0);
		float turn = floor(real_wind * mix(2.2, 3.4, own) + own * 17.0);
		vec2 r = fract(sin(vec2(turn * 12.98 + own * 311.7, turn * 78.23 + own * 183.3)) * 43758.545);
		w = vec3((r.x - 0.5) * 13.0 + cam.x * 0.7, 0.006, mix(2.6, -4.2, r.y * r.y * 0.6 + r.y * 0.4));
		float s = mix(0.010, 0.034, life);
		w += vec3(q.x * s, (q.y * 0.5 + 0.5) * s * 1.7 * (1.0 - life * 0.4), 0.0);
		a = 0.75 * (1.0 - life) * (1.0 - life);
	}
	vec4 air = haze(w, cam);
	tint = vec4(mix(SKY_C * 0.95 + real_hor.rgb * 0.35, air.rgb, air.a * 0.6), a);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float k;
	if (kind < 0.5) k = (1.0 - abs(q.x)) * smoothstep(1.0, 0.2, abs(q.y));
	else { // coroa: gotas que sobem em leque
		float y = q.y * 0.5 + 0.5;
		k = smoothstep(0.20, 0.0, abs(abs(q.x) - 0.25 - y * 0.55)) * smoothstep(1.0, 0.4, y) + 0.6 * smoothstep(0.28, 0.0, length(vec2(q.x, y - 0.75) * vec2(1.0, 1.4)));
	}
	ALBEDO = tint.rgb;
	ALPHA = clamp(tint.a * k, 0.0, 1.0);
}

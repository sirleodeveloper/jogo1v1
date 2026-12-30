shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, fog_disabled, shadows_disabled;
// O lutador de cabeca para baixo na agua: a mesma malha, virada no chao, tremida e apagada.
uniform vec3 color_a : source_color = vec3(0.3);
uniform vec3 key_dir = vec3(0.0, 0.5, -0.8);
uniform vec3 deep : source_color = vec3(0.2);
varying float dip;
varying float up;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	up = n.y * 0.5 + 0.5;
	dip = max(w.y, 0.0);
	w.y = -w.y;
	w.x += (sin(w.y * 21.0 + TIME * 2.1) * 0.014 + sin(w.y * 9.0 - TIME * 1.3 + w.x * 3.0) * 0.012) * smoothstep(0.0, 0.5, dip);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment() {
	ALBEDO = mix(color_a * (0.22 + 0.45 * up), deep, 0.30 + 0.25 * smoothstep(0.0, 2.0, dip));
	ALPHA = 0.80 * (1.0 - smoothstep(0.6, 2.3, dip));
}

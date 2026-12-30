shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
// Sombra do lutador no chao: oito ossos projetados pela luz, mais o contato dos pes.
uniform vec4 seg[8]; // x,z do comeco e do fim
uniform vec4 fat[8]; // raio e maciez nas duas pontas
uniform vec3 tint = vec3(0.25);
uniform float power = 0.6;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float s = 0.0;
	for (int i = 0; i < 8; i++) {
		vec2 a = seg[i].xy; vec2 v = seg[i].zw - a; vec2 p = wp.xz - a;
		float t = clamp(dot(p, v) / max(dot(v, v), 1e-5), 0.0, 1.0);
		vec2 f = mix(fat[i].xy, fat[i].zw, t);
		s = max(s, smoothstep(f.x + f.y, f.x - f.y, length(p - v * t)) * (1.0 - f.y * 1.5));
	}
	vec2 v = seg[1].zw - seg[3].zw; // de um pe ao outro
	vec2 p = wp.xz - seg[3].zw;
	float t = clamp(dot(p, v) / max(dot(v, v), 1e-5), 0.0, 1.0);
	vec2 q = (p - v * t) * vec2(1.0, 1.25);
	float g = smoothstep(0.50, 0.02, length(q)) * 0.55; // o corpo tapa o ceu em volta dos pes
	float f = max(smoothstep(0.17, 0.05, length((wp.xz - seg[1].zw) * vec2(0.8, 1.35))), smoothstep(0.17, 0.05, length((wp.xz - seg[3].zw) * vec2(0.8, 1.35))));
	s = 1.0 - (1.0 - s * power) * (1.0 - g * 0.8) * (1.0 - f * 0.45);
	ALBEDO = mix(vec3(1.0), tint * 0.85, s);
}

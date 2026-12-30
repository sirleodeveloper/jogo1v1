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
	ALBEDO = mix(vec3(1.0), tint, s * power);
}

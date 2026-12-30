shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, world_vertex_coords, fog_disabled, shadows_disabled;
// Petala, neve, cinza: cada pedaco cai, balanca e gira sozinho no video, sem gastar o processador.
uniform vec3 box = vec3(18.0, 6.0, 9.0);
uniform vec3 mid = vec3(0.0, 2.4, 0.5);
uniform float fall = 0.6;
uniform vec2 gale = vec2(0.6, 0.1);
uniform float sway = 0.3;
uniform float spin = 1.0;
uniform float size = 0.03;
uniform float slim = 0.7;
uniform float petal = 1.0; // 1 petala com ponta, 0 floco redondo
uniform float floor_y = 0.0;
uniform vec3 color_a : source_color = vec3(0.8);
uniform vec3 color_b : source_color = vec3(0.6);
uniform float alpha = 0.9;
varying vec3 col;
varying float fade;
void vertex() {
	vec4 r = INSTANCE_CUSTOM; // sorteio
	float v = 0.65 + 0.7 * r.w;
	vec3 p;
	p.y = fract(r.y - TIME * fall * v / box.y);
	float t = TIME * (0.8 + r.x);
	p.x = fract(r.x + TIME * gale.x * v / box.x);
	p.z = fract(r.z + TIME * gale.y * v / box.z);
	fade = smoothstep(0.0, 0.06, p.x) * (1.0 - smoothstep(0.94, 1.0, p.x)) * (1.0 - smoothstep(0.92, 1.0, p.y));
	p = (p - vec3(0.5, 0.0, 0.5)) * box + vec3(mid.x, floor_y, mid.z);
	p.x += sin(t * 1.3 + r.z * 30.0) * sway;
	p.z += cos(t * 1.1 + r.y * 30.0) * sway * 0.6;
	float a = (t * (1.6 + r.y) + r.z * 20.0) * spin;
	float b = (t * (1.1 + r.w) + r.x * 20.0) * spin;
	vec3 ux = vec3(cos(a), sin(a) * 0.8, sin(b) * 0.6);
	vec3 uy = normalize(vec3(-sin(a) * cos(b), cos(a), cos(b) + 0.2));
	if (petal < 0.5) { ux = INV_VIEW_MATRIX[0].xyz; uy = INV_VIEW_MATRIX[1].xyz; }
	float s = size * (0.6 + 0.8 * r.w);
	vec2 q = UV - 0.5;
	VERTEX = p + (normalize(ux) * q.x + uy * q.y * slim) * s;
	col = mix(color_a, color_b, r.x) * (0.80 + 0.35 * abs(sin(b)));
}
void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float e = petal > 0.5 ? length(vec2(q.x * (1.0 + 0.45 * q.y), q.y)) : length(q);
	ALBEDO = col;
	ALPHA = alpha * fade * (1.0 - smoothstep(petal > 0.5 ? 0.80 : 0.25, 1.0, e));
}

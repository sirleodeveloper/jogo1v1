shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never, world_vertex_coords;
// VERTEX = lugar sorteado 0..1; UV = canto; UV2.x = 1 poeira rasteira, 0 grao suspenso; UV2.y = sorte.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D copa : repeat_enable, filter_linear;
uniform vec3 powder = vec3(0.30, 0.22, 0.15); // terra, ou neve solta
uniform float lift = 0.0;
varying vec4 tint;
void vertex() {
	bool low = UV2.x > 0.5;
	float own = UV2.y;
	float g = gale();
	vec3 box = low ? vec3(15.0, 0.10, 3.4) : vec3(9.0, 2.3, 5.0);
	vec3 p = VERTEX;
	p.x = fract(p.x + real_wind * (low ? 0.050 : 0.020 + own * 0.012));
	float edge = smoothstep(0.0, 0.15, p.x) * smoothstep(1.0, 0.85, p.x);
	vec3 w = vec3((p.x - 0.5) * box.x, p.y * box.y + (low ? 0.10 : 0.06) + lift, low ? p.z * box.z - 2.4 : p.z * box.z - 3.0);
	w.y += sin(real_wind * (0.5 + own * 0.6) + own * 40.0) * (low ? 0.02 : 0.14);
	w.z += sin(real_wind * (0.33 + own * 0.4) + own * 23.0) * 0.18;
	vec3 view = normalize(CAMERA_POSITION_WORLD - w);
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), view));
	vec3 up = cross(view, side);
	vec2 q = UV * 2.0 - 1.0;
	float s = low ? 0.0 : mix(0.0024, 0.0048, own);
	w += low ? side * q.x * mix(0.7, 1.25, own) + up * q.y * mix(0.13, 0.24, own) : (side * q.x + up * q.y) * s;
	float lit = leaves(copa, w) * (1.0 - COVER);
	vec3 c = low ? powder * (SUN_C * 0.16 * (0.3 + 0.7 * lit) + SKY_C) : AIR_SUN * (0.5 + 0.9 * lit);
	// a poeira so' levanta quando a rajada passa
	float a = low ? 0.17 * smoothstep(0.72, 1.0, g + 0.18 * sin(real_wind * 0.7 + own * 30.0)) : 0.45 * lit * smoothstep(-0.2, 0.7, sin(real_wind * 1.3 + own * 50.0));
	tint = vec4(c, a * edge);
	VERTEX = w; // world_vertex_coords: sem inverter matriz por ponto
	if (tint.a < 0.004) VERTEX = vec3(0.0, -50.0, 0.0);
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float r = 1.0 - min(dot(q, q), 1.0);
	ALBEDO = tint.rgb;
	ALPHA = tint.a * r * r;
}

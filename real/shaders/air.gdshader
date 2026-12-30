shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// O ar aceso pelo sol: halo, raios entre as copas e bruma baixa. Tudo calculado nos vertices de uma teia em volta do sol; por ponto nao ha' conta nenhuma.
global uniform float real_wind;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 to_sun = vec3(-0.5, 0.16, -0.85);
uniform float power = 1.0;
varying vec3 glow;
void vertex() {
	float a = VERTEX.x; // volta em torno do sol
	float r = VERTEX.y; // distancia do sol, em tangentes
	vec3 s = (VIEW_MATRIX * vec4(to_sun, 0.0)).xyz;
	vec2 p = s.xy / -s.z + vec2(cos(a), sin(a)) * r;
	float dist = 10.0;
	vec3 v = vec3(p * dist, -dist);
	vec3 w = (INV_VIEW_MATRIX * vec4(v, 1.0)).xyz;
	float g = 0.028 * exp(-r * 1.5) + 0.15 * exp(-r * 3.6) + 0.42 * exp(-r * 20.0) + 2.4 * exp(-r * r * 2600.0);
#ifndef LITE
	float c = a / 6.2831853;
	float s1 = textureLod(brush, vec2(c * 2.0 + real_wind * 0.0022, real_wind * 0.004), 1.0).r;
	float s2 = textureLod(brush, vec2(c * 7.0 - real_wind * 0.0030, 0.37 + real_wind * 0.003), 1.0).g;
	g += smoothstep(0.42, 0.66, s1 * 0.6 + s2 * 0.4) * 0.13 * exp(-r * 1.6) * smoothstep(0.02, 0.22, r);
#endif
	float yy = CAMERA_POSITION_WORLD.y + (w.y - CAMERA_POSITION_WORLD.y) * 1.6;
	glow = vec3(1.0, 0.80, 0.58) * g * power * smoothstep(-0.3, 0.9, yy);
	POSITION = PROJECTION_MATRIX * vec4(v, 1.0);
}
void fragment() {
	ALBEDO = glow;
	ALPHA = 1.0;
}

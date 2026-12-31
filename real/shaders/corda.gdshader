shader_type spatial;
render_mode ambient_light_disabled, fog_disabled, world_vertex_coords;
// Corda de fibra torcida. UV.x = volta, UV.y = comprimento; as pernas da corda saem do desenho em espiral.
#include "res://real/shaders/luz.gdshaderinc"
#include "res://real/shaders/onda.gdshaderinc"
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
varying vec4 v_air;
void vertex() {
	vec3 w = VERTEX;
	float s = COLOR.r;
	float hang = max(-0.06 - w.y, 0.0) + 0.05; // ponta solta balanca mais embaixo
	float g = gale();
	float k = s > 1.2 ? hang * 1.1 : s * 0.030;
	w.z += sin(real_wind * 1.3 + w.x * 0.8) * k * g;
	w.x += (0.3 + sin(real_wind * 1.7 + w.x * 1.9)) * k * g * 0.8;
	w.y += bridge(w.x) * 0.012 * (1.0 + s * 2.2);
	wp = w;
	VERTEX = w; // world_vertex_coords: sem inverter matriz por ponto
	v_air = haze(w, CAMERA_POSITION_WORLD);
}
void fragment() {
	float p = fract(UV.x * 1.0 + UV.y);
	float a = abs(fract((UV.x + UV.y) * 3.0 * 0.5) - 0.5) * 2.0;
	float px = fwidth(UV.y) * 1.5;
	a = mix(a, 0.55, clamp(px * 1.2, 0.0, 1.0)); // longe o trancado vira cor lisa
	float f = texture(brush, vec2(UV.x * 0.7 + UV.y * 0.31, UV.y * 0.12 + p * 0.05)).g;
	vec3 c = mix(vec3(0.115, 0.085, 0.052), vec3(0.30, 0.235, 0.155), smoothstep(0.05, 0.8, a) * 0.75 + f * 0.35);
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	ALBEDO = c * (1.0 - v_air.a);
	EMISSION = c * bounce(n, 0.6) * mix(0.45, 1.0, a) * (1.0 - v_air.a) + v_air.rgb * v_air.a;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
void light() { DIFFUSE_LIGHT += clamp((dot(NORMAL, LIGHT) + 0.25) / 1.25, 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI; }

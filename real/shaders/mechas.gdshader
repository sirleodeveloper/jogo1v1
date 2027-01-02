shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, fog_disabled;
// Cabelo e barba esculpidos em mechas: sem recorte de textura. COLOR.r = tom pintado (raiz escura, lombo claro), COLOR.g = ponta solta, TANGENT = por onde o fio corre.
uniform vec3 color_a : source_color = vec3(0.03, 0.025, 0.022);
uniform vec3 puxa = vec3(0.0); // inercia e vento na ponta das mechas (real/fios.gd)
#include "res://real/shaders/corpo.gdshaderinc"

varying vec3 tg;

void vertex() {
	float s = COLOR.g * COLOR.g;
	VERTEX += puxa * s * (0.75 + 0.35 * sin(UV2.x * 90.0 + UV2.y * 60.0)) + vec3(sin(real_wind * 2.6 + UV2.y * 5.0 + UV2.x * 6.0), 0.0, 0.6 * sin(real_wind * 1.9 + UV2.x * 7.0)) * 0.0035 * s;
	v_leaf = body_vertex((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz));
	tg = TANGENT;
}

void fragment() {
	float k = COLOR.r;
	// fio a fio de perto; de longe o risco some antes de virar chuvisco
	float w = fwidth(UV.x) * 3.0;
	float u = UV.x * 7.0 + 0.35 * sin(UV.y * 7.0 + UV2.x * 40.0);
	float fio = 1.0 + 0.14 * sin(u * TAU) * smoothstep(0.16, 0.05, w) + 0.10 * sin(u * TAU * 2.7 + 1.3) * smoothstep(0.06, 0.02, w);
	k = mix(k, 0.80, smoothstep(0.10, 0.45, w) * 0.6);
	ALBEDO = color_a * (0.34 + 1.02 * k * k) * fio * (1.0 - 0.45 * WETNESS);
	ROUGHNESS = 0.75 - 0.35 * WETNESS;
	SPECULAR = 0.12;
	EMISSION = ALBEDO * body_ambient(NORMAL, INV_VIEW_MATRIX, mix(0.35, 1.0, k));
	EMISSION += real_hor.rgb * WETNESS * k * k * 0.05 * max((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y, 0.0);
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float a = ATTENUATION * v_leaf.x;
	DIFFUSE_LIGHT += clamp((nl + 0.3) / 1.69, 0.0, 1.0) * a * LIGHT_COLOR / PI;
	float th = dot(normalize(normalize(tg) + NORMAL * 0.12), normalize(LIGHT + VIEW));
	float s = sqrt(max(0.0, 1.0 - th * th));
	SPECULAR_LIGHT += (pow(s, 60.0) * 0.10 + pow(s, 14.0) * 0.05) * (0.06 + ALBEDO * 2.6) * smoothstep(-0.1, 0.5, nl) * a * LIGHT_COLOR;
}

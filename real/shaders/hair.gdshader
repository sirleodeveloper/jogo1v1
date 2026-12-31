shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, ambient_light_disabled, fog_disabled;
// Cabelo em tiras: brilho que corre ao longo do fio.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 color_a : source_color = vec3(0.03, 0.025, 0.022);
uniform float cut = 0.35;
uniform float shine = 1.0;
uniform float sway = 0.0; // COLOR.g = quanto o fio esta' solto
#include "res://real/shaders/corpo.gdshaderinc"

varying vec3 tg;
varying float strand;

void vertex() {
	if (sway > 0.0) {
		vec3 q = vec3(UV.x * 9.0, UV.y * 5.0, UV.x * 7.0 + 1.0); // preso ao fio, nao ao mundo: andar nao pode tremer o cabelo
		VERTEX += vec3(sin(real_wind * 2.6 + q.x + q.y) + 0.5, 0.1, 0.6 * sin(real_wind * 1.9 + q.z)) * 0.007 * COLOR.g * COLOR.g;
	}
	v_leaf = body_vertex((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	tg = BINORMAL;
	vec4 t = texture(tex, UV);
	strand = t.r;
	ALBEDO = color_a * (0.20 + 2.6 * t.r) * mix(0.5, 1.0, COLOR.r);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = cut;
	ROUGHNESS = 0.75 - 0.35 * WETNESS;
	SPECULAR = 0.12;
	ALBEDO *= 1.0 - 0.45 * WETNESS; // molhado: mais escuro e com um brilho so'
	EMISSION = ALBEDO * body_ambient(NORMAL, INV_VIEW_MATRIX, COLOR.r);
	EMISSION += real_hor.rgb * WETNESS * strand * strand * 0.10 * max((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y, 0.0) * COLOR.r;
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += clamp((nl + 0.4) / 1.96, 0.0, 1.0) * ATTENUATION * v_leaf.x * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float th = dot(normalize(tg + NORMAL * 0.15), h);
	float s = sqrt(max(0.0, 1.0 - th * th));
	SPECULAR_LIGHT += (pow(s, 70.0) * 0.30 + pow(s, 16.0) * 0.12) * shine * strand * strand * 2.2 * smoothstep(-0.2, 0.4, nl) * ATTENUATION * v_leaf.x * LIGHT_COLOR;
}

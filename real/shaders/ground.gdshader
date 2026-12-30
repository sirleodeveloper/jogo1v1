shader_type spatial;
// Chao vivo: mapa do terreno mistura terra e palha; a memoria do chao afunda pegadas, revolve a terra e encharca de sangue.
#include "res://real/shaders/sun.gdshaderinc"
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D land : repeat_disable, filter_linear_mipmap;
uniform sampler2D marks : repeat_disable, filter_linear;
uniform sampler2D a_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D b_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D a_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D b_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec4 feet[4]; // xz no chao, altura do pe', largura
uniform vec4 hips[2];
varying vec3 wp;
varying float sunny;
varying float soft;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	sunny = cloud(brush, wp.xz);
	TANGENT = vec3(1.0, 0.0, 0.0);
	BINORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec2 u = wp.xz * 0.40;
	vec2 v = mat2(vec2(0.83, 0.55), vec2(-0.55, 0.83)) * wp.xz * 0.42;
	vec4 g = texture(land, (wp.xz + vec2(24.0, 30.0)) / vec2(48.0, 36.0));
	vec2 mu = (wp.xz + vec2(6.4, 2.0)) / vec2(12.8, 4.0);
	vec3 t = texture(marks, mu).rgb;
	vec3 ca = texture(a_c, u).rgb;
	vec3 cb = texture(b_c, v).rgb;
	float k = smoothstep(0.30, 0.70, g.r + (dot(cb, vec3(0.33)) - 0.35) * 0.5 - t.g * 0.35);
	vec3 c = mix(ca * vec3(0.95, 0.86, 0.76), cb * vec3(0.62, 0.52, 0.38), k) * tint;
	c *= mix(0.55, 1.30, g.g);
	float wet = g.a * (1.0 - k);
	// terra revolvida e' mais escura e umida que a crosta seca
	c *= mix(1.0, 0.52, clamp(wet * 0.8 + t.g * 0.65 + t.r * 0.40, 0.0, 1.0));
	float bl = smoothstep(0.25, 0.75, t.b);
	c = mix(c, vec3(0.040, 0.004, 0.003) + c * vec3(0.10, 0.02, 0.02), bl * 0.92);
	ALBEDO = c;
	ROUGHNESS = mix(mix(0.95, 0.60, wet), 0.34, bl);
	SPECULAR = 0.2;
	vec3 n = mix(texture(a_n, u).rgb, texture(b_n, v).rgb, k);
#ifndef LITE
	vec2 e = vec2(0.012 / 12.8, 0.012 / 4.0);
	float dx = texture(marks, mu + vec2(e.x, 0.0)).r - t.r;
	float dz = texture(marks, mu + vec2(0.0, e.y)).r - t.r;
	n.xy += vec2(dx, dz) * 0.42 * (1.0 - k * 0.5);
	NORMAL_MAP_DEPTH = mix(1.25, 0.6, wet);
#endif
	NORMAL_MAP = n;
	// oclusao de contato: pes e corpo tapam a luz do ceu
	float o = 1.0;
	for (int i = 0; i < 4; i++) {
		vec2 d = wp.xz - feet[i].xy;
		o *= 1.0 - 0.72 * exp(-dot(d, d) * 55.0) * clamp(1.0 - feet[i].z * 7.0, 0.0, 1.0);
	}
	for (int i = 0; i < 2; i++) {
		vec2 d = wp.xz - hips[i].xy;
		o *= 1.0 - 0.50 * exp(-dot(d, d) * mix(9.0, 3.6, clamp(hips[i].z, 0.0, 1.0)));
	}
	soft = mix(0.55, 1.0, o);
	AO = o * mix(1.0, 0.62, k * smoothstep(-1.2, -3.0, wp.z)) * mix(0.75, 1.0, g.g);
	AO_LIGHT_AFFECT = 0.0;
}

void light() {
	float nl = max(dot(NORMAL, LIGHT), 0.0);
	float a = ATTENUATION * sunny * soft;
	DIFFUSE_LIGHT += nl * a * LIGHT_COLOR / PI;
#ifndef LITE
	// sol rasante contra a camera: brilho comprido e baixo nas pedrinhas e no barro umido
	vec3 h = normalize(LIGHT + VIEW);
	float p = mix(90.0, 10.0, ROUGHNESS);
	SPECULAR_LIGHT += pow(max(dot(NORMAL, h), 0.0), p) * (p + 8.0) / 25.0 * mix(0.10, 0.018, ROUGHNESS) * nl * a * LIGHT_COLOR * 6.0;
#endif
}

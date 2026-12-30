shader_type spatial;
// Chao: terra batida na area da luta, folhas e capim seco em volta. Fotos escaneadas.
uniform sampler2D brush : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D a_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D a_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D a_m : repeat_enable, filter_linear_mipmap;
uniform sampler2D b_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D b_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D b_m : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0);
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	UV = wp.xz;
}

void fragment() {
	vec2 u = wp.xz * 0.40;
	vec2 v = mat2(vec2(0.83, 0.55), vec2(-0.55, 0.83)) * wp.xz * 0.42;
	vec3 n = texture(brush, wp.xz * 0.045).rgb;
	vec3 n2 = texture(brush, wp.xz * 0.21 + 0.3).rgb;
	vec3 am = texture(a_m, u).rgb;
	vec3 bm = texture(b_m, v).rgb;
	float away = smoothstep(0.5, 2.6, abs(wp.z + 0.1) + (n2.r - 0.5) * 1.8);
	float k = smoothstep(-0.12, 0.12, away - 0.55 + (bm.b - am.b) * 0.30 + (n.g - 0.5) * 0.9);
	vec3 c = mix(texture(a_c, u).rgb, texture(b_c, v).rgb, k) * tint * mix(0.72, 1.2, n.r);
	c = mix(c, vec3(dot(c, vec3(0.35, 0.5, 0.15))) * tint, 0.25);
	float wet = (1.0 - k) * smoothstep(0.50, 0.70, n2.g + (0.5 - am.b) * 0.3) * 0.45;
	ALBEDO = c * mix(1.0, 0.55, wet);
	ROUGHNESS = mix(max(mix(am.g, bm.g, k), 0.88), 0.66, wet);
	SPECULAR = 0.14;
	NORMAL_MAP = mix(texture(a_n, u).rgb, texture(b_n, v).rgb, k);
	NORMAL_MAP_DEPTH = mix(1.0, 0.5, wet);
	AO = mix(am.r, bm.r, k);
	AO_LIGHT_AFFECT = 0.4;
}

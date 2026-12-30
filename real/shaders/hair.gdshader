shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
// Cabelo em tiras: brilho que corre ao longo do fio.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 color_a : source_color = vec3(0.03, 0.025, 0.022);
uniform float cut = 0.35;
uniform float shine = 1.0;

varying vec3 tg;
varying float strand;

void fragment() {
	tg = BINORMAL;
	strand = texture(tex, UV).r;
	vec4 t = texture(tex, UV);
	ALBEDO = color_a * (0.08 + 3.4 * t.r * t.r) * mix(0.5, 1.0, COLOR.r);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = cut;
	ROUGHNESS = 0.85;
	SPECULAR = 0.12;
	AO = COLOR.r;
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += clamp((nl + 0.4) / 1.96, 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float th = dot(normalize(tg + NORMAL * 0.15), h);
	float s = sqrt(max(0.0, 1.0 - th * th));
	SPECULAR_LIGHT += (pow(s, 60.0) * 0.10 + pow(s, 14.0) * 0.05) * shine * strand * strand * 2.2 * smoothstep(-0.2, 0.4, nl) * ATTENUATION * LIGHT_COLOR;
}

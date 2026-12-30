shader_type spatial;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	ALBEDO = c * 0.50;
	ROUGHNESS = 0.34;
	SPECULAR = 0.25;
	AO = 0.55;
	AO_LIGHT_AFFECT = 0.6;
}

shader_type spatial;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	if (distance(UV, vec2(0.935, 0.93)) < 0.075) discard; // lente transparente do modelo
	ALBEDO = c * 0.50;
	ROUGHNESS = 0.55;
	SPECULAR = 0.06;
	AO = 0.55;
	AO_LIGHT_AFFECT = 0.75;
}

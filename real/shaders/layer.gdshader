shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// Fundo fotografado com a mesma luz: o arquivo guarda luz / 4.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform float power = 4.0;

uniform float shiver = 0.0;
void fragment() {
	vec2 uv = UV;
	uv += vec2(sin(TIME * 1.3 + uv.y * 90.0 + uv.x * 40.0), sin(TIME * 1.7 + uv.x * 120.0)) * 0.00035 * shiver;
	vec4 t = texture(tex, uv);
	ALBEDO = t.rgb * power;
	{
		ALPHA = t.a;
	}
}

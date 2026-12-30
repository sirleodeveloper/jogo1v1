shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// Portal e arvores vermelhas: recorte justo da foto, para nao pintar pixel vazio. O arquivo guarda luz / 4.
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec4 crop = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 grade = vec3(1.0);
void fragment() {
	vec2 uv = crop.xy + UV * (crop.zw - crop.xy);
	float leaf = smoothstep(0.55, 0.75, uv.x);
	uv += vec2(sin(TIME * 1.3 + uv.y * 90.0 + uv.x * 40.0), sin(TIME * 1.7 + uv.x * 120.0)) * 0.0005 * leaf;
	vec4 t = texture(tex, uv);
	ALBEDO = t.rgb * 4.0 * grade;
	ALPHA = t.a;
}

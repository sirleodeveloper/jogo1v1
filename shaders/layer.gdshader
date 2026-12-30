shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// Camada pintada: a imagem foi feita da camera de referencia e e' projetada de volta no plano dela.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 cam = vec3(0.0, 1.60, 8.6);
uniform vec3 view = vec3(1.12, -0.38, 0.32); // meia largura, baixo, cima (tangentes)
uniform float wind = 0.0;
uniform float base_y = 0.0;
uniform vec4 rect = vec4(0.0, 0.0, 1.0, 1.0); // recorte guardado no arquivo
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 d = wp - cam;
	vec2 t = d.xy / -d.z;
	vec2 uv = vec2(t.x / view.x * 0.5 + 0.5, (view.z - t.y) / (view.z - view.y));
	if (wind > 0.0) {
		float k = clamp((wp.y - base_y) * 1.6, 0.0, 1.0);
		float g = sin(TIME * 0.9 + wp.x * 0.55) * 0.6 + sin(TIME * 2.3 + wp.x * 1.9 + wp.y * 2.0) * 0.4;
		uv.x += g * wind * k * k;
	}
	vec4 c = texture(tex, (uv - rect.xy) / (rect.zw - rect.xy));
	ALBEDO = c.rgb;
	ALPHA = c.a;
}

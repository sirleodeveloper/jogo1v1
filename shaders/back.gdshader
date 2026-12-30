shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, fog_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear, repeat_disable;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 cam = vec3(0.0, 1.60, 8.6);
uniform vec3 view = vec3(1.12, -0.38, 0.32);
uniform vec3 mist : source_color = vec3(0.5);
uniform float mist_k = 0.35;
uniform vec4 rect = vec4(0.0, 0.0, 1.0, 1.0); // recorte guardado no arquivo
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 d = wp - cam;
	vec2 t = d.xy / -d.z;
	vec2 uv = vec2(t.x / view.x * 0.5 + 0.5, (view.z - t.y) / (view.z - view.y));
	vec3 c = texture(tex, (uv - rect.xy) / (rect.zw - rect.xy)).rgb;
	float n = texture(brush, vec2(uv.x * 0.55 + TIME * 0.0022, uv.y * 0.35)).r; // nevoa que anda devagar
	c = mix(c, mist, mist_k * smoothstep(0.35, 0.75, n) * smoothstep(0.14, 0.0, abs(t.y - 0.01)));
	ALBEDO = c;
}

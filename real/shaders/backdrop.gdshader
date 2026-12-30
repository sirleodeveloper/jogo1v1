shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Serra e mata num desenho opaco so' (uma camada a menos para o celular), com a distancia de cada uma.
uniform sampler2D far_tex : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D tex : source_color, repeat_disable, filter_linear_mipmap;
uniform float far_k = 2.3;   // quanto o plano de tras esta' mais longe
uniform vec2 half_size = vec2(1.0);
uniform vec3 ref_cam = vec3(0.0, 1.6, 8.6);
uniform vec2 sun = vec2(-0.577, 0.19); // onde o sol esta', em tangentes da camera de referencia
varying vec2 uv_far;
varying vec2 tan_;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 c = CAMERA_POSITION_WORLD;
	float kk = (c.z - w.z) ;
	tan_ = (w.xy - ref_cam.xy) / (ref_cam.z - w.z);
	// o mesmo raio de visao, levado ate' o plano da serra (z = -90)
	vec2 hit = c.xy + (w.xy - c.xy) * ((c.z + 90.0) / kk);
	vec2 tf = (hit - ref_cam.xy) / (ref_cam.z + 90.0);
	uv_far = vec2((tf.x + 1.12) / 2.24, (0.32 - tf.y) / 0.70);
}
void fragment() {
	vec3 a = texture(far_tex, uv_far).rgb;
	vec4 b = texture(tex, UV + vec2(sin(TIME * 1.3 + UV.y * 90.0 + UV.x * 40.0), sin(TIME * 1.7 + UV.x * 120.0)) * 0.00035);
	vec3 c = mix(a, b.rgb, b.a) * 4.0;
	// claro e quente perto do sol, fechado e frio longe dele
	float d = length((tan_ - sun) * vec2(1.0, 1.5));
	c *= mix(vec3(1.12, 1.02, 0.90), vec3(0.50, 0.55, 0.64), smoothstep(0.05, 1.15, d));
	c *= mix(vec3(0.72, 0.68, 0.66), vec3(1.0), smoothstep(-0.10, 0.10, tan_.y));
	ALBEDO = c;
}

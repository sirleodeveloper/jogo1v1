shader_type spatial;
render_mode unshaded;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(0.02, 0.03, 0.035);
uniform vec3 color_b : source_color = vec3(0.07, 0.08, 0.08);
uniform vec4 lamp_pos[8]; // xyz e força
uniform vec4 lamp_col[8];
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float b = texture(brush, wp.xz * vec2(0.035, 0.16) + vec2(TIME * 0.006, TIME * 0.012)).r;
	float b2 = texture(brush, wp.xz * vec2(0.09, 0.42) - vec2(TIME * 0.010, 0.0)).g;
	float b3 = texture(brush, wp.xz * vec2(0.30, 1.3) + vec2(TIME * 0.02, TIME * 0.03)).b;
	float n = b * 0.6 + b2 * 0.4;
	vec3 c = mix(color_a, color_b, smoothstep(0.42, 0.66, n) * 0.6 + clamp(-wp.z / 90.0, 0.0, 0.4));
	// reflexo alongado de cada lâmpada, quebrado pelas ondas
	vec3 v = normalize(wp - CAMERA_POSITION_WORLD);
	vec3 r = normalize(vec3(v.x + (b2 - 0.5) * 0.10, -v.y, v.z));
	for (int i = 0; i < 8; i++) {
		if (lamp_pos[i].w > 0.0) {
			vec3 d = lamp_pos[i].xyz - wp;
			float along = max(dot(d, r), 0.0);
			vec3 m = r * along - d;
			float k = exp(-abs(m.x) * 3.2) * exp(-abs(m.y) * 0.55);
			c += lamp_col[i].rgb * k * lamp_pos[i].w * smoothstep(0.38, 0.62, b3 * 0.6 + n * 0.4);
		}
	}
	ALBEDO = c;
}

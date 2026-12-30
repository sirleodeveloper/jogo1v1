shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// mode 0: clarão em volta da lâmpada. mode 1: facho no ar com poeira.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(1.0, 0.8, 0.5);
uniform float amount = 1.0;
uniform float mode = 0.0;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	if (mode < 0.5) {
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	}
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	float a;
	if (mode < 0.5) {
		float d = length(UV * 2.0 - 1.0);
		a = pow(max(0.0, 1.0 - d), 3.0) * 0.55 + smoothstep(0.16, 0.05, d) * 0.6;
	} else {
		float f = abs(dot(wn, normalize(CAMERA_POSITION_WORLD - wp)));
		float n = texture(brush, wp.xy * 0.16 + vec2(TIME * 0.008, -TIME * 0.005)).b * 0.6 + texture(brush, wp.xy * 0.41 - vec2(TIME * 0.011, 0.0)).g * 0.4;
		float down = 1.0 - UV.y * 2.0;
		a = smoothstep(0.05, 0.85, f) * pow(clamp(1.0 - UV.y * 2.0, 0.0, 1.0), 1.5) * (0.35 + 1.1 * smoothstep(0.35, 0.7, n));
	}
	ALBEDO = color_a * a * amount;
}

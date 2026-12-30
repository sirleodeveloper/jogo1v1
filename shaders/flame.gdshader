shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// chama pintada: três tons, borda mordida, sempre de pé e virada para a câmera
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform float seed_ = 0.0;
void vertex() {
	vec3 p = MODEL_MATRIX[3].xyz;
	vec3 f = normalize(vec3(INV_VIEW_MATRIX[2].x, 0.0, INV_VIEW_MATRIX[2].z));
	mat4 w = mat4(vec4(cross(vec3(0.0, 1.0, 0.0), f), 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(f, 0.0), vec4(p, 1.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * w;
}
void fragment() {
	vec2 u = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float t = TIME + seed_;
	float n = texture(brush, vec2(UV.x * 0.5 + seed_, UV.y * 0.6 + t * 0.75)).r;
	float n2 = texture(brush, vec2(UV.x * 1.1 - seed_, UV.y * 1.2 + t * 1.25)).g;
	u.x += (n - 0.5) * 1.1 * u.y + sin(t * 5.0 + u.y * 4.0) * 0.10 * u.y;
	float w = 0.62 * pow(max(0.0, 1.0 - u.y), 0.8) * smoothstep(-0.02, 0.20, u.y) + 0.02;
	float d = abs(u.x) / w + (n2 - 0.5) * 0.9 * (0.3 + u.y);
	float a = smoothstep(1.0, 0.86, d) * step(0.0, u.y);
	vec3 c = mix(vec3(0.95, 0.30, 0.07), vec3(1.0, 0.60, 0.18), smoothstep(0.95, 0.55, d + u.y * 0.5));
	c = mix(c, vec3(1.0, 0.88, 0.55), smoothstep(0.55, 0.30, d + u.y * 0.6));
	ALBEDO = c;
	ALPHA = a * 0.95;
}

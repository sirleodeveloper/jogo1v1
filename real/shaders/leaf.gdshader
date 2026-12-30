shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Folha caida: ponta, nervura e luz que atravessa.
varying vec3 col;
void vertex() { col = mix(vec3(0.17, 0.040, 0.018), vec3(0.24, 0.13, 0.045), INSTANCE_CUSTOM.x) * mix(0.55, 1.2, INSTANCE_CUSTOM.y); }
void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float a = atan(q.y, q.x);
	if (length(q) > 0.42 + 0.50 * abs(cos(a * 2.5))) discard;
	ALBEDO = col * mix(0.65, 1.0, smoothstep(0.0, 0.10, abs(q.y)));
	ROUGHNESS = 1.0;
	BACKLIGHT = col * 0.25;
}

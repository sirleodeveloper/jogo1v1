shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// estrela de faísca
void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	float s = pow(p.x, 0.5) + pow(p.y, 0.5);
	float r = length(p);
	ALBEDO = mix(vec3(1.0, 0.97, 0.85), vec3(1.0, 0.62, 0.25), smoothstep(0.2, 0.9, s));
	ALPHA = clamp((1.0 - smoothstep(0.75, 0.95, s)) + (1.0 - smoothstep(0.0, 0.6, r)) * 0.35, 0.0, 1.0);
}

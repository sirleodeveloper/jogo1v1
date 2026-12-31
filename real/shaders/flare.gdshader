shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never, depth_test_disabled;
// Reflexo de lente: poucos discos apagados na linha que vai do sol ao centro, como numa camera de verdade. So' os pedacos acesos sao desenhados.
// UV = canto do quadrado; UV2.x = lugar na linha (0 = sol, 1 = centro, 2 = lado oposto), UV2.y = tamanho; COLOR = tinta, a = forma.
uniform vec3 to_sun = vec3(-0.5, 0.16, -0.85);
uniform float power = 1.0; // ja' descontado o que tapa o sol
varying vec3 tint;
varying float form;
void vertex() {
	vec3 s = (VIEW_MATRIX * vec4(to_sun, 0.0)).xyz;
	vec4 c = PROJECTION_MATRIX * vec4(s, 1.0);
	vec2 sun = c.xy / c.w;
	float asp = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y;
	vec2 at = sun * (1.0 - UV2.x);
	vec2 o = (UV * 2.0 - 1.0) * UV2.y;
	POSITION = vec4(at + vec2(o.x / asp, o.y), 0.5, 1.0);
	// perto da borda o reflexo cresce; com o sol bem fora do quadro, some
	float edge = max(abs(sun.x), abs(sun.y));
	tint = COLOR.rgb * power * smoothstep(1.35, 0.98, edge);
	if (c.w <= 0.0 || tint.r + tint.g + tint.b < 0.0005) POSITION = vec4(3.0, 3.0, 0.5, 1.0);
	form = COLOR.a;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float v;
	if (form < 0.3) { // clarao com pontas finas do diafragma
		float a = atan(p.y, p.x);
		float ray = pow(abs(cos(a * 3.0 + 0.35)), 60.0) * 0.55 + pow(abs(cos(a * 3.0 + 0.95)), 120.0) * 0.30;
		v = (exp(-r * 6.0) + ray * exp(-r * 3.6)) * smoothstep(1.0, 0.55, r);
	} else if (form < 0.7) { // disco fosco de seis lados, borda um pouco mais clara
		vec2 q = abs(p);
		float h = mix(max(q.x * 0.866 + q.y * 0.5, q.y), r, 0.35);
		v = smoothstep(0.96, 0.84, h) * (0.45 + 0.55 * smoothstep(0.35, 0.90, h));
	} else { // anel largo
		v = smoothstep(0.72, 0.86, r) * smoothstep(1.0, 0.88, r);
	}
	ALBEDO = tint * v;
	ALPHA = 1.0;
}

shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// Tudo que e' pequeno e solto. INSTANCE_CUSTOM.x*8 = tipo (fx.gd): 0 fagulha, 1 sangue, 2 poeira, 3 gota ou torrao, 4 palha, 5 borrifo.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
varying flat float kind;
varying flat float own;
void vertex() { kind = floor(INSTANCE_CUSTOM.x * 8.0 + 0.5); own = INSTANCE_CUSTOM.y; }
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	vec3 c = pow(max(COLOR.rgb, vec3(0.0)), vec3(1.65)); // cor vem em sRGB
	float a;
	if (kind < 0.5) { // lasca: miolo claro, ponta fina
		float w = 1.0 - q.x * q.x;
		a = smoothstep(1.0, 0.2, abs(q.y) / max(w, 0.05)) * smoothstep(0.0, 0.25, w);
		c *= 2.2 + 2.2 * a;
	} else if (kind < 1.5) { // gota: cabeca redonda na frente, rabo que afina, um risco de luz molhada
		float w = mix(0.12, 1.0, smoothstep(-1.0, 0.75, q.x)) * sqrt(max(1.0 - max(q.x - 0.55, 0.0) * max(q.x - 0.55, 0.0) * 4.9, 0.0));
		a = smoothstep(1.0, 0.72, abs(q.y) / max(w, 0.03));
		c = mix(c, c * 2.6 + vec3(0.025), smoothstep(0.35, 0.0, length(vec2((q.x - 0.45) * 1.2, q.y + 0.30))));
	} else if (kind > 3.5 && kind < 4.5) { // petala ou semente
		a = 1.0 - smoothstep(0.78, 1.0, length(vec2(q.x, q.y * (1.0 + 0.5 * q.x))));
		c *= mix(0.75, 1.15, UV.x);
	} else {
		float n = texture(brush, UV * 0.13 + vec2(own, own * 3.7)).r;
		a = smoothstep(1.0, 0.55, length(q) + (n - 0.5) * 0.7);
	}
	ALBEDO = c;
	ALPHA = COLOR.a * a;
}

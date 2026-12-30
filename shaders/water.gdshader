shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, world_vertex_coords, fog_disabled, shadows_disabled;
// Espelho d'agua sem fim: devolve o ceu pintado e o portal, com ondas finas que somem ao longe.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;  // ceu
uniform sampler2D mid : source_color, filter_linear_mipmap, repeat_disable;  // o que fica no meio
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec4 mid_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 cam = vec3(0.0, 1.60, 8.6);
uniform vec3 view = vec3(1.12, -0.38, 0.32);
uniform vec3 deep : source_color = vec3(0.1, 0.13, 0.15);
uniform vec4 moon = vec4(0.0, 0.2, 0.0, 0.0); // onde a lua nasce, largura, brilho na agua
uniform vec3 moon_c : source_color = vec3(0.8);
uniform vec4 rings[12]; // x, z, idade 0..1, forca
varying vec3 wp;
void vertex() { wp = VERTEX; }
vec2 back(vec3 p, vec3 r, float z) { // onde o raio refletido cruza a camada pintada em z
	vec3 q = p + r * ((z - p.z) / min(r.z, -0.02)) - cam;
	vec2 t = q.xy / -q.z;
	return vec2(t.x / view.x * 0.5 + 0.5, (view.z - t.y) / (view.z - view.y));
}
float f0(float y) { return clamp(y * 1.6, 0.0, 1.0); }
void fragment() {
	vec3 v = wp - INV_VIEW_MATRIX[3].xyz;
	float d = length(v);
	v /= d;
	float near = 1.0 / (1.0 + d * 0.10);
	vec2 a = texture(brush, wp.xz * vec2(0.10, 0.26) + vec2(TIME * 0.010, TIME * 0.016)).rg - 0.5;
	vec2 b = texture(brush, wp.xz * vec2(0.33, 0.80) - vec2(TIME * 0.022, TIME * 0.008)).gb - 0.5;
	vec2 n = (a * 0.085 + b * 0.060) * near;
	float crest = 0.0;
	for (int i = 0; i < 12; i++) {
		if (rings[i].w <= 0.0) continue;
		vec2 q = wp.xz - rings[i].xy;
		float l = length(q);
		float e = l - rings[i].z * 1.35;
		float k = exp(-e * e * 90.0) * (1.0 - rings[i].z) * rings[i].w;
		n += q / max(l, 0.01) * sin(e * 42.0) * k * 0.16;
		crest += k * max(0.0, cos(e * 42.0));
	}
	vec3 r = normalize(vec3(v.x + n.x, -v.y + abs(n.y) * 0.4, v.z + n.y * 0.6));
	vec3 c = texture(tex, clamp(back(wp, r, -46.0), vec2(0.002), vec2(0.998))).rgb;
	vec2 mu = (back(wp, r, -20.0) - mid_rect.xy) / (mid_rect.zw - mid_rect.xy);
	vec4 m = texture(mid, mu);
	float in_k = step(0.0, mu.x) * step(mu.x, 1.0) * step(0.0, mu.y) * step(mu.y, 1.0);
	c = mix(c, m.rgb, m.a * in_k * 0.85);
	float f = pow(1.0 - clamp(-v.y, 0.0, 1.0), 3.0); // de perto se ve o fundo escuro, de longe so o ceu
	c = mix(deep * (0.8 + 0.5 * texture(brush, wp.xz * 0.12).r), c * 0.94, clamp(0.34 + 0.70 * f, 0.0, 1.0));
	if (moon.z > 0.0) { // caminho de luz: pontos que acendem e apagam na crista das ondas
		float off = (v.x / max(-v.z, 0.05) - moon.x) / (moon.y * (1.0 + 2.2 * f0(-v.y)));
		vec2 q = vec2(wp.x * 1.25, wp.z * 3.6);
		float g = texture(brush, q * 0.55 + vec2(TIME * 0.018, TIME * 0.010)).r * texture(brush, q * 0.83 - vec2(TIME * 0.015, TIME * 0.021)).g;
		float broad = texture(brush, wp.xz * vec2(0.05, 0.16) + TIME * 0.006).b;
		c += moon_c * moon.z * exp(-off * off) * smoothstep(moon.w, moon.w + 0.16, g * (0.75 + 0.5 * broad));
	}
	c += moon_c * 0.24 * crest;
	ALBEDO = c;
	ALPHA = smoothstep(-45.0, -34.0, wp.z);
}

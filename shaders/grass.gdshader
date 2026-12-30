shader_type spatial;
render_mode unshaded, cull_disabled, world_vertex_coords, fog_disabled, shadows_disabled;
// Capim de verdade: cada folha se curva no proprio pe. O vento passa em ondas pelo campo e os lutadores abrem caminho.
// COLOR: r = altura na folha 0..1, g = sorteio da folha, b = 1 flor, a = tamanho da folha. UV = pe da folha na moita. CUSTOM0 = largura ou petala.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 low_c : source_color = vec3(0.1, 0.14, 0.07);
uniform vec3 mid_c : source_color = vec3(0.25, 0.35, 0.15);
uniform vec3 tip_c : source_color = vec3(0.5, 0.6, 0.3);
uniform vec3 bloom_c : source_color = vec3(0.6, 0.1, 0.1);
uniform vec3 haze_c : source_color = vec3(0.5);
uniform vec2 haze_z = vec2(9.0, 30.0);
uniform float haze_max = 0.7;
uniform vec3 key_col = vec3(1.0);
uniform vec2 gale = vec2(0.9, 0.25); // para onde sopra
uniform float force = 1.0;
uniform float lean = 0.35;
uniform vec4 who[2]; // xz do lutador, raio, quanto o capim baixa
uniform float sheen = 0.5;
uniform vec3 sun = vec3(0.0, 0.4, 0.0); // contraluz: posicao no horizonte, largura, forca
varying vec3 col;
void vertex() {
	float t = COLOR.r;
	mat3 m = mat3(MODEL_MATRIX);
	vec3 root = (MODEL_MATRIX * vec4(UV.x, 0.0, UV.y, 1.0)).xyz;
	float h = COLOR.a * length(m[1]);
	float big = length(m[0]);
	float fine = mix(0.40, 1.0, smoothstep(0.10, 0.62, length(m[1]))); // capim baixo e' tambem mais fino
	vec2 wd = normalize(gale);
	float speed = length(gale);
	// rajadas largas que atravessam o campo, com outra menor por dentro, e o tremor de cada folha
	vec2 g1 = root.xz * vec2(0.030, 0.055) - wd * TIME * 0.060 * speed;
	float gust = smoothstep(0.30, 0.72, textureLod(brush, g1, 3.0).r);
	float small = textureLod(brush, root.xz * 0.16 - wd * TIME * 0.17 * speed, 2.0).g - 0.5;
	float r1 = COLOR.g;
	float shiver = sin(TIME * (3.2 + r1 * 2.6) + r1 * 40.0 + root.x * 1.3) * (0.035 + 0.075 * gust);
	float bend = lean * (0.55 + 0.9 * r1) + force * (0.16 + 0.80 * gust + small * 0.55) + shiver * (0.6 + force);
	vec2 dir = normalize(wd + vec2(cos(r1 * 40.0), sin(r1 * 53.0)) * (0.75 - 0.45 * gust));
	float flat_k = 0.0;
	for (int i = 0; i < 2; i++) {
		vec2 d = root.xz - who[i].xy;
		float f = 1.0 - smoothstep(who[i].z * 0.25, who[i].z, length(d));
		dir = normalize(mix(dir, d / max(length(d), 0.02), f * 0.9) + 1e-4);
		bend += f * 0.95;
		flat_k = max(flat_k, f * who[i].w);
	}
	bend = clamp(bend, 0.05, 2.1);
	h *= 1.0 - flat_k;
	float a = bend * t;
	vec3 p = root;
	p.xz += dir * h * (1.0 - cos(a)) / bend;
	p.y += h * sin(a) / bend;
	vec3 along = vec3(dir.x * sin(a), cos(a), dir.y * sin(a));
	if (COLOR.b > 0.5) {
		vec3 o = CUSTOM0.xyz * big;
		p += vec3(o.x + along.x * o.y, o.y * along.y, o.z + along.z * o.y);
	} else {
		vec3 right = INV_VIEW_MATRIX[0].xyz;
		vec3 s = normalize(vec3(cos(r1 * 91.0), 0.0, sin(r1 * 91.0)) * 0.55 * sign(cos(r1 * 91.0) + 0.001) + right);
		p += s * CUSTOM0.x * big * fine;
	}
	VERTEX = p;
	float n = textureLod(brush, root.xz * 0.045 + 0.3, 2.0).b;
	vec3 c = mix(low_c, mid_c, smoothstep(0.0, 0.55, t));
	c = mix(c, tip_c, smoothstep(0.45, 1.0, t) * (0.35 + 0.65 * r1));
	c *= 0.72 + 0.56 * n;
	c += tip_c * key_col * sheen * t * t * smoothstep(0.35, 1.25, bend) * (0.25 + 0.75 * gust); // a folha deitada devolve o ceu
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	float off = ((p.x - cam.x) / max(cam.z - p.z, 0.5) - sun.x) / sun.y;
	float lit = sun.z * exp(-off * off); // debaixo do sol a ponta da folha acende
	c += key_col * tip_c * lit * t * t * (0.35 + 0.65 * r1);
	if (COLOR.b > 0.5) c = (1.0 + lit * 0.5) * bloom_c * (0.40 + 0.55 * r1 + 0.35 * CUSTOM0.w) * (0.65 + 0.5 * n) * (0.55 + 0.45 * smoothstep(0.0, 0.05, length(CUSTOM0.xyz)));
	float d = -(VIEW_MATRIX * vec4(p, 1.0)).z;
	col = mix(c, haze_c, haze_max * smoothstep(haze_z.x, haze_z.y, d));
}
void fragment() { ALBEDO = col; }

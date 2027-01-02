shader_type spatial;
render_mode cull_disabled, fog_disabled, ambient_light_disabled;
// Pano, couro, laca e ferro com luz de verdade. UV em metros; UV2 e COLOR.b guardam a posicao em repouso (para os cortes).
uniform sampler2D brush : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D tex_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_m : repeat_enable, filter_linear_mipmap_anisotropic; // R variacao, G rugosidade, B oclusao
uniform vec3 color_a : source_color = vec3(0.2);
uniform vec3 color_b : source_color = vec3(0.2); // desbotado / segunda cor
uniform vec3 dirt : source_color = vec3(0.14, 0.11, 0.08);
uniform vec2 scale = vec2(3.0);
uniform float bump = 1.0;
uniform float rough = 1.0;
uniform float metal = 0.0;
uniform float spec = 0.3;
uniform float fuzz = 0.3;
uniform float lace = 0.0; // 1 = lamina com cordoes
uniform float wear = 0.4; // quina gasta
uniform float hem = 0.0;  // barra suja
uniform float hem_h = 0.35;
uniform float tuck = 9.0; // daqui para cima (em repouso) o pano vai por dentro do que o cobre
uniform float neck = 9.0; // altura em repouso onde o pano se recolhe para dentro da gola
uniform float stripe = 0.0;
uniform int pat = 0; // estampa: 1 listras, 2 xadrez, 3 ondas, 4 folha de canhamo, 5 cruzes, 6 flechas, 7 brasoes
uniform vec3 color_p : source_color = vec3(0.5);
uniform float through = 0.0; // luz que atravessa
uniform sampler2D dobra : repeat_enable, filter_linear_mipmap_anisotropic; // pano amassado (tools/real/amassado.py): RG normal, B vao e quina, A altura
uniform float slim = 0.0; // metros que a manga perde em volta do ombro e do braco
uniform float fold = 1.0; // quanto o pano amassa
uniform float fold_s = 1.7; // voltas do desenho por metro
// RASGO = peca cortada. A roupa inteira nao leva esse codigo: no Adreno so' a presenca dele ja' dobrava os registradores
// e cortava pela metade quantos pontos a placa calcula de uma vez (medido com o compilador do Mesa, ver design/render.md).
uniform float splash = 0.0; // respingos do outro
#ifdef RASGO
varying float v_near; // abaixo de zero = perto de algum corte
#include "res://real/shaders/rasgo.gdshaderinc"
#endif
#include "res://real/shaders/corpo.gdshaderinc"
varying float v_fz;
float hem_(float d, float w, float a) { return 1.0 - smoothstep(w - a, w + a, abs(d)); }
// Estampas tingidas, em metros de pano. a = tamanho de um ponto da tela: de longe a linha some em vez de tremer.
float motif(vec2 u, int k) {
	float a = clamp(length(fwidth(u)) * 0.8, 0.0002, 0.02);
	float s = 0.0;
	if (k == 1) {
		float x = abs(fract(u.x / 0.036) - 0.5) * 0.036;
		s = max(hem_(x - 0.004, 0.0018, a), hem_(x - 0.0105, 0.0008, a) * 0.8);
	} else if (k == 2) {
		vec2 q = abs(fract(u / 0.10) - 0.5) - 0.25;
		q *= 0.10;
		s = 0.5 - 0.5 * clamp(q.x / a, -1.0, 1.0) * clamp(q.y / a, -1.0, 1.0);
		s *= 0.75;
	} else if (k == 3) { // seigaiha: arcos empilhados
		float r = 0.034;
		vec2 v = u / vec2(r * 2.0, r * 0.5);
		float best = -1.0;
		for (int j = 0; j < 4; j++) {
			float row = floor(v.y) - float(j) + 0.0;
			vec2 c = vec2((floor(v.x - 0.5 * mod(row, 2.0)) + 0.5 + 0.5 * mod(row, 2.0)) * r * 2.0, row * r * 0.5);
			float d = distance(u, c);
			if (d < r) { best = d; }
		}
		for (int i = 1; i < 4; i++) { s = max(s, hem_(best - r * float(i) * 0.32, 0.0013, a)); }
	} else if (k == 4) { // asanoha: estrela de seis pontas em triangulos
		float r = 0.055;
		vec2 g = vec2(r, r * 1.7320508);
		vec2 p1 = mod(u, g) - g * 0.5;
		vec2 p2 = mod(u + g * 0.5, g) - g * 0.5;
		vec2 h = dot(p1, p1) < dot(p2, p2) ? p1 : p2;
		float an = mod(atan(h.y, h.x) + 0.5235988, 1.0471976) - 0.5235988;
		vec2 z = length(h) * vec2(cos(an), abs(sin(an)));
		float ed = r * 0.5 - z.x; // lado do hexagono
		float ray = z.y; // raio ate' o meio do lado
		float ray2 = abs(z.x * 0.5 - z.y * 0.8660254); // raio ate' o canto
		vec2 cn = vec2(r * 0.5, r * 0.288675);
		vec2 mid = vec2(r * 0.3333, 0.0);
		vec2 dv = cn - mid;
		float tt = clamp(dot(z - mid, dv) / dot(dv, dv), 0.0, 1.0);
		float bra = distance(z, mid + dv * tt);
		s = max(max(hem_(ed, 0.0009, a), hem_(ray2, 0.0009, a)), max(hem_(bra, 0.0009, a), hem_(ray, 0.0009, a) * step(z.x, r * 0.3333)));
	} else if (k == 5) { // kasuri: cruzes de fio tingido
		vec2 c = vec2(0.075, 0.075);
		float row = mod(floor(u.y / c.y), 2.0);
		vec2 q = abs((fract(u / c + vec2(row * 0.5, 0.0)) - 0.5) * c);
		s = max(step(q.x, 0.013) * hem_(q.y, 0.0032, a), step(q.y, 0.013) * hem_(q.x, 0.0032, a)) * (0.7 + 0.3 * sin(u.x * 2600.0));
	} else if (k == 6) { // yagasuri: penas de flecha
		float w = 0.042;
		float col = floor(u.x / w);
		float x = abs(fract(u.x / w) - 0.5) * 2.0;
		float y = fract((u.y + x * 0.022 * (mod(col, 2.0) * 2.0 - 1.0)) / 0.11 + mod(col, 2.0) * 0.5);
		s = smoothstep(0.0, a / 0.11, y) * smoothstep(0.5, 0.5 - a / 0.11, y) * smoothstep(0.03, 0.03 + a / w, x) * 0.9;
	} else if (k == 7) { // brasoes: circulo com tres folhas
		vec2 c = vec2(0.15, 0.15);
		float row = mod(floor(u.y / c.y), 2.0);
		vec2 q = (fract(u / c + vec2(row * 0.5, 0.0)) - 0.5) * c;
		float d = length(q);
		float an = atan(q.y, q.x);
		float leaf = 0.0135 * pow(abs(cos(1.5 * an)), 0.6) + 0.002;
		s = max(hem_(d - 0.0205, 0.0016, a), (1.0 - smoothstep(leaf - a, leaf + a, d)));
	}
	return s * smoothstep(0.016, 0.004, a);
}

#ifdef PANO
// Pano simulado: quanto cada ponto da gaiola saiu do lugar e girou. Textura vazia = roupa so' com os ossos.
uniform float pano_on = 0.0; // so' vale com a simulacao rodando: sem ela a imagem vem branca e empurraria a roupa 1 m
uniform sampler2D pano_off : hint_default_black, repeat_disable, filter_linear;
uniform sampler2D pano_rot : hint_default_black, repeat_disable, filter_linear;
uniform float pano_row = 0.0;
varying float v_press;
vec3 spin(vec4 q, vec3 v) { return v + 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v); }
#endif
#ifdef TRAPO
uniform vec4 nodes[20]; // os pontos do retalho, no mundo (trapos.gd)
uniform vec4 piece; // xy canto do tecido, zw meio tamanho em metros
uniform vec3 born; // de que ponto do molde ele saiu
#endif
void vertex() {
#ifdef TRAPO
	int ti = int(VERTEX.x + 0.5); int tj = int(VERTEX.y + 0.5);
	vec3 tx = nodes[tj * 4 + min(ti + 1, 3)].xyz - nodes[tj * 4 + max(ti - 1, 0)].xyz;
	vec3 ty = nodes[min(tj + 1, 4) * 4 + ti].xyz - nodes[max(tj - 1, 0) * 4 + ti].xyz;
	VERTEX = nodes[tj * 4 + ti].xyz;
	NORMAL = normalize(cross(ty, tx) + vec3(0.0, 1e-7, 0.0));
	TANGENT = normalize(tx - NORMAL * dot(tx, NORMAL));
	BINORMAL = cross(NORMAL, TANGENT);
	UV2 = born.xy + vec2(UV.x * piece.z, -UV.y * piece.w);
	COLOR.b = born.z + 0.5;
	UV = piece.xy + UV * piece.zw;
#endif
#ifdef PANO
	v_press = 0.0;
	if (pano_on > 0.5 && CUSTOM0.z > 0.001) {
		vec2 at = (vec2(CUSTOM0.x, CUSTOM0.y + pano_row * 20.0) + 0.5) / vec2(164.0, 40.0);
		vec4 o = textureLod(pano_off, at, 0.0);
		vec4 q = textureLod(pano_rot, at, 0.0);
		q = dot(q, q) > 0.01 ? normalize(q) : vec4(0.0, 0.0, 0.0, 1.0);
		q = normalize(mix(vec4(0.0, 0.0, 0.0, 1.0), q, CUSTOM0.z));
		VERTEX += o.xyz * CUSTOM0.z;
		NORMAL = spin(q, NORMAL);
		TANGENT = spin(q, TANGENT);
		BINORMAL = spin(q, BINORMAL);
		v_press = o.w * CUSTOM0.z;
	}
#endif
#if defined(TRAPO) && defined(RASGO)
	v_near = -1.0;
#endif
#ifndef TRAPO
	VERTEX += NORMAL * smoothstep(tuck, tuck + 0.08, UV2.y) * 0.035; // a calca tem a normal para dentro
	float arm = abs(UV2.x);
	VERTEX -= NORMAL * slim * smoothstep(0.135, 0.215, arm) * (1.0 - smoothstep(0.29, 0.40, arm)) * step(0.9, UV2.y);
	VERTEX.y -= smoothstep(neck, neck + 0.022, UV2.y) * 0.016;
#ifdef RASGO
	v_near = 1.0;
	for (int i = 0; i < cuts; i++) { v_near = min(v_near, distance(vec3(UV2, COLOR.b - 0.5), cut_p[i].xyz) - (cut_d[i].w + cut_p[i].w * 2.6 + 0.09)); }
	if (v_near < 0.0) { VERTEX += NORMAL * torn_lift(vec3(UV2, COLOR.b - 0.5)); }
#endif
#endif
	v_leaf = body_vertex((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz));
}

void fragment() {
	vec3 p = vec3(UV2, COLOR.b - 0.5);
#ifdef TRAPO
	// pedaco solto: a beira e' desfiada (COLOR.a = 1 na borda)
	float fr = texture(brush, UV * 9.0).r * 0.55 + texture(brush, UV * vec2(61.0, 23.0)).g * 0.45;
	if (COLOR.a > 0.50 + 0.50 * fr) { discard; }
#endif
	vec2 uv = UV * scale;
	vec3 m = texture(tex_m, uv).rgb;
	vec3 b = texture(brush, p.xy * 0.9 + p.zz * 0.6).rgb;
#ifdef LITE
	vec3 b2 = b.gbr;
#else
	vec3 b2 = texture(brush, p.xy * 4.3 + p.zz * 3.1).rgb;
#endif
	vec4 f = texture(dobra, UV * fold_s + p.zz * 0.35);
	float vao = (f.b - 0.5) * 2.0 * fold;
	float g = (COLOR.g - 0.5) * 2.0 + vao * 0.55;
	vec3 c = mix(color_a, color_b, smoothstep(0.35, 0.75, b.r * 0.6 + b2.g * 0.4));
	c = mix(c, vec3(dot(c, vec3(0.3, 0.6, 0.1))), 0.20); // tinta de planta desbota: nenhuma roupa mais viva que o lugar
	float r = m.g * rough;
	float mt = metal;
	float sp = spec;
	float fz = fuzz;
	if (lace > 0.5) {
		c = mix(color_b, color_a, step(0.05, m.r)) * mix(0.75, 1.15, m.r);
		fz *= step(0.05, m.r);
		sp = mix(0.6, 0.2, step(0.05, m.r));
	} else {
		c *= mix(0.72, 1.28, m.r);
	}
#ifdef PAT
	if (pat > 0) { c = mix(c, color_p * mix(0.72, 1.28, m.r), motif(UV, pat) * (0.62 + 0.30 * b2.b)); }
#endif
	if (stripe > 0.0) {
		float s = fract(UV.x * 34.0);
		c = mix(c, c * 0.62, stripe * smoothstep(0.10, 0.14, abs(s - 0.5)) * smoothstep(0.24, 0.20, abs(s - 0.5)));
	}
	// quina gasta clareia, vao junta poeira
	float edge = smoothstep(0.10, 0.75, g + (b2.r - 0.5) * 0.5);
	c = mix(c, mix(c * 1.9 + 0.02, vec3(0.42, 0.40, 0.37), metal), edge * wear);
	r = mix(r, r * 0.7, edge * wear * metal);
	c = mix(c, dirt, clamp(-g, 0.0, 1.0) * 0.30 + (1.0 - COLOR.r) * 0.12);
	c *= 1.0 + vao * 0.22;
	float d = smoothstep(hem + hem_h, hem, p.y + (b.g - 0.5) * 0.22) * (0.55 + 0.45 * b2.r);
	c = mix(c, dirt, d * 0.75);
	r = mix(r, 0.95, d * 0.6);
	mt *= 1.0 - d * 0.7;
	// poeira do lugar: sobe da bota, assenta na quina e na trama
	float po = dusty(p.y, b.g * 0.6 + b2.r * 0.4) * (0.55 + 0.45 * clamp(g + 0.5, 0.0, 1.0));
	c = mix(c, soil(), po);
	r = mix(r, 0.95, po);
	mt *= 1.0 - po;
	// chuva: a trama cheia de agua engole a luz (escurece e satura) e a pelicula por cima devolve o ceu nas dobras
	vec3 soak = vec3(0.0);
#ifndef SECO
	if (WETNESS > 0.01) {
		soak = soaking(brush, p, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y, v_leaf.y);
		float hard = max(metal, step(0.45, spec)); // laca e ferro nao bebem: a agua corre por cima
		vec3 deep = c * c * 1.2 + c * 0.15;
		c = mix(c, min(c, deep), soak.x * (1.0 - hard));
		c *= 1.0 - 0.18 * soak.y * (1.0 - hard);
		r = mix(r, mix(0.46, r * 0.55, hard), soak.x * 0.9);
		r = mix(r, 0.16, max(soak.y, soak.z) * mix(0.55, 1.0, hard));
		sp = mix(sp, 0.5, soak.x);
	}
#endif

	float wet = 0.0;
	float hole = 0.0;
#ifdef RASGO
	if (v_near < 0.0) {
		// a vista entra no pano: acha quanto se anda no molde para cada metro para dentro do corpo
		vec3 vx = dFdx(VERTEX); vec3 vy = dFdy(VERTEX);
		vec3 px = dFdx(p); vec3 py = dFdy(p);
		float ee = dot(vx, vx); float ff = dot(vx, vy); float gg = dot(vy, vy);
		float det = max(ee * gg - ff * ff, 1e-14);
		float nv = max(dot(NORMAL, VIEW), 0.42);
		vec3 s = -(VIEW - NORMAL * dot(NORMAL, VIEW)) / nv;
		float sx = dot(s, vx); float sy = dot(s, vy);
		vec3 dp = (px * (gg * sx - ff * sy) + py * (ee * sy - ff * sx)) / det;
#ifdef TRAPO
		dp = vec3(0.0);
#endif
		Torn t = torn(c, p, dp / max(1.0, length(dp) * 0.5), b, b2, m.r, clamp(sqrt(max(ee, gg)) * 0.7, 0.0003, 0.006));
		c = t.c;
		wet = t.wet;
		hole = t.hole;
		vec3 R1 = cross(vy, NORMAL); vec3 R2 = cross(NORMAL, vx); // relevo da beira e dos vincos
		float dt = dot(vx, R1);
		vec3 gr = sign(dt) * (dFdx(t.h) * R1 + dFdy(t.h) * R2);
		NORMAL = normalize(mix(normalize(max(abs(dt), 1e-9) * NORMAL - gr), NORMAL, hole));
	}
#endif
	if (splash > 0.0) { // manchas poucas e largas, no peito e nos bracos
		vec3 sm = texture(brush, p.xy * 0.9 + p.zz * 0.7 + 0.21, 1.5).rgb;
		float zone = smoothstep(0.75, 1.10, p.y) * smoothstep(-0.10, 0.10, p.z);
		float q = smoothstep(0.03, 0.13, sm.r * 0.6 + sm.b * 0.4 - 0.80 + splash * 0.42) * zone * 0.85 * (1.0 - hole);
		c = mix(c, vec3(0.105, 0.010, 0.010), q);
		wet = max(wet, q);
	}
	mt *= 1.0 - hole;
	r = mix(r, mix(0.62, 0.20, wet), hole);
	sp = mix(sp, 0.35, hole);
	fz *= 1.0 - hole;
	ALBEDO = c * mix(0.72, 1.0, COLOR.r);
	r = mix(r, 0.32, wet * 0.8);
	ROUGHNESS = clamp(r, 0.12, 1.0);
	METALLIC = mt * (1.0 - wet);
	SPECULAR = mix(sp, 0.5, wet);
#ifndef LITE
	NORMAL = pleat(NORMAL, TANGENT, BINORMAL, texture(tex_n, uv).rgb, bump * mix(1.15, 0.62, soak.x) * (1.0 - hole * 0.8), f.rg, fold * (1.0 - hole * 0.8));
#endif
	float ao = mix(0.30, 1.0, COLOR.r) * mix(1.0, m.b, 0.7) * mix(1.0, smoothstep(-0.9, 0.35, vao), 0.45); // dobra funda escurece, mas nunca vira mancha preta
	v_fz = fz * (1.0 - wet) * (1.0 - soak.x);
	vec3 amb = body_ambient(NORMAL, INV_VIEW_MATRIX, ao);
	// felpa: o contorno do pano pega a luz do ceu
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = amb * (ALBEDO + (ALBEDO * 0.7 + 0.010) * v_fz * rim * rim) * (1.0 - METALLIC);
#ifndef SECO
	if (soak.x > 0.01) {
#ifdef LITE
		EMISSION += real_hor.rgb * (0.05 + 0.30 * rim * rim * rim) * soak.x * ao;
#else
		vec3 fn = normalize(NORMAL + (TANGENT * (soak.y - 0.4 * soak.z) + BINORMAL * soak.z * 0.5) * 0.30);
		EMISSION += film(fn, VIEW, INV_VIEW_MATRIX, clamp(r * 0.75, 0.1, 0.6), soak.x * (1.5 + 2.6 * soak.y + 1.6 * soak.z), ao);
#endif
	}
#endif

#ifdef SHINE
	vec3 f0 = mix(vec3(0.08 * SPECULAR), ALBEDO, METALLIC);
	EMISSION += body_mirror(NORMAL, VIEW, INV_VIEW_MATRIX, ROUGHNESS, f0, ao);
#endif
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float a = ATTENUATION * v_leaf.x;
	float d = max(nl, 0.0) * (1.0 - METALLIC);
	d += through * clamp(-nl, 0.0, 1.0) * 0.8;
	DIFFUSE_LIGHT += d * a * LIGHT_COLOR / PI;
	float nv = max(dot(NORMAL, VIEW), 0.0);
	SPECULAR_LIGHT += glint(NORMAL, LIGHT, VIEW, ROUGHNESS, mix(vec3(0.08 * SPECULAR_AMOUNT), ALBEDO, METALLIC)) * a * LIGHT_COLOR / PI;
	// felpa do pano acesa pelo sol de tras
	SPECULAR_LIGHT += v_fz * ALBEDO * pow(1.0 - nv, 3.0) * smoothstep(-0.3, 0.5, nl) * a * LIGHT_COLOR * 0.9;
}

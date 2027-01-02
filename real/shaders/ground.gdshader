shader_type spatial;
render_mode ambient_light_disabled, fog_disabled;
// Clareira: chao unico, sem repeticao. O sol que passa entre as pedrinhas e o capim ja' vem calculado; a sombra dos lutadores e' ao vivo.
#include "res://real/shaders/luz.gdshaderinc"
#include "res://real/shaders/vento.gdshaderinc"
#ifndef LITE
#include "res://real/shaders/sonda.gdshaderinc"
#endif
uniform sampler2D c_tex : source_color, repeat_disable, filter_linear_mipmap_anisotropic; // cor, rugosidade
uniform sampler2D n_tex : repeat_disable, filter_linear_mipmap_anisotropic; // RG relevo, B sol, A oclusao
uniform sampler2D s_tex : repeat_disable, filter_linear_mipmap; // sombra das pontas do capim, que balanca; a da base ja' vem em n_tex
uniform sampler2D land : repeat_disable, filter_linear_mipmap;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D marks : repeat_disable, filter_linear;
uniform sampler2D copa : repeat_enable, filter_linear_mipmap;
uniform vec4 feet[4]; // xz no chao, cosseno e seno do giro
uniform vec4 down; // quanto cada pe' encosta
uniform vec4 hips[2];
varying vec3 wp;
varying vec3 wn;
varying vec4 v_air;
varying float v_field;
varying float g_sun;
varying vec2 v_copa;
varying vec2 v_short;
varying vec2 v_sway; // quanto a sombra do capim anda: o mesmo vento e o mesmo empurrao do capim que a faz

#ifdef SNOW
uniform float deep = 0.075;
// quanto a neve sobe ou desce: pe' e corpo afundam ate' o chao batido, o que saiu vira torrao na beira
float snow(vec2 t, vec2 p) {
	float loose = smoothstep(0.02, 0.45, t.g) * (1.0 - smoothstep(0.15, 0.6, t.r));
	return -deep * 0.92 * smoothstep(0.0, 1.0, t.r) + loose * deep * (0.10 + 0.14 * textureLod(brush, p * 0.22, 3.0).r);
}
// a malha tem 4,5 cm: a beira precisa ser mais larga que isso, senao vira caco
vec2 soft(vec2 u) {
	vec2 e = vec2(0.040 / 12.8, 0.040 / 4.0);
	vec2 s = textureLod(marks, u, 0.0).rg * 0.20;
	for (int i = 0; i < 4; i++) {
		vec2 d = vec2(float(i & 1) * 2.0 - 1.0, float(i >> 1) * 2.0 - 1.0);
		s += textureLod(marks, u + d * e, 0.0).rg * 0.11;
		s += textureLod(marks, u + (d.x * d.y > 0.0 ? vec2(d.x, 0.0) : vec2(0.0, d.y)) * e * 1.7, 0.0).rg * 0.09;
	}
	return s;
}
#endif
void vertex() {
#ifdef SNOW
	vec2 mv = (VERTEX.xz + vec2(6.4, 2.0)) / vec2(12.8, 4.0);
	vec2 mi = step(vec2(0.004), mv) * step(mv, vec2(0.996));
	VERTEX.y += snow(soft(mv) * mi.x * mi.y, VERTEX.xz);
#endif
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = NORMAL;
	v_copa = leaf_uv(wp);
	vec2 from = wp.xz + SUN.xz * 0.35;
	v_sway = breeze(brush, from, 1.75, 0.5, 0.6) + shove(from);
	v_short = (SUN.xz / SUN.y - vec2(-1.4521, -2.5152)) * 0.24 / vec2(16.0, 6.40625);
	v_air = haze(wp, CAMERA_POSITION_WORLD);
	v_field = textureLod(land, (wp.xz + vec2(24.0, 30.0)) / vec2(48.0, 36.0), 1.0).b;
}

void fragment() {
	vec2 u = (wp.xz + vec2(8.0, 3.203125)) / vec2(16.0, 6.40625);
#ifdef SNOW
	vec4 c4 = vec4(vec3(0.80, 0.825, 0.860) * mix(1.0, 0.42, HIGH * (1.0 - COVER)), 0.62) /* sol alto passaria do teto de brilho do video */;
#else
	vec4 c4 = texture(c_tex, u);
#endif
	vec4 n4 = texture(n_tex, u);
	vec2 mu = (wp.xz + vec2(6.4, 2.0)) / vec2(12.8, 4.0);
	vec2 inn = step(vec2(0.002), mu) * step(mu, vec2(0.998));
	float near = inn.x * inn.y;
	vec3 t = textureLod(marks, mu, 0.0).rgb * near;
	vec3 c = c4.rgb;
	float press = smoothstep(0.10, 0.65, t.r);
	vec2 sl = (n4.rg * 2.0 - 1.0) * 1.2;
	vec2 sw = v_sway / vec2(16.0, 6.40625);
	// sol mais alto: a sombra do capim encolhe para junto do pe' e a das pedrinhas some
	float sol = mix(n4.b, 1.0, HIGH * 0.55) * texture(s_tex, u - sw * 0.34 + v_short).r;
	float r = c4.a;
#ifdef WET
	// pocas: o que era a mascara de sol guarda onde a agua junta; pegada funda tambem enche
	float pool = clamp(n4.b + smoothstep(0.45, 0.9, t.r) * 0.55, 0.0, 1.0);
	float damp = smoothstep(0.02, 0.45, pool); // barro encharcado em volta
	pool = smoothstep(0.40, 0.85, pool);
	sol = 0.8;
	r = mix(0.55, 0.34, damp);
	c *= mix(0.80, 0.52, damp) * mix(1.0, 0.75, pool);
#endif
#ifdef SNOW
	if (t.r + t.g > 0.01) {
		vec2 e = vec2(0.030 / 12.8, 0.030 / 4.0);
		vec2 t0 = soft(mu);
		float h0 = snow(t0, wp.xz);
		vec2 g = vec2(snow(soft(mu + vec2(e.x, 0.0)), wp.xz + vec2(0.030, 0.0)), snow(soft(mu + vec2(0.0, e.y)), wp.xz + vec2(0.0, 0.030))) - h0;
		sl += clamp(g / 0.030 * -0.62, vec2(-0.7), vec2(0.7));
		sl += (texture(brush, wp.xz * 2.3).rg - texture(brush, wp.xz * 2.3 + vec2(0.012)).rg) * 0.5 * smoothstep(0.05, 0.4, t0.g);
		// dentro da pegada chega menos sol e a sombra e' azul
		sol *= mix(1.0, clamp(1.0 + dot(g, SUN.xz) * -10.0, 0.45, 1.0), smoothstep(0.02, 0.3, t0.r + t0.g));
	}
#elif !defined(LITE)
	if (t.r + t.g > 0.01) {
		vec2 e = vec2(0.012 / 12.8, 0.012 / 4.0);
		float dx = textureLod(marks, mu + vec2(e.x, 0.0), 0.0).r - t.r;
		float dz = textureLod(marks, mu + vec2(0.0, e.y), 0.0).r - t.r;
		sl = mix(sl, vec2(0.0), press * 0.8) + vec2(dx, dz) * 2.3;
		sol = mix(sol, clamp(1.0 + (dx * -0.47 + dz * -0.82) * 3.0, 0.15, 1.0), press * 0.8);
	}
#endif
#ifdef SNOW
	c *= mix(vec3(1.0), vec3(0.86, 0.91, 0.96), press);
#else
	c = mix(c, vec3(dot(c, vec3(0.34))) * vec3(1.12, 0.98, 0.84), press * 0.5);
	c *= 1.0 - 0.42 * clamp(t.g * 0.8 + press * 0.75, 0.0, 1.0);
#endif
	float bl = smoothstep(0.25, 0.75, t.b);
#ifdef SNOW
	c = mix(c, mix(vec3(0.34, 0.030, 0.022), vec3(0.13, 0.008, 0.006), bl), smoothstep(0.02, 0.6, t.b) * 0.94);
#else
	c = mix(c, vec3(0.040, 0.004, 0.003) + c * vec3(0.10, 0.02, 0.02), bl * 0.92);
#endif
	r = mix(r, 0.5, bl);
	vec3 n = normalize(wn + vec3(sl.x, 0.0, sl.y));
	// contato: a sola e o corpo tapam o ceu de perto
	float o = 1.0;
	float k = 1.0;
	float glow = 0.0; // o sol que bateu em volta e volta para ca'
	float soft_ao = 0.0;
#ifndef LITE
	if (gi_on > 0.5 && near > 0.5) {
		vec2 g0 = probe(wp, n, 0.0);
		vec2 g1 = probe(wp, n, 30.0);
		soft_ao = 1.0;
		o *= (1.0 - 0.95 * g0.x) * (1.0 - 0.95 * g1.x);
		glow = (g0.y - 0.35) * smoothstep(0.0, 0.1, inn.x * min(min(mu.x, 1.0 - mu.x), min(mu.y, 1.0 - mu.y)));
	}
#endif
	if (near > 0.5) {
		for (int i = 0; i < 2; i++) {
			vec2 b = wp.xz - hips[i].xy;
			float bb = dot(b, b);
			if (bb > 2.6) continue; // longe dos dois: nada a escurecer
			o *= 1.0 - mix(0.42, 0.12, soft_ao) * exp(-bb * mix(5.0, 3.0, clamp(hips[i].z, 0.0, 1.0)));
			for (int j = i * 2; j < i * 2 + 2; j++) {
				vec2 d = wp.xz - feet[j].xy;
				vec2 q = vec2(d.x * feet[j].z - d.y * feet[j].w, d.x * feet[j].w + d.y * feet[j].z) * vec2(1.9, 1.0) - vec2(0.0, 0.058); // o meio da sola fica a frente do tornozelo
				float dd = dot(q, q);
				o *= 1.0 - down[j] * (0.50 * exp(-dd * 30.0) + 0.45 * exp(-dd * 95.0));
				k *= 1.0 - down[j] * 0.92 * exp(-dd * dd * 4200.0);
			}
		}
	}
	float sky_in = 1.0;
#ifdef SNOW
	sky_in = mix(1.0, 0.62, smoothstep(0.1, 0.8, t.r));
	vec2 grao = floor(wp.xz * 210.0); // graos de gelo que faiscam so' contra o sol
	float gr = fract(sin(dot(grao, vec2(12.9898, 78.233))) * 43758.5453 + dot(CAMERA_POSITION_WORLD.xy, vec2(1.7, 2.3)));
	c *= 1.0 + 0.9 * step(0.9965, gr) * sol;
#endif
#ifdef WET
	vec3 vd = normalize(wp - CAMERA_POSITION_WORLD);
	vec2 rg = vec2(0.0);
	for (int i = 0; i < (pool > 0.004 ? 3 : 0); i++) { // so' onde ha' poca; cada ladrilho recebe uma gota de cada vez, em tempo proprio
		float sc = 3.1 + float(i) * 1.7;
		vec2 p = wp.xz * sc + float(i) * 7.3;
		vec2 id = floor(p);
		float h1 = fract(sin(dot(id, vec2(127.1, 311.7)) + float(i) * 5.1) * 43758.5453);
		float tt = real_wind * 1.25 + h1 * 9.0;
		vec2 at = 0.3 + 0.4 * fract(sin(vec2(h1, h1 + 0.37) * 431.7 + floor(tt) * vec2(12.9, 78.2)) * 4375.85);
		vec2 d = fract(p) - at;
		float l = length(d) + 0.001;
		float q = l - fract(tt) * 0.42;
		rg += d / l * sin(q * 70.0) * exp(-q * q * 260.0) * (1.0 - fract(tt)) * smoothstep(0.48, 0.30, l);
	}
	vec3 nw = normalize(mix(vec3(n.x * 0.9, 1.0, n.z * 0.9), vec3(rg.x * 0.16, 1.0, rg.y * 0.16), pool));
	vec3 rf = reflect(vd, nw);
	rf.y = abs(rf.y) * 0.34; // la' em cima e' copa fechada: a agua devolve tronco e folha, so' um pouco de ceu
	rf = normalize(rf);
	float tree = texture(brush, vec2((wp.x + rf.x / max(-rf.z, 0.2) * 16.0 + rg.x * 0.6) * 0.021, 0.37)).g; // troncos em pe' dentro da poca
	float fr = 1.0 - max(dot(-vd, nw), 0.0);
	fr = 0.03 + 0.97 * fr * fr * fr * fr * fr;
	vec3 shine = mirror(rf, 0.30 * (1.0 - pool), 0.4) * fr * mix(0.22 + 0.20 * damp, 1.0, pool) * o * mix(1.0, mix(0.62, 1.22, smoothstep(0.30, 0.70, tree)), pool);
	n = normalize(mix(n, vec3(0.0, 1.0, 0.0), pool * 0.9));
#endif
	float sun = sol * k * mix(1.0, v_field, smoothstep(-1.6, -3.0, wp.z)) * leaves_at(copa, v_copa);
	ALBEDO = c * (1.0 - v_air.a);
	EMISSION = c * bounce(n, 0.7) * n4.a * o * vec3(0.80, 0.86, 0.96) * sky_in * (1.0 - v_air.a) + c * SUN_C * max(glow, 0.0) * 0.10 * o * (1.0 - v_air.a) + v_air.rgb * v_air.a;
#ifdef WET
	EMISSION += shine * (1.0 - v_air.a);
#endif
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = r;
	SPECULAR = 0.25;
	g_sun = sun; // leva a sombra ja' calculada ate' a conta do sol
}

void light() {
#ifdef SNOW
	float nl = clamp((dot(NORMAL, LIGHT) + 0.12) / 1.12, 0.0, 1.0); // a luz entra um pouco na neve e amacia a sombra
#else
	float nl = max(dot(NORMAL, LIGHT), 0.0);
#endif
	float a = ATTENUATION * g_sun;
	DIFFUSE_LIGHT += nl * a * LIGHT_COLOR / PI;
#ifndef LITE
	vec3 h = normalize(LIGHT + VIEW);
	float p = mix(80.0, 8.0, ROUGHNESS);
	SPECULAR_LIGHT += pow(max(dot(NORMAL, h), 0.0), p) * (p + 8.0) / 25.0 * mix(0.16, 0.022, ROUGHNESS) * nl * a * LIGHT_COLOR;
#endif
}

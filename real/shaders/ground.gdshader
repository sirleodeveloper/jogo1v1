shader_type spatial;
render_mode ambient_light_disabled, fog_disabled;
// Clareira: chao unico, sem repeticao. O sol que passa entre as pedrinhas e o capim ja' vem calculado; a sombra dos lutadores e' ao vivo.
#include "res://real/shaders/luz.gdshaderinc"
#include "res://real/shaders/vento.gdshaderinc"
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

void vertex() {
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
	vec4 c4 = texture(c_tex, u);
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
#ifndef LITE
	if (t.r + t.g > 0.01) {
		vec2 e = vec2(0.012 / 12.8, 0.012 / 4.0);
		float dx = textureLod(marks, mu + vec2(e.x, 0.0), 0.0).r - t.r;
		float dz = textureLod(marks, mu + vec2(0.0, e.y), 0.0).r - t.r;
		sl = mix(sl, vec2(0.0), press * 0.8) + vec2(dx, dz) * 2.3;
		sol = mix(sol, clamp(1.0 + (dx * -0.47 + dz * -0.82) * 3.0, 0.15, 1.0), press * 0.8);
	}
#endif
	c = mix(c, vec3(dot(c, vec3(0.34))) * vec3(1.12, 0.98, 0.84), press * 0.5);
	c *= 1.0 - 0.42 * clamp(t.g * 0.8 + press * 0.75, 0.0, 1.0);
	float bl = smoothstep(0.25, 0.75, t.b);
	c = mix(c, vec3(0.040, 0.004, 0.003) + c * vec3(0.10, 0.02, 0.02), bl * 0.92);
	r = mix(r, 0.5, bl);
	vec3 n = normalize(wn + vec3(sl.x, 0.0, sl.y));
	// contato: a sola e o corpo tapam o ceu de perto
	float o = 1.0;
	float k = 1.0;
	if (near > 0.5) {
		for (int i = 0; i < 2; i++) {
			vec2 b = wp.xz - hips[i].xy;
			float bb = dot(b, b);
			if (bb > 2.6) continue; // longe dos dois: nada a escurecer
			o *= 1.0 - 0.42 * exp(-bb * mix(5.0, 3.0, clamp(hips[i].z, 0.0, 1.0)));
			for (int j = i * 2; j < i * 2 + 2; j++) {
				vec2 d = wp.xz - feet[j].xy;
				vec2 q = vec2(d.x * feet[j].z - d.y * feet[j].w, d.x * feet[j].w + d.y * feet[j].z) * vec2(1.9, 1.0);
				float dd = dot(q, q);
				o *= 1.0 - down[j] * (0.55 * exp(-dd * 34.0) + 0.35 * exp(-dd * 170.0));
				k *= 1.0 - down[j] * 0.85 * exp(-dd * dd * 9000.0);
			}
		}
	}
	float sun = sol * k * mix(1.0, v_field, smoothstep(-1.6, -3.0, wp.z)) * leaves_at(copa, v_copa);
	ALBEDO = c * (1.0 - v_air.a);
	EMISSION = c * bounce(n, 0.7) * n4.a * o * vec3(0.80, 0.86, 0.96) * (1.0 - v_air.a) + v_air.rgb * v_air.a;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = r;
	SPECULAR = 0.25;
	g_sun = sun; // leva a sombra ja' calculada ate' a conta do sol
}

void light() {
	float nl = max(dot(NORMAL, LIGHT), 0.0);
	float a = ATTENUATION * g_sun;
	DIFFUSE_LIGHT += nl * a * LIGHT_COLOR / PI;
#ifndef LITE
	vec3 h = normalize(LIGHT + VIEW);
	float p = mix(80.0, 8.0, ROUGHNESS);
	SPECULAR_LIGHT += pow(max(dot(NORMAL, h), 0.0), p) * (p + 8.0) / 25.0 * mix(0.16, 0.022, ROUGHNESS) * nl * a * LIGHT_COLOR;
#endif
}

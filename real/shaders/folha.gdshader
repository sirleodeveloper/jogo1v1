shader_type spatial;
#ifdef LIT
render_mode cull_disabled, fog_disabled, ambient_light_disabled, specular_disabled, world_vertex_coords;
#else
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled, world_vertex_coords;
#endif
// Folhas de verdade, uma a uma. Toda a conta e' por vertice: por ponto so' sai a cor pronta (e a sombra dos lutadores, em LIT).
// UV2: x = lado, y = altura 0..1. UV = pe' da folha no tufo. COLOR = rumo, tamanho, inclinacao, sorte.
#include "res://real/shaders/luz.gdshaderinc"
#include "res://real/shaders/vento.gdshaderinc"
uniform sampler2D land : repeat_disable, filter_linear_mipmap;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D marks : repeat_disable, filter_linear;
uniform sampler2D copa : repeat_enable, filter_linear;
uniform vec3 tone_a = vec3(0.120, 0.128, 0.046);
uniform vec3 tone_b = vec3(0.300, 0.225, 0.105);
uniform sampler2D cuts : repeat_disable, filter_linear, hint_default_white;
varying vec3 v_sun;
varying vec3 v_sky;

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float up = UV2.y; // world_vertex_coords muda VERTEX: o lugar na folha vem em UV2
	float tone = INSTANCE_CUSTOM.x;
	float own = INSTANCE_CUSTOM.y;
	float turn = INSTANCE_CUSTOM.z * 6.2832;
	float h = INSTANCE_CUSTOM.w;
	float cs = cos(turn);
	float sn = sin(turn);
	vec2 foot = vec2(UV.x * cs - UV.y * sn, UV.x * sn + UV.y * cs) * (0.085 + h * 0.22);
	vec3 root = vec3(at.x + foot.x, at.y, at.z + foot.y);
	float a = COLOR.r * 6.2832 + turn;
	float bh = h * mix(0.55, 1.15, COLOR.g);
	bool arena_ = root.z > -3.6; // so' aqui os lutadores pisam, cortam e empurram
	vec3 m = vec3(0.0);
	vec2 ct = vec2(1.0, 0.0);
	if (arena_) {
		m = textureLod(marks, (root.xz + vec2(6.4, 2.0)) / vec2(12.8, 4.0), 0.0).rgb;
		ct = textureLod(cuts, cut_uv(root.xz), 0.0).rg;
	}
	float low = clamp(m.r * 0.6 + m.g * 0.7 + ct.g * 0.85, 0.0, 1.0); // pisada
	bh *= 1.0 - 0.62 * low - 0.28 * smoothstep(0.55, 0.90, ct.g); // debaixo e na frente de um corpo fica quase no chao
	bh = min(bh, ct.r * 2.0 + step(0.99, ct.r));
	vec2 d = vec2(cos(a), sin(a)) * mix(0.16, 0.72, COLOR.b) * (1.0 + low * 1.1);
	vec2 mv = breeze(brush, at.xz, 1.75, own + COLOR.a * 0.35, up * 0.9) * open_air(at.y);
	d += mv * mix(0.8, 1.2, COLOR.a);
	if (arena_) d += shove(root.xz) * 1.25;
	vec3 w = root + vec3(0.0, bh * up, 0.0) + lean(d, up, bh);
	vec3 e = root + vec3(0.0, bh * (up + 0.08), 0.0) + lean(d, up + 0.08, bh);
	vec3 view = CAMERA_POSITION_WORLD - w;
	float dist = length(view);
	vec3 side = normalize(cross(e - w, view));
	// nunca mais fina que um ponto da tela: folha que some e volta e' o que faz o capim chiar
	float px = dist / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
	float wide = mix(0.0032, 0.0056, COLOR.a) * (1.0 - up * 0.55);
	float real = wide;
	wide = max(wide, px * 1.15);
	w += side * UV2.x * wide;
	VERTEX = w; // world_vertex_coords: sem inverter matriz por ponto
	vec4 gd = textureLod(land, (at.xz + vec2(24.0, 30.0)) / vec2(48.0, 36.0), 1.0);
	float top = smoothstep(0.02, 0.85, up);
	float sun = mix(0.20, 1.0, top) * mix(gd.b, 1.0, 0.25 * top) * leaves(copa, w) * cloud(brush, at.xz);
	// contra a luz a folha acende por dentro; as viradas de lado, menos. Inclinar muda o brilho: e' o que faz a onda aparecer
	sun *= mix(0.55, 1.15, abs(sin(a * 1.0 + 0.6))) * (0.82 + 0.95 * clamp(mv.x, -0.2, 0.55));
	float g = clamp(tone * 0.8 + COLOR.a * 0.45 - 0.1, 0.0, 1.0);
	vec3 c = mix(tone_a, tone_b, g);
	c = mix(c * 0.62, c * 1.28, top);
	c *= mix(vec3(1.0), vec3(0.42, 0.06, 0.05), smoothstep(0.12, 0.6, m.b) * step(0.25, COLOR.a));
	vec4 air = haze(w, CAMERA_POSITION_WORLD);
	v_sun = c * SUN_C * sun * 0.62 * (1.0 - air.a);
	v_sky = mix(c * (SKY_C * 0.85 + GLOW_C * 0.30 + EARTH_C * 0.3) * mix(0.30 * gd.a + 0.06, mix(0.62, 1.0, smoothstep(0.08, 0.35, h)), top), air.rgb, air.a);
#ifdef LIT
	NORMAL = vec3(0.0, 0.8, 0.6);
#endif
}

void fragment() {
#ifdef LIT
	ALBEDO = v_sun;
	EMISSION = v_sky;
	ROUGHNESS = 1.0;
#else
	ALBEDO = v_sun + v_sky;
#endif
}

#ifdef LIT
void light() { DIFFUSE_LIGHT += vec3(ATTENUATION); }
#endif

shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Terreno em volta, quase todo coberto pelo mato: luz pronta, duas leituras por ponto.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D land : repeat_disable, filter_linear_mipmap;
#ifdef PISO
uniform sampler2D b_c : source_color, repeat_enable, filter_linear_mipmap_anisotropic; // olhado quase de lado: sem isto a pedra vira um borrao
#else
uniform sampler2D b_c : source_color, repeat_enable, filter_linear_mipmap;
#endif
#ifdef PISO
uniform sampler2D n_tex : repeat_enable, filter_linear_mipmap_anisotropic;
#endif
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D copa : repeat_enable, filter_linear_mipmap;
uniform sampler2D carpet : source_color, repeat_disable, filter_linear_mipmap; // cor das plantas vistas de longe (tapete.py)
uniform vec3 tone_a = vec3(0.205, 0.148, 0.100);
uniform vec3 tone_b = vec3(0.56, 0.52, 0.43);
varying vec3 wp;
varying vec3 v_sun;
varying vec3 v_sky;
varying vec3 v_top;
varying vec4 v_air;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_sun = SUN_C * max(dot(NORMAL, SUN), 0.0) * cloud(brush, wp.xz) * mix(1.0, leaves(copa, wp), smoothstep(-7.0, -4.0, wp.z));
	v_sky = bounce(NORMAL, 0.6) * 0.95;
	v_top = SUN_C * 0.55 * cloud(brush, wp.xz) + (SKY_C * 0.95 + GLOW_C * 0.22) * 0.55;
	v_air = haze(wp, CAMERA_POSITION_WORLD);
}
void fragment() {
	vec4 g = texture(land, (wp.xz + vec2(24.0, 30.0)) / vec2(48.0, 36.0));
#ifndef SNOW
#ifdef PISO
	// o piso da luta continua ate' o fundo, espelhado na borda: calcada, areia, cinza e terra lavrada
	vec2 pu = (wp.xz + vec2(8.0, 3.203)) / vec2(16.0, 6.406);
	vec2 pm = mod(pu, 2.0) - 1.0;
	pu = 1.0 - abs(pm);
	vec3 c = texture(b_c, pu).rgb * (0.78 + 0.40 * g.g);
	vec4 pn = texture(n_tex, pu); // o mesmo relevo do piso da luta, virado junto com o espelho
	float lit = clamp(1.0 + dot((pn.rg * 2.0 - 1.0) * -sign(pm), SUN.xz) * 1.2 / max(SUN.y, 0.22), 0.0, 2.4) * mix(pn.b, 1.0, HIGH * 0.55);
	c *= mix(1.0, pn.a, 0.8);
#else
	vec3 cb = texture(b_c, wp.xz * 0.40).rgb;
	vec3 c = mix(tone_a, cb * tone_b, smoothstep(0.30, 0.70, g.r)) * (0.55 + 0.75 * g.g);
#endif
#else
	vec3 c = tone_a * (0.93 + 0.14 * g.g) * mix(1.0, 0.42, HIGH * (1.0 - COVER));
#endif
#ifdef PISO
	c *= v_sun * g.b * lit + v_sky * g.a;
#else
	c *= v_sun * g.b + v_sky * g.a;
#endif
#ifdef CARPET
	// de longe nao se ve o chao, so' as pontas: a mesma cor dos tufos, com grao de planta
	vec4 k = texture(carpet, (wp.xz + vec2(24.0, 30.0)) / vec2(48.0, 36.0));
	float n = texture(brush, wp.xz * vec2(0.55, 0.30)).g * 0.6 + texture(brush, wp.xz * vec2(1.9, 0.9)).r * 0.4;
	c = mix(c, k.rgb * v_top * (0.45 + 1.1 * n), k.a * smoothstep(-6.0, -13.0, wp.z) * 0.9);
#endif
	ALBEDO = mix(c, v_air.rgb, v_air.a);
}

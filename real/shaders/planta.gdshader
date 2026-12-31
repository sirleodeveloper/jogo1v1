shader_type spatial;
#ifdef LIT
render_mode cull_disabled, fog_disabled, ambient_light_disabled, specular_disabled;
#else
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
#endif
// Plantas ja' iluminadas por tracado de raios: uma foto so' com o sol, outra so' com o ceu, misturadas aqui.
// Longe: conta simples por ponto. NEAR: tambem abre caminho para os lutadores. LIT: recebe a sombra deles.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D tex : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D tex_l : repeat_disable, filter_linear_mipmap;
uniform sampler2D land : repeat_disable, filter_linear_mipmap;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D marks : repeat_disable, filter_linear;
uniform sampler2D copa : repeat_enable, filter_linear;
uniform vec3 push_a = vec3(0.0, 9.0, 0.0);
uniform vec3 push_b = vec3(0.0, 9.0, 0.0);
uniform vec2 trim[120]; // por tipo e altura: onde a planta comeca e termina de lado; sem isso o video gasta em pontos vazios
uniform float tops[24];
varying vec3 v_sun;
varying vec3 v_sky;
varying vec4 v_air;
varying float v_up;

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float kind = floor(INSTANCE_CUSTOM.x * 32.0 + 0.5);
	float ph = INSTANCE_CUSTOM.z * 6.283;
	float own = fract(INSTANCE_CUSTOM.z * 7.31);
	int ki = int(kind);
	float row = mix(INSTANCE_CUSTOM.w, 1.0, 1.0 - UV.y); // w = base que as plantas da frente sempre tapam (oculta.py)
	float rb = min(row * 4.0, 3.999);
	int ri = ki * 5 + int(rb);
	vec2 tr = mix(trim[ri], trim[ri + 1], fract(rb)) + vec2(-0.02, 0.02) * step(0.01, INSTANCE_CUSTOM.w);
	UV = vec2(mix(tr.x, tr.y, UV.x), 1.0 - row * tops[ki]);
	VERTEX.x = UV.x - 0.5;
	VERTEX.y = 1.0 - UV.y;
	float up = 1.0 - UV.y;
	float sx = VERTEX.x;
	bool tallk = kind < 7.5;
	bool shrub = kind > 19.5;
	UV = tallk ? vec2((UV.x + kind) * 0.125, UV.y * 0.5) : vec2((UV.x + mod(kind - 8.0, 8.0)) * 0.125, 0.5 + (UV.y + floor((kind - 8.0) * 0.125)) * 0.25);
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float size = length(MODEL_MATRIX[1].xyz);
	// a rajada chega da esquerda e corre pelo campo; cada planta responde do seu jeito
	float front = textureLod(brush, vec2(at.x * 0.026 - real_wind * 0.040, at.z * 0.050 + real_wind * 0.007), 2.0).r;
	float g = gale() * smoothstep(0.30, 0.72, front);
	float amp = shrub ? 0.045 : (tallk ? 0.30 : 0.20);
	float freq = (shrub ? 1.5 : (tallk ? 1.9 : 3.3)) * mix(0.78, 1.25, own);
	amp *= mix(0.65, 1.30, fract(own * 5.7));
	float t = real_wind * freq + ph;
	float lag = up * (shrub ? 0.6 : 1.5) + sx * 1.3; // a ponta atrasa, e cada haste do tufo tambem
	float bend = amp * (0.22 + 1.15 * g) * (1.0 + 0.45 * sin(t - lag) + 0.22 * sin(t * 1.73 + 2.0 - lag * 1.6));
	bend += amp * 0.30 * (0.35 + g) * sin(t * 1.21 + ph * 2.0 - lag); // volta contra o vento nos intervalos
	float h = up * up * size;
	float tip = up * up * up;
	float dir = (own - 0.5) * 0.9 + 0.4 * sin(real_wind * 0.17 + at.x * 0.2);
	w.x += bend * h * cos(dir);
	w.z += bend * h * sin(dir);
	w.y -= bend * bend * h * 0.55;
	w.x += sin(real_wind * (shrub ? 6.1 : 8.3) + ph + sx * 9.0 + up * 5.0) * tip * (0.006 + 0.016 * g) * size; // folhas finas tremem mais rapido
#ifdef NEAR
	float low = textureLod(marks, (at.xz + vec2(6.4, 2.0)) / vec2(12.8, 4.0), 0.0).g;
	w.y -= low * h * 0.7;
	w.z += low * h * 0.45;
	for (int i = 0; i < 2; i++) {
		vec3 p = i == 0 ? push_a : push_b;
		vec2 d = at.xz - p.xz;
		float k = smoothstep(0.95, 0.20, length(d)) * h * (shrub ? 0.4 : 1.0);
		w.xz += normalize(d + vec2(0.001)) * k * 0.55;
		w.y -= k * 0.42;
	}
#endif
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	v_up = up;
	// luz: o capim da frente cobre o sol da base; a rajada vira as folhas e muda o brilho
	vec4 gd = textureLod(land, (at.xz + vec2(24.0, 30.0)) / vec2(48.0, 36.0), 1.0);
	float top = smoothstep(0.05, 0.85, up * size / (tallk ? 1.1 : 0.55));
	float sun = mix(gd.b * 0.8, 1.0, top) * cloud(brush, at.xz) * mix(0.90, 1.12, g);
#ifndef LITE
	float near_z = smoothstep(-7.0, -4.0, at.z);
	sun *= mix(1.0, leaves(copa, w), near_z);
#endif
	float n1 = textureLod(brush, at.xz * 0.045, 2.0).g;
	float tn = clamp(INSTANCE_CUSTOM.y * 0.75 + smoothstep(0.35, 0.65, n1) * 0.45 - 0.10, 0.0, 1.0);
	vec3 tone = mix(vec3(0.70, 0.76, 0.60), vec3(1.10, 0.98, 0.82), tn) * mix(0.82, 1.14, fract(own * 13.3));
	v_sun = tone * SUN_C * sun * 1.25;
	v_sky = tone * (SKY_C * 0.95 + GLOW_C * 0.22) * mix(gd.a * 0.85, 1.0, top) * 1.25;
	v_air = haze(w, CAMERA_POSITION_WORLD);
#ifdef LIT
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 0.8, 0.6, 0.0)).xyz);
#endif
}

void fragment() {
	vec4 t = texture(tex, UV);
	// folhas finas somem nas versoes pequenas da textura: o corte acompanha para o tufo nao rarear nem piscar
	float lod = textureQueryLod(tex, UV).x;
	if (t.a < mix(0.46, 0.20, clamp(lod * 0.45, 0.0, 1.0))) discard;
	float s = texture(tex_l, UV).r;
	vec3 sk = t.rgb * (1.0 - s) * v_sky;
	vec3 su = t.rgb * s * v_sun;
#ifdef LIT
	ALBEDO = su * (1.0 - v_air.a);
	EMISSION = mix(sk, v_air.rgb, v_air.a);
	ROUGHNESS = 1.0;
#else
	ALBEDO = mix(sk + su, v_air.rgb, v_air.a);
#endif
}

#ifdef LIT
void light() { DIFFUSE_LIGHT += vec3(ATTENUATION); }
#endif

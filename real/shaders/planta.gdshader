shader_type spatial;
#ifdef LIT
render_mode cull_disabled, alpha_to_coverage, fog_disabled, ambient_light_disabled, specular_disabled, world_vertex_coords;
#else
render_mode unshaded, cull_disabled, alpha_to_coverage, fog_disabled, shadows_disabled, world_vertex_coords;
#endif
// Plantas ja' iluminadas por tracado de raios: uma foto so' com o sol, outra so' com o ceu, misturadas aqui.
// Longe: conta simples por ponto. NEAR: tambem abre caminho para os lutadores. LIT: recebe a sombra deles.
#include "res://real/shaders/luz.gdshaderinc"
#include "res://real/shaders/vento.gdshaderinc"
uniform sampler2D tex : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D tex_l : repeat_disable, filter_linear_mipmap;
uniform sampler2D land : repeat_disable, filter_linear_mipmap;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D marks : repeat_disable, filter_linear;
uniform sampler2D copa : repeat_enable, filter_linear;
uniform vec2 trim[120]; // por tipo e altura: onde a planta comeca e termina de lado; sem isso o video gasta em pontos vazios
uniform float tops[24];
uniform float shrub_sway = 0.28; // arbusto quase parado; canteiro de flor balanca mais
uniform vec3 tone_a = vec3(0.70, 0.76, 0.60);
uniform vec3 tone_b = vec3(1.10, 0.98, 0.82);
uniform sampler2D cuts : repeat_disable, filter_linear, hint_default_white; // altura em que a lamina ceifou (1 = inteiro)
varying vec3 v_sun;
varying vec3 v_sky;
varying vec4 v_air;
varying float v_up;
varying float v_high; // metros acima do chao

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float kind = floor(INSTANCE_CUSTOM.x * 32.0 + 0.5);
	float own = fract(INSTANCE_CUSTOM.z * 7.31);
	int ki = int(kind);
	float row = mix(INSTANCE_CUSTOM.w, 1.0, 1.0 - UV.y); // w = base que as plantas da frente sempre tapam (oculta.py)
#ifdef NEAR
	vec2 ct = textureLod(cuts, cut_uv(at.xz), 0.0).rg; // R = altura do corte, G = quanto foi pisado
	row = min(row, max(ct.r * 2.0 / (length(MODEL_MATRIX[1].xyz) * tops[ki]), INSTANCE_CUSTOM.w) + step(0.99, ct.r));
#endif
	float rb = min(row * 4.0, 3.999);
	int ri = ki * 5 + int(rb);
	vec2 tr = mix(trim[ri], trim[ri + 1], fract(rb)) + vec2(-0.02, 0.02) * step(0.01, INSTANCE_CUSTOM.w);
	UV = vec2(mix(tr.x, tr.y, UV.x), 1.0 - row * tops[ki]);
	VERTEX.x = UV.x - 0.5;
	VERTEX.y = 1.0 - UV.y;
	VERTEX.z = 0.0; // world_vertex_coords entrega o ponto ja' no mundo: aqui ele e' refeito do zero
	float up = 1.0 - UV.y;
	float sx = VERTEX.x;
	bool tallk = kind < 7.5;
	bool shrub = kind > 19.5;
	UV = tallk ? vec2((UV.x + kind) * 0.125, UV.y * 0.5) : vec2((UV.x + mod(kind - 8.0, 8.0)) * 0.125, 0.5 + (UV.y + floor((kind - 8.0) * 0.125)) * 0.25);
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float size = length(MODEL_MATRIX[1].xyz);
	// tufo com barriga: visto de lados diferentes, as hastes do meio passam na frente das pontas
	w += normalize(MODEL_MATRIX[2].xyz) * (0.25 - sx * sx) * 1.1 * length(MODEL_MATRIX[0].xyz) * up;
	// a ponta pesada atrasa: a haste ja' voltou e a pluma ainda vai
	float head = tallk ? up * up * 1.9 : up * 0.9;
	vec2 mv = breeze(brush, at.xz, tallk ? 1.20 : 1.75, own, head + sx * 0.5) * (shrub ? shrub_sway : 1.0) * open_air(at.y);
	vec2 d = mv;
	float g = clamp(0.28 + mv.x * 1.35, 0.0, 1.0);
#ifdef NEAR
	d += shove(at.xz + vec2(sx * 0.3, 0.0)) * (shrub ? 0.35 : 0.95);
	vec2 mk = textureLod(marks, (at.xz + vec2(6.4, 2.0)) / vec2(12.8, 4.0), 0.0).gb;
	// pisada, a planta deita cada uma para um lado e so' aos poucos se levanta
	float an = own * 6.2832;
	float lay = max(ct.g * (shrub ? 0.55 : 1.0), mk.x * 0.5);
	d = mix(d, d * 0.35 + vec2(cos(an), sin(an) * 0.6 + 0.15) * (1.05 + 0.75 * smoothstep(0.70, 0.95, ct.g)), lay);
#endif
	w += lean(d, up, size);
#ifdef NEAR
	w.y = mix(w.y, at.y + (w.y - at.y) * 0.22, smoothstep(0.55, 0.90, ct.g)); // cama do corpo
#endif
	VERTEX = w; // world_vertex_coords: sem inverter matriz por ponto
	v_up = up;
	v_high = up * size - 0.07;
	// luz: o capim da frente cobre o sol da base; a rajada vira as folhas e muda o brilho
	vec4 gd = textureLod(land, (at.xz + vec2(24.0, 30.0)) / vec2(48.0, 36.0), 1.0);
	float top = smoothstep(0.05, 0.85, up * size / (tallk ? 1.1 : 0.55));
	float sun = mix(gd.b * 0.8, 1.0, top) * cloud(brush, at.xz) * mix(0.74, 1.36, g * g * (3.0 - 2.0 * g));
#ifndef LITE
	float near_z = smoothstep(-7.0, -4.0, at.z);
	if (near_z > 0.0) sun *= mix(1.0, leaves(copa, w), near_z);
#endif
	float n1 = textureLod(brush, at.xz * 0.045, 2.0).g;
	float tn = clamp(INSTANCE_CUSTOM.y * 0.75 + smoothstep(0.35, 0.65, n1) * 0.45 - 0.10, 0.0, 1.0);
	vec3 tone = mix(tone_a, tone_b, tn) * mix(0.82, 1.14, fract(own * 13.3));
#ifdef NEAR
	tone *= mix(vec3(1.0), vec3(0.36, 0.055, 0.045), smoothstep(0.15, 0.7, mk.y) * smoothstep(0.02, 0.10, up * size) * step(0.3, fract(own * 5.7)));
#endif
	v_sun = tone * SUN_C * sun * 1.25;
	v_sky = tone * (SKY_C * 0.95 + GLOW_C * 0.22) * mix(gd.a * 0.85, 1.0, top) * 1.25;
	v_air = haze(w, CAMERA_POSITION_WORLD);
#ifdef LIT
	NORMAL = vec3(0.0, 0.8, 0.6);
#endif
}

void fragment() {
	vec4 t = texture(tex, UV);
#ifdef FROST
	// neve juntada no pe' e pousada nas pontas
	t.rgb = mix(t.rgb, vec3(0.80, 0.82, 0.85), clamp(smoothstep(0.36, 0.08, v_high + t.g * 0.16) + smoothstep(0.55, 0.95, fract(v_high * 7.0 + t.r * 3.0)) * 0.40, 0.0, 1.0));
#endif
	// folhas finas somem nas versoes pequenas da textura: o corte acompanha para o tufo nao rarear nem piscar
	float lod = textureQueryLod(tex, UV).x;
	// a borda vira meia cobertura: o MSAA desenha a folha sem degrau
	float cut = mix(0.46, 0.20, clamp(lod * 0.45, 0.0, 1.0));
	float cover = clamp((t.a - cut) / max(fwidth(t.a), 0.02) + 0.5, 0.0, 1.0);
	if (cover < 0.10) discard;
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
	ALPHA = cover;
	ALPHA_SCISSOR_THRESHOLD = 0.05;
	ALPHA_ANTIALIASING_EDGE = 0.5;
	ALPHA_TEXTURE_COORDINATE = vec2(0.0);
}

#ifdef LIT
void light() { DIFFUSE_LIGHT += vec3(ATTENUATION); }
#endif

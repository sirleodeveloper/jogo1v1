// A luz do lugar, igual para tudo. Os valores vem de clima.gd e mudam aos poucos com a hora e o tempo.
global uniform float real_wind;
global uniform vec4 real_sun_dir;
global uniform vec4 real_disc;
global uniform vec4 real_sun;
global uniform vec4 real_sky;
global uniform vec4 real_glow;
global uniform vec4 real_earth;
global uniform vec4 real_field;
global uniform vec4 real_air;
global uniform vec4 real_airsun;
global uniform vec4 real_hor;
global uniform vec4 real_zen;
global uniform vec4 real_env;
#define SUN real_sun_dir.xyz
#define HIGH real_sun_dir.w
#define DISC real_disc.xyz
#define SUN_C real_sun.rgb
#define SKY_C real_sky.rgb
#define GLOW_C real_glow.rgb
#define EARTH_C real_earth.rgb
#define FIELD_C real_field.rgb
#define AIR_C real_air.rgb
#define AIR_SUN real_airsun.rgb
#define COVER real_env.x
#define MIST real_env.z
#define WETNESS real_env.w

// luz indireta por direcao: o lado de baixo recebe a cor da terra, o de tras a do capim, o da camera o azul do ceu
vec3 bounce(vec3 n, float lit) {
	float up = n.y * 0.5 + 0.5;
	vec3 c = SKY_C * (0.30 + 0.70 * up) * (0.72 + 0.28 * n.z);
	float s = clamp(dot(n, SUN) * 0.5 + 0.5, 0.0, 1.0);
	c += GLOW_C * s * s * s * 0.55;
	c += EARTH_C * (1.0 - up) * (0.35 + 0.65 * lit);
	c += FIELD_C * clamp(0.35 - n.z * 0.65, 0.0, 1.0) * (1.0 - 0.6 * up);
	return c;
}

// o lugar visto num espelho: ceu, sol, mata, capim e terra. Feito a mao porque o reflexo de ceu do motor sai preto em alguns celulares.
vec3 mirror(vec3 r, float fosco, float lit) {
	float w = 0.06 + fosco * 0.75; // quanto mais fosco, mais as faixas se misturam
	vec3 sky = mix(real_hor.rgb, real_zen.rgb * 1.05, smoothstep(0.05, 0.85, r.y));
	float s = max(dot(r, DISC), 0.0);
	sky += AIR_SUN * 0.87 * (1.0 - COVER * 0.8) * (pow(s, mix(40.0, 3.0, fosco)) * mix(4.0, 0.9, fosco) + s * s * 0.45);
	vec3 low = mix(EARTH_C * (0.45 + 0.55 * lit), FIELD_C * 1.1, smoothstep(-0.45, 0.02, r.y));
	vec3 trees = mix(vec3(0.16, 0.16, 0.13), AIR_C, 0.35 + 0.4 * s);
	vec3 c = mix(low, trees, smoothstep(0.06 - w, 0.06 + w, r.y));
	return mix(c, sky, smoothstep(0.20 - w, 0.20 + w, r.y));
}

// ar entre a camera e as coisas: azulado longe do sol, claro e quente perto dele. rgb = cor, a = quanto
vec4 haze(vec3 w, vec3 cam) {
	vec3 d = w - cam;
	float l = length(d);
	float s = clamp(dot(d / l, DISC), 0.0, 1.0);
	float k = 1.0 - exp(-max(l - 7.0, 0.0) * 0.013 * MIST * mix(1.0, 1.35, smoothstep(1.5, 0.0, w.y)));
	return vec4(mix(AIR_C, AIR_SUN, pow(s, 7.0)), k);
}

// sombra das copas (fora da tela, 9 m acima): a imagem ja' vem com a penumbra dessa distancia. Tudo e' levado ao chao pelo rumo do sol.
vec2 leaf_uv(vec3 w) {
	vec2 g = w.xz - SUN.xz * (w.y / SUN.y);
	vec2 u = g / 13.0 + vec2(0.57, 0.60);
	return u + vec2(sin(real_wind * 0.55 + u.y * 11.0), cos(real_wind * 0.43 + u.x * 9.0)) * 0.0045 + vec2(sin(real_wind * 1.7 + u.x * 31.0), cos(real_wind * 1.3 + u.y * 27.0)) * 0.0011;
}
float leaves_lod(sampler2D t, vec2 u, float l) {
	vec3 c = textureLod(t, u, l).rgb;
	return mix(0.16, 1.0, smoothstep(0.10, 0.96, mix(c.r, c.g, 0.35))); // penumbra larga: o disco do sol visto pelas folhas
}
float leaves_at(sampler2D t, vec2 u) { return leaves_lod(t, u, 0.0); }
float leaves(sampler2D t, vec3 w) { return leaves_at(t, leaf_uv(w)); }
// nuvens que atravessam o campo, longe da luta
float cloud(sampler2D b, vec2 xz) {
	if (xz.y > -3.0 || COVER > 0.999) return 1.0; // perto da luta ou com o ceu fechado nao muda nada: nem le a imagem
	float n = textureLod(b, xz * 0.014 + vec2(real_wind * 0.005, real_wind * 0.0012), 3.0).r;
	return mix(1.0, mix(0.22, 1.0, smoothstep(0.40, 0.58, n) * (1.0 - COVER) + COVER), smoothstep(-3.0, -7.0, xz.y));
}
// rajadas: periodos fortes e calmos, nunca no mesmo compasso
float gale() { return 0.62 + 0.24 * sin(real_wind * 0.21) + 0.20 * sin(real_wind * 0.083 + 1.7); }

// A luz do lugar, igual para tudo: sol, ceu, e a cor que o chao e o capim devolvem (calculada uma vez, fixa).
global uniform float real_wind;
const vec3 SUN = vec3(-0.4728, 0.3256, -0.8188);      // rumo do sol
const vec3 SUN_C = vec3(1.0, 0.735, 0.485) * 4.6;      // o mesmo da DirectionalLight3D
const vec3 SKY_C = vec3(0.50, 0.59, 0.74) * 0.92;      // ceu aberto, do lado contrario ao sol
const vec3 GLOW_C = vec3(1.0, 0.80, 0.60) * 0.85;      // ceu claro em volta do sol
const vec3 EARTH_C = vec3(0.30, 0.215, 0.145) * 0.80;  // sol que bate na terra e volta
const vec3 FIELD_C = vec3(0.52, 0.41, 0.25) * 0.80;    // sol que atravessa o capim e volta
const vec3 AIR_C = vec3(0.56, 0.60, 0.66) * 0.62;
const vec3 AIR_SUN = vec3(1.0, 0.83, 0.66) * 1.15;

// luz indireta por direcao: o lado de baixo recebe a cor da terra, o de tras a do capim, o da camera o azul do ceu
vec3 bounce(vec3 n, float lit) {
	float up = n.y * 0.5 + 0.5;
	vec3 c = SKY_C * (0.30 + 0.70 * up) * (0.72 + 0.28 * n.z);
	float s = clamp(dot(n, vec3(-0.4970, 0.3479, -0.7952)) * 0.5 + 0.5, 0.0, 1.0);
	c += GLOW_C * s * s * s * 0.55;
	c += EARTH_C * (1.0 - up) * (0.35 + 0.65 * lit);
	c += FIELD_C * clamp(0.35 - n.z * 0.65, 0.0, 1.0) * (1.0 - 0.6 * up);
	return c;
}

// o lugar visto num espelho: ceu, sol, mata, capim e terra. Feito a mao porque o reflexo de ceu do motor sai preto em alguns celulares.
vec3 mirror(vec3 r, float fosco, float lit) {
	float w = 0.06 + fosco * 0.75; // quanto mais fosco, mais as faixas se misturam
	vec3 sky = mix(vec3(0.95, 0.98, 1.02), vec3(0.30, 0.45, 0.74), smoothstep(0.05, 0.85, r.y));
	float s = max(dot(r, vec3(-0.4931, 0.1650, -0.8541)), 0.0);
	sky += vec3(1.0, 0.80, 0.58) * (pow(s, mix(40.0, 3.0, fosco)) * mix(4.0, 0.9, fosco) + s * s * 0.45);
	vec3 low = mix(EARTH_C * (0.45 + 0.55 * lit), FIELD_C * 1.1, smoothstep(-0.45, 0.02, r.y));
	vec3 trees = mix(vec3(0.16, 0.16, 0.13), AIR_C, 0.35 + 0.4 * s);
	vec3 c = mix(low, trees, smoothstep(0.06 - w, 0.06 + w, r.y));
	return mix(c, sky, smoothstep(0.20 - w, 0.20 + w, r.y));
}

// ar entre a camera e as coisas: azulado longe do sol, claro e quente perto dele. rgb = cor, a = quanto
vec4 haze(vec3 w, vec3 cam) {
	vec3 d = w - cam;
	float l = length(d);
	float s = clamp(dot(d / l, vec3(-0.4931, 0.1650, -0.8541)), 0.0, 1.0);
	float k = 1.0 - exp(-max(l - 7.0, 0.0) * 0.013 * mix(1.0, 1.35, smoothstep(1.5, 0.0, w.y)));
	return vec4(mix(AIR_C, AIR_SUN, pow(s, 7.0)), k);
}

// sombra das copas (fora da tela, 9 m acima): a imagem ja' vem com a penumbra dessa distancia. Tudo e' levado ao chao pelo rumo do sol.
vec2 leaf_uv(vec3 w) {
	vec2 g = w.xz - SUN.xz * (w.y / SUN.y);
	vec2 u = g / 13.0 + vec2(0.57, 0.60);
	return u + vec2(sin(real_wind * 0.55 + u.y * 11.0), cos(real_wind * 0.43 + u.x * 9.0)) * 0.0045 + vec2(sin(real_wind * 1.7 + u.x * 31.0), cos(real_wind * 1.3 + u.y * 27.0)) * 0.0011;
}
float leaves_at(sampler2D t, vec2 u) {
	vec3 c = textureLod(t, u, 0.0).rgb;
	return mix(0.14, 1.0, smoothstep(0.18, 0.88, mix(c.r, c.g, 0.35)));
}
float leaves(sampler2D t, vec3 w) { return leaves_at(t, leaf_uv(w)); }
// nuvens que atravessam o campo, longe da luta
float cloud(sampler2D b, vec2 xz) {
	float n = textureLod(b, xz * 0.014 + vec2(real_wind * 0.005, real_wind * 0.0012), 3.0).r;
	return mix(1.0, mix(0.22, 1.0, smoothstep(0.40, 0.58, n)), smoothstep(-3.0, -7.0, xz.y));
}
// rajadas: periodos fortes e calmos, nunca no mesmo compasso
float gale() { return 0.62 + 0.24 * sin(real_wind * 0.21) + 0.20 * sin(real_wind * 0.083 + 1.7); }

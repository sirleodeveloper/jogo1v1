shader_type canvas_item;
render_mode unshaded;
// O quadro do menu com vento: a folhagem balanca, o capim ondula, as fitas das espadas tremulam e a nevoa anda no horizonte.
uniform sampler2D mask : filter_linear;
uniform float t;
uniform float gust = 0.5;
uniform vec4 cut = vec4(0.0, 0.0, 1.0, 1.0); // pedaco da foto que cabe na tela
uniform float soft = 0.0; // 0 = inicio, 1 = atras de outra tela: mais escuro e desfocado
uniform float side = 0.0; // sombra do lado esquerdo, para ler o texto

float n2(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(0.0, 1.0, 57.0, 58.0) + i.x + i.y * 57.0) * 43758.5453);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}

void fragment() {
	vec2 u = cut.xy + UV * cut.zw;
	vec3 m = texture(mask, u).rgb;
	float w = 0.35 + gust;
	vec2 s = vec2(0.0);
	float roll = n2(vec2(u.x * 5.0 + t * 0.55, u.y * 3.0));
	s.x += m.r * (sin(t * 1.15 + u.x * 9.0 + u.y * 5.0) * 0.0011 + sin(t * 2.9 + u.x * 70.0 + u.y * 41.0) * 0.00042 + (roll - 0.4) * 0.0026) * w;
	s.y += m.r * sin(t * 2.3 + u.x * 55.0) * 0.0005 * w;
	s.x += m.g * (sin(t * 1.7 + u.x * 26.0 - u.y * 9.0) * 0.00055 + (n2(vec2(u.x * 9.0 + t * 0.9, u.y * 7.0)) - 0.4) * 0.0020) * w;
	s.x += m.b * (sin(t * 3.1 + u.y * 46.0) * 0.0030 + sin(t * 1.3) * 0.0016) * w;
	s.y += m.b * sin(t * 2.2 + u.x * 90.0) * 0.0016 * w;
	u += s;
	vec3 c = textureLod(TEXTURE, u, soft * 3.2).rgb;
	// nevoa baixa, mais densa no horizonte
	float band = smoothstep(0.565, 0.622, u.y) * smoothstep(0.735, 0.632, u.y) * step(m.b, 0.9);
	float fog = n2(vec2(u.x * 4.0 - t * 0.035, u.y * 9.0)) * 0.6 + n2(vec2(u.x * 11.0 - t * 0.06, u.y * 21.0)) * 0.4;
	c = mix(c, vec3(0.37, 0.41, 0.45), band * smoothstep(0.35, 0.85, fog) * 0.16);
	float dark = smoothstep(0.62, 0.0, UV.x) * side * mix(0.65, 1.0, smoothstep(0.0, 0.7, UV.y));
	c = mix(c, vec3(0.028, 0.036, 0.046), max(dark, soft * 0.62));
	c += (fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5) - 0.5) * 0.008;
	COLOR = vec4(c, COLOR.a);
}

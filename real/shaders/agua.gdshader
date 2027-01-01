shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Lamina d'agua parada: reflete o ceu e a montanha por conta (o mesmo desenho do fundo) e os lutadores por uma camera espelhada.
#include "res://real/shaders/luz.gdshaderinc"
uniform sampler2D tex : source_color, repeat_disable, filter_linear_mipmap; // montanha
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
uniform sampler2D waves : repeat_enable, filter_linear_mipmap; // RG = inclinacao da onda
uniform sampler2D twin : source_color, repeat_disable, filter_linear, hint_default_transparent; // lutadores vistos por baixo
uniform sampler2D marks : repeat_disable, filter_linear;
uniform vec2 band;
uniform vec4 far; // meia largura, topo, base e profundidade do fundo
uniform float fog;
uniform float gain = 0.0; // 0 = sem reflexo dos lutadores
uniform float clock;
uniform vec4 rings[12]; // x, z, quando nasceu, forca
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 v = wp - CAMERA_POSITION_WORLD;
	float l = length(v);
	v /= l;
	float w = real_wind;
	vec2 g = (texture(waves, wp.xz * 0.16 + vec2(w * 0.011, w * 0.006)).rg - 0.5) * 0.075;
	g += (texture(waves, wp.xz * vec2(0.52, 0.47) + vec2(-w * 0.020, w * 0.017)).rg - 0.5) * 0.050;
	g += (texture(waves, wp.xz * 0.031 + vec2(w * 0.004, 0.0)).rg - 0.5) * 0.05;
	// lufada: faixas onde a agua encrespa
	g *= 0.45 + 0.9 * smoothstep(0.35, 0.75, texture(waves, wp.xz * vec2(0.006, 0.021) + vec2(w * 0.003, 0.0)).b);
	float foam = 0.0;
	if (abs(wp.x) < 8.5 && abs(wp.z) < 5.0) {
		for (int i = 0; i < 12; i++) {
			float a = clock - rings[i].z;
			if (rings[i].w <= 0.0 || a > 3.2) continue;
			vec2 d = wp.xz - rings[i].xy;
			float r = length(d) + 0.0001;
			float q = r - (0.05 + 0.62 * a);
			float wide = 0.07 + 0.10 * a;
			if (abs(q) > wide * 2.4) continue;
			float e = exp(-q * q / (wide * wide)) * exp(-a * 1.35) * rings[i].w;
			g += d / r * sin(q * (52.0 - 7.0 * a)) * e * 0.20;
			foam += e * exp(-a * 7.0);
		}
	}
	float still = 1.0 / (1.0 + l * 0.035); // longe as ondas se misturam numa so' media
	vec3 n = normalize(vec3(-g.x * still, 1.0, -g.y * still));
	vec3 r = reflect(v, n);
	r.y = max(abs(r.y), 0.004);
	float s = max(dot(r, DISC), 0.0);
	float s2 = s * s;
	float s8 = s2 * s2 * s2 * s2;
	float el = r.y;
	vec3 vfar = mix(AIR_C, AIR_SUN, s8 * 0.75);
	vec3 sky = mix(real_hor.rgb, real_zen.rgb, 1.0 - exp(-el * 5.0)) + AIR_SUN * (s8 * 0.30 + pow(s, 60.0) * 0.45) * (1.0 - COVER * 0.85);
	vec3 k = textureLod(clouds, vec2(atan(r.x, -r.z) * 0.3183 + w * 0.00028, 1.0 - r.y * 2.5), 1.5).rgb;
	sky = mix(sky, real_hor.rgb * 0.62 + SUN_C * (0.10 + 0.10 * s8) * smoothstep(0.25, 0.85, k.g), k.r * real_env.y * smoothstep(0.02, 0.10, el));
	sky = mix(sky, mix(real_hor.rgb, real_zen.rgb, 0.35) * (0.45 + 1.15 * k.b), COVER * 0.92);
	// a montanha de cabeca para baixo
	float t = (far.w - wp.z) / min(r.z, -0.05);
	vec2 p = wp.xy + r.xy * t;
	vec2 u = vec2(p.x / far.x * 0.5 + 0.5, (far.y - p.y) / (far.y - far.z));
	vec4 m = textureLod(tex, vec2(clamp(u.x, 0.002, 0.998), clamp((u.y - band.x) / (band.y - band.x), 0.002, 0.998)), 1.0);
	vec3 wood = 4.0 * mix(vec3(1.0), vec3(0.66, 0.70, 0.77), smoothstep(1.0, 0.55, s)) * (SUN_C * 0.10 + SKY_C * 0.75) / vec3(0.805, 0.745, 0.734);
	vec3 c = mix(sky, mix(m.rgb * wood, vfar, clamp((MIST - 1.0) * 0.28, 0.0, 0.4)), m.a);
	c = mix(c, vfar, clamp(exp(-max(0.457 - u.y, 0.0) * fog) * 0.80, 0.0, 1.0));
	c += SUN_C * pow(s, 900.0) * 2.2 * (1.0 - COVER);
	if (gain > 0.0 && wp.z > -13.55) {
		vec2 q = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + vec2(g.x * 0.40, g.y * -0.95) * 3.4 / l;
		vec4 b = textureLod(twin, q, 0.0);
		c = mix(c, b.rgb / max(b.a, 0.01) * gain, b.a);
	}
	float fr = 1.0 - max(dot(-v, n), 0.0);
	fr = 0.03 + 0.97 * fr * fr * fr * fr;
	vec3 deep = vec3(0.040, 0.054, 0.052) * (SKY_C + SUN_C * 0.14);
	vec2 mu = (wp.xz + vec2(6.4, 2.0)) / vec2(12.8, 4.0);
	if (mu.x > 0.0 && mu.x < 1.0 && mu.y > 0.0 && mu.y < 1.0) {
		float b = 0.0; // o sangue se espalha e some na agua
		for (int i = 0; i < 4; i++) b += textureLod(marks, mu + vec2(float(i & 1) - 0.5, float(i >> 1) - 0.5) * vec2(0.006, 0.02) + g * 0.05, 0.0).b * 0.25;
		deep = mix(deep, vec3(0.055, 0.006, 0.005) * (SKY_C + SUN_C * 0.14), b * 0.95);
		fr *= 1.0 - b * 0.60;
	}
	c = mix(deep, c, clamp(fr, 0.0, 1.0));
	c = mix(c, SKY_C * 0.8 + SUN_C * 0.06, clamp(foam * 0.20, 0.0, 0.35));
	// horizonte: a agua some na mesma nevoa que cobre o pe' da montanha
	float sv = max(dot(v, DISC), 0.0);
	float sv2 = sv * sv;
	float sv8 = sv2 * sv2 * sv2 * sv2;
	ALBEDO = mix(c, mix(AIR_C, AIR_SUN, sv8 * 0.75), 1.0 - exp(-max(l - 7.0, 0.0) * 0.022 * MIST));
}

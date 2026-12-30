shader_type spatial;
render_mode specular_disabled;
#include "toon.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.5, 0.4, 0.25);
uniform vec3 color_b : source_color = vec3(0.4, 0.42, 0.2);
uniform vec3 color_c : source_color = vec3(0.7, 0.45, 0.2);
uniform float path = 0.0; // 0 mata, 1 rua de pedra com terra, 2 lajes, 3 campo com trilha
uniform float scatter = 0.5;
uniform sampler2D ao_tex : filter_linear, repeat_disable, hint_default_white;
uniform vec4 ao_rect = vec4(-14.0, -13.0, 28.0, 16.2); // x, z, largura, fundo
uniform vec4 feet[6]; // sombra de contato dos lutadores: posição e raio
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 b = texture(brush, wp.xz * vec2(0.22, 0.30)).rgb;
	vec3 b2 = texture(brush, wp.xz * vec2(0.62, 0.90) + 0.4).rgb;
	vec3 b3 = texture(brush, wp.xz * 0.05).rgb;
	float edge = abs(wp.z + 0.1) + (b.r - 0.5) * 1.1 + (b3.b - 0.5) * 1.6;
	vec3 c;
	if (path < 0.5) {
		c = mix(color_a, color_b, smoothstep(1.1, 2.3, edge));
		c = mix(c, color_c, smoothstep(0.60, 0.68, b2.g * 0.5 + b.b * 0.6) * scatter);
	} else if (path < 1.5) {
		// pedras redondas assentadas na terra
		vec2 q = wp.xz * vec2(3.4, 4.2);
		vec2 id = floor(q);
		float d1 = 9.0;
		float d2 = 9.0;
		float who = 0.0;
		for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) {
			vec2 o = id + vec2(float(i), float(j));
			float h = fract(sin(dot(o, vec2(127.1, 311.7))) * 43758.5);
			vec2 e = o + 0.5 + (vec2(h, fract(h * 57.3)) - 0.5) * 0.62 - q;
			float d = dot(e, e);
			if (d < d1) { d2 = d1; d1 = d; who = h; } else if (d < d2) { d2 = d; }
		}
		float gap = sqrt(d2) - sqrt(d1);
		vec3 st = mix(color_b, color_b * vec3(1.28, 1.20, 1.10), who) * (0.86 + 0.24 * smoothstep(0.0, 0.5, gap));
		float mud = smoothstep(1.9, 2.8, abs(wp.z + 0.2) + (b.r - 0.5) * 1.4 + (b3.b - 0.5) * 2.4);
		c = mix(color_a * 0.62, st, smoothstep(0.06, 0.16, gap));
		c = mix(c, color_a, mud);
		c = mix(c, color_c, smoothstep(0.58, 0.68, b2.g * 0.5 + b.b * 0.6) * mud * scatter);
	} else if (path < 2.5) {
		// lajes grandes, gastas no meio
		vec2 q = wp.xz * vec2(1.05, 1.5) + (b2.rg - 0.5) * 0.035;
		float row = floor(q.y);
		q.x += fract(sin(row * 7.13) * 91.7);
		float r = fract(sin(dot(vec2(floor(q.x), row), vec2(12.9898, 78.233))) * 43758.5);
		vec2 f = min(fract(q), 1.0 - fract(q)) / vec2(1.05, 1.5);
		float gap = min(f.x, f.y);
		c = mix(color_a, color_b, r) * (0.90 + 0.2 * smoothstep(0.0, 0.12, gap));
		c = mix(color_c, c, smoothstep(0.008, 0.030, gap + (b.g - 0.5) * 0.02));
		c = mix(c, color_c * 1.25, smoothstep(0.62, 0.72, b.b * 0.6 + b3.g * 0.5) * scatter * 0.6);
	} else {
		float e2 = abs(wp.z - 0.1 + sin(wp.x * 0.22) * 0.5) + (b.r - 0.5) * 1.2 + (b3.b - 0.5) * 1.5;
		c = mix(color_a, color_b, smoothstep(0.7, 1.7, e2));
		c = mix(c, color_c, smoothstep(0.50, 0.66, b2.g * 0.5 + b.b * 0.5) * scatter * smoothstep(1.0, 2.0, e2));
	}
	c *= 1.0 + (b.r - 0.5) * 0.35 + (b2.g - 0.5) * 0.22;
	ALBEDO = c;
	ROUGHNESS = clamp(b.r, 0.05, 1.0);
	vec2 q = (wp.xz - ao_rect.xy) / ao_rect.zw;
	vec2 e = smoothstep(vec2(0.0), vec2(0.04), q) * smoothstep(vec2(0.0), vec2(0.04), 1.0 - q);
	float ao = mix(1.0, texture(ao_tex, q).r, e.x * e.y);
	float touch = 1.0;
	for (int i = 0; i < 6; i++) {
		if (feet[i].w > 0.0) {
			vec2 d = (wp.xz - feet[i].xz) / feet[i].w;
			touch *= 1.0 - 0.62 * exp(-dot(d, d) * 1.6) * clamp(1.0 - feet[i].y * 5.0, 0.0, 1.0);
		}
	}
	vec4 g = gi_read(vec3(wp.x, 0.0, wp.z), vec3(0.0, 1.0, 0.0));
	EMISSION = ALBEDO * (g.rgb + gi_floor) * ao * touch * mix(0.6, 1.0, g.a);
	ALBEDO *= mix(1.0, ao, 0.55) * mix(1.0, touch, 0.75);
}
#include "toon_light.gdshaderinc"

shader_type spatial;
render_mode specular_disabled;
#include "toon.gdshaderinc"
uniform vec3 color_a : source_color = vec3(0.5, 0.4, 0.25);
uniform vec3 color_b : source_color = vec3(0.4, 0.42, 0.2);
uniform vec3 color_c : source_color = vec3(0.7, 0.45, 0.2);
uniform float path = 0.0; // 0 terra, 1 asfalto com faixa, 2 tabuas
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
		c = mix(color_a, color_b, smoothstep(2.6, 2.75, abs(wp.z + 0.3) + (b2.r - 0.5) * 0.30));
		float ln = step(abs(wp.z + 1.5), 0.06) * step(0.35, fract(wp.x * 0.28)) + step(abs(wp.z - 1.95), 0.05);
		c = mix(c, color_c, ln * smoothstep(0.30, 0.42, b2.g + b.r * 0.2));
	} else {
		float pl = wp.x * 3.2;
		float id = floor(pl);
		float r = fract(sin(id * 12.9898) * 43758.5);
		c = mix(color_a, color_b, r * 0.8);
		vec3 g = texture(brush, vec2(wp.x * 1.4 + r, wp.z * 0.12 + r)).rgb;
		c *= 1.0 + (g.g - 0.5) * 0.5;
		float gap = min(fract(pl), 1.0 - fract(pl));
		c = mix(color_c, c, smoothstep(0.02, 0.05, gap));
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

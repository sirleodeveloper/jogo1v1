shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(0.3);
uniform vec3 color_b : source_color = vec3(0.6);
uniform float grain = 0.10;
uniform float lamps = 0.0; // luzes distantes de quem mora na rocha
uniform vec3 lamp_a : source_color = vec3(1.0, 0.68, 0.36);
uniform vec3 lamp_b : source_color = vec3(0.75, 0.85, 0.82);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec3 b = texture(brush, wp.xy * vec2(0.05, 0.09)).rgb;
	vec3 b2 = texture(brush, wp.xy * 0.21).rgb;
	vec3 c = mix(color_b, color_a, smoothstep(0.0, 1.0, UV.y + (b.r - 0.5) * 0.35));
	c *= 1.0 + (b.r - 0.5) * grain * 2.0 + (b2.g - 0.5) * grain;
	if (lamps > 0.0) {
		vec2 g = wp.xy / vec2(1.7, 1.15) + wp.z * 0.37;
		vec2 id = floor(g);
		// agrupadas em vilas, com trechos vazios
		float town = smoothstep(0.15, 0.75, sin(wp.x * 0.11 + wp.z) + 0.5 * sin(wp.x * 0.31 + 1.7 + wp.z)) * smoothstep(0.85, 0.35, UV.y);
		if (h(id) < lamps * town && UV.y < 0.92 && UV.y > 0.12) {
			vec2 o = (vec2(h(id + 3.1), h(id + 7.7)) - 0.5) * 0.5;
			vec2 d = (fract(g) - 0.5 - o) * vec2(1.7, 1.15);
			float r = length(d);
			vec3 lc = mix(lamp_a, lamp_b, step(0.84, h(id + 1.3))) * (0.5 + 0.6 * h(id + 9.0));
			c += lc * (exp(-r * 4.0) * 0.16 + smoothstep(0.13, 0.09, max(abs(d.x) * 0.7, abs(d.y))) * 0.55);
		}
	}
	ALBEDO = c;
}

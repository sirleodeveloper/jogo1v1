shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// planos distantes: serras com neve, colinas, linha de árvores, silhuetas de pedra
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 color_a : source_color = vec3(0.3); // alto
uniform vec3 color_b : source_color = vec3(0.6); // base, já misturada à névoa
uniform float grain = 0.10;
uniform float snow = 0.0; // altura (0..1) onde a neve começa; 0 = sem neve
uniform vec3 snow_c : source_color = vec3(0.9, 0.9, 0.95);
uniform float lamps = 0.0; // janelas acesas ao longe
uniform vec3 lamp_c : source_color = vec3(1.0, 0.68, 0.36);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec3 b = texture(brush, wp.xy * vec2(0.05, 0.09)).rgb;
	vec3 b2 = texture(brush, wp.xy * 0.21).rgb;
	vec3 c = mix(color_b, color_a, smoothstep(0.0, 1.0, UV.y + (b.r - 0.5) * 0.35));
	if (snow > 0.0) {
		// encostas: um lado pega a luz, o outro fica na sombra
		vec2 w = wp.xy + vec2(b.b - 0.5, b2.b - 0.5) * 0.5;
		float ridge = texture(brush, vec2(w.x * 0.028 + w.y * 0.040, w.y * 0.022)).b * 0.55 + texture(brush, vec2(w.x * 0.060 - w.y * 0.045, w.y * 0.05)).r * 0.45;
		float lit = smoothstep(0.42, 0.58, ridge);
		c *= 0.86 + 0.26 * lit;
		float line = snow + (b2.r - 0.5) * 0.16 - (ridge - 0.5) * 0.55;
		c = mix(c, mix(snow_c * 0.66, snow_c, lit), smoothstep(line, line + 0.05, UV.y) * 0.9);
	}
	c *= 1.0 + (b.r - 0.5) * grain * 2.0 + (b2.g - 0.5) * grain;
	if (lamps > 0.0) {
		vec2 g = wp.xy / vec2(1.3, 1.0) + wp.z * 0.37;
		vec2 id = floor(g);
		if (h(id) < lamps && UV.y < 0.9) {
			vec2 d = (fract(g) - 0.5) * vec2(1.3, 1.0);
			c += lamp_c * (0.5 + 0.5 * h(id + 9.0)) * (exp(-length(d) * 5.0) * 0.10 + smoothstep(0.10, 0.07, max(abs(d.x) * 1.3, abs(d.y) * 0.8)) * 0.6);
		}
	}
	ALBEDO = c;
}

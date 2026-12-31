shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
// Portal e arvores vermelhas: recorte justo da foto, para nao pintar pixel vazio. O arquivo guarda luz / 4.
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec4 crop = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 tree = vec2(2.0, 3.0); // faixa de x com arvore; portal e pedra ficam parados
uniform float stiff = 1.0; // galho pesado de neve quase nao mexe
uniform float root = 0.80; // onde o tronco nasce
#include "res://real/shaders/luz.gdshaderinc"
varying vec3 grade;
void vertex() { grade = (SUN_C * 0.13 + SKY_C * 0.60) / vec3(0.874, 0.765, 0.699); }
void fragment() {
	vec2 uv = crop.xy + UV * (crop.zw - crop.xy);
	// tronco quase parado, galhos devagar, folhas depressa; cada galho no seu tempo
	float up = clamp((root - UV.y) / root, 0.0, 1.0) * stiff * step(tree.x, UV.x) * step(UV.x, tree.y);
	float w = real_wind;
	float g = 0.6 + 0.4 * sin(w * 0.23 + UV.x * 2.0);
	uv.x -= (sin(w * 0.62 + UV.y * 1.2) * 0.6 + 0.5) * up * up * 0.0042 * g;
	uv += vec2(sin(w * 1.25 + UV.x * 13.0 + UV.y * 9.0), sin(w * 1.05 + UV.x * 17.0 - UV.y * 6.0)) * 0.0011 * up * g;
	uv += vec2(sin(w * 3.9 + UV.y * 71.0 + UV.x * 43.0), sin(w * 4.7 + UV.x * 83.0 - UV.y * 37.0)) * 0.00042 * up * g;
	vec4 t = texture(tex, uv);
	ALBEDO = t.rgb * 4.0 * grade;
#ifndef FULL
	ALPHA = t.a;
#endif
}

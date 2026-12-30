shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, specular_disabled;
// Susuki: rajadas que correm pelo campo, contraluz que acende so' as plumas, base escura e manchas de nuvem.
#include "res://real/shaders/sun.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D marks : repeat_disable, filter_linear;
uniform float gust = 1.0;
uniform vec3 push_a = vec3(0.0);
uniform vec3 push_b = vec3(0.0);
varying float up;
varying vec3 tone;
varying float sunny;
varying float shorty;

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	shorty = INSTANCE_CUSTOM.z;
	up = 1.0 - UV.y;
	UV.y = mix(UV.y, 0.52 + UV.y * 0.48, INSTANCE_CUSTOM.z);
	UV.x = (UV.x + floor(INSTANCE_CUSTOM.x * 3.99)) * 0.25;
	// frentes de vento que se veem chegar da esquerda
	float front = textureLod(brush, vec2(at.x * 0.030 - real_wind * 0.055, at.z * 0.055 + real_wind * 0.006), 2.0).r;
	float wave = smoothstep(0.38, 0.66, front);
	float bend = (0.07 + 0.46 * wave) * gust + (0.02 + 0.05 * wave) * sin(real_wind * 3.6 + at.x * 5.0 + at.z * 3.0);
	float tall = length(MODEL_MATRIX[1].xyz);
	float h = up * up * tall;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w.x += bend * h * 1.05;
	w.y -= bend * bend * h * 0.60;
#ifndef LITE
	// o que foi pisado fica deitado
	float low = textureLod(marks, (at.xz + vec2(6.4, 2.0)) / vec2(12.8, 4.0), 0.0).g * INSTANCE_CUSTOM.z;
	w.y -= low * h * 0.75;
	w.z += low * h * 0.5;
#endif
	for (int i = 0; i < 2; i++) {
		vec3 p = i == 0 ? push_a : push_b;
		vec2 d = at.xz - p.xz;
		float k = smoothstep(0.75, 0.15, length(d)) * h;
		w.xz += normalize(d + vec2(0.001)) * k * 0.45;
		w.y -= k * 0.5;
	}
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 0.9, 0.45, 0.0)).xyz);
	sunny = cloud(brush, at.xz) * mix(0.82, 1.22, wave);
	float patchy = textureLod(brush, at.xz * 0.07, 2.0).g;
	tone = mix(vec3(0.44, 0.33, 0.20), vec3(0.86, 0.68, 0.45), clamp(INSTANCE_CUSTOM.y * 0.45 + smoothstep(0.35, 0.65, patchy) * 0.65, 0.0, 1.0));
}

void fragment() {
	vec4 t = texture(tex, UV);
	float lod = textureQueryLod(tex, UV).x;
	float a = clamp((t.a - 0.5) / max(fwidth(t.a), 0.0001) + 0.5 + lod * 0.06, 0.0, 1.0);
	a *= step(fract(sin(floor(UV.x * 260.0)) * 43.7) * 0.10, up);
	if (a < 0.5) discard;
	ALBEDO = t.rgb * tone * mix(mix(0.22, 0.55, shorty), mix(1.0, 1.55, shorty), smoothstep(0.0, 0.62, up));
	ROUGHNESS = 1.0;
	AO = smoothstep(mix(-0.05, -0.6, shorty), 0.95, up) * mix(0.70, 1.0, sunny);
}

void light() {
	float through = pow(clamp(dot(-LIGHT, VIEW), 0.0, 1.0), 4.0);
	float s = smoothstep(mix(0.30, -0.1, shorty), 0.95, up);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * sunny * (0.10 + 1.15 * through) * s * s / PI;
}

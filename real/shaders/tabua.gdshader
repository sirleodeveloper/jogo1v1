shader_type spatial;
render_mode ambient_light_disabled, fog_disabled;
// Tabua velha: veio lavado de chuva, quina gasta, vao escuro. Recebe a sombra, o sangue e o peso dos lutadores.
#include "res://real/shaders/luz.gdshaderinc"
#include "res://real/shaders/onda.gdshaderinc"
uniform sampler2D tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_n : repeat_enable, filter_linear_mipmap_anisotropic; // RG inclinacao, B fresta
uniform sampler2D marks : repeat_disable, filter_linear;
uniform vec4 feet[4];
uniform vec4 down;
uniform vec4 hips[2];
varying vec3 wp;
varying vec3 v_tint;
varying float v_top;
varying vec4 v_air;
void vertex() {
	float c = UV2.x;
	VERTEX.y += bridge(c) * 0.010 * smoothstep(-0.2, 1.4, abs(VERTEX.z) + 0.3) + bridge(c + 0.7) * 0.012 * smoothstep(5.0, 8.0, abs(c)); // no meio, onde se pisa, quase nada
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_tint = mix(vec3(0.60, 0.56, 0.52), vec3(1.02, 0.98, 0.92), COLOR.r) * mix(vec3(1.0), vec3(1.05, 0.98, 0.88), COLOR.g);
	v_top = UV2.y;
	v_air = haze(wp, CAMERA_POSITION_WORLD);
}
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	c = mix(c, vec3(dot(c, vec3(0.3, 0.55, 0.15))), 0.72) * v_tint;
	vec3 q = texture(tex_n, UV).rgb;
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec2 mu = (wp.xz + vec2(6.4, 2.0)) / vec2(12.8, 4.0);
	vec2 inn = step(vec2(0.002), mu) * step(mu, vec2(0.998));
	float near = inn.x * inn.y * step(0.9, v_top);
	vec3 t = textureLod(marks, mu + (q.rg - 0.5) * 0.004, 0.0).rgb * near;
	float bl = smoothstep(0.25, 0.75, t.b);
	c *= 1.0 - 0.10 * t.g;
	c = mix(c, vec3(0.045, 0.005, 0.004) + c * vec3(0.12, 0.03, 0.02), bl * 0.92);
	n = normalize(n + vec3((q.r - 0.5) * 0.9, 0.0, (q.g - 0.5) * 0.9));
	float ao = mix(0.30, 1.0, q.b) * v_top;
	float o = 1.0;
	if (near > 0.5) {
		for (int i = 0; i < 2; i++) {
			vec2 b = wp.xz - hips[i].xy;
			float bb = dot(b, b);
			if (bb > 2.6) continue;
			o *= 1.0 - 0.42 * exp(-bb * mix(5.0, 3.0, clamp(hips[i].z, 0.0, 1.0)));
			for (int j = i * 2; j < i * 2 + 2; j++) {
				vec2 d = wp.xz - feet[j].xy;
				vec2 f = vec2(d.x * feet[j].z - d.y * feet[j].w, d.x * feet[j].w + d.y * feet[j].z) * vec2(1.9, 1.0) - vec2(0.0, 0.058);
				float dd = dot(f, f);
				o *= 1.0 - down[j] * (0.50 * exp(-dd * 30.0) + 0.45 * exp(-dd * 95.0));
			}
		}
	}
	ALBEDO = c * (1.0 - v_air.a);
	EMISSION = c * bounce(n, 0.6) * ao * o * (1.0 - v_air.a) + v_air.rgb * v_air.a;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = mix(0.80, 0.45, bl);
	AO = mix(0.55, 1.0, q.b);
}
void light() {
	float nl = max(dot(NORMAL, LIGHT), 0.0) * ATTENUATION;
	DIFFUSE_LIGHT += nl * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW);
	SPECULAR_LIGHT += pow(max(dot(NORMAL, h), 0.0), 18.0) * 0.045 * nl * LIGHT_COLOR;
}

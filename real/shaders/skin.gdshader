shader_type spatial;
render_mode ambient_light_disabled, fog_disabled;
// Pele pintada a mao (tools/real/pessoas.py): sem poro nem foto. A pintura traz os planos e o vinco; aqui ficam a luz, a chuva e as feridas.
uniform sampler2D brush : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic; // alfa = couro cabeludo
uniform vec3 scalp_c : source_color = vec3(0.02);
uniform float scalp = 0.0;
uniform vec3 skin_a : source_color = vec3(0.5); // cor com que a pessoa foi pintada
uniform vec3 skin_b : source_color = vec3(0.5); // cor escolhida
#include "res://shaders/wounds.gdshaderinc"
#include "res://real/shaders/corpo.gdshaderinc"

void vertex() {
	for (int i = 0; i < cuts; i++) { // a pele afunda junto com a ferida, senao fura o pano que desceu
		vec3 d = vec3(UV2, COLOR.b - 0.5) - cut_p[i].xyz;
		d -= cut_d[i].xyz * clamp(dot(d, cut_d[i].xyz), -cut_d[i].w, cut_d[i].w);
		VERTEX -= NORMAL * min(0.030, max(cut_d[i].w - 0.03, 0.0) * 0.34) * exp(-dot(d, d) / 0.0030);
	}
	v_leaf = body_vertex((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz));
}

void fragment() {
	vec3 p = vec3(UV2, COLOR.b - 0.5);
	vec4 t = texture(tex, UV);
	float la = dot(skin_a, vec3(0.3, 0.6, 0.1));
	float k = smoothstep(0.10, 0.60, dot(t.rgb, vec3(0.3, 0.6, 0.1)) / la) * (1.0 - COLOR.g); k = max(k, t.a); // sobrancelha, contorno e olho ficam como sao
	// pele escura e' pintada com muito mais contraste que a clara: ao clarear, o contraste cai junto, senao os brilhos estouram
	float lift = min(1.0, pow(la / max(dot(skin_b, vec3(0.3, 0.6, 0.1)), 0.01), 0.27));
	vec3 rel = max(t.rgb / skin_a, vec3(0.001));
	rel = mix(rel, vec3(dot(rel, vec3(0.3, 0.6, 0.1))), 1.0 - lift); // o tom vem da cor escolhida, nao do brilho azulado da pintura escura
	rel = pow(rel, vec3(lift));
	rel = min(rel, vec3(1.0) + (rel - 1.0) * lift) * mix(0.86, 1.0, lift);
	t.rgb = mix(t.rgb, skin_b * rel, k);
	vec3 c = mix(t.rgb, scalp_c * 0.55, t.a * scalp);
	c = mix(c, COLOR.a > 0.25 ? vec3(0.50, 0.44, 0.35) : vec3(0.20, 0.055, 0.045), step(COLOR.a, 0.75)); // dentes e o interior da boca (tools/real/rostos.py)
	vec3 b = texture(brush, p.xy * 1.7 + p.zz).rgb;
	vec3 b2 = texture(brush, p.xy * 6.3 + p.zz * 3.0).rgb;
	float eye = COLOR.g;
	vec3 w = mix(wounds(c, p, b, b2), c, eye);
	float wet = clamp(length(w - c) * 6.0, 0.0, 1.0);
	ALBEDO = w * mix(0.62, 1.0, COLOR.r);
	ROUGHNESS = mix(mix(0.62, 0.28, wet), 0.16, eye);
	ROUGHNESS = min(ROUGHNESS, mix(0.34, 1.0, COLOR.a));
	SPECULAR = 0.36;
	EMISSION = ALBEDO * body_ambient(NORMAL, INV_VIEW_MATRIX, COLOR.r);
#ifndef SECO
	if (WETNESS > 0.01) { // rosto molhado: brilho largo, fios de agua e gotas
		vec3 soak = soaking(brush, p * 1.6, 0.4, 1.0);
		ROUGHNESS = mix(ROUGHNESS, 0.30, soak.x * 0.8);
		ROUGHNESS = mix(ROUGHNESS, 0.14, max(soak.y, soak.z) * 0.8);
		ALBEDO *= 1.0 - 0.12 * soak.x;
		EMISSION += film(NORMAL, VIEW, INV_VIEW_MATRIX, ROUGHNESS, soak.x * (0.9 + 1.8 * soak.y + 1.4 * soak.z), COLOR.r);
	}
#endif

}

void light() {
	float nl = dot(NORMAL, LIGHT);
	vec3 wrap = vec3(0.42, 0.16, 0.10);
	vec3 d = clamp((vec3(nl) + wrap) / ((1.0 + wrap) * (1.0 + wrap)), 0.0, 1.0);
	float a = ATTENUATION * v_leaf.x;
	DIFFUSE_LIGHT += d * LIGHT_COLOR * mix(vec3(a), vec3(sqrt(a), a, a), 0.5) / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float nh = max(dot(NORMAL, h), 0.0);
	float k = ROUGHNESS;
	float e = 2.0 / (k * k * k * k) - 2.0;
	float f = 0.028 + 0.972 * pow(1.0 - max(dot(LIGHT, h), 0.0), 5.0);
	SPECULAR_LIGHT += (pow(nh, e) * (e + 8.0) / 25.0 * 0.75 + pow(nh, e * 3.5) * (e * 3.5 + 8.0) / 25.0 * 0.25) * f * max(nl, 0.0) * a * LIGHT_COLOR;
}

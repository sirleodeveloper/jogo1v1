// Luz refletida (calculada antes, em tools/build_light.py) lida de um volume 3D.
// Seis faces empilhadas em Z: +X -X +Y -Y +Z -Z. RGB = luz que chega; A = abertura (oclusão).
uniform sampler3D gi_tex : filter_linear, repeat_disable;
uniform vec3 gi_org = vec3(0.0);
uniform vec3 gi_size = vec3(1.0);
uniform float gi_nz = 1.0;
uniform float gi_max = 0.0; // 0 = sem volume
uniform vec3 gi_floor = vec3(0.020, 0.021, 0.026); // o escuro nunca é preto total
uniform float fill = 1.0;

vec4 gi_face(vec3 q, float k) {
	return texture(gi_tex, vec3(q.xy, (k + clamp(q.z, 0.5 / gi_nz, 1.0 - 0.5 / gi_nz)) / 6.0));
}
vec4 gi_read(vec3 p, vec3 n) {
	if (gi_max <= 0.0) return vec4(gi_floor * 4.0 + vec3(0.10, 0.09, 0.08) * (0.6 + 0.4 * n.y), 1.0);
	vec3 q = clamp((p + n * 0.22 - gi_org) / gi_size, 0.0, 1.0);
	vec3 w = n * n;
	vec4 s = gi_face(q, n.x > 0.0 ? 0.0 : 1.0) * w.x + gi_face(q, n.y > 0.0 ? 2.0 : 3.0) * w.y + gi_face(q, n.z > 0.0 ? 4.0 : 5.0) * w.z;
	return vec4(s.rgb * s.rgb * gi_max, s.a);
}
vec3 gi_light(vec3 p, vec3 n) {
	vec4 g = gi_read(p, n);
	float ao = mix(0.30, 1.0, g.a) * mix(0.50, 1.0, smoothstep(0.0, 0.40, p.y + max(n.y, 0.0) * 0.3));
	return (g.rgb * fill + gi_floor) * ao;
}
#define GI_APPLY EMISSION += ALBEDO * gi_light((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, normalize(mat3(INV_VIEW_MATRIX) * NORMAL))

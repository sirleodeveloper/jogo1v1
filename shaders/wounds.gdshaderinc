// Cortes que ficam: talho no tecido, carne por baixo e sangue que encharca e escorre.
const int CUTS = 6;
uniform int cuts = 0;
uniform vec4 cut_p[6];  // posicao em repouso, w = raio encharcado (cresce com o tempo)
uniform vec4 cut_d[6];  // direcao do talho, w = metade do comprimento
#ifndef RASGO
uniform float splash = 0.0; // respingos do outro
#endif
vec3 wounds(vec3 c, vec3 p, vec3 b, vec3 b2) {
	const vec3 wet = vec3(0.105, 0.010, 0.010);
	for (int i = 0; i < cuts; i++) {
		vec3 d = p - cut_p[i].xyz;
		float fine = 1.0;
		if (cut_d[i].w < 0.03 && cut_p[i].y > 1.3) { // risco no rosto: fino, sem encharcar em volta, e sempre na flor da pele
			fine = 0.065;
			vec3 n = vec3(cut_p[i].x * 1.3, 0.0, cut_p[i].z);
			n = normalize(n - cut_d[i].xyz * dot(n, cut_d[i].xyz));
			d -= n * clamp(dot(d, n), -0.03, 0.03);
		}
		float a = dot(d, cut_d[i].xyz);
		float x = clamp(a / cut_d[i].w, -1.0, 1.0);
		float off = length(d - cut_d[i].xyz * (x * cut_d[i].w));
		float down = d.y < 0.0 ? 0.42 : 1.35; // escorre
		float soak = length(vec3(d.x, d.y * down, d.z) - cut_d[i].xyz * (x * cut_d[i].w * 0.7)) + ((b.r - 0.5) * 0.10 + (b2.g - 0.5) * 0.015) * fine;
		float r = cut_p[i].w;
		c = mix(c, wet * (0.8 + b2.r * 0.5), smoothstep(r, r * 0.50, soak) * 0.90);
		float w = (0.017 * (1.0 - x * x) + (b2.g - 0.5) * 0.006) * fine;
		c = mix(c, vec3(0.012, 0.004, 0.004), smoothstep(w + 0.009 * fine, w + 0.004 * fine, off));
		c = mix(c, vec3(0.30, 0.035, 0.028) * (0.6 + b2.b * 0.7), smoothstep(w, w - 0.006 * fine, off));
	}
	if (splash > 0.0) { // manchas poucas e largas, no peito e nos bracos: nunca pontinhos na roupa toda
		vec3 m = texture(brush, p.xy * 0.9 + p.zz * 0.7 + 0.21, 1.5).rgb;
		float zone = smoothstep(0.75, 1.10, p.y) * smoothstep(-0.10, 0.10, p.z);
		c = mix(c, wet, smoothstep(0.03, 0.13, m.r * 0.6 + m.b * 0.4 - 0.80 + splash * 0.42) * zone * 0.85);
	}
	return c;
}

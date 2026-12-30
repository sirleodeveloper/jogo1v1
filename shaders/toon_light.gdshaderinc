// luz de luminária: passagem suave com borda pintada, queda com a distância vinda do motor, e contraluz
void light() {
	float ndl = dot(NORMAL, LIGHT);
	float b = (ROUGHNESS - 0.5) * 0.30;
	float lit = smoothstep(-0.06, 0.30, ndl + b) * 0.55 + smoothstep(0.15, 1.0, ndl + b) * 0.45;
	vec3 l = LIGHT_COLOR / PI * ATTENUATION * gain;
	DIFFUSE_LIGHT += l * lit;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	DIFFUSE_LIGHT += l * rim * rim_amount * smoothstep(-0.4, 0.4, ndl) * (1.0 + 1.6 * max(0.0, -dot(LIGHT, VIEW)));
	if (spec_amount > 0.0) {
		vec3 h = normalize(VIEW + LIGHT);
		SPECULAR_LIGHT += l * spec_amount * smoothstep(0.90, 0.98, max(dot(NORMAL, h), 0.0) + b * 0.1);
	}
}

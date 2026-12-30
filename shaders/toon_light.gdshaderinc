// luz suave em dois degraus com borda pintada, sem contorno
void light() {
	float ndl = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) {
		float b = (ROUGHNESS - 0.5) * 0.35;
		float lit = smoothstep(-0.10, 0.22, ndl + b) * 0.8 + smoothstep(0.35, 0.95, ndl + b) * 0.2;
		lit *= mix(0.12, 1.0, ATTENUATION);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * mix(shade_tint * 0.30, vec3(1.0), lit);
		float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * rim * rim_amount * smoothstep(-0.5, 0.4, ndl);
		if (spec_amount > 0.0) {
			vec3 h = normalize(VIEW + LIGHT);
			SPECULAR_LIGHT += LIGHT_COLOR / PI * spec_amount * smoothstep(0.90, 0.98, max(dot(NORMAL, h), 0.0) + b * 0.1) * ATTENUATION;
		}
	} else {
		DIFFUSE_LIGHT += LIGHT_COLOR / PI * smoothstep(-0.1, 0.7, ndl) * ATTENUATION;
	}
}

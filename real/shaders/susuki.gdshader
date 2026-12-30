shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, specular_disabled;
// Susuki: cartoes com recorte, vento em rajadas e contraluz que acende as plumas.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform float gust = 1.0;
uniform vec3 push_a = vec3(0.0, 0.0, 0.0);
uniform vec3 push_b = vec3(0.0, 0.0, 0.0);
varying float up;
varying float tone;

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	up = 1.0 - UV.y;
	tone = INSTANCE_CUSTOM.y;
	UV.y = mix(UV.y, 0.52 + UV.y * 0.48, INSTANCE_CUSTOM.z); // moita baixa: so' as folhas
	UV.x = (UV.x + floor(INSTANCE_CUSTOM.x * 3.99)) * 0.25;
	float wave = sin(at.x * 0.45 - TIME * 1.5 + at.z * 0.3) * 0.5 + 0.5;
	float bend = (0.10 + 0.34 * wave * wave) * gust + 0.05 * sin(TIME * 3.1 + at.x * 5.0 + at.z * 3.0);
	float h = up * up * length(MODEL_MATRIX[1].xyz);
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w.x += bend * h * 1.1;
	w.y -= bend * bend * h * 0.55;
	for (int i = 0; i < 2; i++) {
		vec3 p = i == 0 ? push_a : push_b;
		vec2 d = at.xz - p.xz;
		float k = smoothstep(0.75, 0.15, length(d)) * h;
		w.xz += normalize(d + vec2(0.001)) * k * 0.45;
		w.y -= k * 0.5;
	}
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 0.9, 0.45, 0.0)).xyz);
}

void fragment() {
	vec4 t = texture(tex, UV);
	float lod = textureQueryLod(tex, UV).x;
	ALPHA = clamp((t.a - 0.5) / max(fwidth(t.a), 0.0001) + 0.5 + lod * 0.06, 0.0, 1.0);
	ALPHA *= step(fract(sin(floor(UV.x * 260.0)) * 43.7) * 0.10, up); // base desfiada
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	vec3 c = t.rgb * mix(vec3(0.66, 0.52, 0.34), vec3(1.02, 0.86, 0.62), tone);
	ALBEDO = c * mix(0.42, 1.0, smoothstep(0.0, 0.55, up));
	ROUGHNESS = 1.0;
	AO = smoothstep(-0.10, 0.70, up);
}

void light() {
	float through = pow(clamp(dot(-LIGHT, VIEW), 0.0, 1.0), 3.0);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * (0.20 + 0.52 * through * mix(0.6, 1.25, tone)) * smoothstep(0.05, 0.75, up) / PI;
}

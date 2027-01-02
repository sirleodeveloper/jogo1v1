// Le' a luz ao vivo (real/shaders/sonda.glsl): grade de 32 x 6 x 5 sondas em volta da luta
uniform sampler2D gi : repeat_disable, filter_linear;
uniform float gi_on = 0.0;
const vec2 GI_PX = vec2(1.0 / 32.0, 1.0 / 67.0);
// n = para onde o ponto olha; x = quanto esta' tapado deste lado, y = claridade do chao em volta
vec2 probe(vec3 w, vec3 n, float row) {
	vec3 o = texelFetch(gi, ivec2(0, 66), 0).xyz;
	float x = (clamp((w.x - o.x) / 0.32 + 15.5, 0.0, 31.0) + 0.5) * GI_PX.x;
	float z = clamp((w.z - o.y) / 0.40 + 2.5, 0.0, 5.0) + 0.5;
	float y = clamp((w.y - o.z - 0.10) / 0.45, 0.0, 3.999);
	float l = floor(y);
	vec4 a = mix(textureLod(gi, vec2(x, (row + l * 6.0 + z) * GI_PX.y), 0.0), textureLod(gi, vec2(x, (row + l * 6.0 + 6.0 + z) * GI_PX.y), 0.0), y - l);
	return vec2(clamp(a.w + dot(a.xyz, n), 0.0, 0.9), textureLod(gi, vec2(x, (60.0 + z) * GI_PX.y), 0.0).r);
}

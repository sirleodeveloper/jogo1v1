shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// O ar: halo do sol, raios que passam entre as copas e poeira baixa acesa. Uma camada so' faz os tres.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec3 to_sun = vec3(-0.5, 0.16, -0.85);
uniform vec3 color : source_color = vec3(1.0, 0.68, 0.38);
uniform float power = 1.0;
varying vec3 vp;
varying float y;
varying vec2 sv;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	y = w.y;
	vp = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	vec3 s = (VIEW_MATRIX * vec4(to_sun, 0.0)).xyz;
	sv = s.xy / -s.z;
}
void fragment() {
	vec2 d = vp.xy / -vp.z - sv;
	float r = length(d);
	float f = exp(-r * 3.4);
	float g = 0.05 * exp(-r * 1.6) + 0.26 * f + 0.9 * exp(-r * 22.0) + 4.0 * exp(-r * r * 2600.0);
#ifndef LITE
	float a = atan(d.y, d.x);
	float s1 = textureLod(brush, vec2(a * 0.42 + TIME * 0.0030, TIME * 0.006), 2.0).r;
	float s2 = textureLod(brush, vec2(a * 1.35 - TIME * 0.0040, 0.37 + TIME * 0.004), 2.0).g;
	float ray = smoothstep(0.40, 0.68, s1 * 0.62 + s2 * 0.38);
	g += ray * 0.30 * exp(-r * 1.7) * smoothstep(0.02, 0.22, r);
	float mist = textureLod(brush, vec2(vp.x * 0.05 - TIME * 0.008, y * 0.25), 3.0).r;
	g += smoothstep(0.35, 0.65, mist) * 0.07 * exp(-r * 1.1) * smoothstep(1.5, 0.2, y);
#endif
	ALBEDO = color * g * power * smoothstep(-0.1, 0.5, y);
	ALPHA = 1.0;
}

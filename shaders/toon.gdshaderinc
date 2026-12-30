uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform float gain = 1.0; // lutadores recebem um pouco mais, para o golpe ficar legível
uniform float rim_amount = 0.35;
uniform float spec_amount = 0.0;
#include "gi.gdshaderinc"
varying vec3 lpos;
varying vec3 lnor;
vec3 tri_brush(vec3 p, vec3 n) {
	vec3 w = abs(n); w = w * w; w /= (w.x + w.y + w.z + 1e-4);
	return texture(brush, p.zy).rgb * w.x + texture(brush, p.xz).rgb * w.y + texture(brush, p.xy).rgb * w.z;
}

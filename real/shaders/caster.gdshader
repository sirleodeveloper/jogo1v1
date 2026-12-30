shader_type spatial;
render_mode cull_disabled;
// Copa fora da tela: so' existe para a sombra. Balanca devagar com o vento.
uniform sampler2D tex : repeat_disable, filter_linear_mipmap;
uniform float seed = 0.0;
void vertex() { UV += vec2(sin(TIME * 0.9 + UV.y * 7.0 + seed), cos(TIME * 1.1 + UV.x * 6.0 + seed)) * 0.010; }
void fragment() { if (texture(tex, UV).a < 0.45) discard; }

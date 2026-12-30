extends RefCounted
## Materiais iluminados do teste realista.

const T := "res://assets/real/tex/"
static var _sh := {}


static func make(shader: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	if not _sh.has(shader):
		_sh[shader] = load("res://real/shaders/%s.gdshader" % shader)
	m.shader = _sh[shader]
	for k in params:
		m.set_shader_parameter(k, params[k])
	if not params.has("brush"):
		m.set_shader_parameter("brush", load("res://assets/textures/brush.png"))
	return m


## Pano e metal: escolhe a trama e o resto vem dos parametros.
static func cloth(weave: String, a: String, b: String, x := {}) -> ShaderMaterial:
	var d := {"tex_n": load(T + weave + "_n.png"), "tex_m": load(T + weave + "_m.png"), "color_a": Color(a), "color_b": Color(b)}
	d.merge(x, true)
	return make("cloth", d)

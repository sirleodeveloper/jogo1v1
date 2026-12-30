extends RefCounted
## Materiais compartilhados. A luz do lugar aberto fica em `light` e todo material novo a recebe.

static var light := {}
static var _sh := {}


static func make(shader: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	if not _sh.has(shader):
		_sh[shader] = load("res://shaders/%s.gdshader" % shader)
	m.shader = _sh[shader]
	m.set_shader_parameter("brush", load("res://assets/textures/brush.png"))
	for k in light:
		m.set_shader_parameter(k, light[k])
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m


static func flat(c: Color, extra := {}) -> ShaderMaterial:
	var d := {"color_a": c, "color_b": c, "color_c": c, "mask": 0.0}
	d.merge(extra, true)
	return make("cloth", d)

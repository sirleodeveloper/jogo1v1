extends RefCounted
## Materiais pintados compartilhados.

static var world := {} ## volume de luz refletida do cenário aberto; todo material novo recebe
static var full := true ## luz completa; false = versão leve para celular fraco

static func make(shader: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % shader)
	m.set_shader_parameter("brush", load("res://assets/textures/brush.png"))
	for k in world:
		m.set_shader_parameter(k, world[k])
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m


static func flat(c: Color, extra := {}) -> ShaderMaterial:
	var d := {"color_a": c, "color_b": c, "color_c": c, "mask": 0.0}
	d.merge(extra, true)
	return make("cloth", d)

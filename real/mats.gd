extends RefCounted
## Materiais iluminados do teste realista.

const Quality = preload("res://real/quality.gd")
const T := "res://assets/real/tex/"
static var _sh := {}


## No nivel Leve o mesmo arquivo compila com LITE: menos leituras de textura por ponto.
static func make(shader: String, params := {}) -> ShaderMaterial:
	Quality.wind()
	var m := ShaderMaterial.new()
	var lite: bool = Quality.now().lite
	var id := shader + ("|lite" if lite else "")
	if not _sh.has(id):
		var s: Shader = load("res://real/shaders/%s.gdshader" % shader)
		if lite and s.code.contains("LITE"):
			var l := Shader.new()
			l.code = s.code.replace("shader_type spatial;", "shader_type spatial;\n#define LITE")
			s = l
		_sh[id] = s
	m.shader = _sh[id]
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

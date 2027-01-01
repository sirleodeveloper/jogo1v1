extends RefCounted
## Materiais iluminados do teste realista.

const Foto = preload("res://real/foto.gd")
const Quality = preload("res://real/quality.gd")
const Lugares = preload("res://real/lugares.gd")
const T := "res://assets/real/tex/"
static var _sh := {}


## No nivel Leve o mesmo arquivo compila com LITE: menos leituras de textura por ponto.
static func make(shader: String, params := {}, defs := []) -> ShaderMaterial:
	Quality.wind()
	var m := ShaderMaterial.new()
	m.shader = code(shader, defs)
	m.set_meta("kind", [shader, defs])
	for k in params:
		m.set_shader_parameter(k, params[k])
	for k: Array in [["brush", "res://assets/textures/brush.png"], ["copa", T + "copa_luz.png"], ["land", Lugares.path("land.png") if FileAccess.file_exists(Lugares.path("capim.bin")) else T + "terreno.png"]]:
		if not params.has(k[0]):
			m.set_shader_parameter(k[0], load(k[1]))
	return m


## Liga ou desliga um pedaco opcional do shader (RASGO = peca cortada, PAT = estampa). So' quem usa paga a conta.
static func flag(m: ShaderMaterial, def: String, on: bool) -> void:
	var k: Array = m.get_meta("kind", [])
	if k.is_empty() or k[0] != "cloth" or (def in k[1]) == on:
		return
	var d: Array = k[1].duplicate()
	if on:
		d.append(def)
		d.sort()
	else:
		d.erase(def)
	m.set_meta("kind", [k[0], d])
	m.shader = code(k[0], d)


static func code(shader: String, defs: Array) -> Shader:
	var lite: bool = Quality.now().lite
	if shader in ["cloth", "skin"] and not Lugares.wet(): # fora da chuva a roupa nem leva a conta da agua
		defs = defs + ["SECO"]
	var id := shader + ("|lite" if lite else "") + "|".join(defs)
	if not _sh.has(id):
		var s: Shader = load("res://real/shaders/%s.gdshader" % shader)
		var d := ""
		if lite and s.code.contains("LITE"):
			d += "\n#define LITE"
		for x: String in defs:
			d += "\n#define " + x
		if d != "":
			var l := Shader.new()
			l.code = s.code.replace("shader_type spatial;", "shader_type spatial;" + d)
			s = l
		_sh[id] = s
	return _sh[id]


## Pano e metal: escolhe a trama e o resto vem dos parametros.
static func cloth(weave: String, a: String, b: String, x := {}) -> ShaderMaterial:
	var d := {"tex_n": Foto.img(T + weave + "_n.png"), "tex_m": Foto.img(T + weave + "_m.png"), "dobra": Foto.img(T + "dobra.png"), "color_a": Color(a), "color_b": Color(b)}
	d.merge(x, true)
	var defs := ["SHINE"] if d.get("metal", 0.0) > 0.0 or d.get("spec", 0.0) > 0.5 else []
	if d.has("pano"): # peca que a simulacao move
		d.erase("pano")
		defs.append("PANO")
	return make("cloth", d, defs)

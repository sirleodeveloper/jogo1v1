extends Node3D
## Cenários pintados: cada lugar são camadas prontas (tools/build_scene.py) projetadas em profundidades
## diferentes. Nenhuma luz da engine: a luz do lugar vai como números para o material dos lutadores.

const Mats = preload("res://view/mats.gd")
const Grass = preload("res://view/grass.gd")

## skip: camadas pintadas que o capim vivo substitui | gale: vento | fall: o que cai | sheets: névoa que anda | water: espelho d'água
## key: de onde vem a luz | top/low: luz do céu e do chão | fill: luz fraca da frente | haze: cor da névoa
## cast: para onde a sombra corre por metro de altura
const THEMES := {
	"colina": {"name": "Mar de capim", "sub": "O vento corre sob a lua cheia",
		"key": Vector3(-0.52, 0.50, -0.70), "key_c": "ffe2b0", "key_k": 1.20, "top": "8c9a94", "low": "4a4632", "fill": "74786c", "haze": "95947e", "haze_k": 0.06, "lift": 1.25,
		"cast": Vector2(0.34, 0.40), "soft": 0.14, "shade": "26241a", "shade_k": 0.60, "mist": "d2c6a6", "mist_k": 0.26, "wind": 0.0030, "dust": "7a6e4c",
		"skip": ["campo", "chao", "frente", "perto"], "gale": Vector2(1.5, 0.35),
		"grass": {"h": 1.0, "low": "17170f", "mid": "57523a", "tip": "b0a27c", "haze": "8d8e78", "haze_z": Vector2(12, 34), "haze_max": 0.62, "force": 1.0, "lean": 0.42, "sheen": 0.40, "sun": Vector3(-0.31, 0.34, 0.75), "lane": 0.40, "front": 0.66, "kinds": [["grass", 1.0, 1.08]], "z0": -20.0},
		"fall": [{"n": 46, "color_a": "e6d8ac", "color_b": "a89a70", "size": 0.036, "slim": 0.35, "fall": 0.10, "gale": Vector2(2.3, 0.2), "sway": 0.25}]},
	"torii": {"name": "Espelho sem fim", "sub": "A lua nasce de dentro da água",
		"key": Vector3(-0.10, 0.50, -0.86), "key_c": "d6ecee", "key_k": 1.35, "top": "6f8a98", "low": "3c5058", "fill": "5e7078", "haze": "42606a", "haze_k": 0.07, "lift": 1.25,
		"cast": Vector2(0.03, 0.34), "soft": 0.14, "shade": "0a1418", "shade_k": 0.40, "mist": "7f9ea6", "mist_k": 0.22, "wind": 0.0, "dust": "93a9b0",
		"skip": ["campo", "chao", "frente", "perto"], "gale": Vector2(0.4, 0.0), "water": "0f2730", "moon": Vector4(-0.034, 0.17, 0.80, 0.30), "moon_c": "cfe3e2",
		"sheets": [{"z": -30.0, "y": 0.4, "h": 2.6, "w": 90.0, "tint": "6f8f98", "power": 0.40, "drift": Vector2(0.006, 0.0), "thin": 0.38}, {"z": -11.0, "y": 0.20, "h": 0.9, "w": 44.0, "tint": "6a8790", "power": 0.22, "drift": Vector2(0.010, 0.0), "thin": 0.44}],
		"fall": []},
	"sakura": {"name": "Floresta de cerejeiras", "sub": "As flores caem sem pressa",
		"key": Vector3(-0.42, 0.62, -0.66), "key_c": "ffe0c4", "key_k": 1.05, "top": "a89a9c", "low": "4c3c3a", "fill": "7c6e6c", "haze": "b59c9a", "haze_k": 0.07, "lift": 1.25,
		"cast": Vector2(0.26, 0.38), "soft": 0.14, "shade": "33221f", "shade_k": 0.66, "mist": "e0ccc4", "mist_k": 0.30, "wind": 0.0, "dust": "b98c90", "deep": 14.2,
		"skip": ["perto"], "layers": {"meio": [-20.0, -8, 0.0, 0.006], "campo": [-6.5, -7, 0.0, 0.007], "perto": [2.4, 7, 0.0, 0.012]}, "gale": Vector2(0.8, 0.2),
		"grass": {"low": "1d1812", "mid": "3f3e29", "tip": "77704c", "bloom": "b9838a", "haze": "a48f8b", "haze_z": Vector2(9, 24), "haze_max": 0.5, "force": 0.7, "lean": 0.75, "sheen": 0.3, "lane": 0.42, "front": 0.8, "kinds": [["grass", 0.80, 0.44]], "z0": -6.2, "dens": 0.75, "ground": false},
		"fall": [{"n": 190, "color_a": "e2b9bb", "color_b": "b97c86", "size": 0.062, "slim": 0.72, "fall": 0.62, "gale": Vector2(0.75, 0.10), "sway": 0.42}, {"n": 16, "color_a": "d6a8ab", "color_b": "a86d78", "size": 0.12, "slim": 0.72, "fall": 0.7, "gale": Vector2(1.2, 0.0), "sway": 0.4, "box": Vector3(10, 5, 0.8), "mid": Vector3(0, 0, 3.4), "alpha": 0.55}]},
	"neve": {"name": "Passo nevado", "sub": "A tempestade não espera",
		"key": Vector3(0.52, 0.60, -0.55), "key_c": "eef0f2", "key_k": 0.95, "top": "9aa6b4", "low": "6c7682", "fill": "6f7680", "haze": "a3aebb", "haze_k": 0.10, "lift": 1.20,
		"cast": Vector2(-0.30, 0.34), "soft": 0.16, "shade": "46525f", "shade_k": 0.52, "mist": "c6ced6", "mist_k": 0.45, "wind": 0.0, "dust": "d5dce2", "deep": 14.2, "marks": "3f4b5a",
		"layers": {"meio": [-20.0, -8, 0.0, 0.0], "campo": [-6.5, -7, 0.0, 0.0], "perto": [3.0, 7, 0.0, 0.0]}, "gale": Vector2(-1.5, 0.2),
		"grass": {"low": "39352c", "mid": "6a5f49", "tip": "a39a82", "haze": "9aa7b5", "haze_z": Vector2(8, 24), "haze_max": 0.6, "force": 1.0, "lean": 0.5, "sheen": 0.25, "lane": 0.0, "front": 0.5, "kinds": [["grass", 0.055, 0.62]], "z0": -6.2, "ground": false},
		"sheets": [{"z": -5.0, "y": 0.45, "h": 1.5, "w": 34.0, "tint": "d2d9e0", "power": 0.42, "drift": Vector2(-0.085, 0.0), "thin": 0.44}, {"z": 1.6, "y": 0.10, "h": 0.6, "w": 22.0, "tint": "d7dee4", "power": 0.36, "drift": Vector2(-0.15, 0.0), "thin": 0.46}],
		"fall": [{"n": 420, "color_a": "eef2f5", "color_b": "c6d0da", "size": 0.036, "slim": 1.0, "petal": 0.0, "fall": 1.15, "gale": Vector2(-1.9, 0.2), "sway": 0.22, "box": Vector3(20, 6, 13), "mid": Vector3(0, 0, -1.5)}, {"n": 26, "color_a": "f2f5f7", "color_b": "d5dde4", "size": 0.10, "slim": 1.0, "petal": 0.0, "fall": 1.4, "gale": Vector2(-2.8, 0.0), "sway": 0.2, "box": Vector3(10, 5, 0.8), "mid": Vector3(0, 0, 3.4), "alpha": 0.42}]},
	"nuvens": {"name": "Acima das nuvens", "sub": "Um pátio antigo sobre o mundo",
		"key": Vector3(-0.42, 0.42, -0.80), "key_c": "ffd0a0", "key_k": 1.20, "top": "8e98aa", "low": "5c4c44", "fill": "786c68", "haze": "c2a692", "haze_k": 0.07, "lift": 1.25,
		"cast": Vector2(0.34, 0.60), "soft": 0.10, "shade": "2c2422", "shade_k": 0.70, "mist": "f0d6bd", "mist_k": 0.35, "wind": 0.0, "dust": "8d7f72", "deep": 14.4,
		"layers": {"meio": [-34.0, -8, 0.0, 0.0], "campo": [-5.4, -5, 0.0, 0.0], "chao": [0.0, -6, 0.0, 0.0]}, "gale": Vector2(0.9, 0.0),
		"sheets": [{"z": -30.0, "y": -2.2, "h": 6.0, "w": 100.0, "tint": "ecd3bd", "power": 0.75, "drift": Vector2(0.010, 0.0), "thin": 0.32, "order": -7}, {"z": -12.0, "y": -1.5, "h": 3.4, "w": 50.0, "tint": "e6cdb9", "power": 0.70, "drift": Vector2(0.018, 0.0), "thin": 0.36, "order": -7}, {"z": -4.6, "y": 0.25, "h": 1.3, "w": 30.0, "tint": "e0cab8", "power": 0.34, "drift": Vector2(0.030, 0.0), "thin": 0.44}, {"z": 2.4, "y": -0.05, "h": 0.9, "w": 20.0, "tint": "e0cab8", "power": 0.30, "drift": Vector2(0.050, 0.0), "thin": 0.46}],
		"fall": [{"n": 30, "color_a": "f0dcc4", "color_b": "c9ad94", "size": 0.018, "slim": 1.0, "petal": 0.0, "fall": 0.05, "gale": Vector2(0.9, 0.0), "sway": 0.3}]},
	"lirios": {"name": "Campo de lírios", "sub": "O sol se deita atrás das serras",
		"key": Vector3(-0.42, 0.40, -0.82), "key_c": "ff8a5c", "key_k": 1.35, "top": "8f706c", "low": "4a2c28", "fill": "7a5a52", "haze": "8c4a3e", "haze_k": 0.07, "lift": 1.25,
		"cast": Vector2(0.34, 0.62), "soft": 0.10, "shade": "2a1512", "shade_k": 0.72, "mist": "b8604a", "mist_k": 0.22, "wind": 0.0030, "dust": "6b4432",
		"skip": ["campo", "chao", "frente", "perto"], "gale": Vector2(-0.9, 0.2),
		"grass": {"low": "150e0a", "mid": "35241a", "tip": "7a5440", "bloom": "98281f", "haze": "7e443a", "haze_z": Vector2(11, 34), "haze_max": 0.66, "force": 0.62, "lean": 0.32, "sheen": 0.40, "lane": 0.42, "sun": Vector3(-0.12, 0.36, 0.65), "front": 0.72, "kinds": [["grass", 0.66, 0.78], ["lily", 0.46, 0.90]], "z0": -20.0},
		"fall": [{"n": 34, "color_a": "b8362a", "color_b": "7c1c18", "size": 0.05, "slim": 0.45, "fall": 0.25, "gale": Vector2(-0.9, 0.1), "sway": 0.3}]},
	"capim": {"name": "Capim branco", "sub": "Cinza no céu, corvos ao longe",
		"key": Vector3(-0.35, 0.62, -0.70), "key_c": "d4dae2", "key_k": 0.95, "top": "9a9fa6", "low": "44444a", "fill": "6c7076", "haze": "a0a5ac", "haze_k": 0.07, "lift": 1.25,
		"cast": Vector2(0.22, 0.34), "soft": 0.15, "shade": "1c1c20", "shade_k": 0.60, "mist": "c8ccd2", "mist_k": 0.35, "wind": 0.0050, "dust": "6a6864",
		"skip": ["campo", "chao", "frente", "perto"], "gale": Vector2(1.2, 0.3),
		"grass": {"low": "141518", "mid": "474a48", "tip": "8b8e88", "bloom": "c6c8c2", "haze": "8f969d", "haze_z": Vector2(11, 34), "haze_max": 0.70, "force": 0.85, "lean": 0.40, "sheen": 0.32, "lane": 0.40, "front": 0.50, "kinds": [["grass", 0.62, 0.72], ["plume", 0.55, 1.15]], "z0": -20.0},
		"fall": [{"n": 60, "color_a": "dcdde0", "color_b": "a9acb2", "size": 0.026, "slim": 0.6, "fall": 0.22, "gale": Vector2(1.4, 0.1), "sway": 0.3}]},
	"ruinas": {"name": "Abadia caída", "sub": "Túmulos, névoa e brasas",
		"key": Vector3(0.34, 0.60, -0.72), "key_c": "b4d0c4", "key_k": 0.95, "top": "78908a", "low": "2c3632", "fill": "586a64", "haze": "6f8a84", "haze_k": 0.10, "lift": 1.25,
		"cast": Vector2(-0.18, 0.34), "soft": 0.13, "shade": "182220", "shade_k": 0.68, "mist": "9cb8b0", "mist_k": 0.45, "wind": 0.0016, "dust": "4c544c", "gale": Vector2(-0.3, 0.1),
		"grass": {"low": "12140f", "mid": "3a3c26", "tip": "7d6a3c", "haze": "5e7a74", "haze_z": Vector2(9, 24), "haze_max": 0.5, "force": 0.4, "lean": 0.30, "sheen": 0.18, "lane": 0.10, "front": 0.7, "kinds": [["grass", 0.16, 0.50]], "z0": -2.4, "ground": false},
		"sheets": [{"z": -4.0, "y": 0.35, "h": 1.5, "w": 30.0, "tint": "8fa9a2", "power": 0.40, "drift": Vector2(-0.012, 0.0), "thin": 0.42}],
		"fall": [{"n": 20, "color_a": "e08a4c", "color_b": "b0562a", "size": 0.016, "slim": 1.0, "petal": 0.0, "fall": -0.35, "gale": Vector2(-0.2, 0.0), "sway": 0.25}]},
	"menu": {"name": "", "sub": "",
		"key": Vector3(-0.70, 0.40, -0.50), "key_c": "ffcaa0", "key_k": 1.10, "top": "8a8ea2", "low": "4a3a3c", "fill": "746870", "haze": "8f7674", "haze_k": 0.06, "lift": 1.25,
		"cast": Vector2(0.40, 0.30), "soft": 0.14, "shade": "1a1214", "shade_k": 0.60, "mist": "d0aa9c", "mist_k": 0.35, "wind": 0.0, "dust": "7c5c5c",
		"skip": ["perto"], "layers": {"meio": [-6.4, -8, 0.0, 0.010]}, "gale": Vector2(0.9, 0.2),
		"grass": {"low": "140f10", "mid": "3a3426", "tip": "7f6c4c", "haze": "7d6664", "haze_z": Vector2(9, 26), "haze_max": 0.55, "force": 0.75, "lean": 0.36, "sheen": 0.42, "lane": 0.55, "front": 0.8, "kinds": [["grass", 1.0, 0.62]], "z0": -9.0},
		"sheets": [{"z": -30.0, "y": 0.0, "h": 5.0, "w": 90.0, "tint": "c6a298", "power": 0.45, "drift": Vector2(0.006, 0.0), "thin": 0.34, "order": -9}],
		"fall": [{"n": 260, "color_a": "e0b0b4", "color_b": "ad6b77", "size": 0.066, "slim": 0.72, "fall": 0.55, "gale": Vector2(-0.95, 0.12), "sway": 0.5, "box": Vector3(20, 6, 11), "mid": Vector3(0, 0, -1.0)}, {"n": 18, "color_a": "d6a4a9", "color_b": "a2616d", "size": 0.13, "slim": 0.72, "fall": 0.7, "gale": Vector2(-1.5, 0.0), "sway": 0.4, "box": Vector3(10, 5, 0.8), "mid": Vector3(0, 0, 3.0), "alpha": 0.5}]},
}
## som de fundo dos lugares que dividem gravação
const AMB := {"sakura": "lirios", "neve": "capim", "nuvens": "colina", "menu": "colina"}
const ORDER := ["colina", "sakura", "torii", "neve", "nuvens", "lirios", "capim", "ruinas"]

## camada: [profundidade onde é projetada, ordem de desenho, vento, tremor das flores]
const LAYERS := {"meio": [-20.0, -8, 0.0, 0.0], "campo": [-2.6, -7, 1.0, 0.0], "chao": [0.0, -6, 0.0, 0.0], "frente": [1.15, 6, 1.0, 0.0], "perto": [3.3, 7, 1.0, 0.0]}
const CAM := Vector3(0, 1.60, 8.6)
const VIEW := Vector3(1.12, -0.38, 0.32)

static var _info := {}

var theme := {}
var shades := []
var grass: Grass
var water: ShaderMaterial
var rings := [] ## ondas na água: x, z, idade, força
var ring_i := 0
var marks: MultiMesh ## pegadas na neve
var mark_i := 0


func build(id: String) -> void:
	theme = THEMES[id]
	info(id)
	light(id)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(theme.haze)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	we.environment = env
	add_child(we)
	_plane(id, "fundo", -46.0, Mats.make("back", {"mist": Color(theme.mist), "mist_k": theme.mist_k}), 0)
	for n in LAYERS:
		if not _info[id].has(n) or n in theme.get("skip", []):
			continue
		var l: Array = theme.get("layers", {}).get(n, LAYERS[n])
		_plane(id, n, l[0], Mats.make("layer", {"wind": theme.wind * l[2], "flutter": l[3]}), l[1])
	if theme.has("water"):
		_lake(id)
	if theme.has("grass"):
		var g: Dictionary = theme.grass.duplicate()
		g.relief = relief.bind(id)
		grass = Grass.new()
		add_child(grass)
		grass.build(g, Color(theme.key_c).srgb_to_linear() * theme.key_k, theme.gale)
	for h in theme.get("sheets", []):
		_sheet(h)
	for f in theme.fall:
		_fall(f)
	if theme.has("marks"):
		_tracks()
	if id == "ruinas":
		_embers(Vector3(-4.75, 1.12, -3.3))
		_embers(Vector3(5.35, 1.12, -3.6))
	for i in 2:
		var m := MeshInstance3D.new()
		var q := PlaneMesh.new()
		q.size = Vector2(5.2, 4.2)
		m.mesh = q
		m.material_override = Mats.make("shade", {"tint": _lin(theme.shade), "power": theme.shade_k})
		m.material_override.render_priority = -4
		m.visible = false
		add_child(m)
		shades.append(m)


## A luz do lugar em números, para o material dos lutadores.
static func light(id: String) -> void:
	var t: Dictionary = THEMES[id]
	var form := Vector3(signf(t.key.x) * 0.62, 0.62, 0.52).normalized()
	Mats.light = {"key_dir": (t.key as Vector3).normalized(), "form_dir": form, "key_col": _pale(t.key_c, t.key_k), "amb_top": _pale(t.top, 2.1), "amb_low": _pale(t.low, 2.0),
		"fill_col": _pale(t.fill, 3.0), "haze": _lin(t.haze), "haze_k": t.haze_k, "lift": t.lift}


## Luz sobre gente: guarda metade da cor do lugar, para a pele não virar verde nem vermelha.
static func _pale(c: String, k := 1.0) -> Vector3:
	var v := _lin(c, k)
	var y := v.dot(Vector3(0.2126, 0.7152, 0.0722))
	return v.lerp(Vector3(y, y, y), 0.52)


static func _lin(c: String, k := 1.0) -> Vector3:
	var v := Color(c).srgb_to_linear()
	return Vector3(v.r, v.g, v.b) * k


## Um retângulo só do tamanho do que a camada tem desenhado; o chão deita, o resto fica de pé.
func _plane(id: String, n: String, z: float, mat: ShaderMaterial, order: int) -> void:
	var r: Array = _info[id][n] # recorte na imagem inteira: x0, y0, x1, y1 (0..1)
	mat.set_shader_parameter("tex", load("res://assets/scenes/%s_%s.webp" % [id, n]))
	mat.set_shader_parameter("rect", Vector4(r[0], r[1], r[2], r[3]))
	mat.render_priority = order
	var at := func(u: float, v: float) -> Vector3:
		var t := Vector2(lerpf(-VIEW.x, VIEW.x, u), lerpf(VIEW.z, VIEW.y, v))
		if n == "chao":
			var k := (CAM.y + 0.004) / -t.y
			return Vector3(CAM.x + t.x * k, -0.004, CAM.z - k)
		return CAM + Vector3(t.x, t.y, -1.0) * (CAM.z - z)
	var v1: float = r[1]
	if n == "chao":
		v1 = maxf(v1, inverse_lerp(VIEW.z, VIEW.y, -CAM.y / theme.get("deep", 11.6))) # daqui para trás já é o campo
	var a := PackedVector3Array([at.call(r[0], v1), at.call(r[2], v1), at.call(r[2], r[3]), at.call(r[0], r[3])])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = a
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


static func info(id: String) -> Dictionary:
	if _info.is_empty():
		_info = JSON.parse_string(FileAccess.get_file_as_string("res://assets/scenes/scenes.json"))
	return _info.get(id, {})


## Relevo atrás da área de luta, igual ao da pintura.
static func relief(x: float, z: float, id: String) -> float:
	var t := clampf((-z - 2.2) / 7.0, 0.0, 1.0)
	var k := t * t * (3.0 - 2.0 * t) * (1.0 + maxf(0.0, -z - 9.0) * 0.035)
	match id:
		"colina":
			return k * (0.075 * x + 0.55 * sin(x * 0.21 + 0.6) - 0.55 + 0.25 * sin(x * 0.5 + z * 0.3))
		"lirios":
			return k * (0.55 * sin(x * 0.16 + 1.1) + 0.30 * sin(x * 0.37 - z * 0.2) - 0.1)
		"capim":
			return k * (-0.105 * x + 0.45 * sin(x * 0.25 + 2.0) - 0.1 + 0.2 * sin(x * 0.6 + z * 0.3))
		"menu": # alto do morro: sobe até a árvore e cai atrás dela
			var m := smoothstep(-1.4, -6.4, z) * 0.95 * exp(-pow((x - 4.6) / 5.5, 2.0))
			return m - 0.25 * maxf(0.0, -z - 6.5) - 0.012 * pow(minf(x - 2.0, 0.0), 2.0)
	return 0.0


## Névoa, nuvem baixa ou neve soprada que atravessa a cena.
func _sheet(h: Dictionary) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(h.w, h.h)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = Vector3(0, h.y + h.h * 0.32, h.z)
	mi.material_override = Mats.make("mist", {"tint": Color(h.tint), "power": h.power, "drift": h.drift, "thin": h.thin, "grain": Vector2(h.w / 60.0, 0.35)})
	mi.material_override.render_priority = h.get("order", 5 if h.z > 0.0 else -5)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## O que cai do céu. Um desenho só; o movimento é todo do vídeo.
func _fall(f: Dictionary) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = f.n
	var r := RandomNumberGenerator.new()
	r.seed = 3
	for i in f.n:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), r.randf()))
	var d := {}
	for k in f:
		if k != "n":
			d[k] = Color(f[k]) if k.begins_with("color") else f[k]
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Mats.make("fall", d)
	mi.material_override.render_priority = 8 if f.get("mid", Vector3.ZERO).z > 2.0 else 4
	mi.custom_aabb = AABB(Vector3(-30, -2, -20), Vector3(60, 14, 30))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _lake(id: String) -> void:
	var q := PlaneMesh.new()
	q.size = Vector2(130, 54)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = Vector3(0, 0, -20)
	water = Mats.make("water", {"tex": load("res://assets/scenes/%s_fundo.webp" % id), "mid": load("res://assets/scenes/%s_meio.webp" % id), "deep": Color(theme.water), "moon": theme.moon, "moon_c": Color(theme.moon_c)})
	var r: Array = _info[id].meio
	water.set_shader_parameter("mid_rect", Vector4(r[0], r[1], r[2], r[3]))
	water.render_priority = -6
	mi.material_override = water
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	for i in 12:
		rings.append(Vector4.ZERO)
	water.set_shader_parameter("rings", rings)


## O reflexo de um lutador: as mesmas peças, viradas no chão.
func reflect(rig: Node3D) -> void:
	if water == null:
		return
	for mi: MeshInstance3D in rig.find_children("*", "MeshInstance3D", true, false):
		if mi.is_queued_for_deletion() or not mi.material_override is ShaderMaterial or mi.has_meta("eco") or not mi.visible:
			continue
		var c: Variant = mi.material_override.get_shader_parameter("color_a")
		if c == null:
			continue
		var e := MeshInstance3D.new()
		e.mesh = mi.mesh
		e.skin = mi.skin
		e.set_meta("eco", true)
		e.extra_cull_margin = 4.0
		e.material_override = Mats.make("mirror", {"color_a": c, "deep": Color(theme.water)})
		e.material_override.render_priority = -5
		e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.add_child(e)
		if mi.skin:
			e.skeleton = e.get_path_to(mi.get_node(mi.skeleton))


func _tracks() -> void:
	marks = MultiMesh.new()
	marks.transform_format = MultiMesh.TRANSFORM_3D
	marks.use_colors = true
	var q := QuadMesh.new()
	q.orientation = PlaneMesh.FACE_Y
	marks.mesh = q
	marks.instance_count = 48
	for i in 48:
		marks.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = marks
	mi.material_override = Mats.make("fleck")
	mi.material_override.render_priority = -4
	mi.custom_aabb = AABB(Vector3(-12, -1, -6), Vector3(24, 3, 12))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Um pé encostou no chão: onda na água, pegada na neve.
func step(p: Vector3, yaw: float, k := 1.0) -> void:
	if water:
		rings[ring_i] = Vector4(p.x, p.z, 0.0, k)
		ring_i = (ring_i + 1) % rings.size()
	if marks:
		marks.set_instance_transform(mark_i, Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(0.15, 1, 0.36)), Vector3(p.x, 0.0015, p.z)))
		marks.set_instance_color(mark_i, Color(Color(theme.marks), 0.55))
		mark_i = (mark_i + 1) % 48


func _process(d: float) -> void:
	if water:
		for i in rings.size():
			var r: Vector4 = rings[i]
			if r.w > 0.0:
				r.z += d * 0.75
				if r.z >= 1.0:
					r.w = 0.0
				rings[i] = r
		water.set_shader_parameter("rings", rings)


func _embers(at: Vector3) -> void:
	var p := _dots(Color("ff8a3c"), 7, 0.020, 1.8)
	p.position = at
	p.emission_box_extents = Vector3(0.16, 0.02, 0.1)
	p.direction = Vector3(-0.15, 1, 0)
	p.spread = 14.0
	p.initial_velocity_min = 0.35
	p.initial_velocity_max = 0.8


func _dots(c: Color, n: int, size: float, life: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = n
	p.lifetime = life
	p.preprocess = life
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.gravity = Vector3.ZERO
	p.angle_max = 360.0
	p.particle_flag_rotate_y = false
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	var q := QuadMesh.new()
	q.size = Vector2(size * 1.5, size * 0.8)
	q.material = Mats.make("fleck")
	q.material.render_priority = 5
	p.mesh = q
	p.color = Color(c, 0.8)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	return p


## Sombra de cada lutador no chão: ossos projetados pela luz do lugar.
func contact(rigs: Array) -> void:
	if grass:
		for i in mini(2, rigs.size()):
			grass.part(i, rigs[i].hips_world(), 0.55)
	for i in shades.size():
		var m: MeshInstance3D = shades[i]
		m.visible = i < rigs.size()
		if not m.visible:
			continue
		var c: Vector2 = theme.cast
		var seg := []
		var fat := []
		var mid := Vector2.ZERO
		for s in rigs[i].shadow_bones():
			var a: Vector3 = s[0]
			var b: Vector3 = s[1]
			var ha := clampf(a.y, 0.0, 2.2)
			var hb := clampf(b.y, 0.0, 2.2)
			seg.append(Vector4(a.x + c.x * ha, a.z + c.y * ha, b.x + c.x * hb, b.z + c.y * hb))
			fat.append(Vector4(s[2], 0.02 + theme.soft * ha, s[3], 0.02 + theme.soft * hb))
			mid += Vector2(seg[-1].x, seg[-1].y)
		mid /= seg.size()
		m.position = Vector3(mid.x, 0.002, mid.y + 0.2)
		m.material_override.set_shader_parameter("seg", seg)
		m.material_override.set_shader_parameter("fat", fat)

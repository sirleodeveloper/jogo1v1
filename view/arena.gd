extends Node3D
## Cenários pintados: cada lugar são camadas prontas (tools/build_scene.py) projetadas em profundidades
## diferentes. Nenhuma luz da engine: a luz do lugar vai como números para o material dos lutadores.

const Mats = preload("res://view/mats.gd")

## key: de onde vem a luz | top/low: luz do céu e do chão | fill: luz fraca da frente | haze: cor da névoa
## cast: para onde a sombra corre por metro de altura | air: o que voa no ar [cor, quantos, tamanho, velocidade]
const THEMES := {
	"lirios": {"name": "Campo de lírios", "sub": "Sol se pondo sobre o lago",
		"key": Vector3(-0.42, 0.40, -0.82), "key_c": "ffa468", "key_k": 1.35, "top": "8f706c", "low": "4a2c28", "fill": "7a5a52", "haze": "a8664a", "haze_k": 0.07, "lift": 1.25,
		"cast": Vector2(0.34, 0.62), "soft": 0.10, "shade": "4a2622", "shade_k": 0.72, "mist": "d88a5c", "mist_k": 0.22, "wind": 0.0030,
		"dust": "6b4432", "air": ["b02a20", 26, 0.035, Vector3(-0.8, -0.18, 0.1)]},
	"colina": {"name": "Colina do vento", "sub": "Vales de névoa ao amanhecer",
		"key": Vector3(-0.60, 0.62, -0.50), "key_c": "dfe8d4", "key_k": 0.95, "top": "93a8a6", "low": "3a4632", "fill": "6c7a74", "haze": "8fb0aa", "haze_k": 0.07, "lift": 1.25,
		"cast": Vector2(0.36, 0.26), "soft": 0.16, "shade": "26321f", "shade_k": 0.60, "mist": "c4d8d2", "mist_k": 0.40, "wind": 0.0060,
		"dust": "56603c", "air": ["c8cfa0", 22, 0.022, Vector3(-1.7, -0.05, 0.1)]},
	"torii": {"name": "Portal na água", "sub": "Água parada, céu frio",
		"key": Vector3(0.25, 0.70, -0.66), "key_c": "c4ccd8", "key_k": 0.85, "top": "8f98a4", "low": "39424a", "fill": "656d76", "haze": "8c96a0", "haze_k": 0.10, "lift": 1.25,
		"cast": Vector2(-0.05, 0.42), "soft": 0.14, "shade": "3a434c", "shade_k": 0.62, "mist": "c6ccd4", "mist_k": 0.42, "wind": 0.0012,
		"dust": "8d99a4", "air": ["c8ced6", 14, 0.016, Vector3(-0.25, 0.02, 0.05)]},
	"capim": {"name": "Capim branco", "sub": "Cinza no céu, corvos ao longe",
		"key": Vector3(-0.35, 0.62, -0.70), "key_c": "d4dae2", "key_k": 0.95, "top": "9a9fa6", "low": "44444a", "fill": "6c7076", "haze": "a0a5ac", "haze_k": 0.07, "lift": 1.25,
		"cast": Vector2(0.22, 0.34), "soft": 0.15, "shade": "2c2c32", "shade_k": 0.60, "mist": "c8ccd2", "mist_k": 0.35, "wind": 0.0050,
		"dust": "6a6864", "air": ["dcdde0", 34, 0.024, Vector3(-1.2, -0.25, 0.1)]},
	"ruinas": {"name": "Abadia caída", "sub": "Túmulos, névoa e brasas",
		"key": Vector3(0.34, 0.60, -0.72), "key_c": "b4d0c4", "key_k": 0.95, "top": "78908a", "low": "2c3632", "fill": "586a64", "haze": "6f8a84", "haze_k": 0.10, "lift": 1.25,
		"cast": Vector2(-0.18, 0.34), "soft": 0.13, "shade": "182220", "shade_k": 0.68, "mist": "9cb8b0", "mist_k": 0.45, "wind": 0.0016,
		"dust": "4c544c", "air": ["d8743a", 16, 0.012, Vector3(-0.15, 0.30, 0.0)]},
}
const ORDER := ["lirios", "colina", "torii", "capim", "ruinas"]

## camada: [profundidade onde é projetada, ordem de desenho, vento]
const LAYERS := {"meio": [-20.0, -8, 0.0], "campo": [-2.6, -7, 1.0], "chao": [0.0, -6, 0.0], "frente": [1.15, 6, 1.0], "perto": [3.3, 7, 1.0]}
const CAM := Vector3(0, 1.60, 8.6)
const VIEW := Vector3(1.12, -0.38, 0.32)

static var _info := {}

var theme := {}
var shades := []
var time := 0.0


func build(id: String) -> void:
	theme = THEMES[id]
	if _info.is_empty():
		_info = JSON.parse_string(FileAccess.get_file_as_string("res://assets/scenes/scenes.json"))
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
		if not _info[id].has(n):
			continue
		var l: Array = LAYERS[n]
		_plane(id, n, l[0], Mats.make("layer", {"wind": theme.wind * l[2]}), l[1])
	_air(theme.air)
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


## Luz sobre gente: guarda só metade da cor do lugar, para a pele não virar verde nem vermelha.
static func _pale(c: String, k := 1.0) -> Vector3:
	var v := _lin(c, k)
	var y := v.dot(Vector3(0.2126, 0.7152, 0.0722))
	return v.lerp(Vector3(y, y, y), 0.6)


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
		v1 = maxf(v1, inverse_lerp(VIEW.z, VIEW.y, -CAM.y / 11.6)) # daqui para trás já é o campo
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


## Pétala, cinza ou semente levada pelo vento. Um desenho só para todas.
func _air(a: Array) -> void:
	var p := _dots(Color(a[0]), a[1], a[2], 9.0)
	p.emission_box_extents = Vector3(8.5, 1.9, 2.4)
	p.position = Vector3(-a[3].x * 3.0, 1.7, -0.4)
	p.direction = a[3].normalized()
	p.spread = 16.0
	p.initial_velocity_min = a[3].length() * 0.6
	p.initial_velocity_max = a[3].length() * 1.3
	p.angular_velocity_min = -90.0
	p.angular_velocity_max = 90.0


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

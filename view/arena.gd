extends Node3D
## Cenários montados por código. Luta acontece em z = 0; câmera olha de +Z para -Z.

const Mats = preload("res://view/mats.gd")

const THEMES := {
	"clareira": {"name": "Clareira", "sub": "Bosque de outono, fim de tarde",
		"top": "5a6f94", "mid": "e39a72", "low": "ffd79a", "cloud": "f7b996", "sun": Vector2(0.66, 0.60), "sun_size": 0.034, "clouds": 0.55,
		"light": "ffd9a6", "energy": 0.80, "ambient": "8c86b4", "amb": 0.50, "rot": Vector3(-30, 148, 0), "fog": "f0b98c", "fog_d": 0.010,
		"ground": ["8a6844", "7c7440", "c0672f"], "path": 0.0,
		"hills": [["c98f86", 13.0, -58.0, 5.0], ["a96f68", 9.0, -48.0, 6.0], ["7a4f50", 6.0, -38.0, 3.0]]},
	"estrada": {"name": "Estrada", "sub": "Deserto, últimas luzes",
		"top": "3f4b78", "mid": "c8707a", "low": "ffb277", "cloud": "f08f7e", "sun": Vector2(0.36, 0.635), "sun_size": 0.045, "clouds": 0.70,
		"light": "ffc18c", "energy": 0.80, "ambient": "8478ae", "amb": 0.55, "rot": Vector3(-26, -146, 0), "fog": "e89a7c", "fog_d": 0.007,
		"ground": ["5d5660", "b27650", "e3cf9c"], "path": 1.0,
		"hills": [["b0697a", 11.0, -60.0, 0.0], ["8f4f5c", 8.0, -50.0, 0.0], ["a8604e", 2.2, -36.0, 3.0]]},
	"pier": {"name": "Píer", "sub": "Neblina da manhã",
		"top": "8fa4b4", "mid": "c3c4bd", "low": "efdcc0", "cloud": "e6dccb", "sun": Vector2(0.55, 0.50), "sun_size": 0.028, "clouds": 0.62,
		"light": "fff0d6", "energy": 0.72, "ambient": "93a6bd", "amb": 0.52, "rot": Vector3(-38, 160, 0), "fog": "d5d2c6", "fog_d": 0.017,
		"ground": ["8d7a68", "6f6157", "3b3533"], "path": 2.0,
		"hills": [["b7bebd", 8.0, -62.0, 5.0], ["9fabaf", 5.0, -52.0, 4.0]]},
}
const ORDER := ["clareira", "estrada", "pier"]

var theme := {}
var rng := RandomNumberGenerator.new()
var env: Environment
var sun: DirectionalLight3D


func build(id: String) -> void:
	theme = THEMES[id]
	rng.seed = hash(id) & 0xffff
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(theme.fog)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(theme.ambient)
	env.ambient_light_energy = theme.amb
	env.fog_enabled = true
	env.fog_light_color = Color(theme.fog)
	env.fog_density = theme.fog_d
	env.fog_sky_affect = 0.0
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = theme.rot
	# luz principal de frente para o jogador ler o golpe; contraluz pelo rim do shader
	sun.rotation_degrees.y = theme.rot.y - 180.0
	sun.light_color = Color(theme.light)
	sun.light_energy = theme.energy
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 22.0
	sun.shadow_opacity = 0.85
	add_child(sun)
	_quad(Vector2(190, 80), Vector3(0, 21, -72), Mats.make("sky", {"top": Color(theme.top), "mid": Color(theme.mid), "low": Color(theme.low), "cloud": Color(theme.cloud),
		"sun": theme.sun, "sun_size": theme.sun_size, "cloud_amount": theme.clouds}))
	var i := 0
	for h in theme.hills:
		_hill(Color(h[0]), h[1], h[2], h[3], id == "estrada" and i < 2, i)
		i += 1
	if id == "pier":
		_box(Vector3(40, 0.3, 7.2), Vector3(0, -0.15, -0.6), _ground())
		_quad(Vector2(200, 90), Vector3(0, -1.3, -40), Mats.make("water", {"color_a": Color("6d8791"), "color_b": Color("d8d3c4")}), true)
		_pier()
	else:
		_quad(Vector2(120, 60), Vector3(0, 0, -22), _ground(), true)
		if id == "clareira":
			_forest()
		else:
			_road()


func _ground() -> ShaderMaterial:
	return Mats.make("ground", {"color_a": Color(theme.ground[0]), "color_b": Color(theme.ground[1]), "color_c": Color(theme.ground[2]), "path": theme.path, "scatter": 0.8})


func _mi(m: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO, shadow := true, parent: Node3D = self) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.position = pos
	n.rotation = rot
	if not shadow:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n


func _quad(size: Vector2, pos: Vector3, mat: Material, flat := false) -> void:
	var q: PrimitiveMesh
	if flat:
		q = PlaneMesh.new()
	else:
		q = QuadMesh.new()
	q.size = size
	_mi(q, mat, pos, Vector3.ZERO, false)


func _box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _mi(b, mat, pos, rot)


func _cyl(r0: float, r1: float, h: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, seg := 9) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.bottom_radius = r0
	c.top_radius = r1
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	return _mi(c, mat, pos, rot)


func _hill(c: Color, h: float, z: float, bumps: float, mesa: bool, sd: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 160
	var w := 170.0
	var nz := FastNoiseLite.new()
	nz.seed = rng.randi() % 9999 + sd
	nz.frequency = 0.022
	var top := []
	for i in n + 1:
		var x := (float(i) / n - 0.5) * w
		var y := 0.45 + 0.55 * nz.get_noise_1d(x)
		if mesa:
			var q := nz.get_noise_1d(x * 1.6 + 300.0)
			y = 0.18 + 0.72 * smoothstep(0.02, 0.09, q) + 0.18 * smoothstep(0.26, 0.30, q) + 0.02 * nz.get_noise_1d(x * 12.0)
		elif bumps > 0.0:
			y += absf(nz.get_noise_1d(x * 14.0)) * bumps * 0.05 + absf(nz.get_noise_1d(x * 34.0)) * bumps * 0.025
		top.append(Vector3(x, maxf(0.05, y) * h, 0))
	for i in n:
		var a: Vector3 = top[i]
		var b: Vector3 = top[i + 1]
		for v in [[a, 1.0], [b, 1.0], [Vector3(b.x, -3, 0), 0.0], [a, 1.0], [Vector3(b.x, -3, 0), 0.0], [Vector3(a.x, -3, 0), 0.0]]:
			st.set_uv(Vector2(0, v[1] * v[0].y / h))
			st.add_vertex(v[0])
	_mi(st.commit(), Mats.make("hill", {"color_a": c, "color_b": c.lerp(Color(theme.fog), 0.65)}), Vector3(0, 0, z), Vector3.ZERO, false)


## Várias folhas/tufos de uma vez. items: [posição, tamanho, giro, normal]
func _cards(tex: String, items: Array, a: Color, b: Color, sway: float, tuft: bool, shadow: bool) -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	if tuft:
		q.center_offset = Vector3(0, 0.46, 0)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = items.size()
	for i in items.size():
		var it: Array = items[i]
		mm.set_instance_transform(i, Transform3D(Basis.from_euler(it[2]).scaled(Vector3.ONE * it[1]), it[0]))
		mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = Mats.make("leaves", {"leaf": load("res://assets/textures/%s.png" % tex), "color_a": a, "color_b": b, "sway": sway, "tuft": 1.0 if tuft else 0.0, "rim_amount": 0.1})
	if not shadow:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


func _tree(p: Vector3, h: float, mat: Material, leaves: Array, spread := 1.0) -> void:
	var lean := rng.randf_range(-0.06, 0.06)
	_cyl(0.17 * h / 6.0, 0.07 * h / 6.0, h, p + Vector3(0, h * 0.5, 0), mat, Vector3(rng.randf_range(-0.04, 0.04), 0, lean))
	for i in 5:
		var y := h * rng.randf_range(0.45, 0.85)
		var s := -1.0 if i % 2 else 1.0
		var ln := h * rng.randf_range(0.16, 0.28)
		var ang := s * rng.randf_range(0.7, 1.1)
		var c := p + Vector3(-lean * (y - h * 0.5) - sin(ang) * ln * 0.5, y + cos(ang) * ln * 0.5, rng.randf_range(-0.2, 0.2))
		_cyl(0.045 * h / 6.0, 0.02, ln, c, mat, Vector3(0, 0, ang), 5)
	for i in int(30 * spread):
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * h * 0.30 * spread
		var q := p + Vector3(cos(a) * r - lean * h * 0.4, h * rng.randf_range(0.62, 1.12) - r * 0.25, sin(a) * r * 0.7)
		leaves.append([q, rng.randf_range(1.0, 1.9) * h / 6.0, Vector3(rng.randf_range(-0.5, 0.2), rng.randf_range(-0.6, 0.6), rng.randf() * TAU)])


func _rock(p: Vector3, s: float, mat: Material) -> void:
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 7
	m.rings = 4
	var n := _mi(m, mat, p, Vector3(rng.randf(), rng.randf() * 6, rng.randf() * 0.5))
	n.scale = Vector3(s * rng.randf_range(1.0, 1.7), s * 0.75, s)


func _scatter(n: int, z0: float, z1: float, size: Vector2, x := 13.0) -> Array:
	var o := []
	for i in n:
		var z := rng.randf_range(z0, z1)
		o.append([Vector3(rng.randf_range(-x, x) * (1.0 + maxf(0.0, -z) * 0.05), 0, z), rng.randf_range(size.x, size.y), Vector3(0, rng.randf_range(-0.7, 0.7), 0)])
	return o


func _forest() -> void:
	var bark := Mats.flat(Color("5a3f3a"), {"brush_scale": 1.2})
	var birch := Mats.flat(Color("a8988a"), {"brush_scale": 1.4, "pattern": 0.0})
	var l1 := []
	var l2 := []
	var l3 := []
	for i in 9:
		var x := -11.5 + i * 2.9 + rng.randf_range(-0.6, 0.6)
		_tree(Vector3(x, 0, rng.randf_range(-5.4, -3.8)), rng.randf_range(5.4, 7.2), birch if i % 3 == 1 else bark, l1 if i % 2 else l2)
	for i in 15:
		_tree(Vector3(-20 + i * 2.8 + rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-15, -8.5)), rng.randf_range(6.5, 9.5), bark, l3 if i % 3 else l1)
	_cards("leaves", l1, Color("e8893a"), Color("a2402a"), 0.05, false, true)
	_cards("leaves", l2, Color("eebf52"), Color("b5642c"), 0.05, false, true)
	_cards("leaves", l3, Color("d4703a"), Color("8a3b35"), 0.05, false, false)
	_cards("tuft", _scatter(150, -9.0, -1.9, Vector2(0.35, 0.85)), Color("b9a04c"), Color("6e6a34"), 0.05, true, false)
	_cards("tuft", _scatter(26, 1.9, 2.8, Vector2(0.30, 0.55), 8.0), Color("a08a42"), Color("57502c"), 0.05, true, false)
	var litter := []
	for i in 130:
		litter.append([Vector3(rng.randf_range(-9, 9), 0.012, rng.randf_range(-4, 2.4)), rng.randf_range(0.16, 0.36), Vector3(-PI / 2, 0, rng.randf() * TAU)])
	_cards("leaves", litter, Color("d9783a"), Color("8f3f28"), 0.0, false, false)
	var rock := Mats.flat(Color("7f7672"), {"brush_scale": 1.6})
	for r in [[-4.6, -2.3, 0.7], [-3.9, -2.6, 0.45], [5.3, -2.7, 0.95], [1.4, -3.4, 0.5]]:
		_rock(Vector3(r[0], 0.12, r[1]), r[2], rock)
	_cyl(0.24, 0.20, 2.8, Vector3(2.9, 0.22, -2.3), bark, Vector3(0, 0.25, PI / 2 + 0.03), 12)
	# cerca velha
	var wood := Mats.flat(Color("6f5548"), {"brush_scale": 1.5})
	for i in 7:
		_box(Vector3(0.10, 1.0, 0.10), Vector3(-9.5 + i * 1.5, 0.45, -3.2), wood, Vector3(0, 0, rng.randf_range(-0.08, 0.08)))
	for i in 6:
		if i != 3:
			_box(Vector3(1.55, 0.09, 0.05), Vector3(-8.75 + i * 1.5, 0.72, -3.14), wood, Vector3(0, 0, rng.randf_range(-0.05, 0.05)))
	_fall("leaves", 26, Color("e0843c"), 0.16, Vector3(-0.5, -0.8, 0))


func _road() -> void:
	var wood := Mats.flat(Color("5b4240"), {"brush_scale": 1.3})
	var metal := Mats.flat(Color("a7a0a0"), {"brush_scale": 1.3})
	var rust := Mats.flat(Color("8c4a34"), {"brush_scale": 1.0})
	for i in 5:
		var x := -16.0 + i * 7.6
		_cyl(0.12, 0.09, 6.4, Vector3(x, 3.2, -5.4), wood, Vector3(0, 0, rng.randf_range(-0.03, 0.03)))
		_box(Vector3(1.8, 0.12, 0.12), Vector3(x, 5.7, -5.4), wood)
		for k in 3:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for j in 14:
				var t0 := j / 14.0
				var t1 := (j + 1) / 14.0
				var a := Vector3(x + (k - 1) * 0.8 + t0 * 7.6, 5.8 - sin(PI * t0) * 0.75, -5.4)
				var b := Vector3(x + (k - 1) * 0.8 + t1 * 7.6, 5.8 - sin(PI * t1) * 0.75, -5.4)
				var u := Vector3(0, 0.022, 0)
				for v in [a, b, b + u, a, b + u, a + u]:
					st.set_normal(Vector3(0, 0, 1))
					st.add_vertex(v)
			_mi(st.commit(), wood, Vector3.ZERO, Vector3.ZERO, false)
	for i in 14:
		_box(Vector3(0.10, 0.75, 0.10), Vector3(-13 + i * 2.0, 0.37, -3.15), metal)
	_box(Vector3(28, 0.24, 0.05), Vector3(0, 0.62, -3.07), metal)
	_box(Vector3(28, 0.05, 0.08), Vector3(0, 0.62, -3.05), Mats.flat(Color("7f787c")))
	# posto abandonado
	var wall := Mats.flat(Color("c79a78"), {"brush_scale": 0.7})
	_box(Vector3(5.4, 2.6, 3.0), Vector3(6.6, 1.3, -9.5), wall)
	_box(Vector3(6.2, 0.28, 3.8), Vector3(6.6, 2.75, -9.2), rust)
	_box(Vector3(1.5, 1.1, 0.06), Vector3(5.4, 1.45, -7.97), Mats.flat(Color("3e4456")))
	_box(Vector3(0.95, 1.9, 0.06), Vector3(7.8, 0.95, -7.97), Mats.flat(Color("5a3c3a")))
	_cyl(0.09, 0.09, 4.6, Vector3(1.9, 2.3, -7.2), metal)
	_box(Vector3(1.9, 1.15, 0.16), Vector3(1.9, 4.6, -7.2), Mats.flat(Color("d9a441"), {"brush_scale": 1.0}))
	_box(Vector3(1.5, 0.16, 0.18), Vector3(1.9, 4.75, -7.18), rust)
	_box(Vector3(0.9, 0.14, 0.18), Vector3(1.9, 4.42, -7.18), rust)
	var cact := Mats.flat(Color("5d7350"), {"brush_scale": 2.0})
	for c in [[-6.2, -6.4, 2.3], [-9.8, -9.0, 3.0], [12.0, -7.5, 2.6], [-2.6, -11.0, 2.8]]:
		var p := Vector3(c[0], 0, c[1])
		var h: float = c[2]
		_cap(0.17, h, p + Vector3(0, h * 0.5, 0), cact)
		for s in [-1, 1]:
			var y := h * rng.randf_range(0.40, 0.58)
			_cap(0.10, 0.62, p + Vector3(0.26 * s, y, 0), cact, Vector3(0, 0, PI / 2))
			_cap(0.10, h * 0.36, p + Vector3(0.50 * s, y + h * 0.15, 0), cact)
	_cards("tuft", _scatter(90, -13.0, -3.6, Vector2(0.35, 0.8)), Color("d8a45c"), Color("8a5a44"), 0.03, true, false)
	_cards("tuft", _scatter(10, 2.6, 3.0, Vector2(0.3, 0.5), 7.0), Color("a87a4c"), Color("6b463a"), 0.03, true, false)
	var rock := Mats.flat(Color("a8634c"), {"brush_scale": 1.4})
	for i in 12:
		_rock(Vector3(rng.randf_range(-14, 14), 0.1, rng.randf_range(-14, -4.2)), rng.randf_range(0.3, 1.1), rock)
	_fall("dust", 22, Color("f2c79a"), 0.045, Vector3(1.6, -0.05, 0))


func _cap(r: float, h: float, p: Vector3, mat: Material, rot := Vector3.ZERO) -> void:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = maxf(h, r * 2.0)
	c.radial_segments = 9
	c.rings = 3
	_mi(c, mat, p, rot)


func _pier() -> void:
	var wood := Mats.flat(Color("6b5a52"), {"brush_scale": 1.4})
	var dark := Mats.flat(Color("443d3f"), {"brush_scale": 1.4})
	for i in 13:
		_box(Vector3(0.15, 1.15, 0.15), Vector3(-13.2 + i * 2.2, 0.55, -3.9), wood)
	_box(Vector3(30, 0.10, 0.16), Vector3(0, 1.12, -3.9), wood)
	_box(Vector3(30, 0.07, 0.06), Vector3(0, 0.62, -3.86), wood)
	for x in [-7.4, 0.9, 8.6]:
		_cyl(0.075, 0.05, 3.9, Vector3(x, 1.95, -3.7), dark)
		_box(Vector3(0.75, 0.05, 0.05), Vector3(x + 0.33, 3.88, -3.7), dark)
		_cyl(0.20, 0.06, 0.20, Vector3(x + 0.66, 3.75, -3.7), dark)
		var s := SphereMesh.new()
		s.radius = 0.10
		s.height = 0.20
		_mi(s, Mats.make("hill", {"color_a": Color("ffe2a6"), "color_b": Color("ffe2a6"), "grain": 0.0}), Vector3(x + 0.66, 3.60, -3.7), Vector3.ZERO, false)
	# barcos e estacas na névoa
	for b in [[-6.0, -13.0, 1.0], [5.6, -18.0, 1.2], [13.0, -24.0, 1.4]]:
		var p := Vector3(b[0], -1.0, b[1])
		var k: float = b[2]
		_cyl(0.45 * k, 0.85 * k, 0.85 * k, p + Vector3(0, 0.3, 0), Mats.flat(Color("7d4a40")), Vector3.ZERO, 14).scale = Vector3(2.6, 1, 0.9)
		_box(Vector3(1.3, 0.8, 0.9) * k, p + Vector3(-0.5, 1.0, 0) * k, Mats.flat(Color("d6cdbb")))
		_cyl(0.05, 0.03, 3.6 * k, p + Vector3(0.7, 2.2, 0) * k, dark)
	for i in 12:
		_cyl(0.13, 0.11, 2.6, Vector3(rng.randf_range(-16, 16), -0.5, rng.randf_range(-15, -6)), dark, Vector3(0, 0, rng.randf_range(-0.08, 0.08)))
	# caixas, corda, bóia
	var crate := Mats.flat(Color("97775a"), {"brush_scale": 1.6})
	for c in [[-5.2, 0.35, -2.9, 0.7, 0.1], [-4.45, 0.30, -3.0, 0.6, -0.2], [-4.9, 0.95, -2.95, 0.5, 0.4], [5.8, 0.40, -2.8, 0.8, -0.1]]:
		_box(Vector3.ONE * c[3], Vector3(c[0], c[1], c[2]), crate, Vector3(0, c[4], 0))
	var tor := TorusMesh.new()
	tor.inner_radius = 0.22
	tor.outer_radius = 0.36
	tor.rings = 20
	tor.ring_segments = 8
	_mi(tor, Mats.flat(Color("c8553f")), Vector3(3.2, 0.72, -3.78), Vector3(PI / 2, 0, 0))
	for i in 5:
		_puff_card(Vector3(-14 + i * 7, 0.6 + i % 2, -6.0 - (i % 3) * 3.0), Vector2(16, 4.5), 0.34)
	_fall("dust", 14, Color("ffffff"), 0.03, Vector3(0.5, 0.05, 0))


func _puff_card(p: Vector3, size: Vector2, a: float) -> void:
	var q := QuadMesh.new()
	q.size = size
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.disable_fog = true
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(theme.fog, a), Color(theme.fog, a * 0.6), Color(theme.fog, 0)])
	g.offsets = PackedFloat32Array([0, 0.4, 1.0])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	m.albedo_texture = t
	var n := _mi(q, m, p, Vector3.ZERO, false)
	var tw := n.create_tween().set_loops()
	tw.tween_property(n, "position:x", p.x + 2.5, 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(n, "position:x", p.x, 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _fall(kind: String, n: int, c: Color, size: float, v: Vector3) -> void:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * size
	p.mesh = q
	p.amount = n
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(9, 2.6, 2.6)
	p.position = Vector3(-v.x * 4.0, 3.2, -1.2)
	p.direction = v.normalized()
	p.spread = 25.0
	p.initial_velocity_min = v.length() * 0.6
	p.initial_velocity_max = v.length() * 1.2
	p.gravity = Vector3.ZERO
	p.angle_max = 360.0
	p.angular_velocity_min = -90.0
	p.angular_velocity_max = 90.0
	p.color = c
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR if kind == "leaves" else BaseMaterial3D.TRANSPARENCY_ALPHA
	if kind == "leaves":
		var pts := PackedVector3Array([Vector3(-0.5, 0, 0), Vector3(-0.05, 0.22, 0), Vector3(0.5, 0, 0), Vector3(-0.05, -0.22, 0)])
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3(0, 0, 1))
			st.add_vertex(pts[i] * size)
		p.mesh = st.commit()
		m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	else:
		m.albedo_color = Color(1, 1, 1, 0.6)
	p.material_override = m
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)

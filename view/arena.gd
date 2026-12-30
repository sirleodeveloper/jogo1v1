extends Node3D
## Cenários montados por código. Luta acontece em z = 0; câmera olha de +Z para -Z.

const Mats = preload("res://view/mats.gd")
const Lights = preload("res://view/lights.gd")

const THEMES := {
	"clareira": {"name": "Clareira", "sub": "Bosque cultivado no subsolo, luz de serviço",
		"top": "0b0b10", "mid": "1b1a20", "low": "3a3029", "town": Vector2(0.62, 0.72), "fog": "1d1a1c", "fog_d": 0.022,
		"exposure": 0.95, "contrast": 1.05, "sat": 0.74, "dust": "ffdcb0",
		"ground": ["8a6844", "7c7440", "c0672f"], "path": 0.0,
		"hills": [["1f1b20", 13.0, -58.0, 5.0], ["19161a", 9.0, -48.0, 6.0], ["131115", 6.0, -38.0, 3.0]]},
	"estrada": {"name": "Estrada", "sub": "Túnel antigo, posto ainda ligado",
		"top": "0c0a0c", "mid": "1e1819", "low": "42301f", "town": Vector2(0.38, 0.72), "fog": "211a18", "fog_d": 0.020,
		"exposure": 1.0, "contrast": 1.06, "sat": 0.92, "dust": "ffcf9a",
		"ground": ["5d5660", "b27650", "e3cf9c"], "path": 1.0,
		"hills": [["241a1b", 11.0, -60.0, 0.0], ["1c1516", 8.0, -50.0, 0.0], ["161112", 2.2, -36.0, 3.0]]},
	"pier": {"name": "Píer", "sub": "Lago subterrâneo, lâmpadas de vapor",
		"top": "090b0e", "mid": "161b1f", "low": "2b3333", "town": Vector2(0.55, 0.72), "fog": "1a2022", "fog_d": 0.024,
		"exposure": 1.0, "contrast": 1.06, "sat": 0.92, "dust": "dfe8e4",
		"ground": ["8d7a68", "6f6157", "3b3533"], "path": 2.0,
		"hills": [["1c2225", 8.0, -62.0, 5.0], ["151a1d", 5.0, -52.0, 4.0]]},
}
const ORDER := ["clareira", "estrada", "pier"]

var theme := {}
var rng := RandomNumberGenerator.new()
var env: Environment
var ground_mat: ShaderMaterial
var lamps := [] ## luzes ao vivo: {n, e, faulty}
var extras := [] ## peças que a luz leve desliga
var time := 0.0
var flash: OmniLight3D

const GI_ORG := Vector3(-14, 0, -13)
const GI_SIZE := Vector3(28, 6.3, 16.1)
const GI_CELLS := Vector3i(80, 18, 46)
const AO_CELLS := Vector2i(700, 402)


func build(id: String, baking := false) -> void:
	theme = THEMES[id]
	rng.seed = hash(id) & 0xffff
	Mats.world = {} if baking else _load_light(id)
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(theme.fog)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.BLACK
	env.ambient_light_energy = 0.0
	env.fog_enabled = true
	env.fog_light_color = Color(theme.fog)
	env.fog_density = theme.fog_d
	env.fog_sky_affect = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 3.0
	env.tonemap_exposure = theme.exposure
	env.adjustment_contrast = theme.contrast
	env.adjustment_saturation = theme.sat
	we.environment = env
	add_child(we)
	_quad(Vector2(190, 80), Vector3(0, 21, -72), Mats.make("sky", {"top": Color(theme.top), "mid": Color(theme.mid), "low": Color(theme.low), "town": theme.town}))
	var i := 0
	for h in theme.hills:
		_hill(Color(h[0]), h[1], h[2], h[3], id == "estrada" and i < 2, i)
		i += 1
	if id == "pier":
		_box(Vector3(40, 0.3, 7.2), Vector3(0, -0.15, -0.6), _ground())
		_quad(Vector2(200, 90), Vector3(0, -1.3, -40), Mats.make("water", _reflections(id)), true)
		_pier()
	else:
		_quad(Vector2(120, 60), Vector3(0, 0, -22), _ground(), true)
		if id == "clareira":
			_forest()
		else:
			_road()
	if not baking:
		_lights(id)


func _ground() -> ShaderMaterial:
	ground_mat = Mats.make("ground", {"color_a": Color(theme.ground[0]), "color_b": Color(theme.ground[1]), "color_c": Color(theme.ground[2]), "path": theme.path, "scatter": 0.8})
	return ground_mat


func _load_light(id: String) -> Dictionary:
	var raw := FileAccess.get_file_as_bytes("res://assets/light/%s.bin" % id)
	if raw.size() < 8:
		return {}
	var n := GI_CELLS.x * GI_CELLS.y * GI_CELLS.z * 6 * 4
	var d := raw.slice(4).decompress(n + AO_CELLS.x * AO_CELLS.y, FileAccess.COMPRESSION_DEFLATE)
	if d.size() != n + AO_CELLS.x * AO_CELLS.y:
		return {}
	var slices: Array[Image] = []
	var one := GI_CELLS.x * GI_CELLS.y * 4
	for i in GI_CELLS.z * 6:
		slices.append(Image.create_from_data(GI_CELLS.x, GI_CELLS.y, false, Image.FORMAT_RGBA8, d.slice(i * one, (i + 1) * one)))
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RGBA8, GI_CELLS.x, GI_CELLS.y, slices.size(), false, slices)
	var ao := ImageTexture.create_from_image(Image.create_from_data(AO_CELLS.x, AO_CELLS.y, false, Image.FORMAT_L8, d.slice(n)))
	return {"gi_tex": t, "gi_org": GI_ORG, "gi_size": GI_SIZE, "gi_nz": float(GI_CELLS.z), "gi_max": raw.decode_float(0), "ao_tex": ao,
		"ao_rect": Vector4(GI_ORG.x, GI_ORG.z, GI_SIZE.x, GI_SIZE.z)}


func _reflections(id: String) -> Dictionary:
	var p := []
	var c := []
	for l in Lights.SETS[id]:
		if l.fix in ["cone", "bulb"]:
			var k := Color(l.c).srgb_to_linear()
			p.append(Vector4(l.at.x, l.at.y, l.at.z, 0.30 if l.fix == "cone" else 0.45))
			c.append(Vector4(k.r, k.g, k.b, 1))
	while p.size() < 8:
		p.append(Vector4.ZERO)
		c.append(Vector4.ZERO)
	return {"color_a": Color("12181b"), "color_b": Color("2c3839"), "lamp_pos": p, "lamp_col": c}


# ---------------------------------------------------------------- luz

func _lights(id: String) -> void:
	for l in Lights.SETS[id]:
		var first := get_child_count()
		var c := Color(l.c)
		_fixture(l, c)
		if l.get("live", false):
			var n: Light3D
			if l.has("to"):
				var s := SpotLight3D.new()
				s.spot_range = l.r
				s.spot_angle = l.ang
				s.spot_attenuation = l.fall
				s.spot_angle_attenuation = 1.0
				n = s
			else:
				var o := OmniLight3D.new()
				o.omni_range = l.r
				o.omni_attenuation = l.fall
				n = o
			n.light_color = c
			n.light_energy = l.e
			n.position = l.at
			add_child(n)
			if l.has("to"):
				n.basis = Basis.looking_at(l.to, Vector3.RIGHT if absf(l.to.normalized().y) > 0.99 else Vector3.UP)
			n.shadow_bias = 0.12
			n.shadow_normal_bias = 3.0
			n.shadow_blur = 1.6
			n.shadow_opacity = 0.88 if l.get("shadow", 0) == 1 else 0.70
			n.set_meta("shadow", l.get("shadow", 0))
			lamps.append({"n": n, "e": l.e, "faulty": l.get("faulty", false)})
		for i in range(first, get_child_count()):
			get_child(i).set_meta("luz", true)
	flash = OmniLight3D.new()
	flash.light_color = Color("ffc27a")
	flash.omni_range = 5.0
	flash.omni_attenuation = 1.6
	flash.light_energy = 0.0
	flash.visible = false
	flash.set_meta("luz", true)
	add_child(flash)
	set_full(Mats.full)


## Completa: duas sombras, ajuste de cor e facho no ar. Leve: uma sombra e o resto calculado.
func set_full(on: bool) -> void:
	for l in lamps:
		var s: int = l.n.get_meta("shadow")
		l.n.shadow_enabled = s == 1 or (s == 2 and on)
	for x in extras:
		x.visible = on
	env.adjustment_enabled = on
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if on else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	if is_inside_tree():
		_shadow_atlas()


func _shadow_atlas() -> void:
	var v := get_viewport()
	v.positional_shadow_atlas_size = 4096 if Mats.full else 2048
	v.positional_shadow_atlas_16_bits = true
	for q in 4:
		v.set_positional_shadow_atlas_quadrant_subdiv(q, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)


func _ready() -> void:
	_shadow_atlas()


func _process(d: float) -> void:
	time += d
	for l in lamps:
		if l.faulty:
			# mau contato: quase sempre firme, às vezes falha por um instante
			var k := 1.0 - 0.05 * absf(sin(time * 23.0))
			if fmod(time, 7.3) < 0.42:
				k *= 0.45 + 0.55 * float(int(time * 26.0) % 3 != 0)
			l.n.light_energy = l.e * k
	if flash.visible:
		flash.light_energy = move_toward(flash.light_energy, 0.0, d * 13.0)
		flash.visible = flash.light_energy > 0.0


## Clarão de faísca: ilumina os lutadores e o chão por um instante.
func spark(p: Vector3, power: float) -> void:
	flash.position = p + Vector3(0, 0.1, 0.35)
	flash.light_energy = clampf(power * 0.5, 0.6, 1.8)
	flash.visible = true


## Sombra de contato dos pés e do corpo no chão.
func contact(rigs: Array) -> void:
	var v := []
	for r in rigs:
		for i in 2:
			var f: Vector3 = r.foot[i]
			v.append(Vector4(f.x, r.foot_lift[i], f.z, 0.21))
		v.append(Vector4((r.foot[0].x + r.foot[1].x) * 0.5, 0.0, (r.foot[0].z + r.foot[1].z) * 0.5, 0.55))
	while v.size() < 6:
		v.append(Vector4.ZERO)
	if ground_mat:
		ground_mat.set_shader_parameter("feet", v)


func _lit(c: Color, k := 1.0) -> ShaderMaterial:
	return Mats.make("hill", {"color_a": c * k, "color_b": c * k, "grain": 0.0})


func _halo(p: Vector3, c: Color, size: float, k: float) -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE * size
	_mi(q, Mats.make("glow", {"color_a": c, "amount": k}), p, Vector3.ZERO, false)


func _fixture(l: Dictionary, c: Color) -> void:
	var p: Vector3 = l.at
	var iron := Mats.flat(Color("3a3a3c"), {"brush_scale": 2.0})
	var enamel := Mats.flat(Color("4f5a55"), {"brush_scale": 2.0})
	var bulb := SphereMesh.new()
	bulb.radius = 0.075
	bulb.height = 0.15
	bulb.radial_segments = 12
	bulb.rings = 6
	match l.fix:
		"flood":
			_box(Vector3(0.7, 0.35, 0.22), p + Vector3(0, 0.22, 0.2), iron).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"pendant", "cone":
			var tilt := Basis(Quaternion(Vector3.DOWN, (l.to as Vector3).normalized()))
			if l.fix == "pendant":
				var a: Vector3 = l.arm
				var d := p + Vector3(0, 0.22, 0) - a
				var arm := _cyl(0.022, 0.022, d.length(), a + d * 0.5, iron, Vector3.ZERO, 6)
				arm.basis = Basis(Quaternion(Vector3.UP, d.normalized()))
				arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var sh := _cyl(0.24, 0.07, 0.17, p + Vector3(0, 0.12, -0.03), enamel, Vector3(-0.35, 0, 0), 16)
				sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_mi(bulb, _lit(c.lerp(Color.WHITE, 0.55), 1.6), p, Vector3.ZERO, false)
			_halo(p + Vector3(0, 0, 0.10), c, 1.5, 0.55)
			# facho de luz no ar, só onde há poeira
			var cone := CylinderMesh.new()
			cone.top_radius = 0.16
			cone.bottom_radius = 1.75
			cone.height = 3.3
			cone.radial_segments = 28
			cone.rings = 4
			cone.cap_top = false
			cone.cap_bottom = false
			var dir := tilt * Vector3.DOWN
			dir = (dir + Vector3.DOWN * 0.9).normalized()
			var b := _mi(cone, Mats.make("glow", {"color_a": c, "amount": 0.10, "mode": 1.0}), p + dir * 1.65, Vector3.ZERO, false)
			b.basis = Basis(Quaternion(Vector3.DOWN, dir))
			extras.append(b)
			extras.append(_motes(p + dir * 1.5))
		"tube":
			_box(Vector3(1.35, 0.07, 0.16), p + Vector3(0, 0.07, 0), iron)
			var t := CylinderMesh.new()
			t.top_radius = 0.028
			t.bottom_radius = 0.028
			t.height = 1.2
			t.radial_segments = 8
			_mi(t, _lit(c.lerp(Color.WHITE, 0.4), 1.5), p, Vector3(0, 0, PI / 2), false)
			var q := QuadMesh.new()
			q.size = Vector2(3.0, 1.3)
			_mi(q, Mats.make("glow", {"color_a": c, "amount": 0.22}), p + Vector3(0, 0, 0.1), Vector3.ZERO, false)
		"work":
			_box(Vector3(0.20, 0.05, 0.16), p + Vector3(0, -0.10, 0), iron).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_mi(bulb, _lit(c.lerp(Color.WHITE, 0.4), 1.4), p, Vector3.ZERO, false)
			for i in 3:
				_cyl(0.008, 0.008, 0.22, p + Vector3(cos(i * TAU / 3) * 0.10, 0.01, sin(i * TAU / 3) * 0.10), iron, Vector3.ZERO, 4).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_halo(p, c, 0.9, 0.35)
		"bulb":
			_mi(bulb, _lit(c.lerp(Color.WHITE, 0.3), 1.0), p, Vector3.ZERO, false)
			_halo(p, c, 1.6, 0.30)


func _motes(p: Vector3) -> CPUParticles3D:
	var m := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 0.022
	m.mesh = q
	m.amount = 16
	m.lifetime = 8.0
	m.preprocess = 8.0
	m.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = 1.2
	m.position = p
	m.direction = Vector3(1, 0.1, 0)
	m.spread = 180.0
	m.initial_velocity_min = 0.02
	m.initial_velocity_max = 0.09
	m.gravity = Vector3(0, -0.004, 0)
	m.scale_amount_min = 0.5
	var cv := Curve.new()
	cv.add_point(Vector2(0, 0))
	cv.add_point(Vector2(0.2, 1))
	cv.add_point(Vector2(0.8, 1))
	cv.add_point(Vector2(1, 0))
	m.scale_amount_curve = cv
	m.material_override = Mats.make("mote", {"color_a": Color(theme.dust), "glow_mul": 2.2})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


# ---------------------------------------------------------------- peças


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
	_mi(st.commit(), Mats.make("hill", {"color_a": c, "color_b": c.lerp(Color(theme.low), 0.35), "lamps": 0.30 if h > 3.0 else 0.0}), Vector3(0, 0, z), Vector3.ZERO, false)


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
	_box(Vector3(1.5, 1.1, 0.06), Vector3(5.4, 1.45, -7.97), Mats.flat(Color("3e4456"), {"glow": Color("6d7058")}))
	_box(Vector3(0.95, 1.9, 0.06), Vector3(7.8, 0.95, -7.97), Mats.flat(Color("5a3c3a")))
	_cyl(0.09, 0.09, 4.6, Vector3(1.9, 2.3, -7.2), metal)
	_box(Vector3(1.9, 1.15, 0.16), Vector3(1.9, 4.6, -7.2), Mats.flat(Color("d9a441"), {"brush_scale": 1.0, "glow": Color("9a6420")}))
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
		_mi(s, Mats.make("hill", {"color_a": Color("e6f4f2") * 1.6, "color_b": Color("e6f4f2") * 1.6, "grain": 0.0}), Vector3(x + 0.66, 3.60, -3.7), Vector3.ZERO, false)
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
		_puff_card(Vector3(-14 + i * 7, 0.6 + i % 2, -6.0 - (i % 3) * 3.0), Vector2(16, 4.5), 0.30)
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
	if kind == "leaves":
		var pts := PackedVector3Array([Vector3(-0.5, 0, 0), Vector3(-0.05, 0.22, 0), Vector3(0.5, 0, 0), Vector3(-0.05, -0.22, 0)])
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3(0, 0, 1))
			st.add_vertex(pts[i] * size)
		p.mesh = st.commit()
	p.material_override = Mats.make("mote", {"color_a": c, "leaf": 1.0 if kind == "leaves" else 0.0})
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)

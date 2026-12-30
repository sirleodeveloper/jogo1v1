extends Node3D
## Cenários medievais montados por código. A luta acontece em z = 0; a câmera olha de +Z para -Z.

const Mats = preload("res://view/mats.gd")
const Lights = preload("res://view/lights.gd")

## hills: [tipo, cor, altura, z, tremido]. orb: sol ou lua no céu (UV e raio).
const THEMES := {
	"vila": {"name": "Vilarejo", "sub": "Fim de tarde na praça do poço",
		"top": "4a5480", "mid": "a87a80", "low": "f0a468", "cloud": "e6a184", "disc": "ffd9a0", "orb": Vector3(0.63, 0.715, 0.016), "cover": 0.52, "stars": 0.0,
		"fog": "b98c78", "fog_d": 0.011, "exposure": 1.0, "contrast": 1.05, "sat": 0.94, "dust": "ffdcb0",
		"ground": ["6e5641", "7d766c", "6b6a3c"], "path": 1.0,
		"hills": [["mount", "6a6488", 21.0, -66.0, 0.62], ["hill", "6d5c6c", 9.0, -56.0, 0.0], ["trees", "4c4348", 5.0, -40.0, 0.0]]},
	"floresta": {"name": "Floresta", "sub": "Manhã de outono entre pedras antigas",
		"top": "93a7ae", "mid": "bfc6bd", "low": "eddfb9", "cloud": "f2ead2", "disc": "fff2cf", "orb": Vector3(0.58, 0.575, 0.015), "cover": 0.42, "stars": 0.0,
		"fog": "a5a48e", "fog_d": 0.017, "exposure": 1.0, "contrast": 1.08, "sat": 0.90, "dust": "fff0c8",
		"ground": ["76583c", "6d6a3a", "b0602e"], "path": 0.0,
		"hills": [["mount", "9aa8aa", 17.0, -66.0, 0.0], ["trees", "93997f", 13.0, -48.0, 0.0], ["trees", "777d61", 9.5, -34.0, 0.0]]},
	"castelo": {"name": "Castelo", "sub": "Pátio de armas à noite",
		"top": "0f1730", "mid": "1e2a4a", "low": "3d4a68", "cloud": "46557a", "disc": "e2e9f5", "orb": Vector3(0.44, 0.535, 0.017), "cover": 0.44, "stars": 1.0,
		"fog": "2a3450", "fog_d": 0.016, "exposure": 1.12, "contrast": 1.05, "sat": 0.94, "dust": "ffd0a0",
		"ground": ["7c7974", "8f8a81", "45443f"], "path": 2.0,
		"hills": [["mount", "33405f", 24.0, -66.0, 0.55]]},
	"ruinas": {"name": "Ruínas", "sub": "Abadia à beira do lago, luar",
		"top": "1c2a44", "mid": "41597a", "low": "93a8b6", "cloud": "8fa5ba", "disc": "f0f4f2", "orb": Vector3(0.565, 0.560, 0.021), "cover": 0.50, "stars": 0.8,
		"fog": "5b7088", "fog_d": 0.014, "exposure": 1.06, "contrast": 1.05, "sat": 0.92, "dust": "dfe8f0",
		"ground": ["5c615e", "696c67", "424a36"], "path": 2.0,
		"hills": [["mount", "4a5f7c", 22.0, -68.0, 0.50], ["hill", "3f5167", 7.0, -60.0, 0.0], ["trees", "2f3e4c", 4.0, -54.0, 0.0]]},
	"campo": {"name": "Campo aberto", "sub": "Acampamento ao pé da serra",
		"top": "6b8bb4", "mid": "b3bfc2", "low": "f6dca8", "cloud": "fbe9c9", "disc": "fff0c4", "orb": Vector3(0.40, 0.60, 0.014), "cover": 0.50, "stars": 0.0,
		"fog": "d0bd98", "fog_d": 0.008, "exposure": 1.0, "contrast": 1.07, "sat": 0.80, "dust": "fff0c8",
		"ground": ["7a6144", "6b6a3c", "8d7e44"], "path": 3.0,
		"hills": [["mount", "7488a6", 27.0, -68.0, 0.42], ["hill", "8c9374", 10.0, -58.0, 0.0], ["hill", "7f7f50", 6.0, -46.0, 0.0], ["trees", "5e6844", 3.0, -38.0, 0.0]]},
}
const ORDER := ["vila", "floresta", "castelo", "ruinas", "campo"]

var theme := {}
var rng := RandomNumberGenerator.new()
var env: Environment
var ground_mat: ShaderMaterial
var lamps := [] ## luzes ao vivo: {n, e, fire}
var extras := [] ## peças que a luz leve desliga
var time := 0.0
var flash: OmniLight3D
var parts := {} ## peças paradas à espera de virar uma malha só por material

const GI_ORG := Vector3(-14, 0, -13)
const GI_SIZE := Vector3(28, 6.3, 16.1)
const GI_CELLS := Vector3i(80, 18, 46)
const AO_CELLS := Vector2i(700, 402)


func build(id: String, baking := false) -> void:
	theme = THEMES[id]
	rng.seed = hash(id) & 0xffff
	Mats.world = {} if baking else _load_light(id)
	var sk: Array = Lights.SKY[id]
	Mats.world["gi_floor"] = Color(sk[1]).lerp(Color(sk[0]), 0.5) * 0.06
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
	_quad(Vector2(190, 80), Vector3(0, 21, -72), Mats.make("sky", {"top": Color(theme.top), "mid": Color(theme.mid), "low": Color(theme.low), "cloud": Color(theme.cloud),
		"disc": Color(theme.disc), "orb": theme.orb, "cover": theme.cover, "stars": theme.stars}))
	var i := 0
	for h in theme.hills:
		_hill(h[0], Color(h[1]), h[2], h[3], h[4], i)
		i += 1
	if id == "ruinas":
		_box(Vector3(60, 0.5, 11.6), Vector3(0, -0.25, 0.2), _ground())
		_quad(Vector2(200, 90), Vector3(0, -0.9, -40), Mats.make("water", _reflections()), true)
	else:
		_quad(Vector2(120, 60), Vector3(0, 0, -22), _ground(), true)
	match id:
		"vila":
			_village()
		"floresta":
			_forest()
		"castelo":
			_castle()
		"ruinas":
			_ruins()
		"campo":
			_field()
	_flush()
	if not baking:
		_lights(id)
		_flush()


func _reflections() -> Dictionary:
	var u: Vector3 = theme.orb
	var c := Color(theme.disc).srgb_to_linear()
	var p := [Vector4(-95 + 190 * u.x, 61 - 80 * u.y, -72, 0.9)]
	var k := [Vector4(c.r, c.g, c.b, 1)]
	while p.size() < 8:
		p.append(Vector4.ZERO)
		k.append(Vector4.ZERO)
	return {"color_a": Color("22344a"), "color_b": Color("6e8799"), "lamp_pos": p, "lamp_col": k}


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


# ---------------------------------------------------------------- luz

func _lights(id: String) -> void:
	for l in Lights.SETS[id]:
		var c := Color(l.c)
		if l.has("fix"):
			_fixture(l, c)
		if not l.get("live", false):
			continue
		var n: Light3D
		if l.get("sun", false):
			var s := DirectionalLight3D.new()
			s.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
			s.directional_shadow_max_distance = 21.0
			s.directional_shadow_fade_start = 0.85
			n = s
		else:
			var o := OmniLight3D.new()
			o.omni_range = l.r
			o.omni_attenuation = l.fall
			o.position = l.at
			n = o
		n.light_color = c
		n.light_energy = l.e
		add_child(n)
		if l.get("sun", false):
			n.basis = Basis.looking_at(l.to)
		n.shadow_enabled = l.get("shadow", 0) == 1
		n.shadow_bias = 0.06
		n.shadow_normal_bias = 2.0
		n.shadow_blur = 1.4
		n.shadow_opacity = 0.90
		n.set_meta("luz", true)
		lamps.append({"n": n, "e": l.e, "fire": l.has("fix"), "sd": rng.randf() * 9.0})
	flash = OmniLight3D.new()
	flash.light_color = Color("ffc27a")
	flash.omni_range = 2.2
	flash.omni_attenuation = 1.6
	flash.light_energy = 0.0
	flash.visible = false
	flash.set_meta("luz", true)
	add_child(flash)
	set_full(Mats.full)


## Completa: sombra nítida, ajuste de cor, poeira e fachos no ar. Leve: sombra simples e o resto calculado.
func set_full(on: bool) -> void:
	for x in extras:
		x.visible = on
	env.adjustment_enabled = on
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if on else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	RenderingServer.directional_shadow_atlas_set_size(4096 if on else 2048, true)


func _process(d: float) -> void:
	time += d
	for l in lamps:
		if l.fire:
			var t: float = time + l.sd
			l.n.light_energy = l.e * (0.90 + 0.07 * sin(t * 7.3) * sin(t * 3.1) + 0.05 * sin(t * 13.7 + 1.0))
	if flash.visible:
		flash.light_energy = move_toward(flash.light_energy, 0.0, d * 5.0)
		flash.visible = flash.light_energy > 0.0


## Clarão curto e pequeno no ponto em que o aço se encontra.
func spark(p: Vector3, power: float) -> void:
	flash.position = p + Vector3(0, 0.05, 0.25)
	flash.light_energy = clampf(power, 0.0, 0.5)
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


func _halo(p: Vector3, c: Color, size: float, k: float) -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE * size
	_mi(q, Mats.make("glow", {"color_a": c, "amount": k}), p, Vector3.ZERO, false).set_meta("luz", true)


func _flame(p: Vector3, w: float, h: float) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(w, h)
	q.center_offset = Vector3(0, h * 0.42, 0)
	_mi(q, Mats.make("flame", {"seed_": rng.randf() * 7.0}), p, Vector3.ZERO, false).set_meta("luz", true)


func _fixture(l: Dictionary, c: Color) -> void:
	var p: Vector3 = l.at
	var iron := _mat("ferro", "35322f", {"brush_scale": 2.0, "spec_amount": 0.15})
	var wood := _mat("haste", "54402f", {"brush_scale": 2.0})
	var ember := _mat("brasa", "3a1c12", {"glow": Color("d2551c"), "brush_scale": 6.0})
	match l.fix:
		"torch":
			_cyl(0.045, 0.035, p.y - 0.10, Vector3(p.x, (p.y - 0.10) * 0.5, p.z), wood, Vector3.ZERO, 7, false)
			_cyl(0.045, 0.075, 0.18, p + Vector3(0, -0.12, 0), iron, Vector3.ZERO, 8, false)
			_flame(p + Vector3(0, -0.05, 0), 0.26, 0.52)
			_halo(p + Vector3(0, 0.12, 0.05), c, 1.5, 0.30)
		"wall":
			_cyl(0.022, 0.022, 0.30, p + Vector3(0, -0.26, -0.13), iron, Vector3(-1.0, 0, 0), 6, false)
			_cyl(0.030, 0.045, 0.34, p + Vector3(0, -0.20, 0), wood, Vector3(0.18, 0, 0), 7, false)
			_cyl(0.045, 0.070, 0.12, p + Vector3(0, -0.06, 0.02), iron, Vector3(0.18, 0, 0), 8, false)
			_flame(p + Vector3(0, -0.02, 0.03), 0.26, 0.54)
			_halo(p + Vector3(0, 0.12, 0.06), c, 1.7, 0.34)
		"brazier":
			for i in 3:
				var a := i * TAU / 3.0 + 0.5
				_cyl(0.020, 0.020, 0.98, Vector3(p.x + cos(a) * 0.16, 0.45, p.z + sin(a) * 0.16), iron, Vector3(sin(a) * -0.20, 0, cos(a) * 0.20), 5)
			_cyl(0.13, 0.27, 0.20, Vector3(p.x, 0.92, p.z), iron, Vector3.ZERO, 14)
			_cyl(0.23, 0.23, 0.05, Vector3(p.x, 1.01, p.z), ember, Vector3.ZERO, 12, false)
			for k in [[-0.08, 0.30, 0.44], [0.09, 0.28, 0.40], [0.0, 0.34, 0.60]]:
				_flame(Vector3(p.x + k[0], 1.02, p.z + 0.02), k[1], k[2])
			_halo(p + Vector3(0, 0.15, 0.10), c, 2.0, 0.34)
		"camp":
			var rock := _mat("pedra_fogo", "6f6a62", {"brush_scale": 2.0})
			for i in 9:
				var a := i * TAU / 9.0
				_rock(Vector3(p.x + cos(a) * 0.42, 0.05, p.z + sin(a) * 0.34), 0.17, rock)
			for i in 5:
				var a := i * TAU / 5.0
				_cyl(0.045, 0.035, 0.62, Vector3(p.x + cos(a) * 0.13, 0.17, p.z + sin(a) * 0.12), wood, Vector3(sin(a) * -0.95, 0, cos(a) * 0.95), 6)
			_cyl(0.20, 0.10, 0.06, Vector3(p.x, 0.05, p.z), ember, Vector3.ZERO, 9, false)
			for k in [[-0.10, 0.30, 0.46], [0.11, 0.30, 0.42], [0.0, 0.38, 0.72]]:
				_flame(Vector3(p.x + k[0], 0.10, p.z + 0.03), k[1], k[2])
			_halo(p + Vector3(0, 0.05, 0.10), c, 1.9, 0.30)
		"lantern":
			for y in [-0.13, 0.11]:
				_box(Vector3(0.18, 0.025, 0.18), p + Vector3(0, y, 0), iron, Vector3.ZERO, false)
			for i in 4:
				_box(Vector3(0.014, 0.24, 0.014), p + Vector3(0.075 * (1 if i % 2 else -1), 0, 0.075 * (1 if i < 2 else -1)), iron, Vector3.ZERO, false)
			_cyl(0.11, 0.02, 0.08, p + Vector3(0, 0.16, 0), iron, Vector3.ZERO, 4, false)
			_flame(p + Vector3(0, -0.10, 0), 0.09, 0.18)
			_halo(p, c, 1.1, 0.34)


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
	m.material_override = Mats.make("mote", {"color_a": Color(theme.dust), "glow_mul": 1.6})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.set_meta("luz", true)
	add_child(m)
	return m


## Facho de sol entre as copas.
func _shaft(p: Vector3, dir: Vector3, w: float, k: float) -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = w * 0.6
	cone.bottom_radius = w
	cone.height = 7.0
	cone.radial_segments = 20
	cone.rings = 4
	cone.cap_top = false
	cone.cap_bottom = false
	var b := _mi(cone, Mats.make("glow", {"color_a": Color(theme.dust), "amount": k, "mode": 1.0}), p, Vector3.ZERO, false)
	b.basis = Basis(Quaternion(Vector3.DOWN, dir.normalized()))
	b.set_meta("luz", true)
	extras.append(b)


# ---------------------------------------------------------------- peças

var cache := {}


## Material com nome: a mesma tinta é uma só, e as peças dela viram uma malha.
func _mat(id: String, c: String, extra := {}) -> ShaderMaterial:
	if not cache.has(id):
		cache[id] = Mats.flat(Color(c), extra)
	return cache[id]


func _static(m: PrimitiveMesh, mat: Material, xf: Transform3D, shadow := true) -> void:
	var k := [mat, shadow]
	if not parts.has(k):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		parts[k] = st
	parts[k].append_from(m, 0, xf)


func _flush() -> void:
	for k in parts:
		_mi(parts[k].commit(), k[0], Vector3.ZERO, Vector3.ZERO, k[1])
	parts.clear()


func _mi(m: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO, shadow := true) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.position = pos
	n.rotation = rot
	if not shadow:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


func _quad(size: Vector2, pos: Vector3, mat: Material, flat := false) -> void:
	var q: PrimitiveMesh
	if flat:
		q = PlaneMesh.new()
	else:
		q = QuadMesh.new()
	q.size = size
	_mi(q, mat, pos, Vector3.ZERO, false)


func _box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO, shadow := true) -> void:
	var b := BoxMesh.new()
	b.size = size
	_static(b, mat, Transform3D(Basis.from_euler(rot), pos), shadow)


func _cyl(r0: float, r1: float, h: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, seg := 9, shadow := true) -> void:
	var c := CylinderMesh.new()
	c.bottom_radius = r0
	c.top_radius = r1
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	_static(c, mat, Transform3D(Basis.from_euler(rot), pos), shadow)


func _prism(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> void:
	var p := PrismMesh.new()
	p.size = size
	_static(p, mat, Transform3D(Basis.from_euler(rot), pos))


func _rock(p: Vector3, s: float, mat: Material) -> void:
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 7
	m.rings = 4
	_static(m, mat, Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf() * 6, rng.randf() * 0.5)) * Basis.from_scale(Vector3(s * rng.randf_range(1.0, 1.7), s * 0.75, s)), p))


func _hill(kind: String, c: Color, h: float, z: float, snow: float, sd: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 320 if kind == "trees" else 200
	var w := 170.0
	var nz := FastNoiseLite.new()
	nz.seed = rng.randi() % 9999 + sd
	nz.frequency = 0.022
	var top := []
	for i in n + 1:
		var x := (float(i) / n - 0.5) * w
		var y := 0.45 + 0.55 * nz.get_noise_1d(x)
		match kind:
			"mount":
				# picos: dobra o ruído para criar cristas
				var a := 1.0 - absf(nz.get_noise_1d(x * 0.75 + 50.0)) * 1.9
				var b := 1.0 - absf(nz.get_noise_1d(x * 2.3 + 900.0)) * 2.0
				y = 0.26 + 0.46 * a + 0.20 * b + 0.05 * nz.get_noise_1d(x * 9.0) + 0.03 * nz.get_noise_1d(x * 26.0)
			"trees":
				# copas: uma dentada por árvore
				var t := x * (1.1 + 0.4 * sd)
				var f := absf(fposmod(t, 1.0) - 0.5) * 2.0
				var r := absf(sin(floor(t) * 91.7) * 43.7)
				y = 0.45 + 0.25 * nz.get_noise_1d(x) + (0.16 + 0.22 * (r - floorf(r))) * (1.0 - f)
		top.append(Vector3(x, maxf(0.05, y) * h, 0))
	for i in n:
		var a: Vector3 = top[i]
		var b: Vector3 = top[i + 1]
		for v in [[a, 1.0], [b, 1.0], [Vector3(b.x, -3, 0), 0.0], [a, 1.0], [Vector3(b.x, -3, 0), 0.0], [Vector3(a.x, -3, 0), 0.0]]:
			st.set_uv(Vector2(0, v[1] * v[0].y / h))
			st.add_vertex(v[0])
	var base := c.lerp(Color(theme.low), 0.45 if kind == "mount" else 0.30)
	_mi(st.commit(), Mats.make("hill", {"color_a": c, "color_b": base, "snow": snow, "snow_c": Color(theme.cloud).lerp(Color("f2f2f4"), 0.45) * (0.55 if theme.stars > 0.0 else 1.0)}), Vector3(0, 0, z), Vector3.ZERO, false)


## Castelo ao longe, em silhueta.
func _far_castle(p: Vector3, k: float, c: Color, lit: float) -> void:
	var m := Mats.make("hill", {"color_a": c, "color_b": c.lerp(Color(theme.low), 0.25), "lamps": lit})
	for b in [[-5.0, 3.6, 2.2], [-2.2, 2.4, 4.4], [0.6, 6.2, 2.6], [2.6, 2.6, 3.0], [5.0, 4.4, 2.0]]:
		_box(Vector3(b[2], b[1], 1.0) * k, p + Vector3(b[0], b[1] * 0.5, 0) * k, m, Vector3.ZERO, false)
		var n := int(b[2] / 0.45)
		for i in n:
			if i % 2 == 0:
				_box(Vector3(0.38, 0.40, 1.0) * k, p + Vector3(b[0] - b[2] * 0.5 + 0.22 + i * 0.45, b[1] + 0.18, 0) * k, m, Vector3.ZERO, false)
	for t in [[0.6, 6.2, 1.5], [-5.0, 3.6, 1.3]]:
		_cyl(t[2] * k, 0.02, 2.4 * k, p + Vector3(t[0], t[1] + 1.2, 0) * k, m, Vector3.ZERO, 10, false)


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


func _scatter(n: int, z0: float, z1: float, size: Vector2, x := 13.0) -> Array:
	var o := []
	for i in n:
		var z := rng.randf_range(z0, z1)
		o.append([Vector3(rng.randf_range(-x, x) * (1.0 + maxf(0.0, -z) * 0.05), 0, z), rng.randf_range(size.x, size.y), Vector3(0, rng.randf_range(-0.7, 0.7), 0)])
	return o


## Pinheiro: tronco e camadas de galhos caídos.
func _pine(p: Vector3, h: float, mat: Material, leaves: Array) -> void:
	_cyl(0.13 * h / 6.0, 0.03, h, p + Vector3(0, h * 0.5, 0), mat, Vector3(0, 0, rng.randf_range(-0.03, 0.03)), 7)
	for i in 34:
		var t := i / 34.0
		var y := lerpf(0.20, 1.02, t)
		var r := (1.0 - t) * h * 0.20 * rng.randf_range(0.6, 1.0)
		var a := rng.randf() * TAU
		leaves.append([p + Vector3(cos(a) * r, h * y, sin(a) * r * 0.7), lerpf(1.7, 0.6, t) * h / 6.0, Vector3(-0.4, rng.randf_range(-0.7, 0.7), PI * 0.5 + rng.randf_range(-0.5, 0.5) + (0.6 if cos(a) > 0 else -0.6))])


func _barrel(p: Vector3, s := 1.0) -> void:
	var w := _mat("barril", "6b4a30", {"brush_scale": 2.0})
	var i := _mat("aro", "3b3733", {"brush_scale": 2.0})
	_cyl(0.24 * s, 0.30 * s, 0.40 * s, p + Vector3(0, 0.20 * s, 0), w, Vector3.ZERO, 12)
	_cyl(0.30 * s, 0.24 * s, 0.40 * s, p + Vector3(0, 0.60 * s, 0), w, Vector3.ZERO, 12)
	for y in [0.12, 0.34, 0.50, 0.70]:
		var r: float = 0.30 - absf(y - 0.40) * 0.15 + 0.006
		_cyl(r * s, r * s, 0.035 * s, p + Vector3(0, y * s, 0), i, Vector3.ZERO, 12)


func _crate(p: Vector3, s: float, yaw: float) -> void:
	_box(Vector3.ONE * s, p + Vector3(0, s * 0.5, 0), _mat("caixa", "7d6145", {"brush_scale": 1.6}), Vector3(0, yaw, 0))
	for y in [0.06, 0.94]:
		_box(Vector3(s * 1.04, s * 0.12, s * 1.04), p + Vector3(0, s * y, 0), _mat("ripa", "5d4632", {"brush_scale": 1.6}), Vector3(0, yaw, 0))


## Fardo de feno.
func _hay(p: Vector3, s: float, yaw: float) -> void:
	_box(Vector3(1.1, 0.55, 0.6) * s, p + Vector3(0, 0.27 * s, 0), _mat("feno", "b39248", {"brush_scale": 4.0, "pattern": 2.0, "color_c": Color("8b6f34")}), Vector3(0, yaw, 0))


## Pano pendurado que balança com o vento.
func _banner(p: Vector3, w: float, h: float, c: String, trim: String, pole := 0.0) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 8
	for i in n:
		for j in 6:
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var u: float = (j + q[0]) / 6.0
				var v: float = (i + q[1]) / float(n)
				# ponta em rabo de andorinha
				var y := -h * v * (1.0 - 0.18 * (1.0 - absf(u * 2.0 - 1.0)) * v)
				var edge := 1.0 if u < 0.01 or u > 0.99 or v > 0.99 or absf(u - 0.5) < 0.01 else 0.0
				st.set_normal(Vector3(0, 0, 1))
				st.set_color(Color(0, 0, edge))
				st.add_vertex(Vector3((u - 0.5) * w, y, 0.03 * sin(u * 9.0)))
	var m := Mats.make("cloth", {"color_a": Color(c), "color_b": Color(c), "color_c": Color(trim), "pattern": 7.0, "brush_scale": 2.0, "sway_top": 0.001, "sway_len": h, "sway": Vector3(0.05, 0.0, 0.10)})
	_mi(st.commit(), m, p)
	var wood := _mat("mastro", "57412e", {"brush_scale": 2.0})
	_cyl(0.022, 0.022, w + 0.16, p + Vector3(0, 0.01, 0), wood, Vector3(0, 0, PI / 2), 6)
	if pole > 0.0:
		_cyl(0.045, 0.030, pole, Vector3(p.x - w * 0.5 - 0.05, pole * 0.5, p.z), wood, Vector3.ZERO, 7)


## Casa de enxaimel: base de pedra, reboco, vigas, telhado, janelas acesas.
func _house(p: Vector3, w: float, h: float, d: float, roof: String, two := false) -> void:
	var stone := _mat("base", "77706a", {"pattern": 1.0, "color_c": Color("4c4641"), "brush_scale": 1.4})
	var wall := _mat("reboco", "c3b08e", {"brush_scale": 0.7})
	var beam := _mat("viga", "4b3728", {"brush_scale": 1.6})
	var rf := _mat("telha" + roof, roof, {"pattern": 8.0, "brush_scale": 1.2})
	var glass := _mat("janela", "5b4a34", {"glow": Color("e08e3c"), "brush_scale": 1.5})
	var door := _mat("porta", "5a3f2b", {"pattern": 2.0, "color_c": Color("442f20"), "brush_scale": 1.5})
	var z := p.z + d * 0.5
	_box(Vector3(w + 0.12, 0.60, d + 0.12), p + Vector3(0, 0.30, 0), stone)
	_box(Vector3(w, h - 0.6, d), p + Vector3(0, 0.6 + (h - 0.6) * 0.5, 0), wall)
	var bays := int(w / 1.05)
	for i in bays + 1:
		_box(Vector3(0.14, h - 0.6, 0.07), Vector3(p.x - w * 0.5 + 0.07 + i * (w - 0.14) / bays, 0.6 + (h - 0.6) * 0.5, z + 0.02), beam)
	var rows := [0.66, h * 0.5 + 0.25, h - 0.08] if two else [0.66, h - 0.08]
	for y in rows:
		_box(Vector3(w + 0.10, 0.15, 0.09), Vector3(p.x, y, z + 0.03), beam)
	var step := (w - 0.14) / bays
	var dr := rng.randi() % bays
	for i in bays:
		var x := p.x - w * 0.5 + 0.07 + (i + 0.5) * step
		if i == dr:
			_box(Vector3(0.78, 1.72, 0.10), Vector3(x, 0.86, z + 0.07), door)
			_box(Vector3(0.94, 0.12, 0.14), Vector3(x, 1.78, z + 0.07), beam)
			_box(Vector3(1.1, 0.14, 0.4), Vector3(x, 0.07, z + 0.24), stone)
		elif i % 2 == dr % 2:
			_box(Vector3(0.56, 0.60, 0.05), Vector3(x, 1.52, z + 0.03), glass)
			for q in [[0.04, 0.60, 0.0, 0.0], [0.56, 0.04, 0.0, 0.0], [0.66, 0.07, 0.0, -0.33], [0.66, 0.07, 0.0, 0.33]]:
				_box(Vector3(q[0], q[1], 0.09), Vector3(x + q[2], 1.52 + q[3], z + 0.04), beam)
			for s in [-1, 1]:
				_box(Vector3(0.20, 0.62, 0.04), Vector3(x + 0.42 * s, 1.52, z + 0.09), door, Vector3(0, -0.5 * s, 0))
		else:
			_box(Vector3(0.11, step * 1.25, 0.06), Vector3(x, 0.6 + (h - 0.6) * (0.25 if two else 0.5), z + 0.015), beam, Vector3(0, 0, 0.75 if i % 4 < 2 else -0.75))
		if two:
			if i % 2:
				_box(Vector3(0.50, 0.56, 0.05), Vector3(x, h * 0.75 + 0.18, z + 0.03), glass)
				_box(Vector3(0.04, 0.56, 0.09), Vector3(x, h * 0.75 + 0.18, z + 0.04), beam)
				_box(Vector3(0.62, 0.06, 0.09), Vector3(x, h * 0.75 - 0.12, z + 0.04), beam)
			else:
				_box(Vector3(0.10, 1.25, 0.06), Vector3(x, h * 0.75 + 0.1, z + 0.015), beam, Vector3(0, 0, 0.7))
	# telhado de duas águas com a empena para os lados
	var rh := d * 0.62
	var sl := sqrt(rh * rh + pow(d * 0.5 + 0.35, 2.0))
	var an := atan2(rh, d * 0.5 + 0.35)
	for s in [-1, 1]:
		_box(Vector3(w + 0.7, 0.12, sl), p + Vector3(0, h + rh * 0.5 - 0.08, s * (d * 0.25 + 0.17)), rf, Vector3(an * s, 0, 0))
	_prism(Vector3(d, rh, w - 0.05), p + Vector3(0, h + rh * 0.5 - 0.1, 0), wall, Vector3(0, PI / 2, 0))
	_box(Vector3(w + 0.8, 0.14, 0.18), p + Vector3(0, h + rh - 0.02, 0), beam)
	_box(Vector3(0.55, 1.5, 0.55), p + Vector3(w * 0.28, h + rh * 0.75, -d * 0.1), stone)


func _village() -> void:
	_far_castle(Vector3(-15, 5.2, -55), 1.15, Color("574a5e"), 0.25)
	_house(Vector3(-7.4, 0, -8.0), 5.2, 2.7, 3.8, "7a4a38")
	_house(Vector3(0.2, 0, -10.6), 4.4, 4.5, 4.0, "665a4c", true)
	_house(Vector3(8.0, 0, -8.2), 5.4, 2.8, 4.0, "7a4a38")
	_house(Vector3(-14.5, 0, -12.5), 5.0, 2.7, 3.8, "665a4c")
	_house(Vector3(15.5, 0, -12.0), 5.0, 4.4, 3.8, "7a4a38", true)
	_house(Vector3(20.5, 0, -7.5), 6.4, 2.8, 4.0, "665a4c")
	# poço
	var stone := _mat("base", "77706a", {"pattern": 1.0, "color_c": Color("4c4641"), "brush_scale": 1.4})
	var wood := _mat("viga", "4b3728", {"brush_scale": 1.6})
	var w := Vector3(-1.6, 0, -4.6)
	_cyl(0.70, 0.66, 0.72, w + Vector3(0, 0.36, 0), stone, Vector3.ZERO, 14)
	_cyl(0.52, 0.52, 0.02, w + Vector3(0, 0.725, 0), _mat("fundo", "17140f"), Vector3.ZERO, 14, false)
	for s in [-1, 1]:
		_box(Vector3(0.10, 1.75, 0.10), w + Vector3(0.62 * s, 0.98, 0), wood)
		_box(Vector3(1.6, 0.07, 0.72), w + Vector3(0, 1.95, 0.27 * s), _mat("telha7a4a38", "7a4a38"), Vector3(0.75 * s, 0, 0))
	_cyl(0.06, 0.06, 1.25, w + Vector3(0, 1.45, 0), wood, Vector3(0, 0, PI / 2), 8)
	_cyl(0.012, 0.012, 0.45, w + Vector3(0.05, 1.22, 0), _mat("corda", "9a855f"), Vector3.ZERO, 5)
	_cyl(0.11, 0.14, 0.22, w + Vector3(0.05, 0.92, 0), _mat("barril", "6b4a30", {"brush_scale": 2.0}), Vector3.ZERO, 10)
	# carroça com feno
	var c := Vector3(5.0, 0, -4.3)
	_box(Vector3(1.9, 0.10, 0.95), c + Vector3(0, 0.72, 0), wood)
	for s in [-1, 1]:
		_box(Vector3(1.9, 0.30, 0.05), c + Vector3(0, 0.92, 0.47 * s), _mat("ripa", "5d4632", {"brush_scale": 1.6}))
		var t := TorusMesh.new()
		t.inner_radius = 0.42
		t.outer_radius = 0.50
		t.rings = 22
		t.ring_segments = 6
		_static(t, wood, Transform3D(Basis(Vector3.RIGHT, PI / 2), c + Vector3(0.2, 0.50, 0.58 * s)))
		for i in 4:
			_box(Vector3(0.90, 0.05, 0.05), c + Vector3(0.2, 0.50, 0.58 * s), wood, Vector3(0, 0, i * PI / 4))
	_box(Vector3(1.5, 0.07, 0.07), c + Vector3(-1.6, 0.55, 0.25), wood, Vector3(0, 0, 0.25))
	_box(Vector3(1.5, 0.07, 0.07), c + Vector3(-1.6, 0.55, -0.25), wood, Vector3(0, 0, 0.25))
	_hay(c + Vector3(-0.2, 0.78, 0), 1.1, 0.1)
	_hay(c + Vector3(0.45, 1.15, 0.05), 0.85, -0.2)
	for b in [[-9.9, -4.9, 1.0], [-9.2, -5.3, 1.05], [7.9, -5.3, 1.0], [3.0, -7.6, 0.95]]:
		_barrel(Vector3(b[0], 0, b[1]), b[2])
	_crate(Vector3(-5.2, 0, -5.4), 0.62, 0.2)
	_crate(Vector3(-4.6, 0, -5.7), 0.50, -0.3)
	_hay(Vector3(9.2, 0, -5.2), 1.0, 0.3)
	_banner(Vector3(1.95, 3.95, -8.45), 0.55, 1.3, "7a2f2a", "c0a060")
	var l1 := []
	var bark := _mat("casca", "4a3a30", {"brush_scale": 1.2})
	_tree(Vector3(-4.0, 0, -11.5), 7.0, bark, l1)
	_tree(Vector3(11.8, 0, -10.8), 7.6, bark, l1)
	_cards("leaves", l1, Color("a8803c"), Color("5f5230"), 0.05, false, true)
	_cards("tuft", _scatter(80, -9.0, -2.9, Vector2(0.25, 0.6)), Color("8a8048"), Color("4d4a2a"), 0.04, true, false)
	_cards("tuft", _scatter(14, 2.3, 3.0, Vector2(0.25, 0.45), 8.0), Color("7a7040"), Color("454226"), 0.04, true, false)
	_fall("dust", 16, Color("ffd9a8"), 0.03, Vector3(0.6, 0.05, 0))
	for x in [-3.6, 2.8]:
		extras.append(_motes(Vector3(x, 1.4, -2.6)))


func _forest() -> void:
	var bark := _mat("casca", "4f3b30", {"brush_scale": 1.2})
	var birch := _mat("betula", "aca08e", {"brush_scale": 1.4})
	var l1 := []
	var l2 := []
	var l3 := []
	var pn := []
	for i in 8:
		var x := -11.8 + i * 3.3 + rng.randf_range(-0.6, 0.6)
		var z := rng.randf_range(-6.4, -4.4)
		if i in [2, 6]:
			_pine(Vector3(x, 0, z - 0.8), rng.randf_range(6.5, 8.0), bark, pn)
		else:
			_tree(Vector3(x, 0, z), rng.randf_range(5.6, 7.4), birch if i % 3 == 1 else bark, l1 if i % 2 else l2)
	for i in 18:
		var p := Vector3(-22 + i * 2.7 + rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-19, -9.0))
		if i % 3 == 0:
			_pine(p, rng.randf_range(8.0, 11.0), bark, pn)
		else:
			_tree(p, rng.randf_range(7.0, 10.0), bark, l3)
	_cards("leaves", l1, Color("d8833a"), Color("8f4428"), 0.05, false, true)
	_cards("leaves", l2, Color("d6ab4a"), Color("8f6430"), 0.05, false, true)
	_cards("leaves", l3, Color("b57a42"), Color("7d5a38"), 0.05, false, false)
	_cards("leaves", pn, Color("566a48"), Color("2f4034"), 0.03, false, true)
	_cards("tuft", _scatter(160, -10.0, -1.9, Vector2(0.35, 0.85)), Color("a08f48"), Color("565a30"), 0.05, true, false)
	_cards("tuft", _scatter(26, 1.9, 2.8, Vector2(0.30, 0.55), 8.0), Color("867a3c"), Color("484a26"), 0.05, true, false)
	var litter := []
	for i in 140:
		litter.append([Vector3(rng.randf_range(-9, 9), 0.012, rng.randf_range(-4, 2.4)), rng.randf_range(0.16, 0.36), Vector3(-PI / 2, 0, rng.randf() * TAU)])
	_cards("leaves", litter, Color("c4703a"), Color("7d3f28"), 0.0, false, false)
	# círculo de pedras antigas
	var rock := _mat("menir", "7d7c74", {"brush_scale": 1.1})
	var moss := _mat("musgo", "646a42", {"brush_scale": 1.6})
	for r in [[-7.4, -4.4, 2.0, 0.10], [-5.4, -5.6, 2.5, -0.06], [-0.9, -5.6, 2.8, 0.04], [2.0, -5.3, 2.3, -0.12], [7.0, -4.9, 2.1, 0.09]]:
		var h: float = r[2]
		_box(Vector3(0.75, h, 0.45), Vector3(r[0], h * 0.46, r[1]), rock, Vector3(0.05, r[3] * 6.0, r[3]))
		_box(Vector3(0.58, 0.35, 0.36), Vector3(r[0] - r[3] * h * 0.4, h * 0.96, r[1]), rock, Vector3(0.1, r[3] * 6.0 + 0.3, r[3] + 0.18))
		_rock(Vector3(r[0], 0.08, r[1] + 0.20), 0.62, moss)
	_box(Vector3(2.9, 0.42, 0.55), Vector3(0.55, 2.62, -5.45), rock, Vector3(0, 0.10, -0.12))
	for r in [[-5.0, -2.7, 0.55], [5.9, -2.9, 0.8], [1.5, -3.9, 0.45], [9.2, -3.6, 0.9]]:
		_rock(Vector3(r[0], 0.12, r[1]), r[2], rock)
	_cyl(0.24, 0.20, 2.6, Vector3(3.0, 0.20, -3.0), bark, Vector3(0, 0.25, PI / 2 + 0.03), 12)
	# estaca com a lanterna, manta e alforje do acampamento
	_box(Vector3(0.10, 2.0, 0.10), Vector3(4.95, 1.0, -3.42), bark, Vector3(0, 0, 0.05))
	_box(Vector3(0.45, 0.07, 0.07), Vector3(4.78, 1.95, -3.40), bark)
	_cyl(0.13, 0.13, 0.75, Vector3(-4.35, 0.14, -3.3), _mat("manta", "6b3f34", {"pattern": 2.0, "color_c": Color("4a2c26"), "brush_scale": 3.0}), Vector3(0, 0.6, PI / 2), 10)
	var sun: Vector3 = Lights.SETS.floresta[0].to
	for s in [[-5.5, -5.0, 0.55, 0.16], [-1.0, -4.0, 0.75, 0.18], [3.6, -5.5, 0.60, 0.16], [8.0, -4.5, 0.70, 0.15]]:
		_shaft(Vector3(s[0], 3.2, s[1]), sun, s[2], s[3])
	extras.append(_motes(Vector3(-1.5, 1.6, -1.6)))
	extras.append(_motes(Vector3(2.8, 1.8, -1.8)))
	_fall("leaves", 26, Color("d07f3c"), 0.14, Vector3(-0.5, -0.8, 0))


## Muralha com ameias. seteiras a cada tanto.
func _wall(x0: float, x1: float, z: float, h: float, mat: Material, cap: Material) -> void:
	var w := x1 - x0
	_box(Vector3(w, h, 1.0), Vector3((x0 + x1) * 0.5, h * 0.5, z), mat)
	_box(Vector3(w, 0.14, 1.16), Vector3((x0 + x1) * 0.5, h, z), cap)
	var n := int(w / 0.95)
	for i in n:
		if i % 2 == 0:
			_box(Vector3(0.72, 0.62, 0.45), Vector3(x0 + (i + 0.5) * w / n, h + 0.38, z + 0.30), mat)


func _tower(p: Vector3, r: float, h: float, mat: Material, cap: Material, roof: Material) -> void:
	_cyl(r * 1.10, r, h, p + Vector3(0, h * 0.5, 0), mat, Vector3.ZERO, 18)
	_cyl(r * 1.02, r * 1.22, 0.45, p + Vector3(0, h - 0.1, 0), cap, Vector3.ZERO, 18)
	for i in 10:
		var a := i * TAU / 10.0
		_box(Vector3(0.42, 0.55, 0.30), p + Vector3(sin(a) * r * 1.12, h + 0.38, cos(a) * r * 1.12), mat, Vector3(0, a, 0))
	if roof:
		_cyl(r * 1.05, 0.03, r * 1.9, p + Vector3(0, h + 0.3 + r * 0.95, 0), roof, Vector3.ZERO, 16)
	var slit := _mat("seteira", "2a1a10", {"glow": Color("b5652a")})
	for y in [h * 0.42, h * 0.72]:
		_box(Vector3(0.12, 0.62, 0.10), p + Vector3(0.10, y, r * 1.05), slit)


func _castle() -> void:
	var st := _mat("muro", "7d7a78", {"pattern": 1.0, "color_c": Color("4b494a"), "brush_scale": 1.1})
	var cap := _mat("cornija", "8a8682", {"brush_scale": 1.2})
	var roof := _mat("ardosia", "4a5060", {"pattern": 8.0, "brush_scale": 1.2})
	var wood := _mat("viga", "4b3728", {"brush_scale": 1.6})
	var iron := _mat("ferro", "35322f", {"brush_scale": 2.0, "spec_amount": 0.15})
	_wall(-20.0, -0.4, -7.2, 3.9, st, cap)
	_wall(2.4, 22.0, -7.2, 3.9, st, cap)
	# portão com arco e grade
	_box(Vector3(0.8, 5.0, 1.5), Vector3(-0.7, 2.5, -7.1), st)
	_box(Vector3(0.8, 5.0, 1.5), Vector3(2.7, 2.5, -7.1), st)
	_box(Vector3(4.2, 1.6, 1.5), Vector3(1.0, 4.6, -7.1), st)
	_box(Vector3(4.4, 0.16, 1.7), Vector3(1.0, 5.4, -7.1), cap)
	for i in 5:
		_box(Vector3(0.55, 0.55, 0.45), Vector3(-0.8 + i * 0.9, 5.75, -6.65), st)
	for i in 9:
		var a := PI * (i + 0.5) / 9.0
		_box(Vector3(0.46, 0.34, 0.30), Vector3(1.0 + cos(a) * 1.42, 2.55 + sin(a) * 1.30, -6.40), cap, Vector3(0, 0, a - PI / 2))
	_box(Vector3(2.8, 3.9, 0.2), Vector3(1.0, 1.95, -8.3), _mat("breu", "0d0f16"))
	for i in 7:
		_box(Vector3(0.07, 3.7, 0.07), Vector3(-0.2 + i * 0.4, 1.95, -7.0), iron)
	for i in 6:
		_box(Vector3(2.7, 0.07, 0.07), Vector3(1.0, 0.5 + i * 0.6, -6.98), iron)
	_tower(Vector3(-6.2, 0, -7.9), 1.55, 6.6, st, cap, null)
	_tower(Vector3(8.4, 0, -8.2), 1.75, 7.4, st, cap, roof)
	# torre de menagem ao fundo
	_box(Vector3(6.4, 11.0, 5.0), Vector3(-1.8, 5.5, -17.0), st)
	for i in 7:
		_box(Vector3(0.62, 0.8, 0.5), Vector3(-4.7 + i * 0.97, 11.3, -14.7), st)
	for q in [[-3.4, 6.6], [-0.4, 8.6], [-3.4, 9.0]]:
		_box(Vector3(0.42, 1.0, 0.1), Vector3(q[0], q[1], -14.46), _mat("janela", "5b4a34", {"glow": Color("e08e3c"), "brush_scale": 1.5}))
	_tower(Vector3(15.0, 0, -15.0), 2.2, 10.0, st, cap, roof)
	for b in [[-3.4, "7a2b2b"], [4.95, "7a2b2b"], [-9.6, "34466b"], [12.6, "34466b"]]:
		_banner(Vector3(b[0], 3.45, -6.55), 0.85, 2.1, b[1], "b79a58")
	# pátio: suporte de armas, boneco de treino, barris, feno
	var steel := _mat("aco", "8f9499", {"pattern": 6.0, "spec_amount": 0.4, "brush_scale": 4.0})
	var k := Vector3(-8.4, 0, -4.6)
	for s in [-1, 1]:
		_box(Vector3(0.09, 1.25, 0.09), k + Vector3(0.85 * s, 0.62, 0), wood)
	for y in [0.45, 1.1]:
		_box(Vector3(1.85, 0.07, 0.10), k + Vector3(0, y, 0.02), wood)
	for i in 5:
		var x := -0.62 + i * 0.31
		_cyl(0.017, 0.017, 2.0, k + Vector3(x, 1.0, 0.12), _mat("haste", "54402f", {"brush_scale": 2.0}), Vector3(-0.10, 0, 0.02 * (i - 2)), 6)
		_prism(Vector3(0.09, 0.28, 0.02), k + Vector3(x, 2.12, 0.0), steel)
	var t := Vector3(7.6, 0, -4.4)
	_box(Vector3(0.10, 1.7, 0.10), t + Vector3(0, 0.85, 0), wood)
	_box(Vector3(1.2, 0.09, 0.09), t + Vector3(0, 1.32, 0), wood)
	_cyl(0.20, 0.25, 0.75, t + Vector3(0, 1.08, 0), _mat("estopa", "a18a5c", {"pattern": 2.0, "color_c": Color("7a6540"), "brush_scale": 3.0}), Vector3.ZERO, 12)
	_rock(t + Vector3(0, 1.68, 0), 0.26, _mat("estopa", ""))
	for b in [[-1.9, -5.6, 1.0], [3.9, -5.7, 1.05], [-11.0, -5.2, 1.0]]:
		_barrel(Vector3(b[0], 0, b[1]), b[2])
	_hay(Vector3(9.8, 0, -4.8), 1.0, 0.2)
	_hay(Vector3(10.0, 0.55, -4.9), 0.95, -0.1)
	_crate(Vector3(5.9, 0, -5.6), 0.7, 0.15)
	_cards("tuft", _scatter(40, -6.4, -3.4, Vector2(0.18, 0.4)), Color("6f7350"), Color("3c4232"), 0.03, true, false)
	_fall("dust", 14, Color("ffc890"), 0.03, Vector3(0.4, 0.1, 0))
	for x in [-3.0, 4.2]:
		extras.append(_motes(Vector3(x, 1.5, -2.6)))


## Arco gótico: dois pilares e aduelas até a ponta. broken corta o arco no meio.
func _arch(x: float, z: float, w: float, h: float, mat: Material, cap: Material, broken := 1.0) -> void:
	for s in [-1, 1]:
		_box(Vector3(0.50, h, 0.62), Vector3(x + s * w * 0.5, h * 0.5, z), mat)
		_box(Vector3(0.62, 0.16, 0.74), Vector3(x + s * w * 0.5, h, z), cap)
		_box(Vector3(0.68, 0.24, 0.80), Vector3(x + s * w * 0.5, 0.12, z), cap)
	var n := 7
	for s in [-1, 1]:
		for i in n:
			var u := (i + 0.5) / n
			if (u * 0.5 if s < 0 else 1.0 - u * 0.5) > broken:
				continue
			# arco de centro no pé oposto
			var a := u * PI / 3.0
			_box(Vector3(w * 1.06 / n, 0.42, 0.52), Vector3(x + s * (cos(a) * w - w * 0.5), h + sin(a) * w, z), cap if i % 2 else mat, Vector3(0, 0, s * (PI / 2 + a)))


func _ruins() -> void:
	var st := _mat("muro", "83857f", {"pattern": 1.0, "color_c": Color("545a4e"), "brush_scale": 1.1})
	var cap := _mat("cornija", "90918a", {"brush_scale": 1.2})
	var moss := _mat("musgo", "5a6844", {"brush_scale": 1.6})
	_arch(-7.6, -4.7, 2.5, 2.5, st, cap)
	_arch(-4.9, -4.7, 2.5, 2.5, st, cap)
	_arch(-2.2, -4.7, 2.5, 2.5, st, cap, 0.42)
	_arch(6.6, -4.7, 2.5, 2.5, st, cap, 0.62)
	_arch(9.3, -4.7, 2.5, 2.5, st, cap)
	# pano de parede com rosácea vazada à direita, e restos à esquerda
	for i in 7:
		_box(Vector3(0.62, [5.4, 5.0, 4.4, 4.1, 3.0, 2.2, 1.3][i], 0.7), Vector3(-11.7 - (6 - i) * 0.0 + i * 0.6 - 2.0, [2.7, 2.5, 2.2, 2.05, 1.5, 1.1, 0.65][i], -4.9), st)
	_box(Vector3(2.4, 0.7, 0.55), Vector3(-6.2, 4.95, -4.7), st, Vector3(0, 0, 0.02))
	_box(Vector3(1.1, 0.5, 0.5), Vector3(-7.4, 5.45, -4.7), st)
	# colunas quebradas
	for c in [[1.2, -4.3, 1.5], [3.4, -4.4, 2.7], [12.2, -4.0, 1.9]]:
		_cyl(0.42, 0.42, 0.20, Vector3(c[0], 0.10, c[1]), cap, Vector3.ZERO, 14)
		_cyl(0.30, 0.27, c[2], Vector3(c[0], 0.2 + c[2] * 0.5, c[1]), cap, Vector3.ZERO, 14)
		_rock(Vector3(c[0], 0.2 + c[2], c[1]), 0.42, cap)
	_cyl(0.28, 0.27, 1.9, Vector3(1.6, 0.26, -3.2), cap, Vector3(0, 0.35, PI / 2), 14)
	for b in [[-1.0, -3.6, 0.55], [2.9, -3.3, 0.4], [6.0, -3.5, 0.6], [-6.4, -3.3, 0.5], [8.2, -3.0, 0.42], [-9.0, -3.4, 0.7]]:
		_box(Vector3(1.3, 0.75, 0.9) * b[2], Vector3(b[0], 0.28 * b[2], b[1]), st if rng.randf() < 0.5 else cap, Vector3(rng.randf_range(-0.2, 0.2), rng.randf() * 3.0, rng.randf_range(-0.25, 0.25)))
	for i in 26:
		_rock(Vector3(rng.randf_range(-16, 16), -0.05, rng.randf_range(-5.7, -5.2)), rng.randf_range(0.3, 0.9), moss if i % 3 == 0 else cap)
	# hera nos arcos
	var ivy := []
	for i in 95:
		var c: Array = [[-8.85, 0.0, 3.2], [-6.3, 0.4, 3.6], [-3.55, 0.0, 2.8], [5.35, 0.3, 2.7], [8.0, 0.0, 3.6], [-12.6, 1.0, 4.2]][i % 6]
		ivy.append([Vector3(c[0] + rng.randf_range(-0.35, 0.35), rng.randf_range(c[1], c[2]), -4.33), rng.randf_range(0.35, 0.7), Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.5, 0.5), rng.randf() * TAU)])
	_cards("leaves", ivy, Color("5f7a4a"), Color("33473a"), 0.02, false, true)
	var l := []
	var bark := _mat("casca", "4a4038", {"brush_scale": 1.2})
	_tree(Vector3(13.6, 0, -4.6), 6.6, bark, l)
	_tree(Vector3(-15.5, 0, -4.4), 6.0, bark, l)
	_cards("leaves", l, Color("66784e"), Color("36483c"), 0.05, false, true)
	_cards("tuft", _scatter(110, -5.4, -2.0, Vector2(0.25, 0.7)), Color("6f7f56"), Color("3a4a38"), 0.05, true, false)
	_cards("tuft", _scatter(20, 2.0, 2.4, Vector2(0.25, 0.5), 8.0), Color("5f6e4a"), Color("323f30"), 0.05, true, false)
	for i in 5:
		_puff_card(Vector3(-14 + i * 7, 0.2 + i % 2 * 0.6, -9.0 - (i % 3) * 4.0), Vector2(18, 3.6), 0.22)
	_fall("dust", 14, Color("dfe8f4"), 0.03, Vector3(0.4, 0.04, 0))


## Barraca de campanha: pano em cone com listras.
func _tent(p: Vector3, r: float, h: float, a: String, b: String) -> void:
	var m := _mat("lona" + a, a, {"brush_scale": 1.0, "pattern": 7.0})
	var n := _mat("lona" + b, b, {"brush_scale": 1.0, "pattern": 7.0})
	_cyl(r, r * 0.94, h * 0.52, p + Vector3(0, h * 0.26, 0), m, Vector3.ZERO, 16)
	_cyl(r * 1.10, r * 1.04, h * 0.09, p + Vector3(0, h * 0.52, 0), n, Vector3.ZERO, 16)
	_cyl(r * 1.08, 0.05, h * 0.50, p + Vector3(0, h * 0.80, 0), m, Vector3.ZERO, 16)
	_cyl(0.03, 0.03, h * 0.25, p + Vector3(0, h * 1.12, 0), _mat("mastro", "57412e", {"brush_scale": 2.0}), Vector3.ZERO, 6)
	for s in [-1, 1]:
		_box(Vector3(0.42, h * 0.50, 0.05), p + Vector3(0.34 * s, h * 0.25, r * 0.97), n, Vector3(-0.03, 0.35 * s, 0.10 * s))
	_box(Vector3(0.55, h * 0.46, 0.05), p + Vector3(0, h * 0.23, r * 0.93), _mat("breu_tenda", "2b2018", {"glow": Color("5a3417")}))


func _field() -> void:
	_far_castle(Vector3(17, 0.5, -57), 1.9, Color("7a7c86"), 0.0)
	_tent(Vector3(6.9, 0, -7.4), 1.55, 3.6, "c9b88f", "8a3a30")
	_tent(Vector3(11.6, 0, -9.6), 1.8, 4.0, "b9ab88", "3f5474")
	_tent(Vector3(-11.4, 0, -10.6), 1.7, 3.8, "c9b88f", "3f5474")
	var bark := _mat("casca", "54402f", {"brush_scale": 1.2})
	var l := []
	_tree(Vector3(-6.4, 0, -6.4), 8.2, bark, l, 1.7)
	_tree(Vector3(-17.5, 0, -14.0), 8.5, bark, l, 1.4)
	_tree(Vector3(19.5, 0, -15.0), 9.0, bark, l, 1.4)
	_cards("leaves", l, Color("8f8c42"), Color("4f5a30"), 0.06, false, true)
	# cerca de galhos
	var wood := _mat("cerca", "6e553c", {"brush_scale": 1.5})
	for i in 11:
		if i in [5, 6]:
			continue
		var x := -10.5 + i * 2.0
		_cyl(0.06, 0.05, 1.1, Vector3(x, 0.5, -4.4), wood, Vector3(0, 0, rng.randf_range(-0.09, 0.09)), 7)
		if not i in [4, 10]:
			for y in [0.45, 0.85]:
				_cyl(0.035, 0.03, 2.1, Vector3(x + 1.0, y, -4.36), wood, Vector3(0, 0, PI / 2 + rng.randf_range(-0.05, 0.05)), 6)
	_banner(Vector3(-2.6, 3.0, -4.9), 0.8, 1.7, "8a3a30", "d0b070", 3.1)
	_banner(Vector3(3.7, 3.2, -5.1), 0.8, 1.7, "3f5474", "d0b070", 3.3)
	_barrel(Vector3(4.9, 0, -5.8))
	_crate(Vector3(8.9, 0, -5.8), 0.65, 0.3)
	_hay(Vector3(-4.6, 0, -4.9), 1.0, 0.2)
	_hay(Vector3(-3.9, 0, -5.4), 1.0, -0.4)
	var rock := _mat("menir", "8a857a", {"brush_scale": 1.4})
	for i in 9:
		_rock(Vector3(rng.randf_range(-14, 14), 0.05, rng.randf_range(-13, -3.0)), rng.randf_range(0.25, 0.8), rock)
	_cards("tuft", _scatter(330, -16.0, -1.8, Vector2(0.35, 0.95)), Color("a89a58"), Color("5c6036"), 0.09, true, false)
	_cards("tuft", _scatter(34, 1.9, 2.9, Vector2(0.30, 0.60), 9.0), Color("a8954c"), Color("5a5c30"), 0.09, true, false)
	_fall("dust", 24, Color("fff0c8"), 0.03, Vector3(1.0, 0.08, 0))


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

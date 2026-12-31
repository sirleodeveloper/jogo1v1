extends "res://view/arena.gd"
## Campo ao entardecer: sol baixo de tras, copas que sombreiam a clareira, nuvens que correm, terreno com relevo e memoria.

const RM = preload("res://real/mats.gd")
const Quality = preload("res://real/quality.gd")
const Marks = preload("res://real/marks.gd")
const Leaves = preload("res://real/leaves.gd")
const R := "res://assets/real/"
const AZ := -30.0 ## para onde queremos o sol, em graus a partir do fundo (negativo = esquerda)
const EL_SKY := 9.5 ## altura do disco no ceu
const EL := 19.0 ## altura da luz (as fotos do capim e do chao usam a mesma; luz.gdshaderinc tambem)
const SUN_COLOR := Color(1.0, 0.735, 0.485) ## linear
const RECT := [-1.12, 1.12, 0.32, -0.38] ## o que a foto do fundo cobre: tangentes da camera de referencia
const HW := 384 ## tamanho do mapa de altura
const HH := 288

var sun := DirectionalLight3D.new()
var env := Environment.new()
var reeds: Array[ShaderMaterial] = []
var ground: ShaderMaterial
var soil: Marks
var leaves: Leaves
var wind := 0.0
var push := [Vector3(0, 9, 0), Vector3(0, 9, 0)]
static var _h := PackedFloat32Array()
static var _seen := {}


func build(_id: String) -> void:
	theme = THEMES["capim"].duplicate()
	theme.dust = "7d5f42"
	light("capim")
	var q := Quality.now()
	if _h.is_empty():
		_h = FileAccess.get_file_as_bytes(R + "terreno.bin").to_float32_array()
	soil = Marks.new(q.marks)
	_sky(q)
	_suns(q)
	_back()
	_ground_()
	_field(q)
	if q.air:
		_air()
	leaves = Leaves.new()
	add_child(leaves)
	leaves.fill(q.leaves, RM.make("leaf"))
	RenderingServer.global_shader_parameter_set("real_wind", 40.0)
	wind = 40.0
	_fall({"n": 40, "color_a": "8e3018", "color_b": "5e2412", "size": 0.075, "slim": 0.85, "fall": 0.55, "gale": Vector2(0.75, 0.10), "sway": 0.6, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)})


static func _dir(el: float) -> Vector3:
	var a := deg_to_rad(AZ)
	var e := deg_to_rad(el)
	return Vector3(sin(a) * cos(e), sin(e), -cos(a) * cos(e))


## Altura do terreno em metros. Na clareira nunca passa de zero: o pe' nao atravessa o chao.
static func height(x: float, z: float) -> float:
	var u := clampf((x + 24.0) / 48.0 * (HW - 1), 0.0, HW - 1.001)
	var v := clampf((z + 30.0) / 36.0 * (HH - 1), 0.0, HH - 1.001)
	var i := int(u)
	var j := int(v)
	var fu := u - i
	var fv := v - j
	var o := j * HW + i
	return lerpf(lerpf(_h[o], _h[o + 1], fu), lerpf(_h[o + HW], _h[o + HW + 1], fu), fv)


func _sky(q: Dictionary) -> void:
	var we := WorldEnvironment.new()
	# o fundo pintado cobre a tela toda. O reflexo no aco vem de mirror() em luz.gdshaderinc: o do motor sai preto em alguns celulares
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("8f979f")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.74)
	env.ambient_light_energy = 0.7
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	# exposicao fixa: a luz do lugar nao muda, entao nada pisca nem 'respira'
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.0
	env.tonemap_agx_contrast = 1.25
	# REGRA: sem glow, sem ajuste de cor e sem nevoa do motor. Tudo cabe num passo so' de video, e o Godot 4.7.2 no Android
	# refaz um buffer por quadro quando MSAA encontra glow ou escala (godot#126228).
	we.environment = env
	add_child(we)


func _suns(q: Dictionary) -> void:
	add_child(sun)
	sun.look_at_from_position(_dir(EL) * 10.0, Vector3.ZERO)
	sun.light_color = SUN_COLOR.linear_to_srgb()
	sun.light_energy = 4.6
	sun.shadow_enabled = true
	# so' os lutadores fazem sombra ao vivo; copas, capim e pedrinhas ja' vem calculados
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 12.5
	sun.directional_shadow_fade_start = 0.95
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.0
	sun.shadow_blur = 1.2 if q.soft > 1 else 1.0
	sun.light_angular_distance = 1.1 if q.penumbra else 0.0 # sombra firme no pe', macia longe dele


func _quad(size: Vector2, at: Vector3, mat: Material, order := 0) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = at
	mi.material_override = mat
	mat.render_priority = order
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## Fotos do fundo: vistas da camera de referencia encaixam no chao de verdade.
func _back() -> void:
	var s := _dir(EL_SKY)
	var z := -34.0
	var k := CAM.z - z
	_quad(Vector2((RECT[1] - RECT[0]) * k, (RECT[2] - RECT[3]) * k), Vector3(0, CAM.y + (RECT[2] + RECT[3]) * 0.5 * k, z),
		RM.make("backdrop", {"far_tex": load(R + "scene/fundo.webp"), "tex": load(R + "scene/mata.webp"), "band": Vector2(0.04, 0.62), "ref_cam": CAM, "sun": Vector2(s.x, s.y) / -s.z}), 50)
	z = -9.0
	k = CAM.z - z
	# portal e arvores: cada um no seu arquivo, sem margem vazia
	for c in [["portal", 546, 0, 1274, 503, Vector2(-1, 0.31)], ["arvore", 1536, 0, 2006, 503, Vector2(-1, 2)]]:
		var u := Rect2(c[1] / 2560.0, c[2] / 799.0, (c[3] - c[1]) / 2560.0, (c[4] - c[2]) / 799.0)
		var w: float = (RECT[1] - RECT[0]) * k
		var h: float = (RECT[2] - RECT[3]) * k
		_quad(Vector2(u.size.x * w, u.size.y * h), Vector3(RECT[0] * k + (u.position.x + u.size.x * 0.5) * w, CAM.y + RECT[2] * k - (u.position.y + u.size.y * 0.5) * h, z),
			RM.make("layer", {"tex": load(R + "scene/%s.webp" % c[0]), "tree": c[5], "root": 0.88}), -5)


## Teia em volta do sol: 96 raios, aneis juntos no centro.
func _air() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rs := [0.0, 0.006, 0.012, 0.02, 0.032, 0.05, 0.08, 0.13, 0.20, 0.30, 0.44, 0.62, 0.86, 1.2, 1.7]
	var n := 96
	for r: float in rs:
		for i in n + 1:
			st.add_vertex(Vector3(TAU * i / n, r, 0))
	for j in rs.size() - 1:
		for i in n:
			var o := j * (n + 1) + i
			for v in [o, o + 1, o + n + 1, o + 1, o + n + 2, o + n + 1]:
				st.add_index(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.custom_aabb = AABB(Vector3(-50, -10, -50), Vector3(100, 40, 70))
	mi.material_override = RM.make("air", {"to_sun": _dir(EL_SKY)})
	mi.material_override.render_priority = 2
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Duas malhas com relevo: a clareira, com chao unico, e o campo em volta, mais barato.
func _ground_() -> void:
	var xs := []
	var zs := []
	for i in 129:
		xs.append(-8.0 + i * 0.125)
	for i in 65:
		zs.append(3.2 - i * 0.1)
	ground = RM.make("ground", {"marks": soil.tex, "c_tex": load(R + "tex/chao_c.png"), "n_tex": load(R + "tex/chao_n.png")})
	_relief(xs, zs, ground, false)
	xs = []
	zs = []
	var x := -24.0
	while x <= 24.0:
		xs.append(x)
		x += 0.5
	for z: float in [6.0, 5.4, 4.8, 4.2, 3.7, 3.2, 2.8, 2.0, 1.0, 0.0, -1.0, -2.0, -2.8, -3.2]:
		zs.append(z)
	var z := -3.2
	while z > -30.0:
		z -= lerpf(0.35, 1.8, clampf((-3.5 - z) / 20.0, 0, 1))
		zs.append(z)
	_relief(xs, zs, RM.make("campo", {"b_c": load(R + "tex/dry.jpg")}), true)


func _relief(xs: Array, zs: Array, mat: Material, hole: bool) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b: float in zs:
		for a: float in xs:
			var e := 0.12
			var under := 0.04 if hole and absf(a) < 7.9 and absf(b) < 3.15 else 0.0
			st.set_normal(Vector3(height(a - e, b) - height(a + e, b), 2.0 * e, height(a, b - e) - height(a, b + e)).normalized())
			st.add_vertex(Vector3(a, height(a, b) - under, b))
	var w := xs.size()
	for j in zs.size() - 1:
		for i in w - 1:
			if hole and xs[i] >= -7.5 and xs[i + 1] <= 7.5 and zs[j] <= 2.8 and zs[j + 1] >= -2.8:
				continue # a clareira cobre este pedaco
			var o := j * w + i
			for v in [o, o + w, o + 1, o + 1, o + w, o + w + 1]:
				st.add_index(v)
	var g := MeshInstance3D.new()
	g.mesh = st.commit()
	g.material_override = mat
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)


## Plantas ja' distribuidas por tools/real/field.py, da frente para tras (o video descarta o que esta' tapado).
## Tres grupos: na frente (recebem sombra dos lutadores), perto (abrem caminho) e longe (so' vento).
func _field(q: Dictionary) -> void:
	var f := FileAccess.get_file_as_bytes(R + "capim.bin").to_float32_array()
	if _trim.is_empty():
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R + "planta.json"))
		_trim = j.trim
		_tops = j.tops
	var hid := FileAccess.get_file_as_bytes(R + "oculta.bin")
	var g := [[], [], []]
	for i in f.size() / 10:
		if f[i * 10 + 9] < q.grass and hid[i * 4 + Quality.level] < 255:
			var z := f[i * 10 + 2]
			g[0 if z > 0.0 else (1 if z > -5.0 else 2)].append(i * 10)
	# ordem: lutadores, capim de perto, de longe, chao, fundo. O que ja' esta' tapado nem e' calculado
	_tufts(f, hid, g[0], ["NEAR", "LIT"], -40)
	_tufts(f, hid, g[1], ["NEAR"], -30)
	_tufts(f, hid, g[2], [], -20)


static var _trim := []
static var _tops := []


func _tufts(f: PackedFloat32Array, hid: PackedByteArray, l: Array, defs: Array, order: int) -> void:
	var q := QuadMesh.new()
	q.center_offset = Vector3(0, 0.5, 0)
	q.subdivide_width = 0 if Quality.now().lite else 1
	q.subdivide_depth = 3
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = l.size()
	for i in l.size():
		var o: int = l[i]
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, f[o + 3]) * Basis.from_scale(Vector3(f[o + 4], f[o + 5], 1.0)), Vector3(f[o], f[o + 1], f[o + 2])))
		mm.set_instance_custom_data(i, Color(f[o + 6] / 32.0, f[o + 7], f[o + 8], hid[o / 10 * 4 + Quality.level] / 254.0))
	var mat := RM.make("planta", {"tex": load(R + "tex/planta.png"), "tex_l": load(R + "tex/planta_l.png"), "marks": soil.tex, "trim": _trim.map(func(v: Array) -> Vector2: return Vector2(v[0], v[1])), "tops": _tops}, defs)
	mat.render_priority = order
	if "NEAR" in defs:
		reeds.append(mat)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.custom_aabb = AABB(Vector3(-45, -1, -30), Vector3(90, 5, 36))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func reflect(_rig: Node3D) -> void:
	pass


func contact(rigs: Array) -> void:
	var f := []
	var hp := []
	var dn := Vector4()
	for i in 2:
		var r: Node3D = rigs[i]
		var h: Vector3 = r.hips_world()
		push[i] = h if push[i].distance_to(h) > 1.5 else push[i].lerp(h, 0.10) # a planta demora a voltar
		for m in reeds:
			m.set_shader_parameter("push_a" if i == 0 else "push_b", push[i])
		hp.append(Vector4(h.x, h.z, clampf(1.0 - h.y / 0.8, 0.0, 1.0), 0))
		for j in 2:
			f.append(Vector4(r.foot[j].x, r.foot[j].z, cos(r.rotation.y), sin(r.rotation.y)))
			dn[i * 2 + j] = clampf(1.0 - r.foot_lift[j] * 6.0, 0.0, 1.0)
		_drag(i, r)
	ground.set_shader_parameter("feet", f)
	ground.set_shader_parameter("hips", hp)
	ground.set_shader_parameter("down", dn)


var _last := [[Vector3.INF, Vector3.INF], [Vector3.INF, Vector3.INF]]


## Pe' apoiado que escorrega risca a terra.
func _drag(i: int, r: Node3D) -> void:
	for j in 2:
		var p: Vector3 = r.foot[j]
		if r.foot_lift[j] > 0.008 or _last[i][j] == Vector3.INF:
			_last[i][j] = p
		elif _last[i][j].distance_to(p) > 0.07:
			if _last[i][j].distance_to(p) < 0.6:
				soil.drag(_last[i][j], p, 0.042, 0.45)
			_last[i][j] = p


func step(p: Vector3, yaw: float, k := 1.0) -> void:
	soil.foot(p, yaw, 0.80 * k)
	leaves.kick(p, 0.34, Vector3.ZERO, 0.8 * k)


## Corpo ou joelho no chao.
func thud(p: Vector3, big: bool, yaw: float) -> void:
	soil.stamp(p, yaw, 0.55 if big else 0.16, 0.24 if big else 0.12, 0.40, 0.45, 0.0, 0.5, 0.08)
	leaves.kick(p, 1.1 if big else 0.6, Vector3.ZERO, 1.9)


func _process(d: float) -> void:
	wind += d * (0.92 + 0.22 * sin(wind * 0.19) + 0.14 * sin(wind * 0.071 + 2.0)) # o proprio vento acelera e acalma
	RenderingServer.global_shader_parameter_set("real_wind", wind)
	leaves.step(minf(d, 0.05))
	soil.flush()

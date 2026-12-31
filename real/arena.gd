extends "res://view/arena.gd"
## Campo ao entardecer: sol baixo de tras, copas que sombreiam a clareira, nuvens que correm, terreno com relevo e memoria.

const RM = preload("res://real/mats.gd")
const Quality = preload("res://real/quality.gd")
const Marks = preload("res://real/marks.gd")
const Flow = preload("res://real/flow.gd")
const Leaves = preload("res://real/leaves.gd")
const Clima = preload("res://real/clima.gd")
const R := "res://assets/real/"
const RECT := [-1.12, 1.12, 0.32, -0.38] ## o que a foto do fundo cobre: tangentes da camera de referencia
const HW := 384 ## tamanho do mapa de altura
const HH := 288

var sun := DirectionalLight3D.new()
var env := Environment.new()
var flow := Flow.new()
var air: ShaderMaterial
var flare: ShaderMaterial
var ground: ShaderMaterial
var soil: Marks
var leaves: Leaves
var wind := 0.0
var now := {} ## luz deste instante (clima.gd)
var _tick := 0
var _was := [Vector3.INF, Vector3.INF]
var _tip := [Vector3.INF, Vector3.INF]
var _sol := {} ## recorte do portal e da arvore, para saber quando tapam o sol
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
	Quality.wind()
	now = Clima.state()
	_sky(q)
	_suns(q)
	_hour()
	_back()
	_ground_()
	_field(q)
	_blades(q)
	if q.air:
		_air()
		_flare()
		_dust_()
	leaves = Leaves.new()
	add_child(leaves)
	leaves.fill(q.leaves, RM.make("leaf"))
	RenderingServer.global_shader_parameter_set("real_wind", 40.0)
	wind = 40.0
	_fall({"n": 40, "color_a": "8e3018", "color_b": "5e2412", "size": 0.075, "slim": 0.85, "fall": 0.55, "gale": Vector2(0.75, 0.10), "sway": 0.6, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)})


## A hora chega ao sol de verdade (sombra dos lutadores), ao ar, ao reflexo e aos materiais.
func _hour() -> void:
	now = Clima.state()
	# nuvem que passa na frente do sol: devagar e pouco
	var veil := smoothstep(0.55, 0.95, 0.5 + 0.30 * sin(wind * 0.061 + 1.0) + 0.24 * sin(wind * 0.143)) * float(now.cloud)
	Clima.put(now, veil)
	var c: Vector3 = now.sun
	var e := maxf(c.x, maxf(c.y, c.z))
	sun.look_at_from_position(Clima.aim(now.el, now.az) * 10.0, Vector3.ZERO)
	sun.light_color = Color(c.x / e, c.y / e, c.z / e).linear_to_srgb()
	sun.light_energy = e * (1.0 - 0.42 * veil * (1.0 - float(now.cover)))
	if Quality.now().penumbra:
		sun.light_angular_distance = now.soft
	env.tonemap_exposure = now.exp * (1.0 + 0.06 * veil)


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
	# exposicao vem de clima.gd, junto com a hora: acompanha a luz sem piscar nem 'respirar'
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.0
	env.tonemap_agx_contrast = 1.25
	# REGRA: sem glow, sem ajuste de cor e sem nevoa do motor. Tudo cabe num passo so' de video, e o Godot 4.7.2 no Android
	# refaz um buffer por quadro quando MSAA encontra glow ou escala (godot#126228).
	we.environment = env
	add_child(we)


func _suns(q: Dictionary) -> void:
	add_child(sun)
	sun.shadow_enabled = true
	# so' os lutadores fazem sombra ao vivo; copas, capim e pedrinhas ja' vem calculados
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 12.5
	sun.directional_shadow_fade_start = 0.95
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.0
	sun.shadow_blur = 1.2 if q.soft > 1 else 1.0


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
	var z := -34.0
	var k := CAM.z - z
	var bg := _quad(Vector2((RECT[1] - RECT[0]) * k, (RECT[2] - RECT[3]) * k), Vector3(0, CAM.y + (RECT[2] + RECT[3]) * 0.5 * k, z),
		RM.make("backdrop", {"clouds": load(R + "scene/nuvens.png"), "hills": load(R + "scene/serra.png"), "tex": load(R + "scene/mata.webp"), "band": Vector2(0.04, 0.62), "ref_cam": CAM}), 50)
	(bg.mesh as QuadMesh).subdivide_width = 63
	(bg.mesh as QuadMesh).subdivide_depth = 23
	z = -9.0
	k = CAM.z - z
	# portal e arvores: cada um no seu arquivo, sem margem vazia
	for c in [["portal", 546, 0, 1274, 503, Vector2(-1, 0.31)], ["arvore", 1536, 0, 2006, 503, Vector2(-1, 2)]]:
		var u := Rect2(c[1] / 2560.0, c[2] / 799.0, (c[3] - c[1]) / 2560.0, (c[4] - c[2]) / 799.0)
		var w: float = (RECT[1] - RECT[0]) * k
		var h: float = (RECT[2] - RECT[3]) * k
		_quad(Vector2(u.size.x * w, u.size.y * h), Vector3(RECT[0] * k + (u.position.x + u.size.x * 0.5) * w, CAM.y + RECT[2] * k - (u.position.y + u.size.y * 0.5) * h, z),
			RM.make("layer", {"tex": load(R + "scene/%s.webp" % c[0]), "tree": c[5], "root": 0.88}), -5)


## Teia em volta do sol: aneis juntos no centro, raios juntos no lado que a tela mostra.
func _air() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rs := [0.0, 0.006, 0.012, 0.02, 0.032, 0.05, 0.08, 0.12, 0.17, 0.23, 0.30, 0.38, 0.47, 0.57, 0.68, 0.80, 0.94, 1.10, 1.30, 1.7]
	var an := []
	for i in 151:
		an.append(deg_to_rad(-105.0 + i * 0.9)) # de -105 a 30 graus: o quadro inteiro, com o sol no canto de cima
	for i in range(1, 46):
		an.append(deg_to_rad(30.0 + i * 5.0))
	var n := an.size() - 1
	for r: float in rs:
		for a: float in an:
			st.add_vertex(Vector3(a, r, 0))
	for j in rs.size() - 1:
		for i in n:
			var o := j * (n + 1) + i
			for v in [o, o + 1, o + n + 1, o + 1, o + n + 2, o + n + 1]:
				st.add_index(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.custom_aabb = AABB(Vector3(-50, -10, -50), Vector3(100, 40, 70))
	air = RM.make("air")
	mi.material_override = air
	air.render_priority = 2
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Reflexo de lente. Cada peca: lugar na linha sol-centro, tamanho, tinta (linear), forma (0 clarao, 0.5 disco, 1 anel).
func _flare() -> void:
	_sol = JSON.parse_string(FileAccess.get_file_as_string(R + "sol.json"))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c in [
		[0.0, 1.30, Color(0.95, 0.66, 0.40, 0.0)],
		[0.0, 0.70, Color(0.095, 0.054, 0.030, 1.0)],
		[0.50, 0.062, Color(0.170, 0.105, 0.055, 0.5)],
		[0.72, 0.130, Color(0.040, 0.036, 0.020, 0.5)],
		[1.22, 0.042, Color(0.022, 0.034, 0.028, 0.5)],
		[1.42, 0.185, Color(0.007, 0.010, 0.011, 0.5)],
		[1.68, 0.080, Color(0.028, 0.017, 0.011, 0.5)],
	]:
		for u in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_uv(u)
			st.set_uv2(Vector2(c[0], c[1]))
			st.set_color(c[2])
			st.add_vertex(Vector3(u.x, u.y, 0))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.custom_aabb = AABB(Vector3(-50, -10, -50), Vector3(100, 40, 70))
	flare = RM.make("flare")
	mi.material_override = flare
	flare.render_priority = 3
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Po' suspenso que brilha na luz e, nas rajadas, uma poeira baixa que corre pela trilha. Tudo por vertice, num desenho so'.
func _dust_() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rn := RandomNumberGenerator.new()
	rn.seed = 9
	for i in 78:
		var big := i >= 70
		var c := Vector3(rn.randf(), rn.randf(), rn.randf())
		for u in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_uv(u)
			st.set_uv2(Vector2(1.0 if big else 0.0, fmod(i * 0.618, 1.0)))
			st.add_vertex(c)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.custom_aabb = AABB(Vector3(-50, -10, -50), Vector3(100, 40, 70))
	var m := RM.make("poeira")
	m.render_priority = 1
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Quanto do sol a camera ve: o portal e a arvore passam na frente quando ela anda.
func _sun_open(cam: Vector3) -> float:
	var s := Clima.aim(now.disc, now.az)
	var w := cam + s * ((cam.z + 9.0) / -s.z)
	var o := 1.0
	for k in _sol:
		var q: Dictionary = _sol[k]
		var u: float = (w.x - q.x0) / (q.x1 - q.x0) * q.w - 0.5
		var v: float = (q.y1 - w.y) / (q.y1 - q.y0) * q.h - 0.5
		if u >= 0.0 and v >= 0.0 and u < q.w - 1.0 and v < q.h - 1.0:
			var i := int(v) * int(q.w) + int(u)
			var a: float = lerpf(lerpf(q.a[i], q.a[i + 1], fmod(u, 1.0)), lerpf(q.a[i + int(q.w)], q.a[i + int(q.w) + 1], fmod(u, 1.0)), fmod(v, 1.0))
			o *= 1.0 - a / 9.0 * 0.5 # folhagem: metade ainda vaza
	return o


## Duas malhas com relevo: a clareira, com chao unico, e o campo em volta, mais barato.
func _ground_() -> void:
	var xs := []
	var zs := []
	for i in 129:
		xs.append(-8.0 + i * 0.125)
	for i in 65:
		zs.append(3.2 - i * 0.1)
	ground = RM.make("ground", {"marks": soil.tex, "c_tex": load(R + "tex/chao_c.png"), "n_tex": load(R + "tex/chao_n.png"), "s_tex": load(R + "tex/chao_s.png"), "flow": flow.tex})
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
	var mat := RM.make("planta", {"tex": load(R + "tex/planta.png"), "tex_l": load(R + "tex/planta_l.png"), "marks": soil.tex, "flow": flow.tex, "trim": _trim.map(func(v: Array) -> Vector2: return Vector2(v[0], v[1])), "tops": _tops}, defs)
	mat.render_priority = order
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.custom_aabb = AABB(Vector3(-45, -1, -30), Vector3(90, 5, 36))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Folhas de verdade, em tufos. Na frente recebem a sombra dos lutadores; atras, so' a luz pronta.
func _blades(q: Dictionary) -> void:
	var f := FileAccess.get_file_as_bytes(R + "folhas.bin").to_float32_array()
	# canteiros de 3 m: so' vai para o video o que a camera enquadra
	var g := {}
	for i in f.size() / 8:
		if f[i * 8 + 7] < q.grass:
			var key := Vector2i(1 if f[i * 8 + 2] <= -1.3 else (0 if f[i * 8 + 2] < 0.7 else 2), floori(f[i * 8] / 3.0))
			if not g.has(key):
				g[key] = []
			g[key].append(i * 8)
	var mesh := [_tuft(q.blades, 2), _tuft(ceili(q.blades * 0.67), 2), _tuft(q.blades, 3)] # no fundo a folha e' mais fina que um ponto; rente a camera, a curva aparece
	var mats := []
	for j in 2:
		mats.append(RM.make("folha", {"marks": soil.tex, "flow": flow.tex}, ["LIT"] if j == 0 else []))
		mats[j].render_priority = -45 if j == 0 else -35
	for key: Vector2i in g:
		var l: Array = g[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh[key.x]
		mm.instance_count = l.size()
		for i in l.size():
			var o: int = l[i]
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(f[o], f[o + 1], f[o + 2])))
			mm.set_instance_custom_data(i, Color(f[o + 5], f[o + 6], f[o + 3] / 6.2832, f[o + 4]))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = mats[key.x % 2]
		mi.custom_aabb = AABB(Vector3(key.y * 3.0 - 0.6, -0.5, -5.0 if key.x == 1 else -1.9), Vector3(4.2, 1.6, 4.3 if key.x == 1 else 5.6))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


## Um tufo: n folhas espalhadas em caracol, cada uma com seg dobras e ponta.
func _tuft(n: int, seg: int) -> ArrayMesh:
	var rn := RandomNumberGenerator.new()
	rn.seed = 4
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var per := seg * 2 + 1
	for i in n:
		var a := i * 2.39996
		st.set_uv(Vector2(cos(a), sin(a)) * sqrt((i + 0.5) / n))
		st.set_color(Color(fposmod(a / TAU + rn.randf_range(-0.12, 0.12), 1.0), rn.randf(), rn.randf(), rn.randf()))
		for k in seg:
			var y := pow(float(k) / seg, 0.85)
			st.add_vertex(Vector3(-1, y, 0))
			st.add_vertex(Vector3(1, y, 0))
		st.add_vertex(Vector3(0, 1, 0))
		var o := i * per
		for k in seg:
			var b := o + k * 2
			for v in ([b, b + 1, b + 2, b + 2, b + 1, b + 3] if k < seg - 1 else [b, b + 1, b + 2]):
				st.add_index(v)
	return st.commit()


func reflect(_rig: Node3D) -> void:
	pass


func contact(rigs: Array) -> void:
	var f := []
	var hp := []
	var dn := Vector4()
	var men := []
	for i in 2:
		var r: Node3D = rigs[i]
		var h: Vector3 = r.hips_world()
		_stir(i, r, h)
		hp.append(Vector4(h.x, h.z, clampf(1.0 - h.y / 0.8, 0.0, 1.0), 0))
		men.append(Vector4(h.x, 0.0, h.z, clampf(r.pos.Head.y + 0.22 if r.pos.has("Head") else 1.7, 0.3, 1.9)))
		for j in 2:
			f.append(Vector4(r.foot[j].x, r.foot[j].z, cos(r.rotation.y), sin(r.rotation.y)))
			dn[i * 2 + j] = clampf(1.0 - r.foot_lift[j] * 6.0, 0.0, 1.0)
		_drag(i, r)
	ground.set_shader_parameter("feet", f)
	ground.set_shader_parameter("hips", hp)
	ground.set_shader_parameter("down", dn)
	if air:
		air.set_shader_parameter("men", men)


## Quem anda, cai ou corta o ar mexe na grama em volta, no rumo do movimento.
func _stir(i: int, r: Node3D, h: Vector3) -> void:
	var d := clampf(get_process_delta_time(), 0.004, 0.05)
	if _was[i] == Vector3.INF or _was[i].distance_to(h) > 1.0:
		_was[i] = h
		_tip[i] = r.tip_world
	var vel: Vector3 = (h - _was[i]) / d
	_was[i] = h
	flow.body(h, vel, 0.62, d)
	var t: Vector3 = r.tip_world
	var tv: Vector3 = (t - _tip[i]) / d
	_tip[i] = t
	var fast := tv.length()
	if fast > 5.0 and fast < 60.0: # lamina baixa mexe mais
		var near := clampf(1.5 - t.y * 0.75, 0.15, 1.0)
		flow.gust(t, Vector2(tv.x, tv.z).limit_length(22.0) * d * 4.5 * near, 1.5)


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
	Clima.step(d)
	_tick += 1
	if _tick % 6 == 0: # dez vezes por segundo sobra: a luz anda devagar
		_hour()
	leaves.step(minf(d, 0.05))
	flow.step(minf(d, 0.034))
	soil.flush()
	if flare:
		var c := get_viewport().get_camera_3d()
		if c:
			# as folhas da mata passam na frente do sol: o brilho oscila devagar
			flare.set_shader_parameter("power", now.flare * _sun_open(c.global_position) * (0.86 + 0.10 * sin(wind * 0.83) + 0.06 * sin(wind * 1.91 + 1.0)))

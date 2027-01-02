extends "res://view/arena.gd"
## Campo ao entardecer: sol baixo de tras, copas que sombreiam a clareira, nuvens que correm, terreno com relevo e memoria.

const Foto = preload("res://real/foto.gd")
const RM = preload("res://real/mats.gd")
const Quality = preload("res://real/quality.gd")
const Marks = preload("res://real/marks.gd")
const Flow = preload("res://real/flow.gd")
const Leaves = preload("res://real/leaves.gd")
const Clima = preload("res://real/clima.gd")
const Corte = preload("res://real/corte.gd")
const Lugares = preload("res://real/lugares.gd")
const Ponte = preload("res://real/ponte.gd")
const R := "res://assets/real/"
const RECT := [-1.12, 1.12, 0.32, -0.38] ## o que a foto do fundo cobre: tangentes da camera de referencia
const HW := 384 ## tamanho do mapa de altura
const HH := 288

var sun := DirectionalLight3D.new()
var env := Environment.new()
var flow := Flow.new()
var air: ShaderMaterial
var flare: ShaderMaterial
var _glare: MeshInstance3D
var _beams: MeshInstance3D ## raios no ar: com o ceu fechado nao existem, entao nem vao para o video
var ground: ShaderMaterial
var soil: Marks
var leaves: Leaves
var wind := 0.0
var place := "campo"
var me := {} ## a ficha do lugar (lugares.gd)
var inf := {}
var cuts := Corte.new()
var bits: Leaves
var fx: Node3D
var lift := 0.0 ## altura da neve
var lake: ShaderMaterial
var bridge: Ponte
var sound := Callable() ## quem toca o som (duel.gd)
var gust := 0.0 ## 0 calmaria, 1 rajada: quem ouve e' game/audio.gd
var pour := 0.4 ## 0 garoa, 1 pancada
var _surge := 0.0 ## a pancada que vem depois do trovao
var foley := "step" ## som da pisada daqui
var lush := false ## tem planta por dentro da luta
var rain: ShaderMaterial
var bolt := 0.0 ## clarao de raio longe
var _storm := 14.0
var _roll := -1.0
var _puff := 6.0
var _shed := [0.0, 0.0]
var hollow := false ## sem terra por baixo: agua ou ponte
var twin: SubViewport
var eye: Camera3D
var age := 0.0
var now := {} ## luz deste instante (clima.gd)
var _tick := 0
var _was := [Vector3.INF, Vector3.INF]
var _tip := [Vector3.INF, Vector3.INF]
var _sol := {} ## recorte do portal e da arvore, para saber quando tapam o sol
static var _h := PackedFloat32Array()
static var _of := ""
static var _seen := {}


func build(id: String) -> void:
	place = id if Lugares.ALL.has(id) or id == "inicio" else "campo"
	Lugares.id = place
	me = Lugares.now()
	inf = Lugares.info()
	lift = me.get("snow", 0.0)
	hollow = me.has("water") or me.has("bridge")
	lush = not hollow and lift == 0.0
	foley = me.get("foley", "step_grama")
	theme = THEMES["capim"].duplicate()
	theme.dust = me.dust
	light("capim")
	var q := Quality.now()
	if _of != place:
		_of = place
		if hollow:
			_h = PackedFloat32Array()
			_h.resize(HW * HH)
		else:
			_h = Foto.bytes(Lugares.path("terreno.bin")).to_float32_array()
	soil = Marks.new(q.marks)
	Quality.wind()
	now = Lugares.tint(Clima.state())
	_sky(q)
	_suns(q)
	_hour()
	_back()
	if me.has("water"):
		_water(q)
	elif me.has("bridge"):
		_bridge()
	else:
		_ground_()
		_field(q)
		if Foto.has(Lugares.path("folhas.bin")):
			_blades(q)
	if q.air:
		_air()
		_flare()
		if not hollow and not me.has("wet"):
			_dust_()
	if me.has("wet"):
		_rain(q)
	leaves = Leaves.new()
	add_child(leaves)
	var petal: bool = me.get("petal", false)
	var lt := {"tone_a": me.leaf[0], "tone_b": me.leaf[1]} if me.has("leaf") else {}
	leaves.fill(int(q.leaves * me.leaves), RM.make("leaf", lt, ["PETAL"] if petal else []), 0.022 if petal else 0.045, 0.034 if petal else 0.085)
	if lush:
		bits = Leaves.new()
		bits.slim = 0.07
		add_child(bits)
		var bt: Array = me.get("blade", [Vector3(0.20, 0.17, 0.075), Vector3(0.42, 0.33, 0.17)])
		bits.fill(70, RM.make("leaf", {"tone_a": bt[0] * 1.25, "tone_b": bt[1] * 1.15}, ["BIT"]), 0.08, 0.24, true)
	RenderingServer.global_shader_parameter_set("real_wind", 40.0)
	wind = 40.0
	if me.has("fall"):
		_fall(me.fall)


## A hora chega ao sol de verdade (sombra dos lutadores), ao ar, ao reflexo e aos materiais.
func _hour() -> void:
	now = Lugares.tint(Clima.state())
	now.wet = me.get("wet", 0.0)
	if bolt > 0.0: # raio atras das nuvens: o ceu inteiro acende, frio, e apaga em dois tempos
		for k: String in ["sky", "hor", "zen", "air", "airsun"]:
			now[k] = now[k] * (1.0 + 1.5 * bolt) + Vector3(0.10, 0.13, 0.17) * bolt
	# nuvem que passa na frente do sol: devagar e pouco
	var veil := smoothstep(0.55, 0.95, 0.5 + 0.30 * sin(wind * 0.061 + 1.0) + 0.24 * sin(wind * 0.143)) * float(now.cloud)
	Clima.put(now, veil)
	var c: Vector3 = now.sun
	var e := maxf(c.x, maxf(c.y, c.z))
	if _beams:
		_beams.visible = now.rays > 0.001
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


## Fotos do fundo: vistas da camera de referencia encaixam no chao de verdade. Faixas e recortes vem de lugar/fundos.json.
func _back() -> void:
	var z: float = me.get("far", -34.0)
	var k := CAM.z - z
	var d := {"clouds": load(R + "scene/nuvens.png"), "hills": load(R + "scene/serra.png"), "tex": Foto.tex(inf.tex), "band": Vector2(inf.band[0], inf.band[1]), "ref_cam": CAM}
	if me.has("water"):
		d.merge({"hills_k": 0.0, "sway_k": 0.0, "fog": 26.0})
	elif me.has("bridge"):
		d.merge({"hills_k": 0.0, "sway_k": 0.0, "fog": 7.0, "fog_y": 0.90, "deep": 0.92})
	elif me.has("wet"):
		d.merge({"hills_k": 0.0, "sway_k": 0.5, "rain": 1.0})
	elif lift > 0.0:
		d.merge({"sway_k": 0.35, "white": 1.0})
	var bg := _quad(Vector2((RECT[1] - RECT[0]) * k, (RECT[2] - RECT[3]) * k), Vector3(0, CAM.y + (RECT[2] + RECT[3]) * 0.5 * k, z), RM.make("backdrop", d), 50)
	(bg.mesh as QuadMesh).subdivide_width = 63
	(bg.mesh as QuadMesh).subdivide_depth = 23
	z = me.get("close", -9.0)
	k = CAM.z - z
	# o que esta' perto (portal, arvores): cada um no seu arquivo, sem margem vazia. rect em fracao da foto inteira
	for c: Dictionary in inf.near:
		var u := Rect2(c.rect[0], c.rect[1], c.rect[2] - c.rect[0], c.rect[3] - c.rect[1])
		var w: float = (RECT[1] - RECT[0]) * k
		var h: float = (RECT[2] - RECT[3]) * k
		var at := Vector3(RECT[0] * k + (u.position.x + u.size.x * 0.5) * w, CAM.y + RECT[2] * k - (u.position.y + u.size.y * 0.5) * h, z)
		var par := {"tex": Foto.tex(c.tex), "tree": Vector2(2, 3) if me.has("water") else Vector2(c.tree[0], c.tree[1]), "root": c.root, "stiff": 0.3 if lift > 0.0 else me.get("stiff", 1.0)}
		var size := Vector2(u.size.x * w, u.size.y * h)
		var mi := _quad(size, at, RM.make("layer", par), -5)
		mi.mesh = _cells(size, c.grade, "1")
		if "2" in c.grade: # miolo sem furo: sai opaco e antes do ceu, que ali atras nem e' calculado
			_quad(size, at, RM.make("layer", par, ["FULL"]), 40).mesh = _cells(size, c.grade, "2")
		if me.has("water"): # o portal aparece no espelho d'agua
			mi.layers |= 16


## So' os quadrinhos da foto que tem o que mostrar (tools/real/quadrinhos.py). O mesmo lugar e o mesmo UV de um QuadMesh.
func _cells(size: Vector2, grid: String, what: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := roundi(sqrt(grid.length()))
	for o in grid.length():
		if grid[o] != what:
			continue
		for c in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			var uv: Vector2 = (Vector2(o % n, o / n) + c) / n
			st.set_uv(uv)
			st.add_vertex(Vector3((uv.x - 0.5) * size.x, (0.5 - uv.y) * size.y, 0))
	st.index()
	return st.commit()


## Agua ate' o horizonte, nevoa em lencois e, fora do nivel Leve, uma segunda camera por baixo que ve os lutadores no espelho.
func _water(q: Dictionary) -> void:
	var y: float = me.water
	var z: float = me.far
	var k := CAM.z - z
	lake = RM.make("agua", {"tex": Foto.tex(inf.tex), "clouds": load(R + "scene/nuvens.png"), "waves": load(Lugares.path("onda.png")), "marks": soil.tex, "band": Vector2(inf.band[0], inf.band[1]),
		"far": Vector4(RECT[1] * k, CAM.y + RECT[2] * k, CAM.y + RECT[3] * k, z), "fog": 26.0})
	var p := PlaneMesh.new()
	p.size = Vector2(330, -z + 6.0)
	var mi := MeshInstance3D.new()
	mi.mesh = p
	mi.position = Vector3(0, y, (z + 6.0) * 0.5)
	mi.material_override = lake
	lake.render_priority = -20
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	for i in 12:
		rings.append(Vector4(0, 0, -99, 0))
	lake.set_shader_parameter("rings", rings)
	# perto rala, longe fechada
	for c in [[-3.6, 26.0, 1.2, 0.22, 0.085], [-9.0, 40.0, 2.4, 0.42, 0.050], [-19.0, 74.0, 5.2, 0.58, 0.028], [-42.0, 140.0, 11.0, 0.72, 0.014], [-85.0, 260.0, 26.0, 0.85, 0.008]]:
		var m := RM.make("nevoa", {"power": c[3], "seed_": absf(c[0]) * 0.137, "scale": c[4]})
		_quad(Vector2(c[1], c[2]), Vector3(0, y + c[2] * 0.5 - 0.01, c[0]), m, -4 + int(c[0] * 0.1))
	if q.lite:
		return
	twin = SubViewport.new()
	twin.transparent_bg = true
	twin.msaa_3d = Viewport.MSAA_DISABLED
	twin.positional_shadow_atlas_size = 0
	twin.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	twin.mesh_lod_threshold = 6.0
	add_child(twin)
	eye = Camera3D.new()
	eye.cull_mask = 16
	eye.near = 0.1
	eye.far = 40.0
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.tonemap_exposure = 0.4
	eye.environment = e
	twin.add_child(eye)
	eye.current = true
	lake.set_shader_parameter("twin", twin.get_texture())
	lake.set_shader_parameter("gain", 1.0 / 0.4)


## Sem chao embaixo: so' a ponte, e lencois de nevoa que correm pela garganta.
func _bridge() -> void:
	bridge = Ponte.new()
	add_child(bridge)
	bridge.build(soil.tex)
	for c in [[-5.0, 34.0, 3.4, 0.16, 0.060, -2.9], [-13.0, 60.0, 6.5, 0.34, 0.034, -5.2], [-30.0, 110.0, 13.0, 0.52, 0.018, -10.0], [-64.0, 210.0, 26.0, 0.62, 0.009, -19.0], [-108.0, 320.0, 40.0, 0.55, 0.006, -26.0]]:
		_quad(Vector2(c[1], c[2] * 1.5), Vector3(0, c[5] + c[2] * 0.25, c[0]), RM.make("nevoa", {"power": c[3], "seed_": absf(c[0]) * 0.137, "scale": c[4]}), -4 + int(c[0] * 0.1))


## Riscos que caem e respingos no chao, num desenho so'.
func _rain(q: Dictionary) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rn := RandomNumberGenerator.new()
	rn.seed = 5
	var kinds := [] # quantos de cada: fio, respingo no chao, no corpo, goteira, perto da lente, fumaca de agua
	for k: Array in [[0.0, 600, 1250], [1.0, 80, 170], [2.0, 20, 48], [3.0, 14, 34], [4.0, 5, 9], [5.0, 0, 7]]:
		for i in k[1 if q.lite else 2]:
			kinds.append(k[0])
	for i in kinds.size():
		var c := Vector3(rn.randf(), rn.randf(), rn.randf())
		for u in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_uv(u)
			st.set_uv2(Vector2(kinds[i], fmod(i * 0.618034, 1.0)))
			st.add_vertex(c)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.custom_aabb = AABB(Vector3(-50, -10, -50), Vector3(100, 40, 70))
	rain = RM.make("chuva")
	mi.material_override = rain
	mi.material_override.render_priority = 4
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Os lutadores aparecem tambem na camera do espelho.
func twins(rigs: Array) -> void:
	if twin == null:
		return
	for r: Node in rigs:
		for n in r.find_children("*", "VisualInstance3D", true, false):
			n.layers |= 16


func _look_up() -> void:
	var c := get_viewport().get_camera_3d()
	if c == null:
		return
	var s := get_viewport().get_visible_rect().size
	var h := clampi(int(minf(DisplayServer.window_get_size().y, Quality.now().px) * 0.5), 180, 540)
	var want := Vector2i(int(h * s.x / s.y), h)
	if twin.size != want:
		twin.size = want
	# camera espelhada no plano da agua; a imagem sai de cabeca para baixo e o shader desvira
	var y: float = me.water
	var t := c.global_transform
	var f := func(v: Vector3) -> Vector3: return Vector3(v.x, -v.y, v.z)
	eye.global_transform = Transform3D(Basis(f.call(t.basis.x), -f.call(t.basis.y), f.call(t.basis.z)), Vector3(t.origin.x, 2.0 * y - t.origin.y, t.origin.z))
	eye.fov = c.fov


## Onda que nasce em p e se abre.
func ripple(p: Vector3, k: float) -> void:
	rings.pop_front()
	rings.append(Vector4(p.x, p.z, age, k))
	lake.set_shader_parameter("rings", rings)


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
	_beams = mi
	air = RM.make("air", {"gaps": load(Lugares.path("raios.png"))})
	mi.material_override = air
	air.render_priority = 2
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Clarao em volta do sol. Cada peca: lugar na linha sol-centro, tamanho, tinta (linear), forma (0 clarao, 0.5 disco, 1 anel).
func _flare() -> void:
	_sol = {}
	for i in inf.near.size():
		_sol[i] = inf.near[i].sol
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c in [
		[0.0, 1.30, Color(0.95, 0.66, 0.40, 0.0)],
		[0.0, 0.70, Color(0.095, 0.054, 0.030, 1.0)],
	]:
		for u in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_uv(u)
			st.set_uv2(Vector2(c[0], c[1]))
			st.set_color(c[2])
			st.add_vertex(Vector3(u.x, u.y, 0))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.custom_aabb = AABB(Vector3(-50, -10, -50), Vector3(100, 40, 70))
	_glare = mi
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
	var m := RM.make("poeira", {"powder": Vector3(0.80, 0.84, 0.90), "lift": lift} if lift > 0.0 else {})
	m.render_priority = 1
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Quanto do sol a camera ve: o portal e a arvore passam na frente quando ela anda.
func _sun_open(cam: Vector3) -> float:
	var s := Clima.aim(now.disc, now.az)
	var w := cam + s * ((cam.z - float(me.get("close", -9.0))) / -s.z)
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
	if lift > 0.0: # neve: malha fina, porque ela afunda de verdade
		var fine := 0.045 if not Quality.now().lite else 0.09
		var a := -8.0
		while a < 8.0:
			xs.append(a)
			a += fine if absf(a) < 6.4 else 0.2
		xs.append(8.0)
		a = 3.2
		while a > -3.2:
			zs.append(a)
			a -= fine if absf(a) < 2.0 else 0.12
		zs.append(-3.2)
	else:
		for i in 129:
			xs.append(-8.0 + i * 0.125)
		for i in 65:
			zs.append(3.2 - i * 0.1)
	var d := {"marks": soil.tex, "n_tex": Foto.img(Lugares.path("chao_n.png")), "s_tex": Foto.img(Lugares.path("chao_s.png")), "flow": flow.tex}
	if lift > 0.0:
		d.deep = lift
	else:
		d.c_tex = Foto.img(Lugares.path("chao_c.png"))
	ground = RM.make("ground", d, ["SNOW"] if lift > 0.0 else (["WET"] if me.has("wet") else []))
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
	var piso: bool = me.get("piso", false)
	var cd := _tones("land", {"b_c": d.c_tex if piso else load(R + "tex/dry.jpg")})
	if piso:
		cd.n_tex = d.n_tex
	if lift == 0.0 and not piso:
		cd.carpet = load(Lugares.path("tapete.png"))
	_relief(xs, zs, RM.make("campo", cd, ["SNOW"] if lift > 0.0 else (["PISO"] if piso else ["CARPET"])), true)


func _tones(k: String, d: Dictionary) -> Dictionary:
	if me.has(k):
		d.tone_a = me[k][0]
		d.tone_b = me[k][1]
	return d


func _relief(xs: Array, zs: Array, mat: Material, hole: bool) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b: float in zs:
		for a: float in xs:
			var e := 0.12
			var under := 0.04 if hole and absf(a) < 7.9 and absf(b) < 3.15 else 0.0
			st.set_normal(Vector3(height(a - e, b) - height(a + e, b), 2.0 * e, height(a, b - e) - height(a, b + e)).normalized())
			st.add_vertex(Vector3(a, height(a, b) + lift - under, b))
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
	var f := Foto.bytes(Lugares.path("capim.bin")).to_float32_array()
	var j := Lugares.trim()
	_trim = j.trim
	_tops = j.tops
	var hid := Foto.bytes(Lugares.path("oculta.bin")) if Foto.has(Lugares.path("oculta.bin")) else PackedByteArray()
	if hid.size() != f.size() / 10 * 4 or me.has("menu"): # sem conta feita, ou outra camera: nada e' escondido
		hid = PackedByteArray()
		hid.resize(f.size() / 10 * 4)
	var g := [[], [], []]
	var mow := lush # aqui a lamina ceifa: o pe' das plantas em volta pode aparecer, entao nada dele e' escondido
	for i in f.size() / 10:
		if me.has("menu"): # menu: poucas plumas sobre capim escuro, sem flor vermelha
			var kd := int(f[i * 10 + 6])
			var rnd := fposmod(sin(i * 12.9898) * 43758.5, 1.0)
			if kd > 21 or kd < 8 and rnd > 0.26 or kd < 16 and rnd > 0.6:
				continue
		if mow and absf(f[i * 10 + 2]) < 2.3:
			hid[i * 4 + q.hid] = 0
		if f[i * 10 + 9] < q.grass and hid[i * 4 + q.hid] < 255:
			var z := f[i * 10 + 2]
			g[0 if z > 0.0 else (1 if z > -5.0 else 2)].append(i * 10)
			if mow and absf(z) < 2.6:
				cuts.grown(f[i * 10], z, f[i * 10 + 5] * _tops[int(f[i * 10 + 6])], f[i * 10 + 4] * 0.35)
	# ordem: lutadores, capim de perto, de longe, chao, fundo. O que ja' esta' tapado nem e' calculado
	for k in 3:
		_beds(f, hid, g[k], [["NEAR", "LIT"], ["NEAR"], []][k], [-40, -30, -20][k])


## Em canteiros de 5 m: metade do campo esta' sempre fora da tela, e canteiro fora da tela nao vai para o video.
func _beds(f: PackedFloat32Array, hid: PackedByteArray, l: Array, defs: Array, order: int) -> void:
	var bed := {}
	for o: int in l:
		var k := floori(f[o] / 5.0)
		if not bed.has(k):
			bed[k] = []
		bed[k].append(o)
	var mat: ShaderMaterial
	for k: int in bed:
		mat = _tufts(f, hid, bed[k], defs, order, mat)


static var _trim := []
static var _tops := []


func _tufts(f: PackedFloat32Array, hid: PackedByteArray, l: Array, defs: Array, order: int, mat: ShaderMaterial) -> ShaderMaterial:
	var q := QuadMesh.new()
	q.center_offset = Vector3(0, 0.5, 0)
	q.subdivide_width = 0 if Quality.now().lite else 1
	q.subdivide_depth = 3
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = l.size()
	var box := AABB()
	for i in l.size():
		var o: int = l[i]
		var r := f[o + 4] * 0.9 + f[o + 5] * 1.3 # largura e o quanto a ponta deita
		var own := AABB(Vector3(f[o] - r, f[o + 1] - 0.4, f[o + 2] - r), Vector3(r * 2.0, f[o + 5] * 1.2 + 0.6, r * 2.0))
		box = own if i == 0 else box.merge(own)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, f[o + 3]) * Basis.from_scale(Vector3(f[o + 4], f[o + 5], 1.0)), Vector3(f[o], f[o + 1], f[o + 2])))
		mm.set_instance_custom_data(i, Color(f[o + 6] / 32.0, f[o + 7], f[o + 8], hid[o / 10 * 4 + int(Quality.now().hid)] / 254.0))
	if mat == null:
		mat = RM.make("planta", _tones("plant", {"tex": Lugares.atlas(), "tex_l": Lugares.atlas(true), "marks": soil.tex, "cuts": cuts.tex, "flow": flow.tex, "trim": _trim.map(func(v: Array) -> Vector2: return Vector2(v[0], v[1])), "tops": _tops, "shrub_sway": 0.28 if place != "sakura" else 0.75}), defs + (["FROST"] if lift > 0.0 else []))
		mat.render_priority = order
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.custom_aabb = box
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mat


## Folhas de verdade, em tufos. Na frente recebem a sombra dos lutadores; atras, so' a luz pronta.
func _blades(q: Dictionary) -> void:
	var f := Foto.bytes(Lugares.path("folhas.bin")).to_float32_array()
	# canteiros de 3 m: so' vai para o video o que a camera enquadra
	var g := {}
	for i in f.size() / 8:
		if f[i * 8 + 7] < q.grass:
			var key := Vector2i(1 if f[i * 8 + 2] <= -1.3 else (0 if f[i * 8 + 2] < 0.7 else 2), floori(f[i * 8] / 3.0))
			if not g.has(key):
				g[key] = []
			g[key].append(i * 8)
			if lush:
				cuts.grown(f[i * 8], f[i * 8 + 2], f[i * 8 + 4], 0.1)
	var mesh := [_tuft(q.blades, 2), _tuft(ceili(q.blades * 0.67), 2), _tuft(q.blades, 3)] # no fundo a folha e' mais fina que um ponto; rente a camera, a curva aparece
	var mats := []
	for j in 2:
		mats.append(RM.make("folha", _tones("blade", {"marks": soil.tex, "cuts": cuts.tex, "flow": flow.tex}), ["LIT"] if j == 0 else []))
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
			for x in [-1, 1]:
				st.set_uv2(Vector2(x, y))
				st.add_vertex(Vector3(x, y, 0))
		st.set_uv2(Vector2(0, 1))
		st.add_vertex(Vector3(0, 1, 0))
		var o := i * per
		for k in seg:
			var b := o + k * 2
			for v in ([b, b + 1, b + 2, b + 2, b + 1, b + 3] if k < seg - 1 else [b, b + 1, b + 2]):
				st.add_index(v)
	return st.commit()


func reflect(_rig: Node3D) -> void:
	pass


## O chao passa a usar a luz ao vivo.
var probed := false
func probe(t: Texture2D) -> void:
	probed = t != null
	if ground:
		ground.set_shader_parameter("gi", t)
		ground.set_shader_parameter("gi_on", 1.0 if probed else 0.0)


func contact(rigs: Array) -> void:
	var f := []
	var hp := []
	var dn := Vector4()
	for i in 2:
		var r: Node3D = rigs[i]
		var h: Vector3 = r.hips_world()
		_stir(i, r, h)
		hp.append(Vector4(h.x, h.z, clampf(1.0 - h.y / 0.8, 0.0, 1.0), 0))
		for j in 2:
			f.append(Vector4(r.foot[j].x, r.foot[j].z, cos(r.yaw_w[j]), sin(r.yaw_w[j])))
			dn[i * 2 + j] = clampf(1.0 - r.foot_lift[j] * 6.0, 0.0, 1.0)
		if lake:
			_wade(i, r)
		elif not bridge:
			_drag(i, r)
	var g: ShaderMaterial = bridge.wood if bridge else ground
	if rain:
		var b := []
		for r: Node3D in rigs:
			var hd: Vector3 = r.global_transform * r.pos.Head
			var hh: Vector3 = r.hips_world()
			b.append(Vector4(hd.x, hd.y + 0.12, hd.z, 0.09))
			var sh := hd.lerp(hh, 0.36)
			b.append(Vector4(sh.x, sh.y + 0.04, sh.z, 0.23))
		rain.set_shader_parameter("body", b)
		var dr := []
		for r: Node3D in rigs:
			for n: String in ["HandL", "HandR", "FootL", "FootR"]:
				var h: Vector3 = r.global_transform * r.pos[n]
				dr.append(Vector4(h.x, h.y + (-0.10 if n.begins_with("H") else 0.12), h.z, 0.07 if n.begins_with("H") else 0.12))
			var top: Vector3 = r.global_transform * r.pos.Head
			dr.append(Vector4(top.x, top.y + 0.02, top.z, 0.15 if r.armoured else 0.05))
			var tip: Vector3 = r.sword.global_transform * Vector3(0, float(r.sword.get_meta("tip")) - 0.02, 0)
			dr.append(Vector4(tip.x, tip.y, tip.z, 0.01))
		rain.set_shader_parameter("drip", dr)
		rain.set_shader_parameter("bolt", bolt)
	if g:
		g.set_shader_parameter("feet", f)
		g.set_shader_parameter("hips", hp)
		g.set_shader_parameter("down", dn)


## Quem anda, cai ou corta o ar mexe na grama em volta, no rumo do movimento.
func _stir(i: int, r: Node3D, h: Vector3) -> void:
	var d := clampf(get_process_delta_time(), 0.004, 0.05)
	if _was[i] == Vector3.INF or _was[i].distance_to(h) > 1.0:
		_was[i] = h
		_tip[i] = r.tip_world
	var vel: Vector3 = (h - _was[i]) / d
	_was[i] = h
	var t: Vector3 = r.tip_world
	var from: Vector3 = _tip[i]
	var tv: Vector3 = (t - from) / d
	_tip[i] = t
	if hollow or lift > 0.0:
		return
	flow.body(h, vel, 0.62, d)
	var fast := tv.length()
	if fast <= 5.0 or fast >= 60.0:
		_legs(i, r, h, vel, d)
	else: # lamina baixa mexe mais
		var near := clampf(1.5 - t.y * 0.75, 0.15, 1.0)
		flow.gust(t, Vector2(tv.x, tv.z).limit_length(22.0) * d * 4.5 * near, 1.5)
		_legs(i, r, h, vel, d)
		if fast > 7.0 and t.y < 1.5:
			_mow(from, t, r.base_world, tv)


## A lamina passa no mato alto: o que estava acima dela cai em pedacos.
func _mow(a: Vector3, b: Vector3, base: Vector3, tv: Vector3) -> void:
	for k in 3:
		var tip := a.lerp(b, (k + 1) / 3.0)
		for q: float in [1.0, 0.72, 0.45]:
			var p := base.lerp(tip, q)
			if p.y > 1.4:
				continue
			var fell := cuts.cut(p)
			if fell > 0.12 and randf() < 0.6:
				brush_(p, 1 + int(fell * 2.0), tv * 0.10, 0.10)
			if fell > 0.5 and _shed[0] <= 0.0 and sound.is_valid():
				_shed[0] = 0.12
				sound.call("corte", 0.45)
			if fell > 0.12 and bits:
				for n in mini(4, 1 + int(fell * 2.2)):
					bits.toss(p + Vector3(randf_range(-0.10, 0.10), randf_range(0.02, 0.22), randf_range(-0.10, 0.10)), tv * randf_range(0.05, 0.14) + Vector3(randf_range(-0.5, 0.5), randf_range(0.3, 1.5), randf_range(-0.5, 0.5)))


## As pernas abrem caminho: o capim deita onde passam, solta semente e petala, e farfalha.
func _legs(i: int, r: Node3D, h: Vector3, vel: Vector3, d: float) -> void:
	var go := Vector2(vel.x, vel.z).length()
	var fresh := 0.0
	for j in 2:
		var p: Vector3 = r.foot[j]
		if r.foot_lift[j] < 0.12:
			fresh += cuts.tread(p, 0.21, 0.62)
	if h.y < 0.62: # ajoelhado ou caido: o corpo todo amassa
		fresh += cuts.tread(h, lerpf(0.55, 0.30, clampf(h.y / 0.62, 0.0, 1.0)), 0.95)
		if not r.dead.is_empty() and Engine.get_process_frames() % 4 == 0: # o corpo estendido abre uma cama no mato, ate' a frente dele: quem perdeu nao some no capim
			for n: String in ["Head", "Chest", "Hips", "LoLegL", "LoLegR"]:
				var q: Vector3 = r.bone_xf(n).origin
				if q.y < 0.50 + height(q.x, q.z):
					cuts.tread(q, 0.50, 1.25)
					cuts.tread(q + Vector3(0, 0, 0.42), 0.55, 1.25)
	if fresh > 0.6 and go > 0.5:
		brush_(Vector3(h.x, 0, h.z), 1 + int(fresh * 0.35), Vector3(vel.x, 0, vel.z) * 0.35, 0.22)
	_shed[i] = maxf(0.0, _shed[i] - d)
	if go > 1.4 and _shed[i] <= 0.0 and sound.is_valid() and not foley in ["step_areia", "step_pedra"]: # so' onde ha' mato
		_shed[i] = randf_range(0.35, 0.70)
		sound.call("mato", clampf(0.05 + go * 0.035, 0.05, 0.20))


## O que a planta daqui solta quando alguem esbarra: petala, semente, pluma, ou agua.
func brush_(p: Vector3, n: int, v: Vector3, r: float) -> void:
	if fx == null or not me.has("chaff"):
		return
	var c: Array = me.chaff
	if me.has("wet"):
		_drops(Vector3(p.x, randf_range(0.15, 0.4), p.z), n * 2, 0.9)
	fx.chaff(p + Vector3(0, float(c[3]) * randf_range(0.5, 1.0), 0), n, v, r, c[0], c[1], c[2])


func _drops(p: Vector3, n: int, k: float) -> void:
	if fx:
		var c := Color("a9b9bc") * clampf(now.exp, 0.6, 1.0)
		c.a = 0.55
		fx.burst(3, p, n, Vector3(0, 1.0, 0.1), 0.8, 1.6 * k, 0.0065, 0.5, c)


var _last := [[Vector3.INF, Vector3.INF], [Vector3.INF, Vector3.INF]]


## Pe' apoiado que escorrega risca a terra; na neve, ate' o pe' que passa baixo abre um sulco e joga neve para a frente.
func _drag(i: int, r: Node3D) -> void:
	var low := 0.008 if lift == 0.0 else lift * 0.75
	for j in 2:
		var p: Vector3 = r.foot[j]
		if r.foot_lift[j] > low or _last[i][j] == Vector3.INF:
			_last[i][j] = p
		elif _last[i][j].distance_to(p) > 0.07:
			var v: Vector3 = p - _last[i][j]
			if v.length() < 0.6:
				if lift > 0.0:
					soil.drag(_last[i][j], p, 0.095, clampf(0.80 - r.foot_lift[j] / lift, 0.18, 0.70), 0.12, 0.0, 0.0)
					_snowy(p + v * 0.6, v.normalized() * 1.0, 2, 0.7)
				else:
					soil.drag(_last[i][j], p, 0.042, 0.45)
			_last[i][j] = p


## Torroes e po' de neve.
func _snowy(p: Vector3, v: Vector3, n: int, k := 1.0) -> void:
	if fx == null:
		return
	var c := Color("dfe4ea") * clampf(now.exp, 0.6, 1.0)
	c.a = 0.95
	fx.burst(3, Vector3(p.x, lift, p.z), n, v + Vector3(0, 0.9, 0), 0.55, 1.7 * k, 0.014, 0.55, c)
	c.a = 0.5
	fx.burst(2, Vector3(p.x, lift, p.z), maxi(1, n / 2), v * 0.5 + Vector3(0, 0.5, 0), 0.8, 0.6 * k, 0.055, 0.7, c)


## Perna que anda dentro da agua puxa ondas atras de si.
func _wade(i: int, r: Node3D) -> void:
	for j in 2:
		var p: Vector3 = r.foot[j]
		if _last[i][j] == Vector3.INF or _last[i][j].distance_to(p) > 1.0:
			_last[i][j] = p
		elif r.foot_lift[j] < 0.10 and _last[i][j].distance_to(p) > 0.16:
			ripple(p, 0.38)
			_last[i][j] = p


func _splash(p: Vector3, n: int, k: float) -> void:
	if fx:
		var c := Color("b9c6cc") * clampf(now.exp, 0.6, 1.0)
		c.a = 0.55
		fx.burst(0, Vector3(p.x, 0.04, p.z), n, Vector3(0, 1.0, 0), 0.7, 1.7 * k, 0.007, 0.5, c)


func step(p: Vector3, yaw: float, k := 1.0) -> void:
	if lake:
		ripple(p, 0.9 * k)
		_splash(p, 5, k)
		return
	if bridge:
		bridge.hit(p.x, 0.55 * k)
		return
	if me.has("wet"): # barro: agua clara para cima, lama escura para os lados
		_splash(p, 6, 1.0 * k)
		if fx:
			fx.burst(3, Vector3(p.x, 0.02, p.z), 5, Vector3(sin(yaw) * -0.5, 0.8, 0.2), 0.8, 1.5 * k, 0.010, 0.5, Color(0.13, 0.105, 0.075, 0.95))
	if lift > 0.0:
		var f := Vector3(sin(yaw), 0, cos(yaw))
		soil.stamp(p + f * 0.03, yaw, 0.190, 0.100, 0.98, 0.30, 0.0, 0.0, 0.0)
		_snowy(p, f * 0.5, 4, k)
		return
	soil.foot(p, yaw, 0.80 * k)
	leaves.kick(p, 0.34, Vector3.ZERO, 0.8 * k)


## Corpo ou joelho no chao.
func thud(p: Vector3, big: bool, yaw: float) -> void:
	if lake:
		for i in 3 if big else 1:
			ripple(p + Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.2, 0.2)) * float(i), 2.2 if big else 1.4)
		_splash(p, 22 if big else 9, 1.6 if big else 1.2)
		return
	if bridge:
		bridge.hit(p.x, 1.6 if big else 1.0)
		return
	if lush:
		cuts.tread(p, 0.75 if big else 0.4, 1.0)
		flow.gust(p, Vector2(0.0, 0.0) + Vector2.from_angle(randf() * TAU) * 1.5, 1.6)
		brush_(p, 16 if big else 6, Vector3(0, 0.6, 0), 0.5)
	if me.has("wet"):
		_splash(p, 22 if big else 9, 1.4)
		if fx:
			fx.burst(3, Vector3(p.x, 0.02, p.z), 14 if big else 5, Vector3(0, 0.9, 0.2), 0.9, 2.0, 0.013, 0.6, Color(0.13, 0.105, 0.075, 0.95))
	if lift > 0.0:
		soil.stamp(p, yaw, 0.72 if big else 0.20, 0.30 if big else 0.16, 0.92, 0.35, 0.0, 0.0, 0.02)
		_snowy(p, Vector3.ZERO, 22 if big else 9, 1.5 if big else 1.1)
		return
	soil.stamp(p, yaw, 0.55 if big else 0.16, 0.24 if big else 0.12, 0.40, 0.45, 0.0, 0.5, 0.08)
	leaves.kick(p, 1.1 if big else 0.6, Vector3.ZERO, 1.9)


## Rajada que se ouve chegar e, na chuva, trovoada longe: o clarao primeiro, o som segundos depois.
func _weather(d: float) -> void:
	var g := 0.62 + 0.24 * sin(wind * 0.21) + 0.20 * sin(wind * 0.083 + 1.7) # o mesmo gale() de luz.gdshaderinc
	if fx:
		fx.gust = g
		fx.dim = clampf(float(now.exp) * (0.55 if float(now.cover) > 0.5 else 0.9), 0.4, 1.0)
	gust = smoothstep(0.35, 1.02, g)
	_puff -= d
	if g > 0.86 and _puff <= 0.0 and sound.is_valid():
		_puff = randf_range(9.0, 16.0)
		sound.call("rajada", 0.36 * float(Lugares.ABERTO.get(Lugares.id, 0.0)))
	if not me.has("wet"):
		return
	# a chuva nunca cai igual: aperta e afrouxa em ondas lentas, com o vento, e desaba depois do trovao
	_surge = maxf(0.0, _surge - d / 11.0)
	var w := 0.38 + 0.24 * sin(wind * 0.36 + 0.6) + 0.18 * sin(wind * 0.131 + 2.1) + 0.16 * (gust - 0.5) + 0.07 * sin(wind * 0.53)
	pour = lerpf(pour, clampf(w + 0.60 * sin(minf(1.0, (1.0 - _surge) * 3.0) * PI * 0.5) * _surge, 0.04, 1.0), 1.0 - exp(-0.8 * d))
	bolt = maxf(0.0, bolt - d * 2.6)
	if bolt > 0.35 and bolt < 0.45 and randf() < 0.25:
		bolt = 0.8
	_storm -= d
	if _storm <= 0.0:
		_storm = randf_range(24.0, 52.0)
		_roll = randf_range(1.4, 3.2)
		bolt = randf_range(0.6, 1.0)
	if _roll > 0.0:
		_roll -= d
		if _roll <= 0.0 and sound.is_valid():
			if randf() < 0.45: # as vezes estala perto; quase sempre rola longe
				sound.call("trovao", randf_range(0.45, 0.75))
			sound.call("longe", randf_range(0.5, 0.9))
			_surge = 1.0


## Vento que chega num ponto: a mesma frente que deita o capim (vento.gdshaderinc), para roupa e cabelo responderem junto com ele.
func breeze_at(p: Vector3) -> Vector3:
	var g := 0.62 + 0.24 * sin(wind * 0.21) + 0.20 * sin(wind * 0.083 + 1.7)
	var f := p.x * 0.55 + p.z * 0.24 - wind * 1.25
	var wave := 0.5 + 0.5 * sin(p.x * 0.15 - wind * 0.58) * sin(wind * 0.231 + 0.8)
	var v := (0.35 + 1.15 * g * (0.45 + 0.55 * wave) + 0.22 * sin(f)) * lerpf(0.55, 1.0, float(Lugares.ABERTO.get(Lugares.id, 1.0)))
	return Vector3(1.0, 0.0, 0.23 + 0.18 * sin(f * 0.71)) * 1.5 * v


func _process(d: float) -> void:
	wind += d * (0.92 + 0.22 * sin(wind * 0.19) + 0.14 * sin(wind * 0.071 + 2.0)) # o proprio vento acelera e acalma
	RenderingServer.global_shader_parameter_set("real_wind", wind)
	Clima.step(d)
	_tick += 1
	_weather(d)
	if _tick % 6 == 0 or bolt > 0.0: # dez vezes por segundo sobra: a luz anda devagar
		_hour()
	leaves.step(minf(d, 0.05))
	if bits:
		bits.step(minf(d, 0.05))
	if bridge:
		bridge.step(d)
	elif lake:
		age += d
		lake.set_shader_parameter("clock", age)
		if twin:
			_look_up()
	else:
		flow.step(minf(d, 0.034))
		cuts.flush()
	soil.flush()
	if flare:
		var c := get_viewport().get_camera_3d()
		if c:
			# as folhas da mata passam na frente do sol: o brilho oscila devagar
			_glare.visible = now.flare > 0.001
			flare.set_shader_parameter("power", now.flare * _sun_open(c.global_position) * (0.86 + 0.10 * sin(wind * 0.83) + 0.06 * sin(wind * 1.91 + 1.0)))

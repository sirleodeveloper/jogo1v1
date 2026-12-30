extends "res://view/arena.gd"
## Campo ao entardecer: sol baixo de tras, copas que sombreiam a clareira, nuvens que correm, terreno com relevo e memoria.

const RM = preload("res://real/mats.gd")
const Quality = preload("res://real/quality.gd")
const Marks = preload("res://real/marks.gd")
const Leaves = preload("res://real/leaves.gd")
const R := "res://assets/real/"
const SUN_U := 0.6064 ## onde o sol esta' na foto do ceu
const AZ := -30.0 ## para onde queremos o sol, em graus a partir do fundo (negativo = esquerda)
const EL_SKY := 9.5 ## altura do disco no ceu
const EL := 19.0 ## altura da luz: um pouco acima do disco, para a sombra caber na tela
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
	if q.trees:
		_canopy()
	_air()
	leaves = Leaves.new()
	add_child(leaves)
	leaves.fill(q.leaves, RM.make("leaf"))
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
	var sky := Sky.new()
	var pm := PanoramaSkyMaterial.new()
	pm.panorama = load(R + "sky.hdr")
	sky.sky_material = pm
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.sky_rotation = Vector3(0, deg_to_rad((SUN_U - 0.5) * 360.0 - AZ), 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.62
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.0
	env.tonemap_agx_contrast = 1.45
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color("a98a6c")
	env.fog_density = 0.0085
	env.fog_sun_scatter = 0.45
	env.fog_sky_affect = 0.0
	if q.glow:
		env.glow_enabled = true
		env.glow_intensity = 0.45
		env.glow_strength = 0.9
		env.glow_bloom = 0.0
		env.glow_hdr_threshold = 1.1
		env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	we.environment = env
	add_child(we)


func _suns(q: Dictionary) -> void:
	add_child(sun)
	sun.look_at_from_position(_dir(EL) * 10.0, Vector3.ZERO)
	sun.light_color = Color("ffb877")
	sun.light_energy = 5.4
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 14.0
	sun.directional_shadow_fade_start = 0.85
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.0
	sun.shadow_blur = 1.3 if q.soft > 1 else 1.0
	# as duas luzes de apoio so' tocam os lutadores: o campo inteiro paga uma luz so'
	for l in [[Vector3(5, 4, 8), Color("94a6c0"), 0.95], [Vector3(-7.0, 3.6, -3.2), Color("ffb070"), 3.0]]:
		var d := DirectionalLight3D.new()
		add_child(d)
		d.look_at_from_position(l[0], Vector3.ZERO)
		d.light_color = l[1]
		d.light_energy = l[2]
		d.light_specular = 0.6
		d.light_cull_mask = 2
		d.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY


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
		RM.make("backdrop", {"far_tex": load(R + "scene/fundo.webp"), "tex": load(R + "scene/mata.webp"), "ref_cam": CAM, "sun": Vector2(s.x, s.y) / -s.z}))
	z = -9.0
	k = CAM.z - z
	for c in [[546, 0, 1274, 503, Vector3(0.80, 0.76, 0.74)], [1536, 0, 2006, 503, Vector3(0.62, 0.62, 0.66)]]:
		var u := Rect2(c[0] / 2560.0, c[1] / 799.0, (c[2] - c[0]) / 2560.0, (c[3] - c[1]) / 799.0)
		var w: float = (RECT[1] - RECT[0]) * k
		var h: float = (RECT[2] - RECT[3]) * k
		_quad(Vector2(u.size.x * w, u.size.y * h), Vector3(RECT[0] * k + (u.position.x + u.size.x * 0.5) * w, CAM.y + RECT[2] * k - (u.position.y + u.size.y * 0.5) * h, z),
			RM.make("layer", {"tex": load(R + "scene/perto.webp"), "crop": Vector4(u.position.x, u.position.y, u.end.x, u.end.y), "grade": c[4]}), -5)


func _air() -> void:
	_quad(Vector2(30, 9), Vector3(0, 3.4, -2.2), RM.make("air", {"to_sun": _dir(EL_SKY)}), 2)


## Malha com relevo: fina perto da luta, larga longe.
func _ground_() -> void:
	var xs := []
	var zs := []
	var x := -24.0
	while x <= 24.0:
		xs.append(x)
		x += 0.25 if absf(x) < 9.0 else 0.75
	var z := 5.0
	while z > -30.0:
		zs.append(z)
		z -= 0.16 if z > -3.5 else lerpf(0.3, 1.6, clampf((-3.5 - z) / 20.0, 0, 1))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b: float in zs:
		for a: float in xs:
			var e := 0.12
			st.set_normal(Vector3(height(a - e, b) - height(a + e, b), 2.0 * e, height(a, b - e) - height(a, b + e)).normalized())
			st.set_tangent(Plane(1, 0, 0, 1))
			st.add_vertex(Vector3(a, height(a, b), b))
	var w := xs.size()
	for j in zs.size() - 1:
		for i in w - 1:
			var o := j * w + i
			for v in [o, o + w, o + 1, o + 1, o + w, o + w + 1]:
				st.add_index(v)
	var g := MeshInstance3D.new()
	g.mesh = st.commit()
	ground = RM.make("ground", {"land": load(R + "tex/terreno.png"), "marks": soil.tex, "a_c": load(R + "tex/mud.jpg"), "a_n": load(R + "tex/mud_n.png"), "b_c": load(R + "tex/dry.jpg"), "b_n": load(R + "tex/dry_n.png")})
	g.material_override = ground
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)


## Tufos: os que o nivel pede, da frente para tras, para o video descartar o que esta' tapado.
func _field(q: Dictionary) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var n := FastNoiseLite.new()
	n.seed = 5
	n.frequency = 0.16
	var tall := []
	var low := []
	var put := func(to: Array, x: float, z: float, h: float, short: bool) -> void:
		var pick := r.randf()
		var b := Basis(Vector3.UP, r.randf_range(-0.55, 0.55)).scaled(Vector3(h * r.randf_range(0.42, 0.62) * (1.5 if short else 1.0) * (1.0 if r.randf() < 0.5 else -1.0), h, 1.0))
		var c := Color(r.randf(), r.randf(), 1.0 if short else 0.0, 0)
		if pick < q.grass:
			to.append([Transform3D(b, Vector3(x, height(x, z) - 0.08, z)), c])
	for i in 2500:
		var z := lerpf(-2.3, -27.0, pow(r.randf(), 1.35))
		var half := 1.12 * (8.6 - z) + 1.0
		var x := r.randf_range(-half, half)
		var path := -2.9 + ((-10.5 - z) * 0.12 if z < -10.5 else (z + 10.5) * 0.20 + 0.35 * sin((z + 10.5) * 0.55))
		var gap := absf(x - path)
		var m := n.get_noise_2d(x, z) # touceiras altas e clareiras baixas em vez de um muro reto
		if gap < 0.75 or z > -2.9 + m * 1.6:
			continue
		var h := (r.randf_range(0.95, 1.45) + m * 0.9) * smoothstep(-1.6, -4.8, z) * smoothstep(0.5, 1.6, gap) + 0.34
		put.call(tall, x, z, h, h < 0.62)
	for i in 460:
		var x := r.randf_range(-9.5, 9.5)
		var m := n.get_noise_2d(x * 2.0, 7.0)
		put.call(low, x, r.randf_range(-3.3, -1.75) - m * 0.7, r.randf_range(0.20, 0.55) * (1.0 + m), true)
	for i in 60:
		var x := r.randf_range(-6.5, 6.5)
		put.call(low, x, r.randf_range(2.0, 3.3), r.randf_range(0.16, 0.46) * (0.7 + 0.5 * absf(x) / 6.5), true)
	for s in [[tall, false], [low, q.blades]]:
		_tufts(s[0], s[1])


func _tufts(l: Array, cast: bool) -> void:
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0].origin.z > b[0].origin.z)
	var q := QuadMesh.new()
	q.center_offset = Vector3(0, 0.5, 0)
	q.subdivide_depth = 1 if Quality.now().lite else 3
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = l.size()
	for i in l.size():
		mm.set_instance_transform(i, l[i][0])
		mm.set_instance_custom_data(i, l[i][1])
	var mat := RM.make("susuki", {"tex": load(R + "tex/susuki.png"), "marks": soil.tex})
	reeds.append(mat)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.custom_aabb = AABB(Vector3(-45, -1, -30), Vector3(90, 5, 36))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Copas entre o sol e a clareira, fora da tela: a luz chega ao chao em manchas que se mexem.
func _canopy() -> void:
	var s := _dir(EL)
	var side := Vector3.UP.cross(s).normalized()
	for c in [[-4.6, 0.2, 3.4, 0.0], [-0.9, -1.0, 2.5, 1.7], [2.3, 0.8, 3.1, 3.1], [5.6, -0.6, 3.6, 4.4]]: # ponto do chao (x, z), tamanho
		var mi := _quad(Vector2(c[2], c[2]), Vector3.ZERO, RM.make("caster", {"tex": load(R + "tex/copa.png"), "seed": c[3]}))
		mi.look_at_from_position(Vector3(c[0], 0, c[1]) + s * 9.0, Vector3(c[0], 0, c[1]) + s * 20.0)
		mi.rotate_object_local(Vector3.BACK, c[3])
		mi.position += side * 0.2
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY


func reflect(_rig: Node3D) -> void:
	pass


func contact(rigs: Array) -> void:
	var f := []
	var hp := []
	for i in 2:
		var r: Node3D = rigs[i]
		var h: Vector3 = r.hips_world()
		for m in reeds:
			m.set_shader_parameter("push_a" if i == 0 else "push_b", h)
		hp.append(Vector4(h.x, h.z, clampf(1.0 - h.y / 0.8, 0.0, 1.0), 0))
		for j in 2:
			f.append(Vector4(r.foot[j].x, r.foot[j].z, r.foot_lift[j], 0))
		_drag(i, r)
	ground.set_shader_parameter("feet", f)
	ground.set_shader_parameter("hips", hp)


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
	soil.foot(p, yaw, 0.62 * k)
	leaves.kick(p, 0.34, Vector3.ZERO, 0.8 * k)


## Corpo ou joelho no chao.
func thud(p: Vector3, big: bool, yaw: float) -> void:
	soil.stamp(p, yaw, 0.55 if big else 0.16, 0.24 if big else 0.12, 0.40, 0.45, 0.0, 0.5, 0.08)
	leaves.kick(p, 1.1 if big else 0.6, Vector3.ZERO, 1.9)


func _process(d: float) -> void:
	wind += d
	RenderingServer.global_shader_parameter_set("real_wind", wind)
	leaves.step(minf(d, 0.05))
	soil.flush()

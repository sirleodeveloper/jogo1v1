extends "res://view/fighter_rig.gd"
## Lutador realista: mesmo esqueleto e mesma animacao, corpo e roupa novos, pano com fisica.

const RM = preload("res://real/mats.gd")
const T := "res://assets/real/tex/"

var kind := "ronin"
static var _info := {}
static var _take := []
var nod := Vector3.ZERO


static func outfit(k: String) -> Dictionary:
	if k == "ronin":
		return {
			"kosode": RM.cloth("linen", "2b3440", "424c56", {"scale": Vector2(4, 4), "bump": 1.6, "through": 0.10, "fuzz": 0.30}),
			"juban": RM.cloth("linen", "9d9482", "857b68", {"scale": Vector2(5, 5), "bump": 1.2}),
			"collar": RM.cloth("linen", "171c24", "232a33", {"scale": Vector2(5, 5), "bump": 1.4}),
			"hakama": RM.cloth("wool", "302b26", "443c33", {"scale": Vector2(5, 5), "bump": 0.9, "hem": 0.12, "hem_h": 0.38, "stripe": 0.30, "through": 0.08, "fuzz": 0.25}),
			"obi": RM.cloth("hessian", "3d1c17", "2b1914", {"scale": Vector2(6, 6), "bump": 1.0}),
			"himo": RM.cloth("wool", "26221e", "3a332b", {"scale": Vector2(7, 7)}),
			"kyahan": RM.cloth("linen", "2a2a2a", "3a3835", {"scale": Vector2(5, 5), "hem": 0.0}),
			"tabi": RM.cloth("linen", "4a443b", "5c5548", {"scale": Vector2(6, 6), "hem": 0.0, "hem_h": 0.14}),
			"straw": RM.cloth("hessian", "85683e", "6a5030", {"scale": Vector2(9, 9), "bump": 1.4, "hem": -0.02, "hem_h": 0.12}),
			"tekko": RM.cloth("leather", "3a2418", "22150f", {"scale": Vector2(5, 5), "rough": 0.80, "spec": 0.45, "fuzz": 0.0, "wear": 0.6}),
			"cord": RM.cloth("hessian", "3b1a14", "2a1511", {"scale": Vector2(12, 12), "bump": 1.4}),
		}
	return {
		"kosode": RM.cloth("wool", "22262b", "31353a", {"scale": Vector2(5, 5), "bump": 0.9, "fuzz": 0.25}),
		"collar": RM.cloth("linen", "6d6454", "57503f", {"scale": Vector2(5, 5)}),
		"hakama": RM.cloth("wool", "35302c", "46403a", {"scale": Vector2(4, 4), "bump": 0.9, "hem": 0.30, "hem_h": 0.30, "through": 0.05}),
		"obi": RM.cloth("wool", "7c725f", "605743", {"scale": Vector2(7, 7)}),
		"kyahan": RM.cloth("linen", "23252a", "302f30", {"scale": Vector2(5, 5)}),
		"tabi": RM.cloth("linen", "26241f", "37332b", {"scale": Vector2(6, 6), "hem": 0.0, "hem_h": 0.14}),
		"straw": RM.cloth("hessian", "7d623c", "624a2d", {"scale": Vector2(9, 9), "bump": 1.4, "hem": -0.02, "hem_h": 0.12}),
		"lames": RM.cloth("lace", "471613", "121110", {"scale": Vector2(1, 1), "lace": 1.0, "bump": 1.1, "fuzz": 0.35, "wear": 0.25, "dirt": Color("3a2c22")}),
		"lacquer": RM.cloth("leather", "15120f", "1d1814", {"scale": Vector2(4, 4), "rough": 0.42, "spec": 0.65, "fuzz": 0.0, "bump": 0.35, "wear": 0.5}),
		"iron": RM.cloth("leather", "4a4846", "2f2a27", {"scale": Vector2(6, 6), "rough": 0.62, "metal": 0.9, "fuzz": 0.0, "bump": 0.45, "wear": 0.5}),
		"gold": RM.cloth("leather", "8a6a35", "5a4526", {"scale": Vector2(8, 8), "rough": 0.55, "metal": 1.0, "fuzz": 0.0, "bump": 0.3, "wear": 0.4}),
		"mask": RM.cloth("leather", "2a0f0c", "170a08", {"scale": Vector2(8, 8), "rough": 0.45, "spec": 0.6, "fuzz": 0.0, "bump": 0.4, "wear": 0.45}),
		"tekko": RM.cloth("leather", "17130f", "221b15", {"scale": Vector2(6, 6), "rough": 0.7, "spec": 0.45, "fuzz": 0.0}),
		"cord": RM.cloth("hessian", "6a2a1f", "4a2018", {"scale": Vector2(12, 12), "bump": 1.4}),
	}


func setup(b: Dictionary) -> void:
	build = b
	kind = b.get("real", "ronin")
	cuts.clear()
	skins.clear()
	lit.clear()
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/real/%s.json" % kind))
	_info[kind] = m
	voice = 0.98
	k_size = m.height / 1.745
	for n in m.bones:
		rest[n] = Vector3(m.bones[n][0], m.bones[n][1], m.bones[n][2])
	for s in ["L", "R"]:
		var g: Dictionary = m["grip" + s]
		grip[s] = {"pos": Vector3(g.pos[0], g.pos[1], g.pos[2]), "axis": Vector3(g.axis[0], g.axis[1], g.axis[2]).normalized()}
	var body: Node3D = load("res://assets/real/%s.glb" % kind).instantiate()
	add_child(body)
	skel = body.find_children("*", "Skeleton3D", true, false)[0]
	for n in rest:
		ids[n] = skel.find_bone(n)
	var o := outfit(kind)
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		var n := String(mi.name)
		mi.extra_cull_margin = 1.0
		mi.lod_bias = 0.45 # a margem acima engana a conta de distancia: sem isto o celular desenha triangulos menores que um ponto
		mi.layers = 3
		match n:
			"skin":
				mi.material_override = RM.make("skin", {"tex": load(T + "skin_%s.jpg" % kind), "tex_n": load(T + "skin_%s_n.png" % kind)})
			"eyes":
				mi.material_override = RM.make("eye", {"tex": load(T + "eye.png")})
			"hair":
				mi.material_override = RM.make("hair", {"tex": load(T + "hair.png"), "color_a": Color("3d332c")})
			"brows":
				mi.material_override = RM.make("hair", {"tex": load(T + "brow_%s.png" % kind), "color_a": Color("15100e"), "cut": 0.22, "shine": 0.0})
			"lashes":
				mi.material_override = RM.make("hair", {"tex": load(T + "lash.png"), "color_a": Color("0c0a09"), "cut": 0.5, "shine": 0.0})
			_:
				mi.material_override = o[n]
		mi.material_override.render_priority = -60 # desenhados primeiro: escondem o que esta' atras
		if n in ["brows", "lashes", "eyes", "kyahan", "juban", "collar", "obi", "himo", "tabi", "tekko", "cord", "mask"]: # tapados por outra peca: nao mudam a sombra
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if not n in ["brows", "lashes", "eyes", "hair"]:
			skins.append(mi.material_override)
	sword = _katana()
	add_child(sword)
	var info := Arsenal.stats(b.sword, b.style)
	cls = info.class
	two_hands = info.two_hands
	_springs(m)
	moved_ok = false
	feet_ready = false
	key = ""
	sword_drop = -1.0


## Katana escaneada (Poly Haven, CC0). Origem na pegada, lamina em +Y, fio em +X.
func _katana() -> Node3D:
	var root := Node3D.new()
	var mi := MeshInstance3D.new()
	var src: Node = load("res://assets/real/katana.glb").instantiate()
	mi.mesh = src.find_children("*", "MeshInstance3D", true, false)[0].mesh
	src.free()
	mi.position.y = 0.062
	mi.layers = 3
	steel = RM.make("steel", {"tex": load(T + "katana.jpg"), "tex_n": load(T + "katana_n.jpg"), "tex_m": load(T + "katana_m.jpg")})
	mi.material_override = steel
	steel.render_priority = -60
	root.add_child(mi)
	root.set_meta("tip", 0.062 + 0.696)
	root.set_meta("base", 0.11)
	root.set_meta("off_hand", -0.125)
	root.set_meta("steel", steel)
	return root


## Pano solto, cordoes e placas balancam com peso e batem nas pernas.
func _springs(m: Dictionary) -> void:
	var sp := SpringBoneSimulator3D.new()
	skel.add_child(sp)
	var chains := []
	var kids := {}
	for e in m.extra:
		kids[e[1]] = e[0]
	for e in m.extra:
		if ids.has(e[1]): # começo de uma corrente
			var end: String = e[0]
			while kids.has(end):
				end = kids[end]
			chains.append([e[0], end])
	sp.setting_count = chains.size()
	for i in chains.size():
		var c: Array = chains[i]
		sp.set_root_bone_name(i, c[0])
		sp.set_end_bone_name(i, c[1])
		var heavy: bool = c[0].begins_with("Kz") or c[0].begins_with("Sode")
		var hk: bool = c[0].begins_with("Hk")
		sp.set_stiffness(i, 1.6 if heavy else (0.7 if hk else 0.25))
		sp.set_drag(i, 0.45 if heavy else (0.55 if hk else 0.5))
		sp.set_gravity(i, 1.2 if heavy else (1.6 if hk else 1.8))
		sp.set_radius(i, 0.02 if heavy else (0.025 if hk else 0.01))
		sp.set_rotation_axis(i, SkeletonModifier3D.ROTATION_AXIS_ALL)
		sp.set_enable_all_child_collisions(i, true)
	for s in ["L", "R"]:
		for q in [["UpLeg", "LoLeg", 0.085], ["LoLeg", "Foot", 0.058]]:
			var a: Vector3 = rest[q[0] + s]
			var d: Vector3 = rest[q[1] + s] - a
			var c := SpringBoneCollisionCapsule3D.new()
			c.radius = q[2]
			c.height = d.length() + q[2] * 2.0
			sp.add_child(c)
			c.bone_name = q[0] + s
			var y := d.normalized()
			var x := y.cross(Vector3.BACK).normalized()
			c.position_offset = d * 0.5
			c.rotation_offset = Basis(x, y, x.cross(y)).get_rotation_quaternion()


## Balanco de guarda gravado de uma pessoa de verdade (CMU), somado a pose; cada lutador le um trecho diferente.
func _life(o: Sim.Fighter, p: Dictionary, r: Dictionary, tired: float, delta: float) -> void:
	if _take.is_empty():
		_take = JSON.parse_string(FileAccess.get_file_as_string("res://assets/real/guarda.json")).q
	var calmer := r.duplicate()
	calmer.sway = r.sway * 0.35
	super(o, p, calmer, tired, delta)
	var f := fposmod((time + (0.0 if kind == "ronin" else 4.3)) * 30.0 * lerpf(0.85, 1.25, tired), float(_take.size()))
	var i := int(f)
	var a: Array = _take[i]
	var b: Array = _take[(i + 1) % _take.size()]
	var u := f - i
	var g := func(n: int) -> Vector3:
		return Vector3(lerpf(a[n], b[n], u), lerpf(a[n + 1], b[n + 1], u), lerpf(a[n + 2], b[n + 2], u)) * alive
	p.hip += g.call(0)
	p.hr += g.call(3)
	p.ch += g.call(6)
	p.h += g.call(12)
	nod = g.call(9)


## A cabeca procura o rival com o movimento gravado.
func _solve(p: Dictionary, live: bool, delta: float) -> void:
	super(p, live, delta)
	if live and ids.has("Head"):
		skel.set_bone_pose_rotation(ids.Head, skel.get_bone_pose_rotation(ids.Head) * Quaternion.from_euler(nod))


func _cloth(_delta: float, _live: bool) -> void:
	pass


func _self_shade() -> void:
	pass

extends "res://view/fighter_rig.gd"
## Lutador realista: mesmo esqueleto e mesma animacao, corpo e roupa novos, pano com fisica.

const Foto = preload("res://real/foto.gd")
const RM = preload("res://real/mats.gd")
const Visual = preload("res://real/visual.gd")
const Pecas = preload("res://real/pecas.gd")
const Corpo = preload("res://real/corpo.gd")
const T := "res://assets/real/tex/"

var kind := "ronin"
var visual := {}
var corpo: Corpo ## as medidas desta pessoa
var parts := {} ## nome da peca -> malha
var fios: Array[MeshInstance3D] = []
var face_of := "" ## de quem e' o rosto montado
var owners := [0, 1, 2, 3] ## que peca de pano mora em volta de cada perna e braco; -1 = nenhuma
static var _info := {}
static var _take := []
var nod := Vector3.ZERO
const Arena = preload("res://real/arena.gd")
const SOLE := [-0.050, 0.110, 0.185] ## calcanhar, bola do pe' e ponta, a partir do tornozelo
const HALF := 0.045 ## meia largura da sola
const PRESS := 0.004 ## a sandalia assenta um pouco na terra
var yaw_w := [0.0, 0.0] ## rumo de cada pe' no mundo: apoiado, nao gira
var yaw_ok := false
const Pano = preload("res://real/pano.gd")
const Placas = preload("res://real/placas.gd")
var placas: Placas
var sex := "m"
var armoured := false ## o golpe bate em laminas de couro laqueado, nao em pano
var pano_on := false
var pano_mats: Array[ShaderMaterial] = []
var pano: Pano ## pano simulado; nulo = molas nos ossos
var slot := 0
var up_of := {} ## osso solto -> pai
var restart := true
var restart_hair := true
const Golpes = preload("res://real/golpes.gd")
const Atos = preload("res://real/atos.gd")
const Presa = preload("res://real/presa.gd")
const Rosto = preload("res://real/rosto.gd")
const Fios = preload("res://real/fios.gd")
const Reacao = preload("res://real/reacao.gd")
var reacao := Reacao.new()
var zone := "" ## onde o ultimo golpe pegou, para a reacao do corpo
var rosto: Rosto
var cabelo: Fios
var air := Vector3(1.5, 0.0, 0.35) ## vento do lugar agora (duel.gd)
var foe: Node3D ## o rival, para onde os olhos vao
var presa: Presa ## a minha lamina esta' (ou ficou) no corpo do outro
var stuck: Presa ## a lamina do outro esta' no meu
var _few := {}
var _torn_n := 0
var _pts := {} ## peca -> [pontos no molde, uv]: para achar onde o corte abre o pano
var cut := "" ## caminho escolhido para o golpe atual
var cut_of := ""
var last_cut := 0
const CALM := {"hip": Vector3(0, -0.01, 0), "hr": Vector3(0, 0.10, 0), "ch": Vector3(0.0, 0.10, 0), "fl": Vector3(0.12, 0, -0.04), "fr": Vector3(-0.12, 0, 0.06), "yl": 0.35, "yr": -0.25,
	"h": Vector3(-0.285, 0.775, 0.10), "b": Vector3(-0.22, -0.80, 0.50), "e": Vector3(0, -0.6, -0.8), "o": Vector3(0.265, 0.775, 0.045), "two": 0.0}
static var _maos := {} ## pegadas calculadas por tools/real/maos.py
var pull := Vector3.ZERO ## a espada cede para a mao de tras alcancar o cabo
var dedo := {} ## mao -> ossos dos dedos, pegada desta espada e o ultimo angulo do cabo na palma
const REACH := 1.05 ## quanto o braco esquerdo alcanca, contando a palma
var hang := {"L": 0.0, "R": 0.0} ## giro da manga em volta do antebraco
## corpo por dentro do pano: osso, osso, raio, peca que mora em volta (-1 = nenhuma)
const TUBES := [["UpLegL", "LoLegL", 0.080, 0], ["LoLegL", "FootL", 0.056, 0], ["UpLegR", "LoLegR", 0.080, 1], ["LoLegR", "FootR", 0.056, 1],
	["Hips", "Chest", 0.120, -1], ["UpArmL", "LoArmL", 0.050, -1], ["UpArmR", "LoArmR", 0.050, -1], ["LoArmL", "HandL", 0.040, 2], ["LoArmR", "HandR", 0.040, 3]]
const HOOD := Transform3D(Basis(Vector3(0.97, 0, 0), Vector3(0, 0.93, 0), Vector3(0, 0, 0.94)), Vector3(0, 0.002, 0.014)) ## capuz mais justo no cranio e mais a' frente do rosto
var low := 0.0 ## quadril acompanha o chao


static func outfit(k: String) -> Dictionary:
	match k.get_slice("_", 0):
		"kimono": return {
			"kosode": RM.cloth("linen", "2b3440", "424c56", {"pano": true, "scale": Vector2(4, 4), "bump": 1.6, "through": 0.10, "fuzz": 0.30}),
			"juban": RM.cloth("linen", "9d9482", "857b68", {"scale": Vector2(5, 5), "bump": 1.2}),
			"collar": RM.cloth("linen", "171c24", "232a33", {"scale": Vector2(5, 5), "bump": 1.4}),
			"hakama": RM.cloth("wool", "302b26", "443c33", {"pano": true, "wear": 0.12, "scale": Vector2(5, 5), "bump": 0.9, "hem": 0.12, "hem_h": 0.38, "stripe": 0.30, "through": 0.08, "fuzz": 0.25}),
			"obi": RM.cloth("hessian", "3d1c17", "2b1914", {"scale": Vector2(6, 6), "bump": 1.0}),
			"himo": RM.cloth("wool", "26221e", "3a332b", {"scale": Vector2(7, 7)}),
			"kyahan": RM.cloth("linen", "2a2a2a", "3a3835", {"scale": Vector2(5, 5), "hem": 0.0}),
			"tabi": RM.cloth("linen", "4a443b", "5c5548", {"scale": Vector2(6, 6), "hem": 0.0, "hem_h": 0.14}),
			"straw": RM.cloth("hessian", "85683e", "6a5030", {"scale": Vector2(9, 9), "bump": 1.4, "hem": -0.02, "hem_h": 0.12}),
			"tekko": RM.cloth("leather", "3a2418", "22150f", {"scale": Vector2(5, 5), "rough": 0.80, "spec": 0.45, "fuzz": 0.0, "wear": 0.6}),
			"cord": RM.cloth("hessian", "3b1a14", "2a1511", {"scale": Vector2(12, 12), "bump": 1.4}),
		}
		"cota": return {
			"malha": RM.cloth("malha", "8a8a89", "5d5852", {"pano": true, "scale": Vector2(7.5, 7.5), "bump": 1.0, "rough": 1.0, "metal": 0.75, "fuzz": 0.0, "wear": 0.25, "hem": 0.50, "hem_h": 0.30}),
			"kosode": RM.cloth("linen", "4f4536", "5f5544", {"scale": Vector2(5, 5), "bump": 1.0}),
			"hakama": RM.cloth("wool", "2b2826", "3a3632", {"scale": Vector2(5, 5), "bump": 0.8}),
			"kyahan": RM.cloth("wool", "5a4f3e", "473e31", {"scale": Vector2(6, 6), "hem": 0.05, "hem_h": 0.25}),
			"obi": RM.cloth("leather", "3b2517", "24170f", {"scale": Vector2(6, 6), "rough": 0.80, "fuzz": 0.0, "wear": 0.6}),
			"couro": RM.cloth("leather", "33221a", "20150f", {"scale": Vector2(6, 6), "rough": 0.80, "fuzz": 0.0, "wear": 0.6}),
			"tekko": RM.cloth("leather", "3a271a", "241810", {"scale": Vector2(5, 5), "rough": 0.80, "fuzz": 0.0, "wear": 0.6}),
			"bota": RM.cloth("leather", "2c2019", "1e1611", {"scale": Vector2(5, 5), "rough": 0.90, "fuzz": 0.0, "wear": 0.6, "hem": 0.0, "hem_h": 0.16}),
			"iron": RM.cloth("leather", "6a6866", "3c3835", {"scale": Vector2(6, 6), "rough": 0.58, "metal": 0.9, "fuzz": 0.0, "bump": 0.4, "wear": 0.5}),
			"collar": RM.cloth("wool", "6d6454", "57503f", {"scale": Vector2(5, 5)}),
		}
		"gibao": return {
			"couro": RM.cloth("leather", "432c1e", "2c1d14", {"scale": Vector2(4, 4), "rough": 0.85, "fuzz": 0.0, "bump": 0.9, "wear": 0.55}),
			"kosode": RM.cloth("linen", "8d8471", "776d5b", {"scale": Vector2(5, 5), "bump": 1.2}),
			"hakama": RM.cloth("wool", "2a2a2c", "393836", {"scale": Vector2(5, 5), "bump": 0.8}),
			"obi": RM.cloth("leather", "261a13", "18110d", {"scale": Vector2(6, 6), "rough": 0.75, "fuzz": 0.0, "wear": 0.6}),
			"tekko": RM.cloth("leather", "2e1f16", "1e1510", {"scale": Vector2(5, 5), "rough": 0.80, "fuzz": 0.0, "wear": 0.6}),
			"bota": RM.cloth("leather", "2b1d15", "1d1410", {"scale": Vector2(5, 5), "rough": 0.80, "fuzz": 0.0, "wear": 0.55, "hem": 0.0, "hem_h": 0.20}),
			"iron": RM.cloth("leather", "7a7468", "4a4238", {"scale": Vector2(6, 6), "rough": 0.55, "metal": 0.9, "fuzz": 0.0, "bump": 0.4, "wear": 0.5}),
			"collar": RM.cloth("linen", "8a8171", "6d6454", {"scale": Vector2(5, 5)}),
		}
		"tunica": return {
			"kosode": RM.cloth("linen", "6f6555", "857a67", {"pano": true, "scale": Vector2(4, 4), "bump": 1.3, "through": 0.10, "hem": 0.28, "hem_h": 0.30, "neck": 1.422}),
			"collar": RM.cloth("wool", "5a4426", "43331e", {"scale": Vector2(7, 7), "bump": 1.2}),
			"hakama": RM.cloth("linen", "35302a", "433d35", {"scale": Vector2(5, 5)}),
			"obi": RM.cloth("wool", "4a231b", "381b15", {"scale": Vector2(6, 6)}),
			"bota": RM.cloth("leather", "35261b", "231912", {"scale": Vector2(5, 5), "rough": 0.90, "fuzz": 0.0, "wear": 0.55, "hem": 0.0, "hem_h": 0.18}),
		}
	return {
		"kosode": RM.cloth("linen", "4f4a42", "625b50", {"pano": true, "scale": Vector2(4, 4), "bump": 1.4, "through": 0.10, "hem": 0.55, "hem_h": 0.20}),
		"collar": RM.cloth("linen", "8b7a5c", "75664c", {"scale": Vector2(5, 5), "bump": 1.4}),
		"hakama": RM.cloth("linen", "39332b", "4a4338", {"pano": true, "scale": Vector2(4, 4), "bump": 1.1, "hem": 0.22, "hem_h": 0.22, "through": 0.05, "tuck": 0.59}),
		"obi": RM.cloth("wool", "5a2f1d", "432418", {"scale": Vector2(6, 6)}),
		"couro": RM.cloth("leather", "35241a", "231811", {"scale": Vector2(6, 6), "rough": 0.80, "fuzz": 0.0, "wear": 0.6}),
		"tekko": RM.cloth("leather", "3a271a", "241810", {"scale": Vector2(5, 5), "rough": 0.80, "fuzz": 0.0, "wear": 0.6}),
		"kyahan": RM.cloth("linen", "6b604e", "574e3f", {"scale": Vector2(6, 6), "hem": 0.05, "hem_h": 0.18}),
		"bota": RM.cloth("leather", "3d2b1d", "291d14", {"scale": Vector2(5, 5), "rough": 0.90, "fuzz": 0.0, "wear": 0.55, "hem": 0.0, "hem_h": 0.16}),
	}


func setup(b: Dictionary) -> void:
	build = b
	visual = Visual.of(b)
	kind = Visual.kind(b)
	armoured = visual.outfit == "cota"
	var sx: String = Visual.sex(visual)
	cuts.clear()
	skins.clear()
	lit.clear()
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/real/%s.json" % kind))
	_info[kind] = m
	corpo = molde(b)
	m.extra = corpo.hang(m.extra)
	sex = sx
	voice = 0.94 + 0.12 * float(hash(str(b.get("quem", "")) + str(b.get("corpo", ""))) % 100) / 100.0 # cada pessoa na sua altura, sem virar outra
	k_size = m.height / 1.745
	for n in m.bones:
		rest[n] = Vector3(m.bones[n][0], m.bones[n][1], m.bones[n][2])
	k_size *= (corpo.joint.Head.y as float) / rest.Head.y
	for s in ["L", "R"]:
		var g: Dictionary = m["grip" + s]
		grip[s] = {"pos": Vector3(g.pos[0], g.pos[1], g.pos[2]) + corpo.joint["Hand" + s] - rest["Hand" + s], "axis": Vector3(g.axis[0], g.axis[1], g.axis[2]).normalized()}
	rest = corpo.joint.duplicate()
	var body: Node3D = load("res://assets/real/%s.glb" % kind).instantiate()
	add_child(body)
	body.top_level = true # as malhas ficam na origem do mundo: ver _root()
	body.global_transform = Transform3D.IDENTITY
	skel = body.find_children("*", "Skeleton3D", true, false)[0]
	for n in rest:
		ids[n] = skel.find_bone(n)
	_hands(sx)
	for n in ["OlhoL", "OlhoR", "Queixo"]:
		skel.set_bone_parent(skel.add_bone(n), ids.Head)
	corpo.bones(skel)
	parts.clear()
	# elmos, chapeus e mascaras moram num arquivo a' parte e entram no mesmo esqueleto
	if not _info.has(sx):
		var h: Array = JSON.parse_string(FileAccess.get_file_as_string("res://assets/real/cabeca_%s.json" % sx)).hc
		_info[sx] = Vector3(h[0], h[1], h[2])
	var hats: Node3D = load("res://assets/real/cabeca_%s.glb" % sx).instantiate()
	for mi: MeshInstance3D in hats.find_children("*", "MeshInstance3D", true, false):
		mi.owner = null
		mi.reparent(skel, false)
		mi.skeleton = NodePath("..")
	hats.free()
	face_of = ""
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		parts[String(mi.name)] = mi
		mi.extra_cull_margin = 1.0
		mi.lod_bias = 0.45 if mi.mesh.surface_get_array_index_len(0) > 30000 else 1.2 # a margem acima engana a conta de distancia: sem isto o celular desenha triangulos menores que um ponto
		mi.layers = 3
	dress(visual)
	owners = m.dona.map(func(x: float) -> int: return int(x))
	_springs(m)
	placas = Placas.new()
	placas.setup(m.extra, rest.duplicate(), skel)
	up_of.clear()
	for e in m.extra:
		up_of[e[0]] = e[1]
		if e[0].begins_with("Slv") and pano and pano.ok:
			rest[e[0]] = Vector3(e[2][0], e[2][1], e[2][2])
			ids[e[0]] = skel.find_bone(e[0])
	restart = true
	moved_ok = false
	feet_ready = false
	yaw_ok = false
	pivot = 0.085
	key = ""
	sword_drop = -1.0


## As medidas de um lutador, antes de ele existir na tela (o pano tambem precisa delas).
static func molde(b: Dictionary) -> Corpo:
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/real/%s.json" % Visual.kind(b)))
	var r := {}
	for n: String in m.bones:
		r[n] = Vector3(m.bones[n][0], m.bones[n][1], m.bones[n][2])
	var up := {}
	for n: String in r:
		up[n] = PARENTS.get(n, "")
		if up[n] == "" and "Tw" in n:
			up[n] = n.replace("Tw", "Arm")
	var c := Corpo.new(r, up, Visual.of(b))
	c.hang(m.extra)
	return c


## Veste o corpo que ja' esta' montado. Pode ser chamado de novo enquanto o jogador escolhe.
func dress(v: Dictionary) -> void:
	visual = v
	skins.clear()
	pano_mats.clear()
	for h in fios:
		h.queue_free()
	fios.clear()
	var o := outfit(kind)
	_colors(o, v)
	for n: String in o: # manga cheia demais no ombro
		o[n].set_shader_parameter("slim", {"tunica": 0.017, "kimono": 0.012}.get(v.outfit, 0.0))
	if face_of != v.quem:
		if parts.has("pele"):
			(parts.pele as Node).queue_free()
		face_of = v.quem
		parts["pele"] = Pecas.pessoa(face_of, skel)
		_face()
	var on := {v.head: true, v.face: true}
	on.erase("")
	var tint := Color(Visual.HAIR_C[v.hair_c])
	for n: String in parts:
		var mi: MeshInstance3D = parts[n]
		var sub := n.get_slice("_", 1) if "_" in n else ""
		mi.visible = on.get(sub if sub != "" else n, sub == "")
		if not mi.visible:
			continue
		match n:
			"pele":
				mi.material_override = RM.make("skin", {"tex": Foto.tex(T + "pessoa_%s.bin" % v.quem), "scalp_c": tint, "skin_a": Color(Visual.pessoas().pele[v.quem]), "skin_b": Color(Visual.skin(v)), "scalp": 0.10 if v.hair == "" else (0.80 if v.hair in ["rente", "nordico"] else 0.92)})
			_:
				mi.material_override = o[n if o.has(n) else n.get_slice("_", 0)]
		mi.material_override.render_priority = -60 # desenhados primeiro: escondem o que esta' atras
		if n in ["kyahan", "juban", "collar", "obi", "himo", "tabi", "tekko", "cord"] or sub == "tapa": # tapados por outra peca: nao mudam a sombra
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if not mi.material_override in skins:
			skins.append(mi.material_override)
	var book := Visual.pessoas()
	cabelo = Fios.new()
	cabelo.hold = {"capuz": 4.0, "turbante": 1.8, "nasal": 1.5}.get(v.head, 1.0)
	for e: Array in [book.cabelo[Visual.sex(v)].get(v.hair, []), [] if v.face == "pano" else book.barba.get(v.quem, {}).get(v.beard, [])]:
		if e.is_empty():
			continue
		var h := Pecas.hair(e, skel, v.head, parts, _info[Visual.sex(v)], _strands(e, e == book.barba.get(v.quem, {}).get(v.beard, [])))
		h.material_override = RM.make("mechas", {"color_a": tint})
		h.material_override.render_priority = -60
		h.name = "fio_%d" % fios.size()
		fios.append(h)
		cabelo.mats.append(h.material_override)
	for n: String in parts:
		corpo.fit(parts[n], skel, HOOD if n == "kosode_capuz" else Transform3D.IDENTITY)
	for h in fios:
		corpo.fit(h, skel)
	_pts.clear()
	_few.clear()
	var naked := Color(Visual.skin(v))
	for n: String in o: # o que aparece por dentro do rasgo, e como cada material se parte
		var leather: bool = n in ["couro", "tekko", "bota", "iron"] or (n == "obi" and v.outfit in ["cota", "gibao"])
		o[n].set_shader_parameter("skin_c", naked)
		o[n].set_shader_parameter("under_c", Color("7d7361") if v.outfit != "cota" else Color("5a5040"))
		o[n].set_shader_parameter("fray", 0.0 if leather else (0.35 if n == "malha" else 1.0))
		o[n].set_shader_parameter("raw", 1.5 if leather else (0.25 if n == "malha" else 1.0))
	rearm(v)
	cls = "duas" # todas as laminas daqui se seguram com as duas maos
	two_hands = true
	if pano and pano.ok:
		for n in ["hakama", "kosode", "malha"]:
			if not o.has(n):
				continue
			var mt: ShaderMaterial = o[n]
			pano_mats.append(mt)
			mt.set_shader_parameter("pano_off", pano.off_tex)
			mt.set_shader_parameter("pano_rot", pano.rot_tex)
			mt.set_shader_parameter("pano_row", float(slot))
			mt.set_shader_parameter("pano_on", 1.0 if pano_on else 0.0)


## Olhos e queixo desta pessoa.
func _face() -> void:
	var p := Visual.pessoas()
	var q: Array = p.queixo[face_of]
	corpo.hang([["OlhoL", "Head", p.olhos[face_of][0]], ["OlhoR", "Head", p.olhos[face_of][1]], ["Queixo", "Head", [0.0, q[0], q[1]]]])
	_rest(["OlhoL", "OlhoR", "Queixo"])
	rosto = Rosto.new(parts.pele, skel, slot)
	rosto.jaw = skel.find_bone("Queixo")
	rosto.jaw_a = q[2]
	for i in 2:
		rosto.eye[i] = skel.find_bone("Olho" + ["L", "R"][i])
		rosto.eye_at[i] = corpo.loose["Olho" + ["L", "R"][i]] - corpo.joint.Head


## Ossos presos 'a cabeca: nascem uma vez e mudam de lugar conforme a pessoa e o penteado.
func _rest(names: Array) -> void:
	for n: String in names:
		var b := skel.find_bone(n)
		if b < 0:
			b = skel.add_bone(n)
			skel.set_bone_parent(b, skel.find_bone("Head"))
		var t := Transform3D(Basis.IDENTITY, corpo.loose[n] - corpo.joint.Head)
		skel.set_bone_rest(b, t)
		skel.set_bone_pose_position(b, t.origin)
		skel.set_bone_pose_rotation(b, Quaternion.IDENTITY)


## Correntes de um cabelo ou de uma barba. Devolve os ossos da peca, na ordem em que o arquivo os chama.
func _strands(e: Array, beard: bool) -> Array:
	var out := ["Head", "Neck", "Chest"]
	if beard:
		out.append("Queixo")
	var chains: Array = e[6] if e.size() > 6 else []
	var pre := "Bar" if beard else "Fio"
	var n := 0
	for c: Array in chains:
		var names := []
		var hung := []
		for i in c.size() - 1:
			names.append(pre + str(n))
			hung.append([pre + str(n), "Head", [c[i][0], c[i][1], c[i][2]]])
			n += 1
		corpo.hang(hung)
		_rest(names)
		out.append_array(names)
		cabelo.add(c, "barba" if beard else ("leque" if chains.size() > 2 and c.size() < 5 and chains[0].size() < 5 else ("fina" if c.size() == 3 else "cauda")), names.map(func(x: String) -> int: return skel.find_bone(x)), corpo)
	return out


## So' a espada: lamina nova na mesma mao.
func rearm(v: Dictionary) -> void:
	visual = v
	var far: int = sword.find_children("*", "VisualInstance3D", true, false)[0].layers if sword else 1 # no espelho d'agua ela tambem aparece embaixo
	if sword:
		sword.queue_free()
	build.sword = Visual.sword(v) if build.has("visual") else build.sword
	sword = _blade(v)
	add_child(sword)
	for n: VisualInstance3D in sword.find_children("*", "VisualInstance3D", true, false):
		n.layers = far
	_grasp(Visual.sex(v))


## Cores e estampas escolhidas por cima do traje.
func _colors(o: Dictionary, v: Dictionary) -> void:
	var paint := func(n: String, c: Color, far := 0.16) -> void:
		if o.has(n):
			o[n].set_shader_parameter("color_a", c)
			o[n].set_shader_parameter("color_b", c.lerp(Color("b0a898"), far))
	if v.c_top > 0:
		var c := Color(Visual.CLOTH[v.c_top])
		paint.call("kosode", c)
		if v.outfit == "kimono":
			paint.call("collar", c.darkened(0.42))
	if v.c_det > 0:
		paint.call("collar", Color(Visual.CLOTH[v.c_det]), 0.10)
	if v.c_bottom > 0:
		paint.call("hakama", Color(Visual.CLOTH[v.c_bottom]), 0.12)
	if v.c_belt > 0:
		var c := Color(Visual.CLOTH[v.c_belt])
		for n in ["obi", "cord"]:
			paint.call(n, c, 0.10)
	if v.c_armor > 0 and v.outfit == "gibao":
		paint.call("couro", Color(Visual.ARMOR[v.c_armor]), 0.12)
	for k: Array in [["kosode", v.p_top], ["hakama", v.p_bottom]]:
		o[k[0]].set_shader_parameter("stripe", 0.30 if k[1] == 1 and k[0] == "hakama" else 0.0)
		if k[1] > 0 and not (k[1] == 1 and k[0] == "hakama"):
			var c: Color = o[k[0]].get_shader_parameter("color_a")
			o[k[0]].set_shader_parameter("pat", int(k[1]))
			RM.flag(o[k[0]], "PAT", int(k[1]) > 0)
			o[k[0]].set_shader_parameter("color_p", c.lerp(Color("c9c0ae"), 0.42) if c.get_luminance() < 0.42 else c.lerp(Color("2a2622"), 0.55))
	# pecas de cabeca que este traje nao tem de origem
	if not o.has("iron"):
		o["iron"] = RM.cloth("leather", "4a4846", "2f2a27", {"scale": Vector2(6, 6), "rough": 0.62, "metal": 0.9, "fuzz": 0.0, "bump": 0.45, "wear": 0.5})
	if not o.has("cord"):
		o["cord"] = RM.cloth("hessian", "6a2a1f", "4a2018", {"scale": Vector2(12, 12), "bump": 1.4})
	var cloth: Color = Color("1b1a1b") if v.c_top == 0 or Visual.CLOTH[v.c_top] == "1d1b1a" else Color(Visual.CLOTH[v.c_top]).darkened(0.25)
	o["kosode_pano"] = RM.cloth("linen", cloth.to_html(false), cloth.lightened(0.10).to_html(false), {"scale": Vector2(5, 5), "bump": 1.4})
	var belt: Color = o.obi.get_shader_parameter("color_a")
	o["kosode_capuz"] = RM.cloth("wool", cloth.to_html(false), cloth.lightened(0.10).to_html(false), {"scale": Vector2(5, 5), "bump": 1.0})
	if v.head == "nasal":
		o["malha_nasal"] = RM.cloth("malha", "8a8a89", "5d5852", {"scale": Vector2(7.5, 7.5), "bump": 1.0, "metal": 0.75, "fuzz": 0.0, "wear": 0.25})
		o["gold_nasal"] = RM.cloth("leather", "55524e", "35302c", {"scale": Vector2(8, 8), "rough": 0.55, "metal": 0.9, "fuzz": 0.0, "bump": 0.3, "wear": 0.6})
	o["obi_faixa"] = RM.cloth("linen", belt.to_html(false), belt.lightened(0.10).to_html(false), {"scale": Vector2(6, 6), "bump": 1.2})
	o["straw_palha"] = RM.cloth("hessian", "8d7448", "5f4a2c", {"scale": Vector2(7, 7), "bump": 1.8, "wear": 0.5})
	o["cord_tapa"] = RM.cloth("hessian", "141212", "1f1b19", {"scale": Vector2(12, 12)})


## Origem na pegada, lamina em +Y, fio em +X (no arquivo o fio olha para -X).
func _blade(v: Dictionary) -> Node3D:
	var s: Dictionary = Visual.SWORDS[v.model]
	var root := Node3D.new()
	var mi := MeshInstance3D.new()
	var got: Array = Pecas.sword(v)
	mi.mesh = got[0]
	mi.position.y = 0.062
	mi.rotation.y = PI
	mi.layers = 3
	var t: String = T + s.mesh
	steel = RM.make("steel", {"tex": load(t + ".jpg"), "tex_n": load(t + "_n.jpg"), "tex_m": load(t + "_m.jpg"), "finish": v.finish, "tip": 0.062 + float(got[1])})
	if v.wrap > 0:
		steel.set_shader_parameter("wrap", Color(Visual.WRAP[v.wrap]))
		steel.set_shader_parameter("wrap_k", 1.0)
	mi.material_override = steel
	steel.render_priority = -60
	root.add_child(mi)
	if v.tsuba != "" and s.mesh == "katana":
		var g := MeshInstance3D.new()
		g.mesh = Pecas.tsuba(v.tsuba)
		g.position.y = 0.062 - 0.0008
		g.layers = 3
		var mt: Array = Visual.METAL[v.metal]
		g.material_override = RM.cloth("leather", mt[1], Color(mt[1]).darkened(0.35).to_html(false), {"scale": Vector2(9, 9), "rough": mt[2], "metal": 1.0, "fuzz": 0.0, "bump": 0.4, "wear": 0.5, "hem_h": 0.0, "hem": -9.0})
		g.material_override.render_priority = -60
		root.add_child(g)
	root.set_meta("tip", 0.062 + float(got[1]))
	root.set_meta("base", 0.11)
	var e: Dictionary = maos().espadas[s.mesh]
	for c: Node3D in root.get_children():
		c.position.x -= float(e.eixo[0]) # o meio do cabo passa na palma
	root.set_meta("off_hand", float(e.off[1]))
	root.set_meta("off_x", float(e.off[0]) - float(e.eixo[0])) # o cabo e' curvo: onde e para onde ele vai na mao de tras
	root.set_meta("off_tilt", float(e.off[2]))
	root.set_meta("steel", steel)
	return root


## Pano solto, cordoes e placas balancam com peso e batem nas pernas.
## Aqui so' o pano sem simulacao; placas e cordoes ficam com placas.gd.
func _springs(m: Dictionary) -> void:
	if pano and pano.ok:
		return
	var sp := SpringBoneSimulator3D.new()
	skel.add_child(sp)
	var chains := []
	var kids := {}
	for e in m.extra:
		kids[e[1]] = e[0]
	for e in m.extra:
		if not (e[0].begins_with("Hk") or e[0].begins_with("Slv")):
			continue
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
		var hk: bool = c[0].begins_with("Hk")
		sp.set_stiffness(i, 0.7 if hk else 0.25)
		sp.set_drag(i, 0.55 if hk else 0.5)
		sp.set_gravity(i, 1.6 if hk else 1.8)
		sp.set_radius(i, 0.025 if hk else 0.01)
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


## Em pe', a' espera: bracos soltos ao lado do corpo, cotovelo para tras, ponta da espada baixa.
func _stance() -> Dictionary:
	if calm:
		return CALM
	return super()


## Golpe em momentos (real/golpes.gd). O contato cai no mesmo quadro de sempre: so' muda o caminho do corpo.
func _swing(o: Sim.Fighter, st: Dictionary, t: float) -> Array:
	if cls != "duas":
		return super(o, st, t)
	var c := float(o.wind) - 0.4
	if o.t < last_cut or cut == "" or cut_of != o.attack:
		# quem ja' esta' com a lamina do lado esquerdo corta voltando
		cut = "back" if o.attack == "side" and not pose.is_empty() and pose.b.x > 0.30 else o.attack
		cut_of = o.attack
	last_cut = o.t
	var heavy := 1.0 if armoured else 0.0
	# prepara sem pressa e solta: a lamina dispara nos ultimos 8 a 12 quadros, por mais longa que seja a preparacao
	var go := clampf(c * 0.36, 8.0, 12.0)
	var x := (0.62 * t / (c - go) if t < c - go else 0.62 + 0.38 * (t - c + go) / go) if t < c else 1.0 + (t - c) / maxf(1.0, float(o.dur) - c)
	var p: Dictionary
	if t >= c and rebound > 0.0:
		# aco parado no aco: a lamina volta pelo caminho de onde veio, e dali para a guarda
		var y := (x - 1.0)
		p = Golpes.pose(cut, st, 1.0 - 0.13 * rebound * ease_out(y * 5.0), heavy)
		p = Poses.mix(p, st, ease_io((y - 0.25) / 0.75))
	else:
		p = Golpes.pose(cut, st, x, heavy)
	return [p, float(p.step) * float(Poses.RHYTHM[cls].step[o.attack])]


func _blocking(o: Sim.Fighter, st: Dictionary, _hold: String) -> Dictionary:
	if o.guard_low:
		return Poses.over(st, Atos.LOW)
	return Poses.over(st, (Atos.TWO if two_hands else Atos.ONE)[incoming if incoming != "low" else ""])


func _dodging(o: Sim.Fighter, st: Dictionary, t: float) -> Dictionary:
	return Atos.dodge(st, o.dodge_dir, o.facing, t / maxf(1.0, o.dur))


func _winning(st: Dictionary, t: float) -> Dictionary:
	return Atos.after(st, two_hands, t)


var gap := 3.0 ## distancia ate' o rival
var brace := [Vector3.ZERO, Vector3.ZERO] ## x: pancada que os bracos e os joelhos estao engolindo
var lag := [Vector3.ZERO, Vector3.ZERO] ## a ponta da lamina chega depois da mao
var loose := [Vector3.ZERO, Vector3.ZERO] ## os ombros chegam depois do quadril
var mood := [{}, 0.0, 0] ## diferenca atual, tempo que falta, qual
var tense := 1.0
var flick := Vector3.ZERO ## tranco na cabeca
var busy := 0.0


## Segurou o golpe: cotovelos dobram, joelhos cedem, e o corpo empurra de volta.
func hold_hit(k: float) -> void:
	rosto.flinch(clampf(k, 0.0, 1.5) * 0.7)
	brace[1].x += 5.2 * (clampf(k, 0.4, 1.8) if k > 0.0 else k) # negativo: aparou, a lamina vai ao encontro


## Solta o corpo: guarda que muda, lamina com peso, ombro atrasado, dor.
func _free(o: Sim.Fighter, p: Dictionary, delta: float) -> void:
	var idle: bool = o.state == Sim.St.IDLE and not calm
	mood[1] -= delta
	if mood[1] <= 0.0 or mood[0].is_empty():
		var first: bool = mood[0].is_empty()
		if first:
			mood[0] = Atos.MOODS[0].duplicate()
		mood[2] = 0 if first else (mood[2] + 1 + randi() % (Atos.MOODS.size() - 1)) % Atos.MOODS.size()
		mood[1] = randf_range(1.6, 4.2)
	var want: Dictionary = Atos.MOODS[mood[2]]
	# perto do rival, ou com golpe a caminho, a guarda fecha
	tense = lerpf(tense, 1.0 if incoming != "" or not idle else 1.0 - 0.85 * smoothstep(1.75, 2.5, gap), 1.0 - exp(-(11.0 if incoming != "" else 3.5) * delta))
	for n in want:
		mood[0][n] = (mood[0][n] as Vector3).lerp(want[n], 1.0 - exp(-2.6 * delta))
	var k := alive * (1.0 - tense) * (1.0 if two_hands else 0.6) * (0.35 if o.wounds > 0 else 1.0)
	if k > 0.002 and not calm:
		p.merge(Atos.add(p, mood[0], k), true)
	# a caminhada passa pelos ombros e pela espada
	if walk > 0.0:
		var c := gait * TAU
		p.h += Vector3(sin(c) * 0.016, -absf(sin(c)) * 0.014 + 0.007, cos(c) * 0.012) * walk
		p.ch += Vector3(0, sin(c) * 0.045, cos(c) * 0.022) * walk
	# peso da lamina e dos ombros
	var soft := 0.0 if o.state == Sim.St.ATTACK else (0.45 if o.state == Sim.St.BLOCK else 1.0)
	if calm:
		soft = 0.3
	var hv: Vector3 = pose_v.get("h", Vector3.ZERO)
	_spring(lag, (-hv * 0.085 - (lean[1] as Vector3) * 0.012).limit_length(0.30) * soft, 15.0, 0.38, delta)
	_spring(loose, (-(pose_v.get("hr", Vector3.ZERO) as Vector3) * 0.05).limit_length(0.12) * soft, 10.0, 0.45, delta)
	p.b = (p.b + lag[0]).normalized()
	p.ch += loose[0]
	# pancada na defesa
	_spring(brace, Vector3.ZERO, 13.0, 0.62, delta)
	var z: float = brace[0].x
	p.h += Vector3(0, -0.10, -0.45) * z
	p.hip += Vector3(0, -0.28, -0.20) * maxf(0.0, z)
	p.ch += Vector3(0.35, 0, 0) * z
	var acting: bool = o.state == Sim.St.ATTACK or (o.state == Sim.St.BLOCK and incoming != "")
	flick = reacao.apply(p, delta, move_toward(busy, 1.0 if acting else 0.0, delta * 9.0))
	busy = move_toward(busy, 1.0 if acting else 0.0, delta * 9.0)
	# ferido no tronco ou no rosto, sem golpe para dar: a mao da frente larga o cabo um instante e vai ao lugar
	var reach := reacao.tight * (1.0 - busy) * (1.0 if o.state == Sim.St.HURT and reacao.zone in ["tronco", "ombro"] and not calm else 0.0)
	if reach > 0.01:
		p.o = (p.o as Vector3).lerp(Vector3(-reacao.side * -0.06, 1.10 if reacao.zone == "tronco" else 1.34, 0.19), reach)
		p.two = lerpf(p.two, 0.0, reach)
	# cortado: encolhe na hora e depois luta um pouco caido para o lado do corte
	if o.grazes > 0:
		var side := -1.0 if _side(o) == "R" else 1.0
		var q := 1.0 - float(o.sore) / Sim.SORE
		var f := (ease_out(q / 0.10) * (1.0 - ease_io((q - 0.10) / 0.75))) if o.sore > 0 else 0.0
		var g := float(mini(o.grazes, Sim.GRAZES))
		p.ch += Vector3(0.20 * f + 0.025 * g, 0, -side * (0.12 * f + 0.018 * g))
		p.hip += Vector3(0, -0.06 * f - 0.010 * g, 0)
		p.h += Vector3(0, -0.08 * f - 0.016 * g, -0.06 * f)
		p.hr += Vector3(0, 0, side * 0.05 * f)


## Balanco de guarda gravado de uma pessoa de verdade (CMU), somado a pose; cada lutador le um trecho diferente.
func _life(o: Sim.Fighter, p: Dictionary, r: Dictionary, tired: float, delta: float) -> void:
	if _take.is_empty():
		_take = JSON.parse_string(FileAccess.get_file_as_string("res://assets/real/guarda.json")).q
	var calmer := r.duplicate()
	calmer.sway = r.sway * 0.45
	super(o, p, calmer, tired, delta)
	var f := fposmod((time + (4.3 if armoured else 0.0)) * 30.0 * lerpf(0.85, 1.25, tired), float(_take.size()))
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
	# o peso passa devagar de uma perna para a outra; o peito vai atras e solta os ombros
	var w := sin(time * 0.83 + (2.1 if armoured else 0.0)) * 0.7 + sin(time * 0.37) * 0.3
	p.hip += Vector3(w * 0.020, -absf(w) * 0.007, 0.0) * alive
	p.hr += Vector3(0, w * 0.018, -w * 0.022) * alive
	p.ch += Vector3(0.012 + sin(breath) * 0.012, w * -0.010, w * 0.026) * alive
	p.h += Vector3(w * 0.036, sin(breath - 0.9) * 0.009, 0) * alive
	_free(o, p, delta)


## A cabeca procura o rival com o movimento gravado.
func _solve(p: Dictionary, live: bool, delta: float) -> void:
	if not live: # o golpe que mata tambem joga a cabeca; depois o pescoco solta
		flick = reacao.apply({"hip": Vector3.ZERO, "hr": Vector3.ZERO, "ch": Vector3.ZERO, "h": Vector3.ZERO, "o": Vector3.ZERO, "b": Vector3.UP}, delta, 1.0)
		p.head = (p.get("head", Vector3.ZERO) as Vector3) + flick
	super(p, live, delta)
	for s in ["L", "R"]:
		if ids.has("Slv" + s):
			_sleeve(s, delta)
	_fingers(delta)
	if live and ids.has("Head"):
		bones.Head = (bones.Head as Basis) * Basis.from_euler(nod + flick)
		skel.set_bone_pose_rotation(ids.Head, ((bones.Neck as Basis).transposed() * (bones.Head as Basis)).get_rotation_quaternion())


## Duas maos no cabo o tempo todo: se o braco esquerdo nao alcanca, a espada inteira se aproxima dele.
func _arm(s: String, g: Vector3, axis: Vector3, free: float, edge := Vector3.ZERO) -> void:
	if s == "R" and float(pose.get("two", 0.0)) > 0.5 and dead.is_empty() and free <= 0.0:
		var off := axis * float(sword.get_meta("off_hand"))
		var k: float = smoothstep(0.5, 1.0, float(pose.two))
		var most: float = ((rest.LoArmL - rest.UpArmL).length() + (rest.HandL - rest.LoArmL).length()) * REACH
		pos.ClavL = _child("ClavL")
		for it in 3:
			var to: Vector3 = bones.Chest.transposed() * (g + off - pos.ClavL - bones.Chest * (rest.UpArmL - rest.ClavL))
			bones.ClavL = bones.Chest * Basis(Vector3.BACK, clampf(to.y * 0.7, -0.05, 0.42)) * Basis(Vector3.UP, -clampf(to.z * 0.35 - 0.05, -0.15, 0.30))
			var d: Vector3 = g + off - _child("UpArmL")
			g -= d.normalized() * maxf(0.0, d.length() - most) * k
			g += _clear(g + off, 0.19) * k
			pos.UpArmL = _child("UpArmL")
			var l1: float = (rest.LoArmL - rest.UpArmL).length()
			var l2: float = (rest.HandL - rest.LoArmL).length() + 0.05
			var el: Vector3 = _ik(pos.UpArmL, g + off, l1, l2, _swivel("L", g + off, l1, l2, 0))[2]
			for q: float in [0.25, 0.5]: # o antebraco de tras tambem contorna a roupa
				var into := _inside((g + off).lerp(el, q), 0.045)
				g += (into + bones.Chest * Vector3(0.3, 0.0, 0.9) * into.length()) * k * 0.8
	elif s == "L" and free <= 0.0:
		g = pos.hold + axis * float(sword.get_meta("off_hand")) + edge * float(sword.get_meta("off_x"))
		axis = (axis + edge * float(sword.get_meta("off_tilt"))).normalized()
	var e: Dictionary = dedo[s]
	if free > 0.0 or not dead.is_empty():
		e.novo = true
		e.want = 1.0 - smoothstep(0.0, 0.25, free) if s == "L" or dead.is_empty() else float(sword_drop < 0.0)
		if dead.is_empty():
			# indo e vindo do cabo, a mao contorna o corpo pelo lado e pela frente, nunca pelas costas
			var away: Vector3 = bones.Chest * Vector3(0.80 if s == "L" else -0.80, 0.0, 0.60)
			g += away * _inside(g, 0.075).length() * 1.2
			var el: Vector3 = pos.get("LoArm" + s, g)
			for q: float in [0.25, 0.5]:
				g += away * _inside(g.lerp(el, q), 0.05).length() / (1.0 - q)
		super(s, g, axis, free, edge)
		return
	e.want = 1.0
	if s == "R" and float(pose.get("two", 0.0)) > 0.99:
		g += (bones.Chest as Basis) * pull
	_grip_arm(s, g, axis, edge)


static func maos() -> Dictionary:
	if _maos.is_empty():
		_maos = JSON.parse_string(preload("res://real/foto.gd").bytes("res://assets/real/maos.json").get_string_from_utf8())
	return _maos


## Ossos dos dedos: a roupa nao os conhece, entram depois do esqueleto do traje.
func _hands(sx: String) -> void:
	var m: Dictionary = maos()[sx]
	var extra := []
	dedo.clear()
	for i in 2:
		var s: String = ["L", "R"][i]
		var k := Vector3(1 if i == 0 else -1, 1, 1)
		var from := {}
		dedo[s] = {"ids": [], "a": Vector3(m.eixo[0], m.eixo[1], m.eixo[2]) * k, "d": Vector3(m.dedos[0], m.dedos[1], m.dedos[2]) * k, "tomba": 0.0, "giro": 0.3, "tem": 0.0, "feito": Vector3.INF, "solta": _quats(m.solta, i == 1)}
		for n: String in maos().ossos:
			var up := "Hand" + s if n.ends_with("1") else n.left(5) + str(int(n.right(1)) - 1) + s
			var b := skel.find_bone(n + s)
			if b < 0:
				b = skel.add_bone(n + s)
				skel.set_bone_parent(b, skel.find_bone(up))
			dedo[s].ids.append(b)
			extra.append([n + s, up, m.juntas[n][i]])
	corpo.hang(extra)


## Numeros da mao esquerda; a direita e' o espelho.
static func _quats(a: Array, mirror: bool) -> Array:
	return a.map(func(q: Array) -> Quaternion: return Quaternion(q[0], -q[1] if mirror else q[1], -q[2] if mirror else q[2], q[3]).normalized())


## A pegada desta espada nas duas maos.
func _grasp(sx: String) -> void:
	for s: String in dedo:
		var t: Dictionary = maos()[sx][Visual.SWORDS[visual.model].mesh + s]
		var k := Vector3(1 if s == "L" else -1, 1, 1)
		dedo[s].q = t.q.map(func(a: Array) -> Array: return _quats(a, s == "R"))
		dedo[s].c = t.c.map(func(c: Array) -> Vector3: return Vector3(c[0], c[1], c[2]) * k)
		dedo[s].feito = Vector3.INF
		grip[s].axis = dedo[s].a
		_seat(s)


## Casas vizinhas na tabela de angulos: [casa, quanto da seguinte].
static func _slot(l: Array, v: float) -> Array:
	for i in l.size() - 1:
		if v < float(l[i + 1]) or i == l.size() - 2:
			return [i, clampf((v - float(l[i])) / (float(l[i + 1]) - float(l[i])), 0.0, 1.0)]
	return [0, 0.0]


func _corner(s: String) -> Array:
	var t := _slot(maos().tomba, rad_to_deg(dedo[s].tomba))
	var g := _slot(maos().giro, fposmod(rad_to_deg(dedo[s].giro) + 30.0, 180.0) - 30.0)
	var n: int = maos().tomba.size()
	return [g[0] * n + t[0], g[0] * n + t[0] + 1, (g[0] + 1) * n + t[0], (g[0] + 1) * n + t[0] + 1, t[1], g[1]]


## Onde o cabo assenta na palma neste angulo.
func _seat(s: String) -> void:
	var k := _corner(s)
	var c: Array = dedo[s].c
	grip[s].pos = rest["Hand" + s] + (c[k[0]] as Vector3).lerp(c[k[1]], k[4]).lerp((c[k[2]] as Vector3).lerp(c[k[3]], k[4]), k[5])


## Cotovelo de gente: braco caido, aponta para tras; braco a' frente, para baixo; braco erguido, para a frente. Nunca ao contrario.
func _pole(s: String, g: Vector3) -> Vector3:
	if not dead.is_empty():
		return super(s, g)
	return _swivel(s, g, (rest["LoArm" + s] - rest["UpArm" + s]).length(), (rest["Hand" + s] - rest["LoArm" + s]).length() + 0.05, 1)


## Em volta da linha ombro-mao, o cotovelo abre para fora so' o quanto o tronco pede. Anda a partir do quadro anterior.
func _swivel(s: String, w: Vector3, l1: float, l2: float, turns: int) -> Vector3:
	var e: Dictionary = dedo[s]
	var k := 1.0 if s == "L" else -1.0
	var a: Vector3 = pos["UpArm" + s]
	var u := (w - a).normalized()
	var c: Vector3 = (bones.Chest as Basis).transposed() * u
	var back: Vector3 = bones.Chest * Vector3(k * 0.35, -c.z - 0.25, c.y - 0.15)
	back = (back - u * back.dot(u)).normalized()
	var out := u.cross(back)
	out *= signf(out.dot(bones.Chest * Vector3(k, 0, 0)) + 0.0001)
	var d := clampf((w - a).length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.998)
	var x := (l1 * l1 + d * d - l2 * l2) / (2.0 * d)
	var mid := a + u * x
	var r := sqrt(maxf(0.0, l1 * l1 - x * x))
	var fi: float = e.get("gira", 0.2)
	for t in turns:
		var best := fi
		var least := 99.0
		for f: float in [fi, maxf(fi - 0.16, 0.0), minf(fi + 0.16, 1.15)]:
			var el := mid + (back * cos(f) + out * sin(f)) * r
			var n := f * f * 0.02
			for q: float in [0.0, 0.3, 0.6]:
				n += _inside(el.lerp(w, q), 0.050).length() * 8.0
			if n < least - 0.0005:
				least = n
				best = f
		fi = lerpf(fi, best, 0.7)
	e.gira = fi
	return back * cos(fi) + out * sin(fi)


## Tronco vestido: um oval por altura, na medida do corpo escolhido. Devolve o quanto sair (zero = ja' esta' fora).
func _inside(p: Vector3, margin: float) -> Vector3:
	var a: Vector3 = pos.Hips
	var d: Vector3 = pos.Neck - a
	var h := (p - a).dot(d) / d.length_squared()
	if h > 1.15 or h < -0.9:
		return Vector3.ZERO
	var u := clampf(h / 0.8, 0.0, 1.0)
	var b: Basis = bones.Chest if h > 0.55 else (bones.Spine if h > 0.15 else bones.Hips)
	var fat: Basis = corpo.lin.Chest if h > 0.55 else corpo.lin.Spine
	var v := b.transposed() * (p - a - d * clampf(h, 0.0, 1.0))
	v.y = 0.0
	v.z -= lerpf(0.085, 0.025, u) * fat.z.z
	var q := Vector2(v.x / (lerpf(0.165, 0.140, u) * fat.x.x + margin), v.z / (lerpf(0.145, 0.115, u) * fat.z.z + margin))
	var l := q.length()
	if l >= 1.0:
		return Vector3.ZERO
	if l < 0.15:
		v.z += 0.05
		l = 0.3
	return b * v * (1.0 / l - 1.0) * smoothstep(1.15, 0.95, h)


func _clear(g: Vector3, radius: float) -> Vector3:
	return _inside(g, (radius - 0.155) * k_size)


## Limites de um punho humano, em radianos: para o mindinho, para o polegar, para a palma ou para as costas.
const ULNAR := 0.52
const RADIAL := 0.33
const FLEX := 0.80
const PALM := {"L": 0.45, "R": 0.20} ## giro natural do cabo na palma; ele e' livre para rolar a volta inteira


## A mao no cabo para um tombo e um giro.
func _hold(e: Dictionary, k: float, tomba: float, giro: float, cabo: Basis) -> Basis:
	var ax: Vector3 = e.a * cos(tomba) + e.d * sin(tomba)
	var f: Vector3 = e.d * cos(tomba) - e.a * sin(tomba)
	var z := ax.cross(f) * k
	var ed := f * cos(giro) + z * sin(giro)
	return cabo * Basis(ax, ed, ax.cross(ed)).transposed()


## Quanto esta mao forca o punho. lo: antebraco | fore: rumo dele
func _strain(e: Dictionary, s: String, tomba: float, giro: float, h: Basis, lo: Basis, fore: Vector3) -> float:
	var v := h.transposed() * fore
	var u := atan2(v.dot(e.x), v.dot(e.y))
	var f := atan2(v.dot(e.n), v.dot(e.y))
	var c := pow(u / (ULNAR if u > 0.0 else RADIAL), 2.0) + pow(f / FLEX, 2.0)
	var q := (h * lo.transposed()).get_rotation_quaternion()
	var tw := wrapf(2.0 * atan2(Vector3(q.x, q.y, q.z).dot(fore), q.w), -PI, PI) * (1.0 if s == "L" else -1.0)
	c += pow(maxf(0.0, absf(wrapf(tw + 1.0, -PI, PI)) - 1.2) / 0.6, 2.0) # o antebraco so' roda ate' certo ponto
	return c + pow((tomba - 0.25) / 0.6, 2.0) * 0.4 + pow(wrapf(giro - float(PALM[s]), -PI, PI) / 1.2, 2.0) * 0.6


## Braco cuja mao segura o cabo. A mao obedece a' espada; tombo e giro do cabo na palma andam, quadro a quadro,
## para onde o punho sofre menos. Como partem sempre do quadro anterior, a mao nunca vira de repente.
func _grip_arm(s: String, g: Vector3, axis: Vector3, edge: Vector3) -> void:
	var k := 1.0 if s == "L" else -1.0
	var e: Dictionary = dedo[s]
	var cl := "Clav" + s
	var up := "UpArm" + s
	var lo := "LoArm" + s
	var hd := "Hand" + s
	pos[cl] = _child(cl)
	bones[cl] = bones.Chest
	var to: Vector3 = (bones.Chest as Basis).transposed() * (g - _child(up))
	bones[cl] = bones.Chest * Basis(Vector3.BACK, clampf(to.y * 0.7, -0.05, 0.42) * k) * Basis(Vector3.UP, -clampf(to.z * 0.35 - 0.05, -0.15, 0.30) * k)
	pos[up] = _child(up)
	if s == "R": # a mao nunca fica colada no ombro com o braco todo dobrado
		var away: Vector3 = g - pos[up]
		var least := 0.36 * k_size
		if away.length() < least:
			g = pos[up] + (away + bones.Chest * Vector3(k * 0.12, -0.24, 0.15) * (1.0 - away.length() / least)).normalized() * least
	var r1: Vector3 = rest[lo] - rest[up]
	var r2: Vector3 = rest[hd] - rest[lo]
	var rn := r1.cross(r2).normalized()
	edge = (edge - axis * edge.dot(axis)).normalized()
	var cabo := Basis(axis, edge, axis.cross(edge))
	if not e.has("y"):
		e.y = r2.normalized() # punho reto
		e.x = (e.a - e.y * e.a.dot(e.y)).normalized() # do mindinho para o indicador
		e.n = e.x.cross(e.y)
	var first: bool = e.get("novo", true)
	e.novo = false
	if first:
		e.tomba = 0.25
		e.giro = PALM[s]
	var rel: Vector3 = grip[s].pos - rest[hd]
	var elbow := Vector3.ZERO
	var fore := Vector3.ZERO
	var nn := Vector3.ZERO
	var h := Basis.IDENTITY
	for it in (14 if first else 3):
		h = _hold(e, k, e.tomba, e.giro, cabo)
		var w := g - h * rel
		var pole := _swivel(s, w, r1.length(), r2.length(), 6 if first and it == 0 else (1 if it == 0 else 0))
		var ik: Array = _ik(pos[up], w, r1.length(), r2.length(), pole)
		elbow = ik[2]
		fore = ik[1]
		if s == "R": # alem do alcance, a espada vem com a mao
			g = elbow + fore * r2.length() + h * rel
		var d1: Vector3 = (elbow - pos[up]).normalized()
		nn = d1.cross(fore)
		nn = nn.normalized() if nn.length() > 0.02 else d1.cross(-pole).normalized()
		bones[up] = _frame(d1, nn) * _frame(r1, rn).transposed()
		bones[lo] = _frame(fore, nn) * _frame(r2, rn).transposed()
		if it == (13 if first else 2):
			break
		var c := _strain(e, s, e.tomba, e.giro, h, bones[lo], fore)
		if it == 1 and c < 1.2 and not first: # confortavel: uma volta por quadro basta
			break
		var step := 0.12 if c < 2.0 else 0.22 # punho sofrendo: a mao rola mais depressa
		for ax in 2:
			var a: float = [e.tomba, e.giro][ax]
			var best := a
			for sg: float in [-step, step]:
				var v: float = clampf(a + sg, -0.12, 0.62) if ax == 0 else a + sg
				var t: float = v if ax == 0 else e.tomba
				var r: float = v if ax == 1 else e.giro
				var hh := _hold(e, k, t, r, cabo)
				var n := _strain(e, s, t, r, hh, bones[lo], (g - hh * rel - elbow).normalized())
				if n < c - 0.004:
					best = a + (v - a) * minf(1.0, (c - n) * 3.0) # perto do fundo, passos curtos
					c = n
			if ax == 0:
				e.tomba = best
			else:
				e.giro = best
	bones[hd] = h
	pos[lo] = _child(lo)
	pos[hd] = _child(hd)
	var q := (h * (bones[lo] as Basis).transposed()).get_rotation_quaternion()
	var tw := wrapf(2.0 * atan2(Vector3(q.x, q.y, q.z).dot(fore), q.w), -PI, PI)
	bones["LoTw" + s] = Basis(fore, clampf(tw, -2.2, 2.2) * 0.62) * bones[lo]
	pos["LoTw" + s] = _child("LoTw" + s)
	var sw: Basis = bones[cl] * Basis(Quaternion(r1.normalized(), ((bones[cl] as Basis).transposed() * (pos[lo] - pos[up])).normalized()))
	bones["UpTw" + s] = Basis(sw.get_rotation_quaternion().slerp((bones[up] as Basis).get_rotation_quaternion(), 0.5))
	pos["UpTw" + s] = pos[up]
	if s == "R":
		pos["hold"] = pos[hd] + bones[hd] * rel
	else: # o que faltou para a mao de tras chegar ao cabo, ou o quanto o punho entrou na roupa, a espada anda no quadro seguinte
		pull = (Vector3.ZERO if first else pull * 0.96) + (bones.Chest as Basis).transposed() * ((pos[hd] + h * rel - g) * 0.4 + (_inside(pos[hd], 0.045) + _inside(pos[hd].lerp(elbow, 0.3), 0.045)) * 0.3)
	_seat(s)


func _fingers(delta: float) -> void:
	for s: String in dedo:
		var e: Dictionary = dedo[s]
		if s == "R" and sword_drop >= 0.0:
			e.want = 0.0
		e.tem = e.get("want", 1.0) if delta > 0.5 else move_toward(e.tem, e.get("want", 1.0), delta * 9.0)
		var now := Vector3(e.tomba, e.giro, e.tem)
		if now.distance_squared_to(e.feito) < 0.0001:
			continue
		e.feito = now
		var k := _corner(s)
		var hold := smoothstep(0.0, 1.0, float(e.tem))
		for i in 15:
			var q: Quaternion = e.solta[i]
			if hold > 0.0:
				var g0: Quaternion = (e.q[k[0]][i] as Quaternion).slerp(e.q[k[1]][i], k[4])
				var g1: Quaternion = (e.q[k[2]][i] as Quaternion).slerp(e.q[k[3]][i], k[4])
				q = q.slerp(g0.slerp(g1, k[5]), hold)
			skel.set_bone_pose_rotation(e.ids[i], q)


## A boca da manga cai para o chao, seja qual for o giro do punho: pano nao roda junto com o antebraco.
func _sleeve(s: String, delta: float) -> void:
	var lo: Basis = bones["LoArm" + s]
	var a: Vector3 = (lo * (rest["Hand" + s] - rest["LoArm" + s])).normalized()
	var now: Vector3 = lo * Vector3.DOWN
	now -= a * now.dot(a)
	var want := Vector3.DOWN - a * Vector3.DOWN.dot(a)
	var flat := smoothstep(0.2, 0.6, want.length()) # braco em pe' nao tem lado de baixo
	if a.y < -0.6: # braco caido: a boca da manga repousa atras do antebraco, junto do corpo
		var k := smoothstep(-0.6, -0.95, a.y)
		var back: Vector3 = bones.Chest * Vector3(0.10 if s == "L" else -0.10, 0, -1)
		want = want.lerp((back - a * back.dot(a)).normalized(), k)
		flat = maxf(flat, k)
	var turn := 1.7
	if not dead.is_empty(): # no chao a manga deita aberta ao lado do braco, para o lado dos pes: nem em pe', nem enterrada
		var low := clampf(1.5 - pos["LoArm" + s].y * 2.6, 0.0, 1.0) * (1.0 - smoothstep(0.25, 0.50, absf(a.y)))
		var flank := a.cross(Vector3.UP)
		flank *= signf(flank.dot(pos.Hips - pos.Chest) + 0.001)
		if flank.length() > 0.05:
			want = want.normalized().lerp(flank.normalized() + Vector3(0, -0.15, 0), low)
			flat = maxf(flat, low)
		if s == "L" and dead.has("el"): # deitado de lado: cai na frente da barriga
			var front := Vector3(0.8, -0.35, 0.5)
			want = want.lerp((front - a * front.dot(a)).normalized(), clampf(1.8 - pos.Chest.y * 2.6, 0.0, 1.0))
		turn = 3.1
	var to := clampf(now.signed_angle_to(want, a), -turn, turn) if want.length() > 0.05 and now.length() > 0.05 else 0.0
	hang[s] = to * flat if restart else lerpf(hang[s], to, (1.0 - exp(-14.0 * delta)) * flat)
	var n := "Slv" + s
	bones[n] = Basis(a, hang[s]) * lo
	pos[n] = pos["LoArm" + s] + lo * (rest[n] - rest["LoArm" + s])
	skel.set_bone_pose_rotation(ids[n], (lo.transposed() * bones[n]).get_rotation_quaternion())


## Contato: a sola le o terreno em volta, deita na inclinacao dele e o tornozelo sobe so' o preciso para ela encostar.
## O pe' gira pela bola apoiada, nao pelo tornozelo: o calcanhar sobe e a ponta nem entra na terra nem escorrega.
func _plant(i: int, inv: Transform3D, p: Dictionary, live: bool) -> Array:
	var ry := 0.22 if i == 0 else -0.22
	var yaw := _foot_yaw(i, p)
	var turn := Basis(Vector3.UP, yaw)
	var at: Vector3 = inv * foot[i]
	var deep: float = -rest.FootL.y - 0.008
	var g := func(l: Vector3) -> float:
		return _floor(at + turn * l)
	var pitch := atan2(g.call(Vector3(0, 0, SOLE[0])) - g.call(Vector3(0, 0, SOLE[2])), SOLE[2] - SOLE[0])
	var roll := atan2(g.call(Vector3(HALF, 0, SOLE[1])) - g.call(Vector3(-HALF, 0, SOLE[1])), HALF * 2.0)
	var tilt: float = foot_tilt[i] if live else foot_lift[i] * 6.0
	var b := turn * Basis(Vector3.RIGHT, clampf(pitch, -0.35, 0.35) + tilt) * Basis(Vector3.BACK, clampf(roll, -0.25, 0.25))
	var ball := Vector3(0, deep, SOLE[1])
	var d := turn * ball - b * ball
	at.x += d.x
	at.z += d.z
	var y := -1.0
	for z: float in SOLE:
		for x: float in [-HALF, HALF]:
			var c := b * Vector3(x, deep, z)
			y = maxf(y, _floor(at + c) - c.y)
	at.y = y - PRESS + foot_lift[i]
	return [at, b * Basis(Vector3.UP, -ry)]


## Pe' apoiado guarda o rumo mesmo que o corpo gire; no ar vai para o rumo novo.
func _foot_yaw(i: int, p: Dictionary) -> float:
	if not dead.is_empty():
		return super(i, p)
	return clampf(wrapf(yaw_w[i] - rotation.y, -PI, PI), super(i, p) - 0.75, super(i, p) + 0.75)


func _feet(o: Sim.Fighter, p: Dictionary, fstep: float, delta: float, live: bool) -> void:
	super(o, p, fstep, delta, live)
	for i in 2:
		var want: float = rotation.y + (p.yl if i == 0 else p.yr)
		if not yaw_ok or not live:
			yaw_w[i] = want
		elif foot_t[i] < 1.0:
			yaw_w[i] = lerp_angle(yaw_w[i], want, 1.0 - exp(-16.0 * delta))
	yaw_ok = true


func reset() -> void:
	super()
	restart = true
	restart_hair = true
	rosto.reset()
	reacao.reset()
	flick = Vector3.ZERO
	presa = null
	stuck = null
	loose_r = 0.0
	mood = [{}, 0.0, 0]
	for q in [brace, lag, loose]:
		q[0] = Vector3.ZERO
		q[1] = Vector3.ZERO
	yaw_ok = false


func _pelvis(delta: float) -> float:
	var a := Arena.height(foot[0].x, foot[0].z)
	var b := Arena.height(foot[1].x, foot[1].z)
	low = lerpf((a + b) * 0.5 if fresh else low, lerpf((a + b) * 0.5, minf(a, b), 0.5), 1.0 - exp(-10.0 * delta))
	return low


func _floor(l: Vector3) -> float:
	var w := global_transform * l
	return Arena.height(w.x, w.z) - global_position.y


## O lugar do lutador entra no osso da bacia, e nao na malha. No Adreno do celular (Godot 4.7.2, Vulkan) pecas com o mesmo
## material as vezes sao desenhadas com a posicao de outra malha: a roupa de um aparecia no corpo do outro.
## Com todas as malhas na origem, trocar uma posicao pela outra nao muda nada.
func animate(o: Sim.Fighter, intro: float, delta: float, frac := 0.0) -> void:
	super(o, intro, delta, frac)
	var g := global_transform
	skel.set_bone_pose_position(ids.Hips, g * (pos.Hips as Vector3))
	skel.set_bone_pose_rotation(ids.Hips, (g.basis * (bones.Hips as Basis)).get_rotation_quaternion())
	_alive(o, g, delta)


## Rosto e cabelo: por ultimo, com o corpo ja' no lugar.
func _alive(o: Sim.Fighter, g: Transform3D, delta: float) -> void:
	var hb: Basis = g.basis * (bones.Head as Basis)
	var hp: Vector3 = g * (pos.Head as Vector3)
	var to := hp + g.basis.z * 3.0
	var hands := to
	if foe and foe.pos.has("Head"):
		to = foe.global_transform * ((foe.pos.Head as Vector3) + Vector3(0, 0.07, 0.05))
		hands = foe.sword.global_transform * Vector3(0, 0.25, 0) if foe.sword else to
	rosto.step(o, calm, incoming != "", gap, 1.0 - o.stamina / 100.0, breath, hb, hp + hb * Vector3(0, 0.07, 0.10), to, hands, delta)
	var fat: float = corpo.gross.Chest
	var cb: Basis = g.basis * (bones.Chest as Basis)
	var c: Vector3 = g * (pos.Chest as Vector3)
	var l: Vector3 = g * (pos.UpArmL as Vector3)
	var r: Vector3 = g * (pos.UpArmR as Vector3)
	var hc: Vector3 = hp + hb * (corpo.place(_info[sex], "Head") - corpo.joint.Head)
	cabelo.fresh = cabelo.fresh or restart_hair
	restart_hair = false
	cabelo.run(hb, hp, g.basis * (bones.Neck as Basis), g * (pos.Neck as Vector3), cb, c, [
		[hc, hc + hb * Vector3(0, -0.03, 0.01), 0.092], [g * (pos.Neck as Vector3), hp, 0.062], [l.lerp(r, 0.06), r.lerp(l, 0.06), 0.082 * fat], [c + cb * Vector3(0.05, -0.05, -0.01), c + cb * Vector3(-0.05, -0.05, -0.01), 0.125 * fat]], air, time, delta, skel)


func _cloth(delta: float, _live: bool) -> void:
	var lit: bool = pano != null and pano.sonda != null and pano.sonda.live
	if lit != lit_on and foe != null:
		lit_on = lit
		_shine(lit)
	placas.fresh = placas.fresh or restart
	placas.run(bones, pos, global_transform, air, time, delta, skel)
	var on := pano != null and pano.live
	if on != pano_on:
		pano_on = on
		for m in pano_mats:
			m.set_shader_parameter("pano_on", 1.0 if on else 0.0)
	if not (pano and pano.ok):
		restart = false
		return
	var g := global_transform
	var xf := []
	for n: String in pano.bones[slot]:
		while not bones.has(n):
			n = up_of[n]
		xf.append(g * Transform3D(bones[n], pos[n] - bones[n] * rest[n]))
	var caps := []
	for q in TUBES:
		caps.append([rest[q[0]], rest[q[1]], g * (pos[q[0]] as Vector3), g * (pos[q[1]] as Vector3), q[2] * corpo.gross[q[0]], owners[q[3]] if q[3] >= 0 else -1])
	for i in 2: # o pe', do calcanhar a' ponta
		var n: String = ["FootL", "FootR"][i]
		var c := Transform3D(bones[n], pos[n] - bones[n] * rest[n])
		var a := Vector3(rest[n].x, 0.045, rest[n].z - 0.03)
		var b := Vector3(rest[n].x, 0.035, rest[n].z + 0.13)
		caps.append([a, b, g * (c * a), g * (c * b), 0.045, owners[i]])
	caps.append([rest.Head, rest.Head, g * (pos.Head as Vector3 + bones.Head * Vector3(0, 0.03, 0.02)), g * (pos.Head as Vector3 + bones.Head * Vector3(0, 0.10, 0.02)), -0.105, -1]) # cabeca: so' para a luz; raio negativo nao empurra pano
	pano.feed(slot, g, xf, caps, air, time, global_position.y + _floor(pos.Hips), delta, restart)
	restart = false


var lit_on := false


## Liga a luz ao vivo em tudo o que este corpo veste. A cor que volta e' a da roupa do outro.
func _shine(on: bool) -> void:
	var c: Color = foe.tone()
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		for m: Variant in [mi.material_override, mi.get_surface_override_material(0) if mi.mesh and mi.mesh.get_surface_count() > 0 and mi.get_surface_override_material_count() > 0 else null, mi.mesh.surface_get_material(0) if mi.mesh and mi.mesh.get_surface_count() > 0 else null]:
			if m is ShaderMaterial:
				m.set_shader_parameter("gi", pano.sonda.tex)
				m.set_shader_parameter("gi_row", float((1 - slot) * 30))
				m.set_shader_parameter("gi_c", c)
				m.set_shader_parameter("gi_on", 1.0 if on else 0.0)


## Cor media da roupa, para a luz que rebate nela.
func tone() -> Color:
	for n: String in ["malha", "gibao", "manto", "tunica", "kosode"]:
		if parts.has(n) and parts[n].material_override is ShaderMaterial:
			var c: Variant = parts[n].material_override.get_shader_parameter("color_a")
			if c is Color:
				return c
	return Color(0.20, 0.18, 0.15)


## Onde o golpe abre a roupa, no molde. fundo: o pano por baixo (acolchoado da cota, camisa das mulheres).
func add_wound(limb: String, attack: String, o: Sim.Fighter, fatal := false) -> void:
	var m: Dictionary = corpo.old
	var s := _side(o)
	var x := -1.0 if s == "R" else 1.0
	var c := {}
	zone = {"arm": "braco", "leg": "perna"}.get(limb, {"over": "ombro", "low": "perna"}.get(attack, "tronco"))
	zone_side = s
	if limb == "arm":
		var a: Vector3 = m["UpArm" + s]
		var b: Vector3 = m["LoArm" + s]
		c = {"p": a.lerp(b, 0.52) + Vector3(x * 0.03, 0.03, 0.045), "q": a.lerp(b, 0.52), "d": Vector3(x * 0.25, -0.75, 0.6), "l": 0.085, "w": 0.027, "f": 0.0060, "r": 0.03, "to": 0.110, "bone": "UpArm" + s}
	elif limb == "leg":
		var a: Vector3 = (m["UpLeg" + s] as Vector3).lerp(m["LoLeg" + s], 0.62)
		c = {"p": a + Vector3(x * 0.050, 0, 0.060), "q": a, "d": Vector3(x * 0.6, 0.35, -0.7), "l": 0.095, "w": 0.029, "f": 0.0065, "r": 0.03, "to": 0.150, "bone": "UpLeg" + s}
	else:
		var y: float = lerpf(m.Spine.y, m.Neck.y, 0.36)
		match attack:
			"over": # entra entre o pescoco e o ombro e desce para o peito
				var a: Vector3 = (m.Neck as Vector3).lerp(m["UpArm" + s], 0.56)
				c = {"p": a + Vector3(0, 0.005, 0.055), "n": Vector3(x * 0.22, 0.72, 0.62), "d": Vector3(-x * 0.10, -0.62, 0.74), "l": 0.105, "w": 0.027, "f": 0.0105, "r": 0.05, "to": 0.145, "bone": "Chest"}
			"thrust":
				var p := Vector3(x * 0.035, y + 0.03, 0.125)
				cuts.append({"p": Vector3(p.x, p.y + 0.01, -0.13), "n": Vector3(0, 0, -1), "d": Vector3(0.45, 0.9, 0), "l": 0.034, "w": 0.0075, "f": 0.0045, "k": 0.020, "v": 1.0, "r": 0.02, "to": 0.12, "bone": "Chest"})
				c = {"p": p, "n": Vector3(x * 0.15, 0, 1), "d": Vector3(0.45, 0.9, 0), "l": 0.036, "w": 0.0080, "f": 0.0050, "k": -0.014, "v": 1.0, "r": 0.03, "to": 0.13, "bone": "Chest"}
			"low":
				var a: Vector3 = (m["UpLeg" + s] as Vector3).lerp(m["LoLeg" + s], 0.55)
				c = {"p": a + Vector3(x * 0.05, 0, 0.065), "q": a, "d": Vector3(x * 0.9, 0.2, -0.3), "l": 0.120, "w": 0.035, "f": 0.0105, "r": 0.05, "to": 0.155, "bone": "UpLeg" + s}
			_:
				c = {"p": Vector3(x * 0.095, y + 0.03, 0.090), "q": Vector3(0, y + 0.03, -0.02), "d": Vector3(x * 0.9, 0.12, -0.45), "l": 0.160, "w": 0.037, "f": 0.0105, "r": 0.05, "to": 0.155, "bone": "Chest"}
	_seat_cut(c)
	c.y = randf()
	if c.bone == "Chest" and (armoured or Visual.sex(visual) == "f"):
		c.y += 10.0
	if c.on in ["malha", "iron"]: # aneis e ferro abrem menos
		c.w *= 0.55
	elif c.on in ["couro", "obi"]:
		c.w *= 0.70
	c.f *= 1.35
	if fatal:
		c.r += 0.02
		c.to += 0.03
		c.l *= 1.08
		c.w *= 1.40
		c.f *= 1.40
		if attack == "thrust" and not cuts.is_empty(): # as costas, por onde a ponta saiu, abrem mais que a frente
			cuts[-1].f *= 2.2
			cuts[-1].w *= 1.7
			cuts[-1].to += 0.03
	cuts.append(c)
	while cuts.size() > 6:
		cuts.pop_front()
	_paint_cuts()


## O golpe chegou: o corpo inteiro responde. e: evento da luta | from: quem bateu
func struck(e: Dictionary, from: Node3D) -> void:
	var l := (global_transform.basis.orthonormalized().inverse() * (from.global_position - global_position))
	l.y = 0.0
	l = l.normalized()
	var k: float = 0.55 if e.type == "graze" else (1.5 if e.fatal else 0.80 + 0.5 * float(e.sev))
	var lado := -1.0 if zone_side == "R" else 1.0
	var where := zone
	if l.z < -0.25 and where in ["tronco", "ombro"]:
		where = "costas"
	# a lamina empurra para longe de quem bateu, e o corte de lado tambem arrasta na horizontal
	var push := -l
	if e.attack in ["side", "low"]:
		push = (push + Vector3(-lado * 0.9, 0, 0)).normalized()
	reacao.hit(where, lado, push, k * (0.8 if armoured and where == "tronco" else 1.0))
	rosto.hurt({"graze": 0.62}.get(e.type, 1.0) + (0.25 if where == "rosto" else 0.0) + (0.5 if e.type == "hit" and e.fatal else 0.0))


var zone_side := "R"


func feel(e: Dictionary, o: Sim.Fighter) -> void:
	zone_side = _side(o)
	zone = {"arm": "braco", "leg": "perna"}.get(e.get("limb", ""), {"over": "ombro", "low": "perna"}.get(e.attack, "tronco"))


## Raspao: so' a roupa e a pele de cima se abrem, e quase nao encharca.
func scratch(attack: String, o: Sim.Fighter) -> void:
	# o golpe de cima que quase pega passa no rosto ou no braco; rosto coberto nao se corta
	if attack == "over" and visual.face == "" and visual.head in ["", "faixa", "palha"] and randf() < 0.5:
		_slash_face(o)
		return
	add_wound("leg" if attack == "low" else ("arm" if attack == "over" else "body"), "side" if attack == "thrust" else attack, o)
	var c: Dictionary = cuts[-1]
	c.r = 0.010
	c.to = 0.030
	c.l *= 0.55
	c.w *= 0.45
	c.f = 0.0022
	_paint_cuts()


## Risco fino no rosto, do lado que a camera ve: abre a pele e sangra pouco.
func _slash_face(o: Sim.Fighter) -> void:
	zone = "rosto"
	zone_side = _side(o)
	var x := -1.0 if zone_side == "R" else 1.0
	var q: Array = Visual.pessoas().olhos[face_of][0]
	var h := randf_range(-0.047, -0.038)
	var d := Vector3(-x * 0.55, 0.80, 0.10).normalized()
	var n := Vector3(x * 0.55, 0.05, 0.83)
	n = (n - d * n.dot(d)).normalized()
	cuts.append({"p": Vector3(x * 0.040, q[1] + h, q[2] - 0.004), "n": n, "d": d, "l": randf_range(0.014, 0.020), "w": 0.0015, "f": 0.0, "k": 0.0, "v": 0.0, "r": 0.0014, "to": 0.0030, "bone": "Head", "on": "", "uv": Vector2.ZERO, "y": randf()})
	while cuts.size() > 6:
		cuts.pop_front()
	_paint_cuts()


## Encosta o corte no pano que esta' por fora naquele ponto.
func _seat_cut(c: Dictionary) -> void:
	if not c.has("n"):
		c.n = c.p - c.q
	var d: Vector3 = (c.d as Vector3).normalized()
	c.n = ((c.n as Vector3) - d * d.dot(c.n)).normalized()
	c.d = d
	c.on = ""
	c.uv = Vector2.ZERO
	cloth_points()
	var best := -1.0
	var P: Vector3 = c.p
	var n: Vector3 = c.n
	for k: String in _pts:
		var v: PackedVector3Array = _pts[k][0]
		for i in v.size():
			var q := v[i] - P
			if absf(q.y) > 0.06 or absf(q.x) > 0.09:
				continue
			var h := q.dot(n)
			if h > best and h < 0.065 and (q - n * h).length_squared() < 0.00050:
				best = h
				c.on = k
				c.uv = _pts[k][1][i]
	if best > -0.06:
		c.p = P + n * best


## Le as pecas de roupa uma vez, antes da luta: na hora do corte nao se pede nada 'a placa de video.
func cloth_points() -> void:
	if not _pts.is_empty():
		return
	for k in ["kosode", "malha", "couro", "iron", "hakama", "obi", "juban", "collar"]:
		if not parts.has(k) or not parts[k].visible:
			continue
		var a: Array = parts[k].mesh.surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
		var p := PackedVector3Array()
		var w := PackedVector2Array()
		for i in range(0, v.size(), 2):
			p.append(v[i])
			w.append(u[i])
		_pts[k] = [p, w]
	for k: String in parts: # poucos pontos por peca: so' para saber se algum corte chega nela
		var v: PackedVector3Array = parts[k].mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var few := PackedVector3Array()
		for i in range(0, v.size(), maxi(1, v.size() / 90)):
			few.append(v[i])
		_few[k] = few


## Liga o material rasgado nas pecas que algum corte alcanca; all = todas, para o aparelho preparar o shader no escuro.
func tearing(all := false) -> void:
	var on := {}
	for k: String in parts:
		var m: ShaderMaterial = parts[k].material_override
		if m == null or on.get(m, false):
			continue
		on[m] = all and parts[k].visible
		if all or not parts[k].visible or not _few.has(k):
			continue
		for c: Dictionary in cuts:
			var far: float = c.l + c.to * 2.6 + 0.14
			for q: Vector3 in _few[k]:
				if q.distance_squared_to(c.p) < far * far:
					on[m] = true
					break
			if on[m]:
				break
	for m: ShaderMaterial in on:
		RM.flag(m, "RASGO", on[m])
	_torn_n = cuts.size()


func _paint_cuts() -> void:
	super()
	if cuts.size() != _torn_n:
		cloth_points()
		tearing()
	var n := []
	var k := []
	for i in 6:
		if i < cuts.size():
			var c: Dictionary = cuts[i]
			n.append(Vector4(c.n.x, c.n.y, c.n.z, c.w))
			k.append(Vector4(c.get("k", 0.0), c.get("y", 0.0), c.f, c.get("v", 0.0)))
		else:
			n.append(Vector4(0, 0, 1, 0))
			k.append(Vector4.ZERO)
	for m: ShaderMaterial in skins:
		m.set_shader_parameter("cut_n", n)
		m.set_shader_parameter("cut_k", k)


func bone_xf(n: String) -> Transform3D:
	return global_transform * Transform3D(bones[n], pos[n])


func ground_at(w: Vector3) -> float:
	return Arena.height(w.x, w.z)


func cut_at(c: Dictionary) -> Vector3:
	return global_transform * (pos[c.bone] + bones[c.bone] * (corpo.place(c.p, c.bone) - rest[c.bone]))


## A ferida das costas fica onde a lamina de fato sai, tambem quando o corpo se dobra em volta dela.
func seat_exit(blade: Transform3D) -> void:
	if cuts.size() < 2:
		return
	var c: Dictionary = cuts[-2]
	var xf := bone_xf(c.bone).affine_inverse() * blade
	var ax := xf.basis.y.normalized()
	if absf(ax.z) < 0.3:
		return
	var q: Vector3 = bone_xf(c.bone).affine_inverse() * cut_at(c)
	var d := xf.origin + ax * ((q.z - xf.origin.z) / ax.z) - q
	c.p += Vector3(clampf(d.x, -0.08, 0.08), clampf(d.y, -0.08, 0.08), 0.0)
	_paint_cuts()


func cut_out(c: Dictionary) -> Vector3:
	return global_transform.basis * (bones[c.bone] * (c.n as Vector3))


func wound_world() -> Vector3:
	return global_position if cuts.is_empty() else cut_at(cuts[-1])


## O pano aberto pelo ultimo corte, no mundo, para trapos.gd.
func torn_at() -> Dictionary:
	var c: Dictionary = cuts[-1]
	if c.on == "" or c.on == "iron":
		return {}
	var b: Basis = global_transform.basis * (bones[c.bone] as Basis)
	return {"m": parts[c.on].material_override, "uv": c.uv, "p": c.p, "at": cut_at(c), "n": b * (c.n as Vector3), "d": b * (c.d as Vector3), "across": (c.n as Vector3).cross(c.d), "l": c.l, "w": c.w, "r": c.r, "rig": self, "bone": c.bone,
		"hard": 0.85 if c.on == "couro" else (0.5 if c.on in ["malha", "obi"] else 0.08)}


func fall_at(t: float) -> float:
	if stuck == null:
		return t
	t = stuck.fall(t)
	return minf(t, 116.0) if stuck.stays and stuck.kind == "over" else t # fica de joelhos, curvado sobre a espada


## Com ferro atravessado o tronco nao dobra: ele se curva so' em volta da lamina, e as maos vao ate' ela.
func _speared(p: Dictionary, t: float) -> void:
	if stuck == null:
		return
	var k := 1.0 - smoothstep(34.0, 62.0, t)
	if stuck.kind in ["thrust", "over"]:
		p.ch = Vector3(p.ch.x * lerpf(1.0, 0.42 if stuck.kind == "thrust" else 0.60, k), p.ch.y, p.ch.z)
	elif stuck.kind == "side":
		p.ch.y *= lerpf(1.0, 0.45, k)


## Quem cravou a lamina: [pose, passo, nome, pressa]
func _after_hit(st: Dictionary, delta: float) -> Array:
	if presa == null:
		return []
	presa.step(delta)
	if presa.held():
		var p := presa.body(st)
		var xf := global_transform.affine_inverse() * presa.world()
		p.h = xf.origin / Vector3(1, k_size, k_size)
		p.b = xf.basis.y
		p.e = xf.basis.x
		# o quadril fica onde os bracos alcancam o cabo: perto ao cravar, esticados ao puxar
		p.hip.z = clampf(p.h.z - lerpf(0.47, 0.66, presa.strain()), -0.24, 0.40)
		return [p, float(Poses.RHYTHM[cls].step[presa.kind]), "presa", 26.0]
	var t: float = presa.t - presa.gone
	var k: float = float(Poses.RHYTHM[cls].step[presa.kind]) * (1.0 - smoothstep(10.0, 40.0, t))
	if presa.stays:
		loose_r = move_toward(loose_r, 1.0, delta * 7.0)
		presa.droop = lerpf(presa.droop, 0.10, 1.0 - exp(-3.0 * delta))
		return [Atos.empty(st, t), k, "larga", 11.0]
	return [Atos.freed(st, two_hands, t), k, "livre", 13.0]


## Depois que os dois corpos se mexeram: a espada volta para a ferida, sem folga.
func seat_blade() -> void:
	if presa == null or not (presa.held() or presa.stays):
		return
	var xf := presa.world()
	if presa.held():
		var hand := sword.global_position
		xf.origin = xf.origin.lerp(hand, smoothstep(0.05, 0.12, hand.distance_to(xf.origin))) # alem do alcance, vale a mao
	sword.global_transform = xf
	tip_world = xf * Vector3(0, sword.get_meta("tip"), 0)
	base_world = xf * Vector3(0, sword.get_meta("base"), 0)


func _self_shade() -> void:
	pass

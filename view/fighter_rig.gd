extends Node3D
## Personagem na tela: roupa, espada e animação calculada a partir do estado do duelo.

const Arsenal = preload("res://sim/arsenal.gd")
const Sim = preload("res://sim/duel_sim.gd")
const Poses = preload("res://view/poses.gd")
const Mats = preload("res://view/mats.gd")
const SwordMesh = preload("res://view/sword_mesh.gd")

const PARENTS := {"Spine": "Hips", "Chest": "Spine", "Neck": "Chest", "Head": "Neck",
	"ClavL": "Chest", "UpArmL": "ClavL", "UpTwL": "ClavL", "LoArmL": "UpArmL", "LoTwL": "LoArmL", "HandL": "LoArmL", "UpLegL": "Hips", "LoLegL": "UpLegL", "FootL": "LoLegL",
	"ClavR": "Chest", "UpArmR": "ClavR", "UpTwR": "ClavR", "LoArmR": "UpArmR", "LoTwR": "LoArmR", "HandR": "LoArmR", "UpLegR": "Hips", "LoLegR": "UpLegR", "FootR": "LoLegR"}

## panos que balançam: altura onde começa, comprimento, quanto
const SWAY := {"cape": [1.30, 1.0, 1.0], "mantle": [1.36, 0.3, 0.12], "tunic": [0.95, 0.5, 0.35], "tunic_short": [0.95, 0.4, 0.2], "tabard": [0.95, 0.5, 0.45], "hakama": [0.90, 0.8, 0.35]}

## peça de fora sempre na frente da de dentro
const LAYER := {"boots": 1, "tunic": 1, "tunic_short": 1, "mail_skirt": 1, "faulds": 2, "top_vest": 2, "tabard": 2, "cuirass": 2, "hakama": 2, "belt": 3, "belt_over": 4, "wraps": 1, "greaves": 2, "kneecaps": 3,
	"bracers": 2, "pauldrons": 4, "mantle": 4, "collar": 2, "scarf": 5, "helm": 2, "kettle": 2, "hood_up": 1, "headband": 1}
const MARKS := ["none", "eye", "cheek", "band", "stripes", "freckles"]
const WRIST := 0.78 ## dobra máxima do punho, em radianos
const SLIDE := 0.45 ## quanto o cabo pode deitar na palma além da diagonal natural
const CHANNELS := ["hip", "hr", "ch", "h", "o", "two", "yl", "yr"]
## rapidez com que cada estado assume o corpo (maior = mais seco)
const SETTLE := {Sim.St.IDLE: 13.0, Sim.St.BLOCK: 30.0, Sim.St.ATTACK: 22.0, Sim.St.STAGGER: 24.0, Sim.St.HURT: 26.0, Sim.St.DODGE: 22.0, Sim.St.WIN: 6.0, Sim.St.DEAD: 14.0}

static var _meta := {}

var voice := 1.0 ## altura da voz
var build := {}
var sword: Node3D
var skel: Skeleton3D
var pose := {}
var pose_v := {} ## velocidade de cada canal, para a transição não perder o embalo
var pose_q := Quaternion.IDENTITY
var blade_v := Vector3.ZERO
var off := {}
var off_t := 0.0
var last_dur := 0
var last_t := 0
var cls := "duas"
var two_hands := false
var incoming := "" ## golpe do rival chegando: a guarda vai ao encontro dele
var rebound := 0.0 ## 1 = o golpe bateu em aço e voltou
var alive := 0.0
var lean := [Vector3.ZERO, Vector3.ZERO]
var jolt_h := [Vector3.ZERO, Vector3.ZERO]
var jolt_c := [Vector3.ZERO, Vector3.ZERO]
var jolt_b := [Vector3.ZERO, Vector3.ZERO]
var sink := 0.0 ## quanto o quadril desce para a perna alcançar o pé
var meet := Vector3.ZERO ## leva a mão até o ponto em que as lâminas se tocam
var drape := [Vector3.ZERO, Vector3.ZERO]
var swaying := []
var last_pos := Vector3.ZERO
var moved_ok := false
var key := ""
var time := 0.0
var breath := 0.0
var rest := {}
var ids := {}
var grip := {}
var k_size := 1.0
var foot := [Vector3.ZERO, Vector3.ZERO] ## posição no mundo
var foot_from := [Vector3.ZERO, Vector3.ZERO]
var foot_to := [Vector3.ZERO, Vector3.ZERO]
var foot_t := [1.0, 1.0]
var foot_lift := [0.0, 0.0]
var feet_ready := false
var foot_len := [0.16, 0.16] ## duração do passo de cada pé
var foot_tilt := [0.0, 0.0] ## ponta para baixo (+) ou para cima (-)
var heel := [0.0, 0.0] ## calcanhar que já saiu do chão no fim do apoio
var foot_amp := [0.05, 0.05] ## altura do passo de cada pé
var pivot := 0.0 ## quanto o tornozelo pode subir girando pela ponta, quando a perna estica
var reach := [0.0, 0.0] ## calcanhar que sobe para a perna alcançar, 0..1
var fresh := true ## primeiro quadro depois de reiniciar: assenta direto
var walk := 0.0 ## 0 parado, 1 andando
var gait := 0.0 ## volta da passada: 0..1, cada pé pisa uma vez
var bones := {} ## bases globais do quadro
var pos := {}
var misfit := {} ## quanto faltou ao punho para a pegada perfeita (radianos)
var hand_z := {} ## para onde cada mão apontava, no espaço do peito
var sword_drop := -1.0
var drop_from := Transform3D.IDENTITY
var drop_v := Vector3.ZERO
var dead := {} ## queda em andamento
var dead_feet := [Vector3.ZERO, Vector3.ZERO]
var fall_turn := 0.0 ## quanto o corpo cai em diagonal (a tela soma ao giro)
var cuts := [] ## cortes no corpo: ponto em repouso, direção, tamanho, encharcado agora e no fim, osso
var skins := [] ## materiais de pano e pele que recebem o sangue
var steel: ShaderMaterial
var lit := [] ## tudo que recebe a sombra do próprio corpo
var sheath: Node3D
var sheath_xf := Transform3D.IDENTITY
var limp := 0.0
var hat: MeshInstance3D ## chapéu de palha na cabeça
var hat_free: MeshInstance3D ## o mesmo chapéu, solto no chão
var hat_from := Transform3D.IDENTITY
var hat_t := -1.0
var gore := 0.0 ## sangue do rival na lâmina
var clutch := 0.0
var calm := false ## menus: pose relaxada
var loose_r := 0.0 ## 1 = a mão direita largou o cabo
var tip_world := Vector3.ZERO
var base_world := Vector3.ZERO
var stepped := 0


func setup(b: Dictionary) -> void:
	build = b
	for c in get_children():
		c.queue_free()
	cuts.clear()
	skins.clear()
	hat = null
	hat_t = -1.0
	gore = 0.0
	var look: Dictionary = b.look
	if _meta.is_empty():
		_meta = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/characters.json"))
	var m: Dictionary = _meta[look.sex]
	voice = 1.24 if look.sex == "female" else 0.98
	k_size = m.height / 1.745
	for n in m.bones:
		rest[n] = Vector3(m.bones[n][0], m.bones[n][1], m.bones[n][2])
	for s in ["L", "R"]:
		var g: Dictionary = m["grip" + s]
		grip[s] = {"pos": Vector3(g.pos[0], g.pos[1], g.pos[2]), "axis": Vector3(g.axis[0], g.axis[1], g.axis[2]).normalized()}
	var body: Node3D = load("res://assets/characters/%s.glb" % look.sex).instantiate()
	add_child(body)
	skel = body.find_children("*", "Skeleton3D", true, false)[0]
	ids.clear()
	for n in rest:
		ids[n] = skel.find_bone(n)
	_dress(body, look)
	lit.clear()
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if mi.material_override is ShaderMaterial and not mi.is_queued_for_deletion() and mi != hat_free:
			lit.append(mi.material_override)
	sword = SwordMesh.build(b.sword)
	add_child(sword)
	steel = sword.get_meta("steel")
	steel.set_shader_parameter("tip", float(sword.get_meta("tip")))
	var info := Arsenal.stats(b.sword, b.style)
	cls = info.class
	two_hands = info.two_hands
	sheath = SwordMesh.scabbard(b.sword)
	if sheath:
		var at := BoneAttachment3D.new()
		at.bone_name = "Hips"
		skel.add_child(at)
		sheath.position = Vector3(0.185, 0.03, 0.03) * k_size
		sheath.rotation = Vector3(0.62, 0.0, 0.10)
		at.add_child(sheath)
		sheath_xf = sheath.transform
	moved_ok = false
	feet_ready = false
	key = ""
	sword_drop = -1.0


func _dress(body: Node3D, look: Dictionary) -> void:
	var cc := func(k: String) -> Color: return Color(Arsenal.CLOTH_COLORS[look[k]])
	var skin := Color(Arsenal.SKIN_TONES[look.skin])
	var hair := Color(Arsenal.HAIR_COLORS[look.hair_color])
	var top: Color = cc.call("top_color")
	var inner: Color = cc.call("inner_color")
	var bot: Color = cc.call("bottom_color")
	var shoe: Color = cc.call("shoes_color")
	var ext: Color = cc.call("head_color")
	var hide := Color("4a3424")
	var show := {"skin_head": 1, "skin_hands": 1, "eyes": 1, "lashes": 1}
	var cloth := {}
	var wool := func(c: Color, trim: Color, x := {}) -> Dictionary: return _with({"color_a": c, "color_b": c, "color_c": trim, "pattern": 7.0}, x)
	var steel := func(x := {}) -> Dictionary: return _with({"color_a": Color("73787d"), "color_b": Color("73787d"), "color_c": Color("5a564e"), "pattern": 6.0, "spec_amount": 0.40, "brush_scale": 5.0}, x)
	var mail := func() -> Dictionary: return {"color_a": Color("45484b"), "color_b": Color("45484b"), "color_c": Color("4a4840"), "pattern": 3.0, "spec_amount": 0.18}
	var leather := func(c: Color) -> Dictionary: return {"color_a": c, "color_b": c, "color_c": c.darkened(0.35), "pattern": 5.0, "spec_amount": 0.10}
	# peitoral: da cintura para cima, já com os braços da peça
	var glove := false
	match look.top:
		"tunic":
			cloth["top_long"] = wool.call(top, inner)
			cloth["bracers"] = leather.call(hide.lightened(0.05))
		"gambeson":
			cloth["top_long"] = wool.call(top, inner, {"pattern": 4.0})
			cloth["collar"] = wool.call(top.darkened(0.15), inner)
			glove = true
		"leather", "cloak":
			cloth["top_long"] = wool.call(inner, inner.darkened(0.25))
			cloth["top_vest"] = leather.call(top.lerp(hide, 0.5))
			cloth["bracers"] = leather.call(hide.lightened(0.05))
			if look.top == "cloak":
				cloth["cape"] = wool.call(top, top.darkened(0.3))
		"mail":
			cloth["top_long"] = mail.call()
			cloth["collar"] = wool.call(top, inner)
			glove = true
		"surcoat":
			cloth["top_long"] = mail.call()
			cloth["top_vest"] = wool.call(top, inner)
			glove = true
		"plate":
			cloth["top_long"] = mail.call()
			cloth["cuirass"] = steel.call()
			cloth["pauldrons"] = steel.call()
			cloth["bracers"] = steel.call()
			glove = true
		"doublet":
			cloth["top_long"] = wool.call(top, inner, {"color_in": inner, "open_front": 0.10, "pattern": 2.0, "color_c": top.darkened(0.22)})
			cloth["collar"] = wool.call(Color("cdbf9f"), inner)
			glove = true
		"kosode", "travel":
			cloth["top_long"] = wool.call(top, top.darkened(0.45), {"color_in": inner, "open_front": 0.6})
			if look.top == "travel":
				cloth["mantle"] = wool.call(top, top.darkened(0.3))
				cloth["bracers"] = leather.call(hide.lightened(0.05))
	# pernas: da cintura para baixo
	var under := wool.call(bot.darkened(0.35), bot.darkened(0.45)) as Dictionary
	var skirts := true
	match look.bottom:
		"pants":
			cloth["pants"] = wool.call(bot, bot.darkened(0.25))
			skirts = false
		"slim":
			cloth["pants_slim"] = wool.call(bot, bot.darkened(0.15))
			skirts = false
		"wraps":
			cloth["pants_slim"] = wool.call(bot, bot.darkened(0.15))
			cloth["wraps"] = wool.call(Color("a3947a"), Color("7d705a"), {"pattern": 2.0})
			skirts = false
		"hakama":
			cloth["hakama"] = wool.call(bot, bot.darkened(0.3))
			cloth["pants_slim"] = wool.call(bot.darkened(0.4), bot.darkened(0.4))
			skirts = false
		"skirt":
			cloth["tunic_short"] = wool.call(bot, bot.darkened(0.3))
		"long":
			cloth["tunic"] = wool.call(bot, bot.darkened(0.3))
		"tabard":
			cloth["tabard"] = wool.call(bot, bot.darkened(0.3))
		"mail_skirt":
			cloth["tunic"] = mail.call()
		"faulds":
			cloth["faulds"] = steel.call()
	if skirts:
		cloth["pants_slim"] = under
		if look.top != "plate" or look.bottom != "faulds":
			cloth["belt_over"] = leather.call(hide)
	else:
		cloth["belt" if look.bottom == "hakama" else "belt_over"] = wool.call(top.darkened(0.5), top.darkened(0.5)) if look.top in ["kosode", "travel"] else leather.call(hide)
	cloth["shoes" if look.shoes == "shoes" else "boots"] = leather.call(shoe.lerp(hide, 0.45))
	if look.shoes == "greaves":
		cloth["greaves"] = steel.call()
		cloth["kneecaps"] = steel.call()
	var covered := false
	match look.head:
		"headband":
			cloth["headband"] = wool.call(ext, ext)
		"hood":
			cloth["hood_up"] = wool.call(ext, ext.darkened(0.3))
			covered = true
		"coif":
			cloth["coif"] = mail.call()
			covered = true
		"helm":
			cloth["coif"] = mail.call()
			cloth["helm"] = steel.call({"color_c": Color("8a7142")})
			covered = true
		"kettle":
			cloth["coif"] = wool.call(ext.lerp(Color("5a5040"), 0.4), ext.darkened(0.3))
			cloth["kettle"] = steel.call()
			covered = true
		"kasa":
			cloth["kasa"] = wool.call(Color("8a7450"), Color("3a2c20"), {"pattern": 9.0, "brush_scale": 5.0})
	if cloth.has("coif"):
		cloth.erase("collar")
	if look.head == "scarf":
		cloth["scarf"] = wool.call(ext, ext)
		cloth.erase("collar")
	if look.beard == "full" and look.sex == "male" and not look.head in ["coif", "helm", "kettle"]:
		show["beard"] = 1
	if look.head == "kasa" and look.hair == "topknot":
		look = look.merged({"hair": "short"}, true)
	if not covered or look.head == "hood": # sob malha ou elmo o cabelo não aparece
		show["hair_" + ("buzz" if covered else look.hair)] = 1
	swaying.clear()
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		var n := String(mi.name)
		mi.extra_cull_margin = 1.0
		if cloth.has(n):
			var d: Dictionary = cloth[n]
			d["rest_uv"] = 1.0
			d["layer"] = float(LAYER.get(n, 0))
			if look.bottom != "hakama" and n in ["top_long", "top_vest", "cuirass"]:
				d["cut_y"] = rest.Hips.y + 0.07
			mi.material_override = Mats.make("cloth", d)
			if n == "kasa":
				hat = mi
				hat_free = MeshInstance3D.new()
				hat_free.mesh = mi.mesh
				hat_free.material_override = mi.material_override
				hat_free.visible = false
				add_child(hat_free)
			if SWAY.has(n):
				var v: Array = SWAY[n]
				mi.material_override.set_shader_parameter("sway_top", v[0] * k_size)
				mi.material_override.set_shader_parameter("sway_len", v[1] * k_size)
				swaying.append([mi.material_override, v[2]])
		elif show.has(n):
			if n.begins_with("skin"):
				mi.material_override = Mats.make("skin", {"sober": 1.0, "color_a": skin, "lip_color": Color(0.80, 0.42, 0.38), "brow_color": hair.darkened(0.25), "is_face": 1.0 if n == "skin_head" else 0.0,
					"beard_tex": load("res://assets/characters/beard_%s.png" % look.sex), "beard": {"stubble": 0.55, "full": 1.25}.get(look.beard, 0.0) if look.sex == "male" else 0.0,
					"mark": MARKS.find(look.mark), "mark_color": Color(Arsenal.MARK_COLORS[look.mark_color]),
					"glove": 1.0 if glove and n == "skin_hands" else 0.0, "glove_color": hide, "face": load("res://assets/characters/face_%s.png" % look.sex)})
			elif n == "eyes":
				mi.material_override = Mats.make("eye", {"color_a": Color(Arsenal.EYE_COLORS[look.eye_color])})
			elif n == "lashes":
				mi.material_override = Mats.make("hair", {"color_a": Color("150d0d")})
			else:
				mi.material_override = Mats.make("hair", {"color_a": hair})
		else:
			mi.queue_free()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mi.material_override and (cloth.has(n) or n.begins_with("skin")):
			skins.append(mi.material_override)


static func _with(d: Dictionary, x: Dictionary) -> Dictionary:
	d.merge(x, true)
	return d


## Volta à guarda do zero: começo de assalto, sem se levantar da queda.
func reset() -> void:
	hand_z = {}
	pose = {}
	pose_v = {}
	key = ""
	feet_ready = false
	fresh = true
	reach = [0.0, 0.0]
	walk = 0.0
	heel = [0.0, 0.0]
	foot_tilt = [0.0, 0.0]
	moved_ok = false
	rebound = 0.0
	sink = 0.0
	meet = Vector3.ZERO
	dead = {}
	fall_turn = 0.0
	sword_drop = -1.0
	clutch = 0.0
	for s in [lean, jolt_h, jolt_c, jolt_b, drape]:
		s[0] = Vector3.ZERO
		s[1] = Vector3.ZERO


# ---------------------------------------------------------------- animação

func _stance() -> Dictionary:
	if calm:
		return Poses.REST
	var st := Poses.stance(cls, build.style)
	st.two = 1.0 if two_hands else 0.0
	return st


static func ease_out(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return 1.0 - pow(1.0 - t, 3.0)


static func ease_io(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _blocking(o: Sim.Fighter, st: Dictionary, hold: String) -> Dictionary:
	return Poses.over(st, Poses.PARRY_LOW if o.guard_low else Poses.PARRY[hold][incoming if incoming != "low" else ""])


func _dodging(o: Sim.Fighter, st: Dictionary, t: float) -> Dictionary:
	var d: Dictionary = Poses.DODGE["back" if o.dodge_dir.x < 0.0 else ("fwd" if o.dodge_dir.x > 0.5 else "side")]
	var q := clampf(t / maxf(1.0, o.dur), 0.0, 1.0)
	var p := Poses.mix(st, Poses.over(st, d), ease_io(q / 0.22) * (1.0 - ease_io((q - 0.55) / 0.45)))
	if o.dodge_dir.y != 0.0:
		p.ch += Vector3(0, 0.25 * o.dodge_dir.y * o.facing * sin(PI * q), o.dodge_dir.y * o.facing * 0.26 * sin(PI * q))
		p.hip += Vector3(0.05 * o.dodge_dir.y * o.facing * sin(PI * q), 0, 0)
	return p


func _winning(st: Dictionary, t: float) -> Dictionary:
	return Poses.mix(st, Poses.over(st, Poses.VICTORY), ease_io(t / 50.0))


## Golpe inteiro numa linha do tempo: arma, dispara do chão para a ponta, atravessa e volta à guarda.
func _swing(o: Sim.Fighter, st: Dictionary, t: float) -> Array:
	var a: Array = Poses.ATK[cls][o.attack]
	var r: Dictionary = Poses.RHYTHM[cls]
	var w := float(o.wind)
	var p0 := Poses.over(st, a[0])
	var p1 := Poses.over(st, a[1])
	var p2 := Poses.over(st, a[2])
	var c := w - 0.4
	var s0: float = maxf(2.0, minf(w * r.start, c - 6.0)) # golpe rápido também tem percurso: a mão nunca salta
	var len := maxf(1.0, o.rec * r.follow)
	var fstep := 0.0
	var pose_: Dictionary
	if t < c:
		# carrega: quadril primeiro; perto do fim a lâmina passa um pouco do ponto
		var q := minf(t / s0, 1.0)
		pose_ = Poses.mix_parts(st, p0, ease_io(q * 1.25), ease_io(q * 1.10), ease_io(q), ease_io(q) + 0.05 * sin(PI * clampf(q * 1.6 - 0.6, 0.0, 1.0)))
		# solta: pé e quadril saem antes, o peito vem atrás e a lâmina chega por último
		var lead := w * 0.26
		if t > s0 - lead:
			var u := (t - s0 + lead) / (c - s0 + lead)
			var uc := (t - s0 + lead * 0.55) / (c - s0 + lead * 0.55)
			var um := maxf(0.0, (t - s0) / maxf(0.5, c - s0))
			var e: float = pow(um, lerpf(1.35, r.pow, clampf((c - s0 - 5.0) / 6.0, 0.0, 1.0)))
			pose_ = Poses.mix_parts(pose_, p1, ease_io(u), ease_io(uc), e, maxf(0.0, e - r.drag * sin(PI * um)))
			fstep = ease_io(u * 1.1)
	elif t < c + len:
		var q := (t - c) / len
		if rebound > 0.0:
			# aço parado no aço: a lâmina volta em vez de atravessar
			pose_ = Poses.mix(p1, p0, 0.30 * ease_out(q * 1.6) * rebound)
		else:
			pose_ = Poses.mix_parts(p1, p2, ease_io(q), ease_io(q * 1.05), ease_out(q), ease_out(q * 1.1))
		fstep = 1.0
	else:
		var q := (t - c - len) / maxf(1.0, o.dur - c - len)
		var from := Poses.mix(p1, p0, 0.30 * rebound) if rebound > 0.0 else p2
		# recupera a base primeiro, a arma vem atrás
		pose_ = Poses.mix_parts(from, st, ease_io(q * 1.2), ease_io(q * 1.1), ease_io(q), ease_io(q * 0.95 + 0.05 * q))
		fstep = 1.0 - ease_io(q)
	return [pose_, fstep * float(r.step[o.attack])]


## Chama uma vez por quadro. frac: fração do próximo passo da lógica (0..1).
func animate(o: Sim.Fighter, intro: float, delta: float, frac := 0.0) -> void:
	time += delta
	var tired := 1.0 - o.stamina / 100.0
	breath += delta * lerpf(1.5, 5.2, tired)
	var r: Dictionary = Poses.RHYTHM[cls]
	var st := _stance()
	var k := "%d%s" % [o.state, o.attack if o.state == Sim.St.ATTACK else ""]
	if o.state == Sim.St.BLOCK:
		k += "L" if o.guard_low else incoming # "low" e' o golpe baixo que vem contra a guarda alta: outra pose
	if (o.state == Sim.St.ATTACK or o.state == Sim.St.DODGE) and (o.t < last_t or o.dur != last_dur): # o raspao alonga a esquiva no meio
		k += "*"
	last_t = o.t
	last_dur = o.dur
	var changed := k.trim_suffix("*") != key or k.ends_with("*")
	key = k.trim_suffix("*")
	if changed and o.t <= 2:
		rebound = 0.0
	var t := o.t + frac
	if o.state == Sim.St.DEAD:
		t = fall_at(t)
	var target := st
	var fstep := 0.0
	var hold := "two" if two_hands else "one"
	match o.state:
		Sim.St.IDLE:
			if intro < 1.0:
				target = Poses.mix(Poses.over(st, Poses.VICTORY), st, ease_io(intro))
		Sim.St.ATTACK:
			var sw := _swing(o, st, t)
			target = sw[0]
			fstep = sw[1]
		Sim.St.BLOCK:
			target = _blocking(o, st, hold)
		Sim.St.STAGGER:
			target = Poses.mix(Poses.over(st, Poses.STAGGER[hold]), st, ease_io((t / maxf(1.0, o.dur) - 0.45) / 0.55))
		Sim.St.HURT:
			target = Poses.mix(Poses.over(st, Poses.HURT.get(o.hurt_by, Poses.HURT.side)), st, ease_io((t / maxf(1.0, o.dur) - 0.5) / 0.5))
			if o.dur < 30: # so' um raspao: o corpo encolhe e volta
				target = Poses.mix(st, target, 0.45)
		Sim.St.DODGE:
			target = _dodging(o, st, t)
		Sim.St.WIN:
			target = _winning(st, t)
		Sim.St.DEAD:
			target = Poses.over(st, Poses.death(o.death if Poses.DEATH.has(o.death) else "side", t))
			if target.get("plant", 0.0) > 0.0: # a espada fincada segura o corpo: a mao fica na altura que a lamina permite
				target.h.y = lerpf(target.h.y, clampf(float(sword.get_meta("tip")) * 0.97 - 0.04, 0.62, 1.12) / k_size, target.plant)
			target.two = 0.0
			_speared(target, t)
			fall_turn = -o.facing * float(Poses.DEATH[o.death if Poses.DEATH.has(o.death) else "side"].turn) * ease_io(t / 60.0)
			dead = target
	var grip_on := _after_hit(st, delta) # lamina presa no corpo do outro: o corpo de quem bateu obedece a ela
	if not grip_on.is_empty():
		target = grip_on[0]
		fstep = grip_on[1]
		changed = key != grip_on[2]
		key = grip_on[2]
	_carry(target, changed, delta, float(SETTLE.get(o.state, 16.0)) * float(r.settle) if grip_on.is_empty() else float(grip_on[3]))
	var live: bool = o.state != Sim.St.DEAD
	if live:
		dead = {}
		fall_turn = move_toward(fall_turn, 0.0, delta * 2.0)
	var p := pose.duplicate()
	if live:
		_life(o, p, r, tired, delta)
		if not grip_on.is_empty() and grip_on[2] == "presa":
			for c in ["h", "b", "e"]:
				p[c] = target[c]
	else:
		# o golpe ainda empurra o corpo no começo da queda
		_spring(jolt_h, Vector3.ZERO, 20.0, 0.55, delta)
		_spring(jolt_c, Vector3.ZERO, 14.0, 0.50, delta)
		var g := clampf(1.0 - t / 40.0, 0.0, 1.0)
		p.ch += jolt_c[0] * g
		p.hip += Vector3(jolt_h[0].x, 0, jolt_h[0].z) * 0.35 * g
	_feet(o, p, fstep, delta, live)
	_solve(p, live, delta)
	if not live:
		_ground(p, delta)
	_place_sword(o, p, t, delta)
	if hat:
		_place_hat(o, t, delta)
	_cloth(delta, live)
	_soak(delta)
	_self_shade()


## Quadro da queda. O corpo preso na lâmina espera por ela.
func fall_at(t: float) -> float:
	return t


func _speared(_p: Dictionary, _t: float) -> void:
	pass


func _after_hit(_st: Dictionary, _delta: float) -> Array:
	return []


## Transição sem corte: a diferença entre a pose atual e a nova some em curva, levando junto a velocidade que o corpo tinha.
func _carry(target: Dictionary, changed: bool, delta: float, w: float) -> void:
	var tq := Poses.blade_q(target)
	if pose.is_empty():
		pose = target.duplicate()
		pose_q = tq
		off.clear()
		return
	if changed:
		off.clear()
		for k in CHANNELS:
			off[k] = [pose[k] - target[k], pose_v.get(k, pose[k] * 0.0)]
		var dq := pose_q * tq.inverse()
		if dq.w < 0.0:
			dq = -dq
		off["q"] = [dq.get_axis() * dq.get_angle() if dq.get_angle() > 0.0001 else Vector3.ZERO, blade_v]
		off_t = 0.0
	off_t += delta
	var out := target.duplicate()
	var q := tq
	if not off.is_empty():
		var e := exp(-w * off_t)
		for k in off:
			var x: Variant = (off[k][0] + (off[k][1] + off[k][0] * w) * off_t) * e
			if k == "q":
				var a: Vector3 = x
				if a.length() > 0.0005:
					q = Quaternion(a.normalized(), a.length()) * tq
			else:
				out[k] = target[k] + x
		if w * off_t > 9.0:
			off.clear()
	if delta > 0.0001:
		for k in CHANNELS:
			var v: Variant = (out[k] - pose[k]) / delta
			pose_v[k] = v.limit_length(6.0) if v is Vector3 else clampf(v, -8.0, 8.0)
		var d := q * pose_q.inverse()
		if d.w < 0.0:
			d = -d
		blade_v = (d.get_axis() * d.get_angle() / delta).limit_length(14.0) if d.get_angle() > 0.0001 else Vector3.ZERO
	pose_q = q
	out.b = q * Vector3.UP
	out.e = q * Vector3.RIGHT
	pose = out


## Mola com inércia: valor, velocidade.
static func _spring(s: Array, target: Vector3, w: float, z: float, dt: float) -> void:
	var n := maxi(1, ceili(dt / 0.012))
	var h := dt / n
	for i in n:
		s[1] += ((target - s[0]) * w * w - s[1] * 2.0 * z * w) * h
		s[0] += s[1] * h


## O que nunca fica parado: respiração, balanço da guarda, peso nos passos, solavancos.
func _life(o: Sim.Fighter, p: Dictionary, r: Dictionary, tired: float, delta: float) -> void:
	var guard: float = 1.0 if o.state == Sim.St.IDLE else (0.4 if o.state == Sim.St.BLOCK else (0.8 if o.state == Sim.St.WIN else 0.0))
	alive = lerpf(alive, guard, 1.0 - exp(-9.0 * delta))
	var br := sin(breath)
	var amp := lerpf(0.006, 0.020, tired)
	p.hip += Vector3(0, br * amp * 0.5, 0)
	p.ch += Vector3(br * amp * 1.6 + tired * 0.11, 0, 0)
	p.h += Vector3(0, sin(breath - 0.5) * amp - tired * 0.05, 0)
	p.o += Vector3(0, sin(breath - 0.7) * amp - tired * 0.04, 0)
	# balanço da guarda: o peso troca de pé e a arma acompanha com atraso
	var a: float = r.sway * alive * (0.5 if calm else 1.0)
	var c: float = time * r.pace
	p.hip += Vector3(sin(c) * a * 1.5, -absf(sin(c)) * a * 0.6, sin(c * 0.5 + 0.8) * a * 1.6)
	p.hr += Vector3(0, sin(c) * a * 2.2, 0)
	p.ch += Vector3(sin(c * 0.5) * a, -sin(c - 0.4) * a * 2.4, sin(c) * a * 1.2)
	p.h += Vector3(sin(c - 0.7) * a * 1.4, sin(c * 2.0 - 0.6) * a * 0.9, cos(c * 0.5 - 0.6) * a * 1.4)
	p.o += Vector3(sin(c - 1.1) * a, sin(c * 2.0 - 1.2) * a, 0)
	p.b = (p.b + Vector3(sin(c - 1.1) * a * 2.6, sin(c * 1.3 - 0.9) * a * 2.4, 0)).normalized()
	# velocidade real do corpo, no espaço dele
	var v := Vector3.ZERO
	if delta > 0.0001 and moved_ok:
		v = global_transform.basis.inverse() * ((global_position - last_pos) / delta)
		v = v.limit_length(4.0)
	last_pos = global_position
	moved_ok = true
	_spring(lean, v, 11.0, 0.75, delta)
	var l: Vector3 = lean[0]
	var push: Vector3 = lean[1] / 11.0 # quanto o corpo ainda está acelerando
	p.ch += Vector3(clampf(l.z * 0.055 + push.z * 0.05, -0.20, 0.22), 0, clampf(-l.x * 0.05, -0.12, 0.12))
	p.hip += Vector3(0, -absf(l.z) * 0.010, clampf(l.z * 0.012, -0.03, 0.03))
	p.h += Vector3(-push.x * 0.012, 0, clampf(-push.z * 0.030, -0.07, 0.07))
	# passo: o quadril desce e vai para o pé de apoio
	for i in 2:
		if foot_t[i] < 1.0:
			var lift := sin(PI * foot_t[i])
			var side := -1.0 if i == 0 else 1.0
			p.hip += Vector3(side * lerpf(0.022, 0.030, walk) * lift, lerpf(0.012, 0.024, walk) * lift - 0.006, 0)
			p.hr += Vector3(0, -side * lerpf(0.07, 0.12, walk) * lift, side * lerpf(0.025, 0.045, walk) * lift)
			p.ch += Vector3(0, side * 0.05 * lift, 0)
	_hurt_body(o, p, delta)
	# solavanco de impacto
	_spring(jolt_h, Vector3.ZERO, 24.0, 0.42, delta)
	_spring(jolt_c, Vector3.ZERO, 17.0, 0.45, delta)
	_spring(jolt_b, Vector3.ZERO, 30.0, 0.30, delta)
	p.h += jolt_h[0] + meet
	meet *= exp(-9.0 * delta)
	p.hip += Vector3(jolt_h[0].x, 0.0, jolt_h[0].z) * 0.35
	p.ch += jolt_c[0]
	p.b = (p.b + jolt_b[0]).normalized()


## Quem está ferido luta ferido: o braço cortado perde a pegada, a perna cortada manca.
func _hurt_body(o: Sim.Fighter, p: Dictionary, delta: float) -> void:
	var easy: bool = o.state in [Sim.St.IDLE, Sim.St.BLOCK, Sim.St.DODGE, Sim.St.STAGGER, Sim.St.WIN]
	clutch = move_toward(clutch, 1.0 if o.wounds > 0 and easy and not calm else 0.0, delta * (2.2 if easy else 7.0))
	if o.wounds == 0 or calm:
		return
	var k := ease_io(clutch)
	var right := _side(o) == "R"
	var pain := sin(time * 5.3) * 0.5 + sin(time * 8.9 + 1.0) * 0.5
	if o.arm_wound:
		p.ch += Vector3(0.13, 0.0, 0.10 if right else -0.10) * (0.4 + 0.6 * k)
		p.h += Vector3(0.0, -0.13, -0.05) * k + Vector3(pain, -pain * 0.7, 0) * 0.007 * k
		p.b = (p.b + Vector3(0.10 + pain * 0.03, -0.35, 0) * k).normalized()
		if right: # a outra mão aperta o corte
			p.two = lerpf(p.two, 0.0, k)
			p.o = (p.o as Vector3).lerp(p.h * 0.45 + Vector3(-0.23, 1.36, 0.02) * 0.55 + Vector3(0.03, -0.03, 0.08), k)
		else: # o braço cortado pende
			p.two = lerpf(p.two, 0.0, k)
			p.o = (p.o as Vector3).lerp(Vector3(0.26, 0.88 + pain * 0.006, 0.10), k)
	if o.leg_wound:
		var s := -1.0 if right else 1.0
		var step := pow(sin(PI * foot_t[1 if right else 0]), 2.0) if foot_t[1 if right else 0] < 1.0 else 0.0
		p.hip += Vector3(-s * 0.05, -0.075 - 0.05 * step, 0)
		p.hr += Vector3(0.05, 0, s * 0.10)
		p.ch += Vector3(0.17 + 0.10 * step, 0, -s * 0.07)
		if p.two < 0.5 or easy:
			p.two = lerpf(p.two, 0.0, k * (0.0 if two_hands and o.state == Sim.St.BLOCK else 1.0))
			p.o = (p.o as Vector3).lerp(Vector3(s * 0.05 + 0.05, 0.84, 0.31), k * 0.9)


static func _side(o: Sim.Fighter) -> String:
	return "R" if o.facing > 0 else "L" # o lado que a câmera vê


## Pancada recebida. dir no espaço do personagem (para onde a força empurra).
func impact(k: float, dir := Vector3(0, 0, -1), body := false) -> void:
	k = clampf(k, 0.0, 2.4)
	jolt_h[1] += dir * 1.9 * k + Vector3(0, -0.3 * k, 0)
	jolt_b[1] += Vector3(dir.x, dir.y + 0.4, dir.z) * 5.0 * k # a lâmina vibra
	jolt_c[1] += Vector3(dir.z * 1.3 - dir.y * 1.0, dir.x * -1.6, dir.x * 1.0) * k * (3.0 if body else 1.0)


## Encosta uma lâmina na outra: v é o quanto falta, em coordenadas do mundo.
func touch(v: Vector3) -> void:
	meet = (global_transform.basis.inverse() * v).limit_length(0.16)


func _cloth(delta: float, live: bool) -> void:
	var l: Vector3 = lean[0] if live else Vector3.ZERO
	var twist: float = pose_v.get("ch", Vector3.ZERO).y if live else 0.0
	var wind := Vector3(sin(time * 1.1) * 0.02, 0, -0.025 - 0.02 * sin(time * 1.7 + 1.0)) if live else Vector3.ZERO
	var want := Vector3(-l.x * 0.10 - twist * 0.030, 0, -l.z * 0.13) + wind
	want.z = minf(want.z, 0.04) # recuando, o pano encosta na perna em vez de atravessar
	_spring(drape, want.limit_length(0.34), 7.0, 0.34, minf(delta, 0.05))
	for m in swaying:
		m[0].set_shader_parameter("sway", drape[0] * m[1])
	var lm := 0.0 if live else clampf(1.5 - pos.Chest.y * 1.3, 0.0, 1.0)
	if lm != limp:
		limp = lm
		for m: ShaderMaterial in skins:
			m.set_shader_parameter("limp", limp)
	if sheath and (not live or sheath.transform != sheath_xf):
		# a bainha também encosta no chão em vez de furar
		var xf := sheath_xf
		if not live:
			var a: Vector3 = pos.Hips + bones.Hips * xf.origin
			var d: Vector3 = bones.Hips * (xf.basis * Vector3.DOWN)
			var sl: float = sheath.get_meta("len")
			var ey := maxf(lerpf(d.y, minf(d.y, 0.0), limp), (0.03 - a.y) / sl)
			ey = clampf(ey, -0.98, 0.98)
			var flat := Vector3(d.x, 0, d.z)
			flat = flat.normalized() if flat.length() > 0.2 else (flat + Vector3(0.25, 0, -0.3)).normalized()
			var e := flat * sqrt(1.0 - ey * ey) + Vector3(0, ey, 0)
			xf.basis = bones.Hips.transposed() * Basis(Quaternion(d.normalized(), e)) * bones.Hips * xf.basis
			if a.y < 0.03:
				xf.origin += bones.Hips.transposed() * Vector3(0, 0.03 - a.y, 0)
		sheath.transform = xf


func _feet(o: Sim.Fighter, p: Dictionary, fstep: float, delta: float, live: bool) -> void:
	var inv := global_transform.affine_inverse()
	var home := [p.fl * k_size, p.fr * k_size]
	var go: Vector3 = lean[0] if live else Vector3.ZERO
	go.y = 0.0
	var pace := go.length()
	var strolling: bool = live and (o.state == Sim.St.IDLE or o.state == Sim.St.BLOCK) and not calm
	walk = move_toward(walk, smoothstep(0.22, 0.75, pace) if strolling else 0.0, delta * 7.0)
	var ahead := go / maxf(pace, 0.001)
	if walk > 0.0:
		# andando, a base fecha, o pé de trás aponta para onde vai e o quadril acompanha
		var along := absf(ahead.z)
		for i in 2:
			home[i].z *= lerpf(1.0, lerpf(0.95, 0.50, along), walk)
			home[i].x *= lerpf(1.0, lerpf(1.15, 0.80, along), walk)
		p.yl = lerpf(p.yl, p.yl * lerpf(0.75, 0.40, along) - ahead.x * 0.0, walk)
		p.yr = lerpf(p.yr, p.yr * 0.6, walk)
		p.hr.y = lerpf(p.hr.y, p.hr.y * 0.6, walk * along)
		p.hip.y += 0.022 * walk
	var front := 0 if p.fl.z > p.fr.z else 1
	home[front].z += fstep
	if not feet_ready:
		for i in 2:
			foot[i] = global_transform * home[i]
			foot_t[i] = 1.0
		feet_ready = true
	stepped = 0
	if not live:
		heel = [0.0, 0.0]
		foot_tilt = [0.0, 0.0]
		if o.t <= 1:
			for i in 2:
				dead_feet[i] = inv * foot[i]
		var q := ease_io(float(o.t) / 12.0)
		for i in 2:
			var a: Vector3 = home[i]
			foot_lift[i] = a.y + sin(PI * q) * 0.03
			a.y = 0.0
			foot[i] = global_transform * (dead_feet[i] * Vector3(1, 0, 1)).lerp(a, q)
			foot_t[i] = 1.0
		return
	# velocidade medida do corpo: vale também para a investida e a esquiva
	var root_v: Vector3 = global_transform.basis * (lean[0] as Vector3)
	root_v.y = 0.0
	var quick := o.state == Sim.St.DODGE or o.state == Sim.St.ATTACK
	# passada: o tamanho cresce com a velocidade e o tempo sai da distância, então o pé nunca patina
	var stride := (0.62 + 0.30 * clampf(pace, 0.0, 2.6)) * k_size * lerpf(0.72, 1.0, absf(ahead.z)) * (0.8 if o.leg_wound else 1.0)
	var lap := clampf(stride / maxf(pace, 0.05), 0.34, 1.0)
	var walking := walk > (0.25 if pivot == 0.0 else 0.22) and strolling
	if walking:
		gait = fposmod(gait + delta / lap, 1.0)
	for i in 2:
		var want: Vector3 = global_transform * home[i] + root_v * (minf(lap * 0.27, 0.20) if walking else 0.10)
		want.y = global_position.y
		if foot_t[i] < 1.0:
			var span: float = 0.12 if quick else (lap * 0.44 if walking else lerpf(0.24, 0.17, clampf(pace / 1.2, 0.0, 1.0)))
			span *= lerpf(1.0, 0.35, reach[1 - i]) # o outro pé já está no limite: este pousa logo
			foot_len[i] = lerpf(foot_len[i], span, 1.0 - exp(-14.0 * delta))
			foot_t[i] = minf(1.0, foot_t[i] + delta / foot_len[i])
			var q := ease_io(foot_t[i])
			foot[i] = foot_from[i].lerp(want, q)
			foot_amp[i] = lerpf(foot_amp[i], 0.05 if quick else lerpf(0.045, 0.085, walk), 1.0 - exp(-14.0 * delta))
			foot_lift[i] = pow(sin(PI * pow(foot_t[i], 0.85)), 1.2) * foot_amp[i]
			if foot_t[i] >= 1.0:
				stepped = 1 + i
		else:
			foot_lift[i] = 0.0
			var err: float = foot[i].distance_to(want)
			if walking:
				# cada pé sai na sua metade da volta; na partida, sai já o que ficou para trás
				var mine := fposmod(gait + 0.5 * i, 1.0)
				var late: float = (inv * foot[i] - home[i]).dot(-ahead)
				var first: bool = foot_t[1 - i] >= 1.0 and late > stride * (0.30 if pivot == 0.0 else 0.17) and late >= (inv * foot[1 - i] - home[1 - i]).dot(-ahead)
				if foot_t[1 - i] >= 0.80 and ((mine < 0.42 and late > stride * 0.10) or first):
					if first:
						gait = fposmod(0.5 * i, 1.0)
					foot_from[i] = foot[i]
					foot_t[i] = 0.0
					foot_len[i] = lap * 0.44
			elif err > (0.10 if quick else 0.13) and (foot_t[1 - i] >= 1.0 or err > 0.40 or (quick and foot_t[1 - i] > 0.55)):
				var other: float = foot[1 - i].distance_to(global_transform * home[1 - i] + root_v * 0.10)
				if err >= other or foot_t[1 - i] < 1.0:
					foot_from[i] = foot[i]
					foot_t[i] = 0.0
					foot_len[i] = 0.12 if quick else 0.20
	# calcanhar sobe no fim do apoio, a ponta empurra e o pé pousa de calcanhar
	for i in 2:
		var tilt := 0.0
		var up := 0.0
		if foot_t[i] < 1.0:
			tilt = lerpf(0.55, -0.30, smoothstep(0.15, 0.85, foot_t[i])) * smoothstep(1.0, 0.85, foot_t[i]) * lerpf(0.45, 1.0, walk) * lerpf(0.3, 1.0, absf(ahead.z)) * (1.0 if ahead.z > -0.2 else -0.5)
		else:
			var behind: float = (inv * foot[i]).dot(-ahead) if ahead.z > 0.0 else 0.0
			up = smoothstep(0.10, 0.38, behind) * walk
			tilt = up * 0.5
		foot_tilt[i] = lerpf(foot_tilt[i], tilt, 1.0 - exp(-24.0 * delta))
		heel[i] = lerpf(heel[i], up * 0.055, 1.0 - exp(-24.0 * delta))
	# nunca deixa o pé para trás demais
	# nem estica a perna além do que o quadril alcança: aí o pé arrasta em vez de o corpo sentar
	var leg: float = (rest.LoLegL - rest.UpLegL).length() + (rest.FootL - rest.LoLegL).length()
	var hb := _euler(p.hr)
	for i in 2:
		var j: Vector3 = hb * (rest[["UpLegL", "UpLegR"][i]] - rest.Hips)
		j = Vector3(j.x + p.hip.x, 0, j.z + p.hip.z)
		var up: float = rest.UpLegL.y + (p.hip.y - 0.07) * k_size - rest.FootL.y
		var far := sqrt(maxf(0.04, leg * leg * 0.96 - up * up))
		var l: Vector3 = inv * foot[i]
		var off: Vector3 = l - j
		off.y = 0
		if pivot > 0.0: # antes de arrastar, o calcanhar sobe: o tornozelo ganha altura e a perna alcança mais
			var over := sqrt(maxf(0.04, leg * leg * 0.96 - pow(up - pivot, 2))) - far
			var ask := smoothstep(-0.06, over, off.length() - far) if foot_t[i] >= 1.0 else 0.0
			reach[i] = lerpf(reach[i], ask, 1.0 - exp(-22.0 * delta))
			foot_tilt[i] = maxf(foot_tilt[i], 0.62 * reach[i])
			far += over
		if off.length() > far:
			foot[i] = global_transform * (j + off.limit_length(far))


static func _frame(d: Vector3, n: Vector3) -> Basis:
	var y := d.normalized()
	var z := (n - y * n.dot(y))
	z = z.normalized() if z.length() > 0.0001 else y.cross(Vector3(0.3, 0.1, 0.9)).normalized()
	return Basis(y.cross(z), y, z)


func _child(n: String) -> Vector3:
	var pr: String = PARENTS[n]
	return pos[pr] + bones[pr] * (rest[n] - rest[pr])


## Dois ossos até o alvo. Devolve as direções dos dois segmentos.
static func _ik(a: Vector3, t: Vector3, l1: float, l2: float, pole: Vector3) -> Array:
	var d := t - a
	var len := clampf(d.length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.998)
	var u := d.normalized()
	var c := clampf((l1 * l1 + len * len - l2 * l2) / (2.0 * l1 * len), -1.0, 1.0)
	var pn := pole - u * pole.dot(u)
	pn = pn.normalized() if pn.length() > 0.001 else Vector3.UP
	var mid := a + (u * c + pn * sqrt(1.0 - c * c)) * l1
	return [(mid - a).normalized(), (a + u * len - mid).normalized(), mid]


func _limb(up: String, lo: String, end: String, target: Vector3, pole: Vector3) -> void:
	pos[up] = _child(up)
	var r1: Vector3 = rest[lo] - rest[up]
	var r2: Vector3 = rest[end] - rest[lo]
	var s := _ik(pos[up], target, r1.length(), r2.length(), pole)
	var rn := r1.cross(r2).normalized()
	var n: Vector3 = s[0].cross(s[1])
	n = n.normalized() if n.length() > 0.02 else s[0].cross(-pole).normalized()
	bones[up] = _frame(s[0], n) * _frame(r1, rn).transposed()
	bones[lo] = _frame(s[1], n) * _frame(r2, rn).transposed()
	pos[lo] = _child(lo)
	pos[end] = _child(end)


func _euler(v: Vector3) -> Basis:
	return Basis(Vector3.UP, v.y) * Basis(Vector3.RIGHT, v.x) * Basis(Vector3.BACK, v.z)


func _solve(p: Dictionary, live: bool, delta: float) -> void:
	var inv := global_transform.affine_inverse()
	var hipb := _euler(p.hr)
	bones.Hips = hipb
	var hp: Vector3 = rest.Hips + p.hip * k_size
	hp.x = p.hip.x
	hp.z = p.hip.z
	var ft := []
	var fb := []
	for i in 2:
		var pl := _plant(i, inv, p, live)
		ft.append(pl[0])
		fb.append(pl[1])
	hp.y += _pelvis(delta)
	# abaixa o quadril se a perna não alcança
	var leg: float = (rest.LoLegL - rest.UpLegL).length() + (rest.FootL - rest.LoLegL).length()
	var need := 0.0
	if live:
		for i in 2:
			var jn: String = ["UpLegL", "UpLegR"][i]
			var j: Vector3 = hp + hipb * (rest[jn] - rest.Hips)
			var hz := Vector2(j.x - ft[i].x, j.z - ft[i].z).length()
			var maxy: float = ft[i].y + sqrt(maxf(0.05, pow(leg * 0.985, 2) - hz * hz))
			need = maxf(need, j.y - maxy)
	# desce e sobe com amortecimento, nunca de um quadro para o outro
	sink = minf(need, 0.12) if fresh else lerpf(sink, minf(need, 0.12), 1.0 - exp(-(20.0 if need > sink else 9.0) * delta))
	hp.y = hp.y - sink
	fresh = false
	if live:
		hp.y = maxf(hp.y, 0.56 * k_size) # ferido e agachado, o joelho segura o corpo
	pos.Hips = hp
	var chb := _euler(p.ch)
	bones.Spine = Basis(hipb.get_rotation_quaternion().slerp(chb.get_rotation_quaternion(), 0.5))
	pos.Spine = _child("Spine")
	bones.Chest = chb
	pos.Chest = _child("Chest")
	var lookb := _euler(Vector3(0.06 + p.ch.x * 0.25, p.ch.y * 0.15, 0)) if live else chb * _euler(p.get("head", Vector3.ZERO))
	bones.Neck = Basis(chb.get_rotation_quaternion().slerp(lookb.get_rotation_quaternion(), 0.45))
	pos.Neck = _child("Neck")
	bones.Head = lookb
	pos.Head = _child("Head")
	for i in 2:
		var s: String = ["L", "R"][i]
		var yaw := _foot_yaw(i, p)
		var fdir := Basis(Vector3.UP, yaw) * Vector3(0, 0, 1)
		var pole: Vector3 = (fdir + Vector3(0.10 if i == 0 else -0.10, 0.1, 0)) if live else (p.kl if i == 0 else p.kr)
		for q in 7: # caído, o joelho que entraria no chão rola para cima em vez de levantar o corpo todo
			_limb("UpLeg" + s, "LoLeg" + s, "Foot" + s, ft[i], pole.normalized().lerp(Vector3.UP, q / 6.0 * 0.9))
			var knee: Vector3 = pos["LoLeg" + s]
			if live or knee.y >= 0.055 * k_size + _floor(knee):
				break
		bones["Foot" + s] = fb[i]
		if not live:
			var flat: Quaternion = bones["Foot" + s].get_rotation_quaternion()
			bones["Foot" + s] = Basis(flat.slerp((bones["LoLeg" + s] * Basis(Vector3.RIGHT, 0.95)).get_rotation_quaternion(), p.toe))
	# braços
	var h: Vector3 = p.h * Vector3(1, k_size, k_size)
	var b: Vector3 = p.b.normalized()
	# as mãos nunca entram no tronco: se a pegada passa por dentro, sai pela frente ou pelo lado
	if live:
		h += _clear(h, 0.21)
		if p.two > 0.5:
			h += _clear(h + b * float(sword.get_meta("off_hand")), 0.20)
	var edge: Vector3 = p.e
	edge = (edge - b * edge.dot(b)).normalized()
	_arm("R", h, b, loose_r, edge)
	var off: Vector3 = p.o * Vector3(1, k_size, k_size)
	var two: float = p.two
	var second: Vector3 = h + b * float(sword.get_meta("off_hand"))
	if two > 0.99:
		_arm("L", second, b, 0.0, edge)
	else:
		if live:
			off += _clear(off, 0.19)
		_arm("L", off.lerp(second, two), Poses.dir_mix(chb * Vector3(-0.3, 0.75, 0.6), b, two), 1.0 - two, edge)
	# escreve no esqueleto
	skel.set_bone_pose_position(ids.Hips, pos.Hips)
	skel.set_bone_pose_rotation(ids.Hips, bones.Hips.get_rotation_quaternion())
	for n in PARENTS:
		skel.set_bone_pose_rotation(ids[n], (bones[PARENTS[n]].transposed() * bones[n]).get_rotation_quaternion())


## Onde o tornozelo fica e como o pé gira. Aqui o chão é reto; o lugar realista troca por contato com o terreno.
func _plant(i: int, inv: Transform3D, p: Dictionary, live: bool) -> Array:
	var l: Vector3 = inv * foot[i]
	l.y += rest.FootL.y + foot_lift[i] + heel[i]
	return [l, Basis(Vector3.UP, _foot_yaw(i, p) - (0.22 if i == 0 else -0.22)) * Basis(Vector3.RIGHT, foot_tilt[i] if live else foot_lift[i] * 6.0)]


func _foot_yaw(i: int, p: Dictionary) -> float:
	return p.yl if i == 0 else p.yr


## Quanto o quadril desce ou sobe com o chão.
func _pelvis(_delta: float) -> float:
	return 0.0


## Altura do chão debaixo de um ponto do corpo (no espaço do lutador).
func _floor(_l: Vector3) -> float:
	return 0.0


## Quanto afastar um ponto da coluna para ele ficar fora do corpo.
func _clear(g: Vector3, radius: float) -> Vector3:
	var a: Vector3 = pos.Hips
	var d: Vector3 = pos.Neck - a
	var k := clampf((g - a).dot(d) / d.length_squared(), 0.0, 1.0)
	var o := g - (a + d * k)
	var n: Vector3 = o + bones.Chest * Vector3(0, 0, 0.06) # na dúvida, para a frente
	n -= d * (n.dot(d) / d.length_squared())
	var l := (o - d * (o.dot(d) / d.length_squared())).length()
	return n.normalized() * maxf(0.0, radius * k_size - l) * smoothstep(1.35, 1.0, (g - a).dot(d) / d.length_squared())


## Para onde o cotovelo aponta.
func _pole(s: String, _g: Vector3) -> Vector3:
	var side := 1.0 if s == "L" else -1.0
	return bones.Chest * (Vector3(side * 0.25, -0.3, -1.0) if calm else Vector3(side * 0.50, -1.0, -0.22))


## g: centro da pegada | axis: direção do cabo | free: 1 = mão vazia, que só acompanha o antebraço
## edge: para onde aponta o fio; numa pegada real os dedos ficam do lado do fio e o pulso do lado das costas
func _arm(s: String, g: Vector3, axis: Vector3, free: float, edge := Vector3.ZERO) -> void:
	var side := 1.0 if s == "L" else -1.0
	var cl := "Clav" + s
	pos[cl] = _child(cl)
	bones[cl] = bones.Chest
	var sh: Vector3 = _child("UpArm" + s)
	var to: Vector3 = bones.Chest.transposed() * (g - sh)
	var lift := clampf(to.y * 0.7, -0.05, 0.42)
	var fwd := clampf(to.z * 0.35 - 0.05, -0.15, 0.30)
	bones[cl] = bones.Chest * Basis(Vector3.BACK, lift * side) * Basis(Vector3.UP, -fwd * side)
	var up := "UpArm" + s
	var lo := "LoArm" + s
	var hd := "Hand" + s
	var gr: Dictionary = grip[s]
	var rel: Vector3 = gr.pos - rest[hd]
	pos[up] = _child(up)
	var pole: Vector3 = _pole(s, g)
	if not dead.is_empty(): # deitado, o cotovelo fica de lado e para cima, nunca dentro do chão
		pole = pole.lerp(bones.Chest * Vector3(side, 0, 0) * Vector3(1, 0, 1) + Vector3(0, 0.12, 0), clampf(1.6 - pos.Chest.y * 1.6, 0.0, 1.0))
		if s == "L" and dead.has("el"): # deitado de lado, o braço de cima cai para a frente
			pole = pole.lerp(dead.el, clampf(1.8 - pos.Chest.y * 2.6, 0.0, 1.0))
	if s == "R" or free > 0.0: # a mão nunca fica colada no ombro com o braço todo dobrado
		var away: Vector3 = g - pos[up]
		var least := 0.36 * k_size if s == "R" else 0.40 * k_size * free
		if away.length() < least:
			g = pos[up] + (away + bones.Chest * Vector3(side * 0.12, -0.24, 0.15) * (1.0 - away.length() / least)).normalized() * least
	# conta exata: antebraço e mão formam um triângulo do cotovelo ao cabo, então a mão nunca sai da
	# espada; o punho dobra só o necessário para a palma cruzar o cabo, até o limite humano
	var r1: Vector3 = rest[lo] - rest[up]
	var r2: Vector3 = rest[hd] - rest[lo]
	var l2 := r2.length()
	var r := rel.length()
	var skew: float = rel.angle_to(gr.axis) # o cabo cruza a palma na diagonal
	var beta := 0.2
	var most := WRIST / (1.0 + r / l2)
	var ideal := edge # rumo do pulso para os dedos
	pole = (pole.normalized() - edge * 0.55 * (1.0 - free)).normalized()
	var elbow := Vector3.ZERO
	var u := Vector3.FORWARD
	var side_ := Vector3.UP
	for it in 4:
		var reach := r * cos(beta) + sqrt(l2 * l2 - pow(r * sin(beta), 2.0))
		var k: Array = _ik(pos[up], g, r1.length(), reach, pole)
		elbow = k[2]
		u = k[1]
		if it == 0 and dead.is_empty(): # antebraço dentro do tronco: abre o cotovelo
			pole += _clear((elbow + g) * 0.5, 0.17) * 6.0
		# a mão da guarda obedece ao fio; a do pomo gira solta no cabo. Os dois lados cedem um pouco ao antebraço
		var flat: Vector3 = u - axis * u.dot(axis)
		var fing: Vector3 = (edge * (0.9 if s == "R" else 0.22) + flat * (0.8 if s == "R" else 1.0)).normalized()
		var need := axis * cos(skew) + fing * sin(skew)
		var give := clampf(u.angle_to(need) - most, 0.0, SLIDE) # o cabo desliza na palma antes de o punho estourar
		ideal = (axis * cos(skew - give) + fing * sin(skew - give)).normalized()
		var want: float = u.angle_to(ideal)
		beta = minf(want, most) * (1.0 - free)
		if it == 3:
			g = elbow + u * reach
			side_ = ideal - u * u.dot(ideal)
			var last: Vector3 = bones.Chest * (hand_z.get(s, Vector3(0, 0.6, 0.4)) as Vector3)
			side_ += (last - u * last.dot(u)) * 0.12 * (1.0 - side_.length()) # direção indefinida: vale a do quadro anterior
			side_ = side_.normalized() if side_.length() > 0.001 else u.cross(Vector3.RIGHT).normalized()
			hand_z[s] = bones.Chest.transposed() * side_
			misfit[s] = (want - beta) * (1.0 - free)
	var hdir: Vector3 = u * cos(beta) + side_ * sin(beta)
	var wrist: Vector3 = g - hdir * r
	var ay: Vector3 = axis - hdir * axis.dot(hdir)
	bones[hd] = _frame(hdir, ay) * _frame(rel, gr.axis).transposed()
	var d1: Vector3 = (elbow - pos[up]).normalized()
	var fore: Vector3 = (wrist - elbow).normalized()
	var nn: Vector3 = d1.cross(fore)
	nn = nn.normalized() if nn.length() > 0.02 else d1.cross(-pole).normalized()
	var rn := r1.cross(r2).normalized()
	bones[up] = _frame(d1, nn) * _frame(r1, rn).transposed()
	bones[lo] = _frame(fore, nn) * _frame(r2, rn).transposed()
	pos[lo] = _child(lo)
	pos[hd] = _child(hd)
	# divide a torção entre antebraço e mão
	var q: Quaternion = (bones[hd] * bones[lo].transposed()).get_rotation_quaternion()
	var pr := Vector3(q.x, q.y, q.z).dot(fore)
	var tw := 2.0 * atan2(pr, q.w)
	tw = wrapf(tw, -PI, PI)
	bones["LoTw" + s] = Basis(fore, clampf(tw, -2.2, 2.2) * 0.62) * bones[lo]
	pos["LoTw" + s] = _child("LoTw" + s)
	# no braço, metade do giro fica no ombro: sem isso a manga se espreme como um papel de bala
	var sw: Basis = bones[cl] * Basis(Quaternion(r1.normalized(), (bones[cl].transposed() * (pos[lo] - pos[up])).normalized()))
	bones["UpTw" + s] = Basis(sw.get_rotation_quaternion().slerp(bones[up].get_rotation_quaternion(), 0.5))
	pos["UpTw" + s] = pos[up]
	if s == "R":
		pos["hold"] = pos[hd] + bones[hd] * rel


func _sword_xf(p: Dictionary) -> Transform3D:
	var y: Vector3 = p.b.normalized()
	var x: Vector3 = p.e - y * p.e.dot(y)
	x = x.normalized() if x.length() > 0.01 else y.cross(Vector3(0.2, 0.1, 1)).normalized()
	return Transform3D(Basis(x, y, x.cross(y)), pos.hold)


## Nada atravessa o chão: se algum osso passou, o corpo inteiro sobe o que falta.
const FLESH := {"Hips": 0.115, "Spine": 0.11, "Chest": 0.12, "Neck": 0.08, "Head": 0.10, "LoArmL": 0.045, "LoArmR": 0.045, "UpArmL": 0.07, "UpArmR": 0.07}

func _ground(p: Dictionary, delta: float) -> void:
	for it in 2:
		var up := 0.0
		for n in FLESH:
			up = maxf(up, FLESH[n] * k_size - pos[n].y + _floor(pos[n]))
		var skull: Vector3 = pos.Head + bones.Head * Vector3(0, 0.13, 0.02)
		up = maxf(up, 0.10 - skull.y + _floor(skull))
		if up < 0.002:
			return
		p.hip.y += up / k_size
		_solve(p, false, 0.0)


func _place_sword(o: Sim.Fighter, p: Dictionary, t: float, delta: float) -> void:
	if o.state == Sim.St.DEAD and t > float(Poses.DEATH[o.death if Poses.DEATH.has(o.death) else "side"].drop):
		if sword_drop < 0.0:
			sword_drop = 0.0
			drop_from = sword.transform
		sword_drop += delta
		# cai deitando: a lâmina guarda o rumo que tinha, bate, quica pouco e assenta
		var fl := _floor(drop_from.origin)
		var h := maxf(0.02, drop_from.origin.y - 0.03 - fl)
		var fall := sqrt(h / 4.9)
		var q := clampf(sword_drop / fall, 0.0, 1.0)
		var y := drop_from.basis.y
		y = Vector3(y.x, 0, y.z)
		y = y.normalized() if y.length() > 0.15 else Vector3(-0.5, 0, 0.86)
		var land := Transform3D(Basis(y.cross(Vector3.UP), y, Vector3.UP).orthonormalized(), drop_from.origin + Vector3(-0.05, 0, 0.08))
		var xf := drop_from.interpolate_with(land, minf(1.0, q * 1.02))
		xf.origin.y = lerpf(drop_from.origin.y, 0.03 + fl, q * q)
		var tip: float = sword.get_meta("tip")
		if xf.origin.y + xf.basis.y.y * tip < 0.02 + fl: # a ponta chega primeiro e escora
			xf.origin.y = 0.02 + fl - xf.basis.y.y * tip
		if q >= 1.0:
			var s := sword_drop - fall
			var b := exp(-9.0 * s) * absf(sin(s * 17.0))
			xf.origin.y += 0.045 * b
			xf.basis = Basis(land.basis.x, 0.10 * b) * xf.basis
		sword.transform = xf
	else:
		sword_drop = -1.0
		sword.transform = _sword_xf(p)
	tip_world = sword.global_transform * Vector3(0, sword.get_meta("tip"), 0)
	base_world = sword.global_transform * Vector3(0, sword.get_meta("base"), 0)


## O chapéu solta quando a cabeça desce, rola de lado e para no chão.
func _place_hat(o: Sim.Fighter, t: float, delta: float) -> void:
	var off := o.state == Sim.St.DEAD and t > float(Poses.DEATH[o.death if Poses.DEATH.has(o.death) else "side"].drop) + 26.0
	hat.visible = not off
	hat_free.visible = off
	if not off:
		hat_t = -1.0
		return
	if hat_t < 0.0:
		hat_t = 0.0
		hat_from = Transform3D(bones.Head, pos.Head)
	hat_t += delta
	var fall := sqrt(maxf(0.05, hat_from.origin.y) / 4.9)
	var q := clampf(hat_t / fall, 0.0, 1.0)
	var rock := exp(-4.0 * maxf(0.0, hat_t - fall)) * sin(maxf(0.0, hat_t - fall) * 15.0) * 0.16
	var brim: float = 0.075 * k_size # da junta da cabeça até a aba
	var back := -1.0 if o.death == "thrust" else 1.0
	var land := Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.RIGHT, 0.05 + rock), Vector3(hat_from.origin.x + 0.34, -brim + 0.03, hat_from.origin.z + 0.40 * back))
	var xf := hat_from.interpolate_with(land, q)
	xf.origin.y = lerpf(hat_from.origin.y, land.origin.y, q * q) + 0.05 * absf(rock)
	hat_free.transform = xf * Transform3D(Basis(), -rest.Head)


func hips_world() -> Vector3:
	var q: Vector3 = global_transform * pos.Hips
	return Vector3(q.x, 0.0, q.z)


# ---------------------------------------------------------------- ferimento

## Abre um corte no corpo, onde o golpe pegou. O pano encharca aos poucos e fica assim até o fim do assalto.
func add_wound(limb: String, attack: String, o: Sim.Fighter, fatal := false) -> void:
	var s := _side(o)
	var x := -1.0 if s == "R" else 1.0
	var c := {}
	if limb == "arm":
		var a: Vector3 = rest["UpArm" + s].lerp(rest["LoArm" + s], 0.52)
		c = {"p": a + Vector3(x * 0.035, 0.02, 0.03), "d": Vector3(x * 0.25, -0.75, 0.6), "l": 0.075, "r": 0.03, "to": 0.135, "bone": "UpArm" + s}
	elif limb == "leg":
		var a: Vector3 = rest["UpLeg" + s].lerp(rest["LoLeg" + s], 0.62)
		c = {"p": a + Vector3(x * 0.045, 0, 0.055), "d": Vector3(x * 0.6, 0.35, -0.7), "l": 0.085, "r": 0.03, "to": 0.175, "bone": "UpLeg" + s}
	else:
		var y: float = lerpf(rest.Spine.y, rest.Neck.y, 0.36)
		match attack:
			"over":
				c = {"p": Vector3(x * 0.04, y + 0.12, 0.135), "d": Vector3(-x * 0.62, -0.78, 0.0), "l": 0.20, "r": 0.05, "to": 0.24, "bone": "Chest"}
			"thrust":
				c = {"p": Vector3(x * 0.03, y - 0.05, 0.125), "d": Vector3(0.2, 1, 0), "l": 0.032, "r": 0.03, "to": 0.22, "bone": "Chest"}
			"low":
				c = {"p": rest["UpLeg" + s].lerp(rest["LoLeg" + s], 0.55) + Vector3(x * 0.03, 0, 0.07), "d": Vector3(x * 0.9, 0.2, -0.3), "l": 0.11, "r": 0.05, "to": 0.24, "bone": "UpLeg" + s}
			_:
				c = {"p": Vector3(x * 0.07, y - 0.04, 0.115), "d": Vector3(x * 0.9, 0.12, -0.45), "l": 0.17, "r": 0.05, "to": 0.23, "bone": "Chest"}
	if fatal:
		c.r += 0.02
	cuts.append(c)
	if cuts.size() > 6:
		cuts.pop_front()
	_paint_cuts()


## Raspao: um risco raso e curto, que nao encharca.
func scratch(attack: String, o: Sim.Fighter) -> void:
	add_wound("leg" if attack == "low" else ("arm" if attack == "over" else "body"), attack, o)
	var c: Dictionary = cuts[-1]
	c.r = 0.012
	c.to = 0.035
	c.l *= 0.62
	_paint_cuts()


func hold_hit(_k: float) -> void:
	pass


func _paint_cuts() -> void:
	var a := []
	var b := []
	for i in 6:
		if i < cuts.size():
			var c: Dictionary = cuts[i]
			var d: Vector3 = c.d.normalized()
			a.append(Vector4(c.p.x, c.p.y, c.p.z, c.r))
			b.append(Vector4(d.x, d.y, d.z, c.l))
		else:
			a.append(Vector4.ZERO)
			b.append(Vector4(1, 0, 0, 1))
	for m: ShaderMaterial in skins:
		m.set_shader_parameter("cut_p", a)
		m.set_shader_parameter("cut_d", b)
		m.set_shader_parameter("cuts", cuts.size())


func _soak(delta: float) -> void:
	var grow := false
	for c in cuts:
		if c.to - c.r > 0.0005:
			c.r = lerpf(c.r, c.to, 1.0 - exp(-0.8 * delta))
			grow = true
	if grow:
		_paint_cuts()


## O ferro que cortou volta sujo, e quem cortou leva respingo.
func bloody(k: float) -> void:
	gore = clampf(gore + k, 0.0, 1.0)
	steel.set_shader_parameter("blood", gore)
	for m: ShaderMaterial in skins:
		m.set_shader_parameter("splash", gore * 0.45)
		m.set_shader_parameter("blood", gore * 0.40)


func wound_world() -> Vector3:
	if cuts.is_empty():
		return global_position
	var c: Dictionary = cuts[-1]
	return global_transform * (pos[c.bone] + bones[c.bone] * (c.p - rest[c.bone]))


func clear_wounds() -> void:
	cuts.clear()
	_paint_cuts()


## Entrega ao material os ossos como cápsulas: o braço escurece o peito, a cabeça o ombro, uma perna a outra.
func _self_shade() -> void:
	var g := global_transform
	var a := PackedVector4Array()
	var b := PackedVector4Array()
	var add := func(p: Vector3, q: Vector3, r0: float, r1: float) -> void:
		p = g * p
		q = g * q
		a.append(Vector4(p.x, p.y, p.z, r0 * k_size))
		b.append(Vector4(q.x, q.y, q.z, r1 * k_size))
	add.call(pos.Hips, pos.Chest, 0.135, 0.150)
	add.call(pos.Chest, pos.Neck, 0.150, 0.075)
	add.call(pos.Head + bones.Head * Vector3(0, 0.05, 0.02), pos.Head + bones.Head * Vector3(0, 0.13, 0.01), 0.085, 0.095)
	for s in ["L", "R"]:
		add.call(pos["UpArm" + s], pos["LoArm" + s], 0.052, 0.044)
		add.call(pos["LoArm" + s], pos["Hand" + s] + bones["Hand" + s] * (grip[s].pos - rest["Hand" + s]), 0.044, 0.046)
		add.call(pos["UpLeg" + s], pos["LoLeg" + s], 0.085, 0.060)
		add.call(pos["LoLeg" + s], pos["Foot" + s], 0.058, 0.045)
	for m: ShaderMaterial in lit:
		m.set_shader_parameter("cap_a", a)
		m.set_shader_parameter("cap_b", b)
		m.set_shader_parameter("caps", a.size())


## Ossos que fazem sombra: começo, fim e grossura em cada ponta.
func shadow_bones() -> Array:
	var g := global_transform
	var o := []
	for s in ["L", "R"]:
		o.append([g * pos["LoLeg" + s], g * pos["Foot" + s], 0.07, 0.085])
		o.append([g * pos["UpLeg" + s], g * pos["LoLeg" + s], 0.11, 0.07])
	o.append([g * pos.Hips, g * pos.Neck, 0.17, 0.15])
	o.append([g * pos.Neck, g * (pos.Head + bones.Head * Vector3(0, 0.12, 0)), 0.09, 0.11])
	o.append([g * pos.UpArmR, g * pos.HandR, 0.06, 0.05])
	o.append([base_world, tip_world, 0.022, 0.012])
	return o

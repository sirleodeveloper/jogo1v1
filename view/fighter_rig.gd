extends Node3D
## Personagem na tela: roupa, espada e animação calculada a partir do estado do duelo.

const Arsenal = preload("res://sim/arsenal.gd")
const Sim = preload("res://sim/duel_sim.gd")
const Poses = preload("res://view/poses.gd")
const Mats = preload("res://view/mats.gd")
const SwordMesh = preload("res://view/sword_mesh.gd")

const PARENTS := {"Spine": "Hips", "Chest": "Spine", "Neck": "Chest", "Head": "Neck",
	"ClavL": "Chest", "UpArmL": "ClavL", "LoArmL": "UpArmL", "HandL": "LoArmL", "UpLegL": "Hips", "LoLegL": "UpLegL", "FootL": "LoLegL",
	"ClavR": "Chest", "UpArmR": "ClavR", "LoArmR": "UpArmR", "HandR": "LoArmR", "UpLegR": "Hips", "LoLegR": "UpLegR", "FootR": "LoLegR"}

static var _meta := {}

var build := {}
var sword: Node3D
var skel: Skeleton3D
var pose := {}
var snap := {}
var blend_t := 1.0
var blend_dur := 1.0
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
var bones := {} ## bases globais do quadro
var pos := {}
var sword_drop := -1.0
var drop_from := Transform3D.IDENTITY
var kick := 0.0
var speed := 0.0
var wounds: Array[Node3D] = []
var calm := false ## menus: pose relaxada
var tip_world := Vector3.ZERO
var base_world := Vector3.ZERO
var stepped := 0


func setup(b: Dictionary) -> void:
	build = b
	for c in get_children():
		c.queue_free()
	wounds.clear()
	var look: Dictionary = b.look
	if _meta.is_empty():
		_meta = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/characters.json"))
	var m: Dictionary = _meta[look.sex]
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
	sword = SwordMesh.build(b.sword)
	add_child(sword)
	feet_ready = false
	key = ""
	sword_drop = -1.0


func _dress(body: Node3D, look: Dictionary) -> void:
	var skin := Color(Arsenal.SKIN_TONES[look.skin])
	var hair := Color(Arsenal.HAIR_COLORS[look.hair_color])
	var top := Color(Arsenal.CLOTH_COLORS[look.top_color])
	var inner := Color(Arsenal.CLOTH_COLORS[look.inner_color])
	var bot := Color(Arsenal.CLOTH_COLORS[look.bottom_color])
	var shoe := Color(Arsenal.CLOTH_COLORS[look.shoes_color])
	var ext := Color(Arsenal.CLOTH_COLORS[look.extra_color])
	var show := {"skin_head": 1, "skin_hands": 1, "eyes": 1, "lashes": 1}
	var bare: bool = look.top == "shirt" or look.top == "vest"
	if bare:
		show["skin_arms"] = 1
	show["hair_" + look.hair] = 1
	var cloth := {}
	match look.top:
		"jacket":
			cloth["top_long"] = {"color_a": top, "color_b": top.darkened(0.12), "color_c": top.darkened(0.45), "color_in": inner, "open_front": 0.7}
			cloth["collar"] = {"color_a": top.darkened(0.25)}
		"hoodie":
			cloth["top_long"] = {"color_a": top, "color_b": top, "color_c": top.darkened(0.28)}
			cloth["hood"] = {"color_a": top.darkened(0.10)}
		"shirt":
			cloth["top_short"] = {"color_a": top, "color_b": inner, "color_c": inner}
		"vest":
			cloth["top_vest"] = {"color_a": top, "color_b": top, "color_c": top.darkened(0.4), "color_in": inner, "open_front": 0.35}
		"coat":
			cloth["top_long"] = {"color_a": top, "color_b": top, "color_c": top.darkened(0.4), "color_in": inner, "open_front": 0.45}
			cloth["coat"] = {"color_a": top, "color_b": top, "color_c": top.darkened(0.4)}
			cloth["collar"] = {"color_a": top.darkened(0.2)}
		"flannel":
			cloth["top_long"] = {"color_a": top, "color_b": top, "color_c": top.darkened(0.55), "color_in": inner, "open_front": 0.55, "pattern": 1.0}
			cloth["collar"] = {"color_a": top.darkened(0.3)}
	match look.bottom:
		"pants":
			cloth["pants"] = {"color_a": bot, "color_c": bot.darkened(0.25)}
		"slim":
			cloth["pants_slim"] = {"color_a": bot, "color_c": bot.darkened(0.15)}
		"hakama":
			cloth["hakama"] = {"color_a": bot, "color_c": bot.darkened(0.3)}
			cloth["pants_slim"] = {"color_a": bot.darkened(0.4), "color_c": bot.darkened(0.4)}
	cloth[look.shoes] = {"color_a": shoe, "color_c": Color("d9cfba") if look.shoes == "shoes" else shoe.darkened(0.5)}
	match look.extra:
		"scarf":
			cloth["scarf"] = {"color_a": ext}
			cloth.erase("hood")
			cloth.erase("collar")
		"headband":
			cloth["headband"] = {"color_a": ext}
		"belt":
			cloth["belt"] = {"color_a": ext}
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		var n := String(mi.name)
		mi.extra_cull_margin = 1.0
		if cloth.has(n):
			var d: Dictionary = cloth[n]
			if not d.has("color_b"):
				d["color_b"] = d.color_a
			if not d.has("color_c"):
				d["color_c"] = d.color_a
			mi.material_override = Mats.make("cloth", d)
		elif show.has(n):
			if n.begins_with("skin"):
				mi.material_override = Mats.make("skin", {"color_a": skin, "lip_color": Color(0.80, 0.42, 0.38), "brow_color": hair.darkened(0.25), "is_face": 1.0 if n == "skin_head" else 0.0,
					"glove": 1.0 if look.extra == "gloves" and n == "skin_hands" else 0.0, "glove_color": ext, "face": load("res://assets/characters/face_%s.png" % look.sex)})
			elif n == "eyes":
				mi.material_override = Mats.make("eye")
			elif n == "lashes":
				mi.material_override = Mats.make("hair", {"color_a": Color("150d0d")})
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			else:
				mi.material_override = Mats.make("hair", {"color_a": hair})
		else:
			mi.queue_free()
		if mi.material_override is ShaderMaterial:
			mi.material_override.set_shader_parameter("fill", 2.2)
			mi.material_override.set_shader_parameter("gain", 1.35)
			mi.material_override.set_shader_parameter("rim_amount", 0.6)


# ---------------------------------------------------------------- animação

func _stance() -> Dictionary:
	return Poses.REST if calm else Poses.STANCE[build.style]


static func ease_out(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return 1.0 - pow(1.0 - t, 3.0)


static func ease_io(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


## Chama uma vez por quadro. frac: fração do próximo passo da lógica (0..1).
func animate(o: Sim.Fighter, intro: float, delta: float, frac := 0.0) -> void:
	time += delta
	var tired := 1.0 - o.stamina / 100.0
	breath += delta * lerpf(1.5, 5.2, tired)
	kick = move_toward(kick, 0.0, delta * 4.0)
	var st := _stance()
	var k := "%d%s%s" % [o.state, o.attack if o.state == Sim.St.ATTACK else "", "l" if o.guard_low and o.state == Sim.St.BLOCK else ""]
	if (o.state == Sim.St.ATTACK or o.state == Sim.St.DODGE) and o.t <= 1:
		k += "*"
	var changed := k.trim_suffix("*") != key or (k.ends_with("*") and blend_t > 0.1)
	key = k.trim_suffix("*")
	if changed or pose.is_empty():
		snap = pose.duplicate() if not pose.is_empty() else st.duplicate()
		blend_t = 0.0
		blend_dur = {Sim.St.IDLE: 0.22, Sim.St.BLOCK: 0.085, Sim.St.STAGGER: 0.10, Sim.St.HURT: 0.09, Sim.St.DODGE: 0.10, Sim.St.WIN: 0.8, Sim.St.DEAD: 0.12}.get(o.state, 0.1)
	blend_t += delta
	var t := o.t + frac
	var target := st
	var two: float = 1.0 if o.stats.get("two_hands", false) else st.two
	if calm:
		two = 0.0
	st = Poses.over(st, {"two": two})
	var fstep := 0.0
	match o.state:
		Sim.St.IDLE:
			target = st
			if intro < 1.0:
				target = Poses.mix(Poses.over(st, Poses.VICTORY), st, ease_io(intro))
		Sim.St.ATTACK:
			var a: Array = Poses.ATK[o.attack]
			var w := float(o.wind)
			var p0 := Poses.over(st, a[0])
			var p1 := Poses.over(st, a[1])
			var p2 := Poses.over(st, a[2])
			var c := w - 0.4
			if t < w * 0.62:
				target = p0
				blend_dur = w * 0.62 / 60.0
			elif t < w * 0.80:
				target = Poses.mix(p0, p1, -0.06 * ease_io((t - w * 0.62) / (w * 0.18)))
			elif t < c:
				var q := (t - w * 0.80) / (c - w * 0.80)
				target = Poses.mix(p0, p1, q * q)
				fstep = q
			elif t < c + o.rec * 0.32:
				target = Poses.mix(p1, p2, ease_out((t - c) / (o.rec * 0.32)))
				fstep = 1.0
			else:
				var q2 := ease_io((t - c - o.rec * 0.32) / maxf(1.0, o.dur - c - o.rec * 0.32))
				target = Poses.mix(p2, st, q2)
				fstep = 1.0 - q2
			fstep *= Poses.STEP[o.attack]
		Sim.St.BLOCK:
			target = Poses.over(st, Poses.BLOCK_LOW if o.guard_low else Poses.BLOCK_HIGH)
		Sim.St.STAGGER:
			var q3 := t / maxf(1.0, o.dur)
			target = Poses.mix(Poses.over(st, Poses.STAGGER), st, ease_io((q3 - 0.55) / 0.45))
		Sim.St.HURT:
			var h: Dictionary = Poses.HURT_LEG if o.leg_wound and not o.arm_wound else Poses.HURT_ARM
			target = Poses.mix(Poses.over(st, h), st, ease_io((t / maxf(1.0, o.dur) - 0.6) / 0.4))
		Sim.St.DODGE:
			var d: Dictionary = Poses.DODGE_SIDE
			if o.dodge_dir.x < 0.0:
				d = Poses.DODGE_BACK
			elif o.dodge_dir.x > 0.5:
				d = Poses.DODGE_FWD
			target = Poses.mix(Poses.over(st, d), st, ease_io((t / maxf(1.0, o.dur) - 0.6) / 0.4))
			if o.dodge_dir.y != 0.0:
				target = target.duplicate()
				target.ch += Vector3(0, 0, o.dodge_dir.y * o.facing * 0.28 * sin(PI * clampf(t / o.dur, 0, 1)))
		Sim.St.WIN:
			target = Poses.over(st, Poses.VICTORY)
		Sim.St.DEAD:
			var dk: Array = Poses.DEATH_BACK if o.death == "side" or o.death == "thrust" else Poses.DEATH_FWD
			var r := Poses.over(st, {"two": 0.0})
			var d0 := Poses.over(r, dk[0])
			var d1 := Poses.over(r, dk[1])
			target = Poses.mix(r, d0, ease_out(t / 24.0)) if t < 24.0 else Poses.mix(d0, d1, pow(clampf((t - 24.0) / 26.0, 0, 1), 2.0))
	pose = Poses.mix(snap, target, ease_out(blend_t / maxf(blend_dur, 0.01)) if o.state != Sim.St.ATTACK else ease_io(blend_t / maxf(blend_dur, 0.01)))
	var live: bool = o.state != Sim.St.DEAD
	var p := pose.duplicate()
	if live:
		var br := sin(breath)
		var amp := lerpf(0.006, 0.020, tired)
		p.hip += Vector3(0, br * amp * 0.5, 0)
		p.ch += Vector3(br * amp * 1.6 + tired * 0.10, 0, 0)
		p.h += Vector3(0, br * amp - tired * 0.05, 0)
		if o.arm_wound and o.state == Sim.St.IDLE:
			p.h += Vector3(0, -0.07, -0.03)
		if o.leg_wound:
			p.hip += Vector3(0.02, -0.04, 0)
			p.ch += Vector3(0.05, 0, 0.06)
		if kick > 0.0:
			p.h += Vector3(0, 0.02, -0.11) * kick
			p.ch += Vector3(-0.10, 0, 0) * kick
	_feet(o, p, fstep, delta, live)
	_solve(p, live)
	_place_sword(o, p, t, delta)


func impact(k: float) -> void:
	kick = clampf(k, 0.0, 1.2)


func _feet(o: Sim.Fighter, p: Dictionary, fstep: float, delta: float, live: bool) -> void:
	var inv := global_transform.affine_inverse()
	var home := [p.fl * k_size, p.fr * k_size]
	var front := 0 if p.fl.z > p.fr.z else 1
	home[front].z += fstep
	if not feet_ready:
		for i in 2:
			foot[i] = global_transform * home[i]
			foot_t[i] = 1.0
		feet_ready = true
	stepped = 0
	if not live:
		for i in 2:
			foot[i] = foot[i].lerp(global_transform * home[i], 1.0 - exp(-10.0 * delta))
			foot_lift[i] = 0.0
			foot_t[i] = 1.0
		return
	var root_v := Vector3(o.vel, 0, 0) * 60.0
	var quick := o.state == Sim.St.DODGE or o.state == Sim.St.ATTACK
	for i in 2:
		var want: Vector3 = global_transform * home[i] + root_v * 0.10
		want.y = global_position.y
		if foot_t[i] < 1.0:
			foot_t[i] = minf(1.0, foot_t[i] + delta / (0.11 if quick else 0.17))
			var q := ease_io(foot_t[i])
			foot[i] = foot_from[i].lerp(want, q)
			foot_lift[i] = sin(PI * foot_t[i]) * (0.05 if quick else 0.065)
			if foot_t[i] >= 1.0:
				stepped = 1
		else:
			foot_lift[i] = 0.0
			var err: float = foot[i].distance_to(want)
			if err > (0.10 if quick else 0.16) and (foot_t[1 - i] >= 1.0 or err > 0.34):
				var other: float = foot[1 - i].distance_to(global_transform * home[1 - i] + root_v * 0.10)
				if err >= other or foot_t[1 - i] < 1.0:
					foot_from[i] = foot[i]
					foot_t[i] = 0.0
	# nunca deixa o pé para trás demais
	for i in 2:
		var l: Vector3 = inv * foot[i]
		var off: Vector3 = l - home[i]
		off.y = 0
		if off.length() > 0.62:
			foot[i] = global_transform * (home[i] + off.limit_length(0.62))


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


func _solve(p: Dictionary, live: bool) -> void:
	var inv := global_transform.affine_inverse()
	var hipb := _euler(p.hr)
	bones.Hips = hipb
	var hp: Vector3 = rest.Hips + p.hip * k_size
	hp.x = p.hip.x
	hp.z = p.hip.z
	var ankle: float = rest.FootL.y
	var ft := []
	for i in 2:
		var l: Vector3 = inv * foot[i]
		l.y = l.y + ankle + foot_lift[i]
		ft.append(l)
	# abaixa o quadril se a perna não alcança
	var leg: float = (rest.LoLegL - rest.UpLegL).length() + (rest.FootL - rest.LoLegL).length()
	if live:
		for i in 2:
			var jn: String = ["UpLegL", "UpLegR"][i]
			var j: Vector3 = hp + hipb * (rest[jn] - rest.Hips)
			var hz := Vector2(j.x - ft[i].x, j.z - ft[i].z).length()
			var maxy: float = ft[i].y + sqrt(maxf(0.05, pow(leg * 0.985, 2) - hz * hz))
			if j.y > maxy:
				hp.y -= j.y - maxy
	pos.Hips = hp
	var chb := _euler(p.ch)
	bones.Spine = Basis(hipb.get_rotation_quaternion().slerp(chb.get_rotation_quaternion(), 0.5))
	pos.Spine = _child("Spine")
	bones.Chest = chb
	pos.Chest = _child("Chest")
	var lookb := _euler(Vector3(0.06 + p.ch.x * 0.25, p.ch.y * 0.15, 0)) if live else chb
	bones.Neck = Basis(chb.get_rotation_quaternion().slerp(lookb.get_rotation_quaternion(), 0.45))
	pos.Neck = _child("Neck")
	bones.Head = lookb
	pos.Head = _child("Head")
	for i in 2:
		var s: String = ["L", "R"][i]
		var yaw: float = p.yl if i == 0 else p.yr
		var fdir := Basis(Vector3.UP, yaw) * Vector3(0, 0, 1)
		_limb("UpLeg" + s, "LoLeg" + s, "Foot" + s, ft[i], (fdir + Vector3(0.10 if i == 0 else -0.10, 0.1, 0)) if live else Vector3(0.3 if i == 0 else -0.3, 1, 0.4))
		var rest_yaw: float = 0.22 if i == 0 else -0.22
		bones["Foot" + s] = Basis(Vector3.UP, yaw - rest_yaw) * Basis(Vector3.RIGHT, foot_lift[i] * 6.0) if live else bones["LoLeg" + s]
	# braços
	var h: Vector3 = p.h * Vector3(1, k_size, k_size)
	var b: Vector3 = p.b.normalized()
	_arm("R", h, b)
	var off: Vector3 = p.o * Vector3(1, k_size, k_size)
	var two: float = p.two
	var second: Vector3 = h + b * float(sword.get_meta("off_hand"))
	if two > 0.99:
		_arm("L", second, b)
	else:
		_arm("L", off.lerp(second, two), Poses.dir_mix(Vector3(-0.3, 0.75, 0.6), b, two))
	# escreve no esqueleto
	skel.set_bone_pose_position(ids.Hips, pos.Hips)
	skel.set_bone_pose_rotation(ids.Hips, bones.Hips.get_rotation_quaternion())
	for n in PARENTS:
		skel.set_bone_pose_rotation(ids[n], (bones[PARENTS[n]].transposed() * bones[n]).get_rotation_quaternion())


func _arm(s: String, g: Vector3, axis: Vector3) -> void:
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
	var rest_f := _frame(gr.axis, rel).transposed()
	var pole: Vector3 = bones.Chest * Vector3(side * 0.75, -1.0, -0.25)
	pos[up] = _child(up)
	var fore: Vector3 = (g - pos[up]).normalized()
	for it in 2:
		# a mão segue o antebraço, sem dobrar o pulso demais quando a lâmina aponta para a frente
		var dn: Vector3 = Vector3(0, -1, 0) if absf(axis.y) < 0.8 else Vector3(0, 0, 1)
		var al := absf(fore.dot(axis))
		var want := (fore + dn * smoothstep(0.45, 0.95, al) * 0.9)
		bones[hd] = _frame(axis, want) * rest_f
		var wrist: Vector3 = g - bones[hd] * rel
		_limb(up, lo, hd, wrist, pole)
		fore = (pos[hd] - pos[lo]).normalized()
	# divide a torção entre antebraço e mão
	var q: Quaternion = (bones[hd] * bones[lo].transposed()).get_rotation_quaternion()
	var pr := Vector3(q.x, q.y, q.z).dot(fore)
	var tw := 2.0 * atan2(pr, q.w)
	tw = wrapf(tw, -PI, PI)
	bones[lo] = Basis(fore, clampf(tw, -2.2, 2.2) * 0.5) * bones[lo]
	if s == "R":
		pos["hold"] = pos[hd] + bones[hd] * rel


func _sword_xf(p: Dictionary) -> Transform3D:
	var y: Vector3 = p.b.normalized()
	var x: Vector3 = p.e - y * p.e.dot(y)
	x = x.normalized() if x.length() > 0.01 else y.cross(Vector3(0.2, 0.1, 1)).normalized()
	return Transform3D(Basis(x, y, x.cross(y)), pos.hold)


func _place_sword(o: Sim.Fighter, p: Dictionary, t: float, delta: float) -> void:
	if o.state == Sim.St.DEAD and t > 9.0:
		if sword_drop < 0.0:
			sword_drop = 0.0
			drop_from = sword.transform
		sword_drop += delta
		var q := clampf(sword_drop / 0.42, 0.0, 1.0)
		var land := Transform3D(Basis(Vector3(-0.94, 0, -0.342), Vector3(-0.342, 0.0, 0.94), Vector3.UP).orthonormalized(), Vector3(-0.62, 0.02, 0.30))
		var xf := drop_from.interpolate_with(land, q)
		xf.origin.y = lerpf(drop_from.origin.y, 0.02, q * q)
		sword.transform = xf
	else:
		sword_drop = -1.0
		sword.transform = _sword_xf(p)
	tip_world = sword.global_transform * Vector3(0, sword.get_meta("tip"), 0)
	base_world = sword.global_transform * Vector3(0, sword.get_meta("base"), 0)


## Marca de corte na roupa.
func add_wound(limb: String) -> void:
	var a := BoneAttachment3D.new()
	a.bone_name = "UpArmR" if limb == "arm" else ("UpLegR" if limb == "leg" else "Chest")
	skel.add_child(a)
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.15, 0.05)
	m.mesh = q
	m.material_override = Mats.make("slash")
	var n := {"arm": "UpArmR", "leg": "UpLegR", "body": "Chest"}[limb] as String
	var c: Vector3 = {"arm": Vector3(-0.07, -0.10, 0.075), "leg": Vector3(-0.02, -0.14, 0.105), "body": Vector3(-0.02, 0.10, 0.155)}[limb]
	if n == "":
		return
	m.position = c
	m.rotation = Vector3(-0.1, -0.5 if limb != "body" else 0.0, 0.7)
	a.add_child(m)
	wounds.append(a)


func clear_wounds() -> void:
	for w in wounds:
		if is_instance_valid(w):
			w.queue_free()
	wounds.clear()

extends SceneTree
## Os braços do corpo realista, golpe a golpe: a mão esquerda fica no cabo? punho, tronco e cabeça livres?
## tools/dev/t.sh tools/dev/arms_real.gd [tudo] [novos = corpos femininos, estilos e laminas da personalizacao]
const Rig = preload("res://real/rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
const Golpes = preload("res://real/golpes.gd")

static func seg(p: Vector3, a: Vector3, b: Vector3) -> float:
	var d := b - a
	return p.distance_to(a + d * clampf((p - a).dot(d) / d.length_squared(), 0.0, 1.0))

func _initialize() -> void:
	await process_frame
	if Rig.Arena._h.is_empty(): Rig.Arena._h.resize(Rig.Arena.HW * Rig.Arena.HH) # chao reto
	var full := "tudo" in OS.get_cmdline_user_args()
	var bad := 0
	var cases := [["ronin", "rio", {}], ["samurai", "pedra", {}]]
	if "novos" in OS.get_cmdline_user_args():
		cases = [["ronin f rio", "rio", {"quem": "aiko"}], ["ronin f pedra", "pedra", {"quem": "aiko"}], ["samurai f", "pedra", {"quem": "aiko", "outfit": "armadura"}], ["vento", "vento", {"model": 1}], ["agulha", "agulha", {"model": 5}], ["nodachi", "pedra", {"model": 2, "length": 4}], ["sabre", "rio", {"model": 4}]]
	for ca: Array in cases:
		var kind: String = ca[0]
		var sw := A.default_sword(); sw.blade = "katana"
		var style: String = ca[1]
		for a in ["over", "side", "back", "thrust", "low"]:
			var r := Rig.new(); root.add_child(r)
			if ca[2].is_empty():
				r.setup({"sword": sw, "look": {}, "style": style, "real": kind})
			else:
				var vis: Dictionary = Rig.Visual.base(ca[2].get("quem", "kenji"))
				vis.merge(ca[2], true)
				var bb: Dictionary = Rig.Visual.build(vis); bb.style = style
				r.setup(bb)
			var o := Sim.Fighter.new(); o.stats = A.stats(sw, style); o.wind = 20; o.act = 4; o.rec = 26; o.dur = 50; o.facing = 1
			for n in 40: r.animate(o, 1.0, 1 / 60.0)
			o.state = Sim.St.ATTACK; o.attack = "side" if a == "back" else a
			var worst := {"solta": 0.0, "punhoL": 0.0, "punhoR": 0.0, "tronco": 0.0, "cabeca": 0.0, "curto": 0.0}
			var at := {}
			var line := ""
			for n in 50:
				o.t = n
				if a == "back" and n == 1: r.cut = "back"
				r.animate(o, 1.0, 1 / 60.0)
				var ax: Vector3 = (r.pose.b as Vector3).normalized()
				var gl: Vector3 = r.pos.HandL + r.bones.HandL * (r.grip.L.pos - r.rest.HandL)
				var v: Vector3 = gl - r.pos.hold
				var e := {"solta": (v - ax * clampf(v.dot(ax), -0.24, -0.06)).length(), "tronco": 0.0, "cabeca": 0.0}
				for s in ["L", "R"]:
					var fore: Vector3 = (r.pos["Hand" + s] - r.pos["LoArm" + s]).normalized()
					var rf: Vector3 = (r.rest["Hand" + s] - r.rest["LoArm" + s]).normalized()
					e["punho" + s] = rad_to_deg((r.bones["Hand" + s] * rf).angle_to(fore))
					var mid: Vector3 = (r.pos["Hand" + s] + r.pos["LoArm" + s]) / 2
					e.tronco = maxf(e.tronco, 0.16 - minf(seg(mid, r.pos.Hips, r.pos.Neck), seg(r.pos["Hand" + s], r.pos.Hips, r.pos.Neck)))
					var skull: Vector3 = r.pos.Head + r.bones.Head * Vector3(0, 0.10, 0.02)
					e.cabeca = maxf(e.cabeca, 0.14 - minf(skull.distance_to(mid), skull.distance_to(r.pos["Hand" + s])))
					if n == 20 and s == "R": e.curto = 0.80 - r.pos.HandR.distance_to(r.pos.UpArmR) / ((r.rest.LoArmR - r.rest.UpArmR).length() + (r.rest.HandR - r.rest.LoArmR).length())
				for k in e:
					if e[k] > worst[k]: worst[k] = e[k]; at[k] = n
				if full and n % 2 == 0: line += " %d:%d" % [n, roundi(e.solta * 100)]
			var lim := {"solta": 0.035, "punhoL": 65.0, "punhoR": 65.0, "tronco": 0.02, "cabeca": 0.0, "curto": 0.0}
			var t := ""
			for k in worst:
				if worst[k] > lim[k]: bad += 1; t += "  %s %s (q%d)" % [k, snappedf(worst[k], 0.01), at[k]]
			print(kind, " ", a, t, line)
			r.free()
	print("FALHAS ", bad)
	quit()

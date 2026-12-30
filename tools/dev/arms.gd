extends SceneTree
## Mede os braços em todas as poses: punho dobrado demais, antebraço dentro do tronco ou da cabeça, braço encolhido no contato.
## godot --headless --path . -s tools/dev/arms.gd [-- tudo]
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")

static func seg(p: Vector3, a: Vector3, b: Vector3) -> float:
	var d := b - a
	return p.distance_to(a + d * clampf((p - a).dot(d) / d.length_squared(), 0.0, 1.0))

func _initialize() -> void:
	create_timer(20.0).timeout.connect(quit)
	await process_frame
	var bad := 0
	var worst := {}
	for blade in ["gladio", "katana", "rapieira", "longa"]:
		for style in ["rio", "vento", "pedra", "agulha"]:
			var sw := A.default_sword(); sw.blade = blade
			for a in ["over", "side", "thrust", "low", "guarda", "B", "Bover", "Bside", "Bthrust", "Blow", "stag", "Hover", "Hside", "Hthrust", "Hlow", "win"]:
				if a.length() > 1 and a != "side" and a != "over" and a != "thrust" and a != "low" and a != "guarda" and style != "rio": continue
				var r := Rig.new(); root.add_child(r)
				r.setup({"sword": sw, "look": A.default_look(), "style": style})
				var o := Sim.Fighter.new(); o.stats = A.stats(sw, style); o.wind = 20; o.act = 4; o.rec = 26; o.dur = 50; o.facing = 1
				for n in 40: r.animate(o, 1.0, 1 / 60.0)
				var last := 50
				if a in ["over", "side", "thrust", "low"]: o.state = Sim.St.ATTACK; o.attack = a
				elif a.begins_with("B"): o.state = Sim.St.BLOCK; r.incoming = a.substr(1); o.guard_low = a == "Blow"; last = 16
				elif a == "stag": o.state = Sim.St.STAGGER; o.dur = 24; last = 24
				elif a.begins_with("H"): o.state = Sim.St.HURT; o.hurt_by = a.substr(1); o.dur = 36; last = 30
				elif a == "win": o.state = Sim.St.WIN; last = 60
				for n in last:
					o.t = n; r.animate(o, 1.0, 1 / 60.0)
					for s in ["L", "R"]:
						var fore: Vector3 = (r.pos["Hand" + s] - r.pos["LoArm" + s]).normalized()
						var rf: Vector3 = (r.rest["Hand" + s] - r.rest["LoArm" + s]).normalized()
						var bend: float = rad_to_deg((r.bones["Hand" + s] * rf).angle_to(fore))
						var mid: Vector3 = (r.pos["Hand" + s] + r.pos["LoArm" + s]) / 2
						var core: float = minf(seg(mid, r.pos.Hips, r.pos.Neck), seg(r.pos["Hand" + s], r.pos.Hips, r.pos.Neck))
						var skull: Vector3 = r.pos.Head + r.bones.Head * Vector3(0, 0.10, 0.02)
						var head: float = minf(skull.distance_to(mid), skull.distance_to(r.pos["Hand" + s]))
						var l: float = (r.rest["LoArm" + s] - r.rest["UpArm" + s]).length() + (r.rest["Hand" + s] - r.rest["LoArm" + s]).length()
						var ext: float = r.pos["Hand" + s].distance_to(r.pos["UpArm" + s]) / l
						var miss: float = (r.pos.hold as Vector3).distance_to(r.pose.h * Vector3(1, r.k_size, r.k_size)) if s == "R" else 0.0
						var e := {"punho": bend, "tronco": 0.16 - core, "cabeca": 0.14 - head}
						if o.state == Sim.St.ATTACK and n == 20 and s == "R": e["encolhido"] = 0.80 - ext
						for k in e:
							var id := "%s %s %s %s %s" % [k, r.cls, a, s, style]
							if e[k] > (62.0 if k == "punho" else 0.0) and e[k] > worst.get(id, [0.0])[0]: worst[id] = [e[k], n, snappedf(ext, 0.01), snappedf(rad_to_deg((r.bones["Hand" + s] * (r.grip[s].pos - r.rest["Hand" + s])).angle_to(fore)), 1)]
				r.free()
	var ks := worst.keys(); ks.sort()
	for k in ks:
		if OS.get_cmdline_user_args().size() > 0 or k.ends_with("rio"): print(k, "  ", snappedf(worst[k][0], 0.01), " q", worst[k][1], " alc ", worst[k][2], " eixo ", worst[k][3])
	print("TOTAL ", ks.size())
	quit()

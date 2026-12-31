extends SceneTree
## Como o cabo cruza cada mao durante a luta: tomba (graus alem da diagonal natural) e giro (fio contra os dedos).
## tools/dev/t.sh tools/dev/maos.gd
const Rig = preload("res://real/rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")

func _initialize() -> void:
	await process_frame
	if Rig.Arena._h.is_empty(): Rig.Arena._h.resize(Rig.Arena.HW * Rig.Arena.HH)
	for vis_ in [{"quem": "kenji"}, {"quem": "aiko", "model": 5}]:
		for mode in ["guarda", "calmo", "BLOCK", "over", "side", "back", "thrust", "low"]:
			var r := Rig.new(); root.add_child(r)
			var vis: Dictionary = Rig.Visual.base(vis_.quem); vis.merge(vis_, true)
			r.setup(Rig.Visual.build(vis)); r.calm = mode == "calmo"
			var o := Sim.Fighter.new(); o.stats = A.stats(r.build.sword, "livre"); o.wind = 20; o.act = 4; o.rec = 26; o.dur = 50; o.facing = 1
			for n in 60: r.animate(o, 1.0, 1 / 60.0)
			if mode == "BLOCK": o.state = Sim.St.BLOCK
			elif mode in ["over", "side", "back", "thrust", "low"]: o.state = Sim.St.ATTACK; o.attack = "side" if mode == "back" else mode
			var all := {"L": [[], [], [], [], [], [], []], "R": [[], [], [], [], [], [], []]}
			for n in 50:
				o.t = n
				if mode == "back" and n == 1: r.cut = "back"
				r.animate(o, 1.0, 1 / 60.0)
				for s in ["L", "R"]:
					if s == "L" and float(r.pose.two) < 0.99: continue
					var b: Basis = r.bones["Hand" + s]
					var rel: Vector3 = r.grip[s].pos - r.rest["Hand" + s]
					var rf: Vector3 = r.dedo[s].d
					var ax: Vector3 = b.transposed() * (r.sword.basis.y as Vector3)
					var ed: Vector3 = b.transposed() * (r.sword.basis.x as Vector3)
					var ga: Vector3 = r.grip[s].axis
					var fore: Vector3 = (r.pos["Hand" + s] - r.pos["LoArm" + s]).normalized()
					var hf: Vector3 = (r.rest["Hand" + s] - r.rest["LoArm" + s]).normalized()
					var q: Quaternion = (b * (r.bones["LoArm" + s] as Basis).transposed()).get_rotation_quaternion()
					all[s][3].append(rad_to_deg((b * hf).angle_to(fore)))
					all[s][4].append(rad_to_deg(wrapf(2.0 * atan2(Vector3(q.x, q.y, q.z).dot(fore), q.w), -PI, PI)) * (1.0 if s == "L" else -1.0))
					var v: Vector3 = b.transposed() * fore
					var e: Dictionary = r.dedo[s]
					all[s][5].append(rad_to_deg(atan2(v.dot(e.x), v.dot(e.y))) if e.has("y") else 0.0)
					all[s][6].append(rad_to_deg(atan2(v.dot(e.n), v.dot(e.y))) if e.has("y") else 0.0)
					var f := rf
					var side: float = 1.0 if s == "L" else -1.0
					all[s][0].append(rad_to_deg(atan2(ax.dot(rf), ax.dot(ga))))
					var f2 := (f - ax * f.dot(ax)).normalized()
					all[s][1].append(rad_to_deg(f2.signed_angle_to(ed, ax)) * side)
					all[s][2].append((b * rel + r.pos["Hand" + s]).distance_to(r.sword.position + r.sword.basis.y * clampf((b * rel + r.pos["Hand" + s] - r.sword.position).dot(r.sword.basis.y), -0.3, 0.1)) * 1000)
			for s in ["L", "R"]:
				var t := ""
				for k in 7:
					var v: Array = all[s][k]; v.sort()
					if v.size(): t += " %s %d/%d/%d" % [["tomba", "giro", "fora mm", "dobra", "torce", "lado", "palma"][k], v[0], v[v.size() / 2], v[-1]]
				print(vis_.quem, " ", mode, " ", s, t)
			r.free()
	quit()

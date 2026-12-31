extends SceneTree
## Mede o contato dos pes no chao do lugar realista: folga (+) ou afundamento (-) da sola apoiada, e quanto ela desliza.
const RANGE := [-0.05, 0.02, 0.10, 0.185]
func _initialize(): run()
func run():
	var Arena = load("res://real/arena.gd"); load("res://game/save.gd").load_all()
	var k: Dictionary = load("res://real/main.gd").KATANA
	var gaps := []; var hang := []; var slides := []; var deep := 0.0; var air := 0; var body := []; var jump := 0.0; var worst := ""; var sj := {}
	await process_frame
	for sd in [7, 21, 33]:
		var d: Node3D = load("res://real/duel.gd").new(); root.add_child(d); d.set_process(false)
		d.start({"sword": k, "style": "rio", "look": {}, "real": "ronin"}, {"sword": k.duplicate(), "style": "pedra", "look": {}, "real": "samurai"}, "capim", 2, false, sd)
		d.demo = load("res://sim/bot.gd").new(); d.demo.setup(2, 0, sd + 4)
		var last := [{}, {}]; var ly := [{}, {}]; var lv := [{}, {}]
		for n in 1100:
			d._process(1.0 / 60.0)
			for i in 2:
				var r = d.rigs[i]; var o = d.sim.f[i]
				if d.sim.phase_t < 3: last[i] = {}; ly[i] = {}; lv[i] = {}
				for s in 2:
					var f: String = ["FootL", "FootR"][s]; var turn := Basis(Vector3.UP, 0.22 if s == 0 else -0.22); var low := 9.0; var high := -9.0; var ball := Vector3.ZERO
					for z in RANGE:
						for x in [-0.045, 0.045]:
							var w: Vector3 = r.global_transform * (r.pos[f] + r.bones[f] * (turn * Vector3(x, -r.rest[f].y - 0.008, z)))
							var g: float = w.y - Arena.height(w.x, w.z); low = minf(low, g); high = maxf(high, g)
							if z == 0.10: ball += w * 0.5
					if o.state == 6 or r.dead.size() > 0: continue
					deep = minf(deep, low)
					if low < -0.02: air += 1
					if r.foot_t[s] >= 1.0 and r.foot_lift[s] < 0.001:
						gaps.append(low)
						if low > 0.004 and OS.has_environment("DBG"): print("D folga %.3f est %d t%d pe %d sink %.3f quadril %.3f" % [low, o.state, o.t, s, r.sink, r.pos.Hips.y])
						hang.append(high - low)
						if last[i].has(s):
							var mv := Vector2(ball.x - last[i][s].x, ball.z - last[i][s].z).length(); slides.append(mv)
							if mv > 0.012 and OS.has_environment("DBG"): print("D desliza %.3f est %d t%d pe %d fase %d/%d vel %.2f walk %.2f" % [mv, o.state, o.t, s, d.sim.phase, d.sim.phase_t, r.lean[0].length(), r.walk])
							var kk := "%s" % o.state; sj[kk] = sj.get(kk, 0.0) + mv
						last[i][s] = ball
					else: last[i].erase(s)
					var y: float = r.pos[f].y
					if ly[i].has(s) and lv[i].has(s):
						var j := absf(y - ly[i][s] - lv[i][s])
						if j > jump: jump = j; worst = "estado %d t%d pe %d ft %.2f" % [o.state, o.t, s, r.foot_t[s]]
					if ly[i].has(s): lv[i][s] = y - ly[i][s]
					ly[i][s] = y
				if r.dead.size() > 0 and o.t > 110:
					var lo := 9.0
					for b in r.FLESH: var w: Vector3 = r.global_transform * r.pos[b]; lo = minf(lo, w.y - Arena.height(w.x, w.z) - r.FLESH[b] * r.k_size)
					body.append(lo)
					if lo < -0.03 and OS.has_environment("DBG") and o.t % 40 == 0: print("D corpo ", o.death, " ", r.FLESH.keys().map(func(b): return "%s %.2f" % [b, r.pos[b].y]))
		d.free()
	gaps.sort(); hang.sort(); slides.sort(); body.sort()
	var q := func(a: Array, u: float) -> String: return "%.1f" % (a[int((a.size() - 1) * u)] * 1000.0) if a.size() else "-"
	print("pe apoiado, folga em mm: 5%% %s  meio %s  95%% %s  maior %s | quadros %d" % [q.call(gaps, 0.05), q.call(gaps, 0.5), q.call(gaps, 0.95), q.call(gaps, 1.0), gaps.size()])
	print("ponta ou calcanhar no ar, mm: meio %s 95%% %s | afundamento maior %.1f mm, quadros fundos %d" % [q.call(hang, 0.5), q.call(hang, 0.95), deep * 1000, air])
	print("deslize por quadro, mm: meio %s 95%% %s maior %s | por estado (m) %s" % [q.call(slides, 0.5), q.call(slides, 0.95), q.call(slides, 1.0), sj])
	print("tranco vertical do tornozelo: %.1f mm (%s) | corpo caido, folga mm: %s a %s" % [jump * 1000, worst, q.call(body, 0.0), q.call(body, 1.0)])
	var bad: bool = gaps[int(gaps.size() * 0.95)] > 0.004 or gaps[int(gaps.size() * 0.05)] < -0.012 or deep < -0.025
	print("FALHAS: %d" % int(bad)); quit()

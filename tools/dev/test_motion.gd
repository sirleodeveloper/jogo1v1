extends SceneTree
## Mede a fluidez: roda duelos inteiros e procura trancos (salto de um quadro para o outro) no quadril, na cabeça e na mão.
const Sim = preload("res://sim/duel_sim.gd")
const Bot = preload("res://sim/bot.gd")
const A = preload("res://sim/arsenal.gd")
func _initialize(): run()
func run():
	var args := OS.get_cmdline_user_args(); var real := args.has("real") # real: o boneco do jogo; sem isso, o boneco base
	var Rig = load("res://real/rig.gd" if real else "res://view/fighter_rig.gd"); var bad := 0
	if real: var Ar = load("res://real/arena.gd"); Ar._h.resize(Ar.HW * Ar.HH); Ar._h.fill(0.0)
	for pair in [["longa", "gladio"], ["rapieira", "sabre"], ["montante", "katana"], ["cutelo", "jian"]]:
		var sim := Sim.new(); var rigs := []; var bots := []; var bl := []
		for i in 2:
			var sw := A.default_sword(); sw.blade = pair[i]
			bl.append({"sword": sw, "look": A.default_look(), "style": A.STYLES.keys()[(i * 2 + pair[0].length()) % 4]})
			var r = Rig.new(); root.add_child(r); r.setup(bl[i]); rigs.append(r)
			var b := Bot.new(); b.setup(2, i, 5 + i); bots.append(b)
		sim.setup(bl[0], bl[1])
		var last := [{}, {}]; var vel := [{}, {}]; var top := {"quadril": [0.0, ""], "cabeça": [0.0, ""], "mão": [0.0, ""]}; var lowhip := [9.0, ""]; var n := 0
		await process_frame
		while sim.phase != Sim.Ph.MATCH_END and n < 2400:
			n += 1; sim.step(bots[0].think(sim), bots[1].think(sim))
			for i in 2:
				var o = sim.f[i]; var r = rigs[i]
				r.position = Vector3(o.x, 0, o.lane); r.rotation.y = atan2(o.aim.x, o.aim.y)
				if sim.phase_t < 2 and sim.phase == Sim.Ph.INTRO: r.reset(); last[i] = {}; vel[i] = {}
				var e = sim.f[1 - i]; if real: r.gap = sim.distance()
				r.incoming = e.attack if e.state == Sim.St.ATTACK and e.t < e.wind + e.act + 6 else ""
				r.animate(o, 1.0, 1 / 60.0)
				if o.state != Sim.St.DEAD and r.pos.Hips.y < lowhip[0]: lowhip = [r.pos.Hips.y, "%s %s t%d" % [Sim.St.keys()[o.state], o.attack, o.t]]
				var now := {"quadril": r.pos.Hips, "cabeça": r.pos.Head, "mão": r.pos.hold}
				for k in now:
					if last[i].has(k) and o.state != Sim.St.DEAD:
						var v: Vector3 = now[k] - last[i][k]
						if vel[i].has(k):
							var j: float = (v - vel[i][k]).length()
							if j > top[k][0] and o.sore < Sim.SORE - 4 and not (o.state in [Sim.St.STAGGER, Sim.St.HURT, Sim.St.WIN] and o.t < 4): # pancada é seca de propósito
								top[k] = [j, "%s %s t%d/%d" % [Sim.St.keys()[o.state], o.attack, o.t, o.dur]]
						vel[i][k] = v
				last[i] = now
		print(pair, " quadros ", n, " maior tranco (m por quadro): ", top, " quadril mais baixo ", lowhip)
		if top["quadril"][0] > 0.06 or top["cabeça"][0] > 0.09 or top["mão"][0] > 0.45 or lowhip[0] < 0.55: bad += 1
		for r in rigs: r.free()
	print("FALHAS: %d" % bad); quit(bad)

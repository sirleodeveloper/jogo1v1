extends SceneTree
## Encaixe da mão no cabo: quantos graus faltaram ao punho em cada golpe e guarda.
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
func _initialize(): run()
func run():
	create_timer(30).timeout.connect(quit)
	for bl in ["longa", "gladio", "sabre", "rapieira"]:
		for st in ["rio", "pedra"]:
			var r = Rig.new(); root.add_child(r); r.rotation.y = PI / 2
			var sw := A.default_sword(); sw.blade = bl; if bl != "longa": sw.hilt = 0
			r.setup({"sword": sw, "look": A.default_look(), "style": st}); await process_frame
			for atk in ["guarda", "over", "side", "thrust", "low", "Bover", "Bside", "Bthrust", "Blow"]:
				var o := Sim.Fighter.new(); o.stats = A.stats(sw, st)
				r.reset(); r.incoming = ""
				for n in 60: r.animate(o, 1.0, 1 / 60.0)
				if atk.begins_with("B"): o.state = Sim.St.BLOCK; o.guard_low = atk == "Blow"; r.incoming = atk.substr(1)
				elif atk != "guarda": o.state = Sim.St.ATTACK; o.attack = atk; o.wind = 20; o.act = 4; o.rec = 22; o.dur = 46
				var line := ""; var top := 0.0
				for n in 46:
					o.t = n + 1; r.animate(o, 1.0, 1 / 60.0)
					var m := rad_to_deg(maxf(r.misfit.get("R", 0.0), r.misfit.get("L", 0.0) if r.two_hands else 0.0)); top = maxf(top, m)
					if n in [8, 14, 19, 21, 24, 30, 40]: line += "%4d" % m
				if top > 20: print("%-9s %-6s %-8s max %3d | t9 t15 t20 t22 t25 t31 t41 %s" % [bl, st, atk, top, line])
			r.free()
	print("fim"); quit()

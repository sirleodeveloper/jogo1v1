extends SceneTree
## Cotovelo dobrando ao contrario e antebraco dentro do tronco, em todas as poses, corpos e trajes.
## tools/dev/t.sh tools/dev/bracos.gd
const Rig = preload("res://real/rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")

## quanto o ponto entra no oval do tronco vestido (igual a _inside, mas medido aqui sem margem)
static func deep(r: Node3D, p: Vector3) -> float:
	return (r._inside(p, 0.02) as Vector3).length()

func _initialize() -> void:
	await process_frame
	if Rig.Arena._h.is_empty(): Rig.Arena._h.resize(Rig.Arena.HW * Rig.Arena.HH)
	var bad := 0
	var who := [{"quem": "tadao"}, {"quem": "kenji", "outfit": "cota", "head": "capuz"}, {"quem": "aiko", "outfit": "tunica", "corpo": "magro"}, {"quem": "eirik", "model": 5, "outfit": "manto"}, {"quem": "nandi", "corpo": "forte", "altura": "baixa", "model": 4}]
	var arg := OS.get_cmdline_user_args() # parte total: todas as pessoas, rodando corpos, alturas, trajes e espadas
	if arg.size() > 1:
		who = []
		var V := Rig.Visual
		var n := 0
		for g in V.GENTE:
			for rep in 3:
				n += 1
				if n % int(arg[1]) != int(arg[0]): continue
				var x := {"quem": g.id}
				if rep > 0:
					x.corpo = V.Corpo.TIPOS[(n * 2 + rep) % V.Corpo.TIPOS.size()][0]
					x.altura = V.Corpo.ALTURAS[(n + rep) % V.Corpo.ALTURAS.size()][0]
					x.outfit = V.OUTFIT[(n + n / 5 + rep * 3) % V.OUTFIT.size()][0]
					x.model = (n + rep * 2) % V.SWORDS.size()
				who.append(x)
	for q in who:
		for face in ([1, -1] if arg.size() < 2 else [1]):
			var r := Rig.new(); root.add_child(r)
			var v: Dictionary = Rig.Visual.base(q.quem); v.merge(q, true)
			r.setup(Rig.Visual.build(Rig.Visual.fix(v)))
			for mode in ["guarda", "calmo", "BLOCK", "over", "side", "back", "thrust", "low", "DODGE", "STAGGER", "HURT", "braco", "perna", "WIN"]:
				r.calm = mode == "calmo"
				var o := Sim.Fighter.new(); o.stats = A.stats(r.build.sword, "livre"); o.wind = 20; o.act = 4; o.rec = 26; o.dur = 50; o.facing = face
				r.restart = true
				if mode == "braco": o.arm_wound = true; o.wounds = 1
				if mode == "perna": o.leg_wound = true; o.wounds = 1
				for n in 60: r.animate(o, 1.0, 1 / 60.0)
				if Sim.St.has(mode): o.state = Sim.St[mode]
				elif mode in ["over", "side", "back", "thrust", "low"]: o.state = Sim.St.ATTACK; o.attack = "side" if mode == "back" else mode
				var w := {"L": [0.0, 0.0, 0.0, 0, 0], "R": [0.0, 0.0, 0.0, 0, 0]}
				var old := {}
				for n in 70:
					o.t = n
					if mode == "back" and n == 1: r.cut = "back"
					r.animate(o, 1.0, 1 / 60.0)
					for s in ["L", "R"]:
						var k := 1.0 if s == "L" else -1.0
						var a: Vector3 = r.pos["UpArm" + s]; var el: Vector3 = r.pos["LoArm" + s]; var h: Vector3 = r.pos["Hand" + s]
						var u := (h - a).normalized()
						var out := el - a - u * (el - a).dot(u)
						var ch: Basis = r.bones.Chest
						var c: Vector3 = ch.transposed() * u
						var pole: Vector3 = ch * Vector3(0, -c.z - 0.25, c.y - 0.15); pole -= u * pole.dot(u)
						if out.length() > 0.03:
							# para dentro do corpo ou ao contrario nao existe; abrir para fora, sim
							var ang := rad_to_deg(out.angle_to(pole))
							w[s][0] = maxf(w[s][0], ang)
						var dp := 0.0
						for t: float in [0.0, 0.25, 0.5, 0.75, 1.0]: dp = maxf(dp, deep(r, el.lerp(h, t)))
						if dp * 100 > w[s][1]: w[s][1] = dp * 100; w[s][4] = n
						if dp > 0.03: w[s][3] += 1
						if old.has(s): w[s][2] = maxf(w[s][2], el.distance_to(old[s]) * 100)
						old[s] = el
				var t := ""
				for s in ["L", "R"]:
					var x: Array = w[s]
					if x[0] > 100.0: bad += 1; t += "  %s AVESSO %d" % [s, x[0]]
					if x[1] > 3.0: bad += 1; t += "  %s DENTRO %.1f cm em %d quadros (pior no %d)" % [s, x[1], x[3], x[4]]
					if x[2] > 18.0: bad += 1; t += "  %s TRANCO %.1f cm" % [s, x[2]]
				if t != "": print(q.quem, " ", q.get("outfit", ""), " ", q.get("corpo", ""), " m", q.get("model", "-"), " ", face, " ", mode, t)
			r.free()
	print("FALHAS ", bad)
	quit()

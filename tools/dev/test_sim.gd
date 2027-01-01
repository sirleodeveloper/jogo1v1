extends SceneTree
## Testes da lógica: godot --headless -s tools/dev/test_sim.gd [-- balance]
const Sim = preload("res://sim/duel_sim.gd")
const Bot = preload("res://sim/bot.gd")
const A = preload("res://sim/arsenal.gd")
const Pace = preload("res://game/pace.gd")
var fails := 0
var graz := 0

func ok(c: bool, n: String) -> void:
	print(("ok    " if c else "FALHA ") + n)
	if not c: fails += 1

func bd(blade := "katana", style := "vento", w := 2, l := 2, extra := {}) -> Dictionary:
	var s := A.default_sword(); s.blade = blade; s.weight = w; s.length = l
	for k in extra: s[k] = extra[k]
	return {"sword": s, "style": style}

func fresh(a := {}, b := {}) -> Sim:
	var s := Sim.new()
	s.setup(a if a else bd(), b if b else bd())
	while s.phase == Sim.Ph.INTRO: s.step(0, 0)
	s.f[0].x = -0.6; s.f[1].x = 0.6
	return s

func play(s: Sim, a: Callable, b: Callable, n: int) -> Array:
	var ev := []
	for i in n:
		s.step(a.call(i), b.call(i)); ev.append_array(s.events.duplicate())
	return ev

func types(ev: Array) -> Array: return ev.map(func(e): return e.type)

func _init() -> void:
	var clash := false
	for h in range(360, 2200, 4):
		for q in 46:
			for l in [false, true]:
				var pl: Array = Pace.plan(h, 0.55 + q * 0.01, l)
				clash = clash or (pl[0] != 1.0 and pl[1] != 0) or pl[0] > 1.0
	ok(not clash and Pace.plan(1080, 1.0, false) == [1.0, 1], "suavizacao 3D nunca junto com escala: vaza memoria no Android")
	var none := func(_i): return 0
	var tap := func(bits): return func(i): return bits if i < 3 else 0
	var s := fresh()
	var ev := play(s, tap.call(Sim.ATTACK | Sim.UP), none, 60)
	ok(s.f[1].state == Sim.St.DEAD, "corte alto limpo mata em um golpe")
	s = fresh(); ev = play(s, tap.call(Sim.ATTACK), none, 60)
	ok(s.f[1].wounds == 1 and s.f[1].arm_wound, "corte lateral medio so fere")
	s = fresh(); ev = play(s, tap.call(Sim.ATTACK | Sim.UP), func(_i): return Sim.BLOCK, 60)
	ok("block" in types(ev) and s.f[1].wounds == 0, "guarda alta segura corte alto")
	s = fresh(); ev = play(s, tap.call(Sim.ATTACK | Sim.DOWN), func(_i): return Sim.BLOCK, 60)
	ok(s.f[1].leg_wound, "guarda alta nao segura corte baixo")
	s = fresh(); ev = play(s, tap.call(Sim.ATTACK | Sim.DOWN), func(_i): return Sim.BLOCK | Sim.DOWN, 60)
	ok(s.f[1].wounds == 0, "guarda baixa segura corte baixo")
	s = fresh(); play(s, tap.call(Sim.ATTACK), none, 2)
	var w: int = s.f[0].wind
	s = fresh(); ev = play(s, tap.call(Sim.ATTACK), func(i): return Sim.BLOCK if i >= w - 3 else 0, 60)
	ok("parry" in types(ev), "bloqueio na hora certa apara")
	s = fresh(); ev = play(s, tap.call(Sim.ATTACK | Sim.UP), func(i): return (Sim.DODGE | Sim.UP) if i > 22 and i < 26 else 0, 80)
	ok(s.f[1].wounds == 0 and s.f[1].grazes == 0, "passo lateral escapa do corte alto")
	s = fresh(); s.f[1].x = 4.0; play(s, func(_i): return Sim.pack(0, Vector2(0.5, 0.5)), none, 20)
	var fast := Vector2(s.f[0].vel.x, s.f[0].vel.y)
	ok(fast.x > 0.004 and fast.y > 0.004, "direcional livre anda na diagonal")
	s = fresh(); s.f[1].x = 4.0; play(s, func(_i): return Sim.pack(0, Vector2(0.15, 0.15)), none, 20)
	ok(s.f[0].vel.length() > 0.0 and s.f[0].vel.length() < fast.length() * 0.7, "pouco dedo, passo lento")
	s = fresh(); play(s, func(_i): return Sim.pack(0, Vector2(0, 1)), none, 200)
	ok(s.f[0].lane <= Sim.LANE_NEAR + 0.001 and s.distance() >= Sim.BODY_GAP - 0.02, "nao sai do chao de luta nem atravessa o rival")
	ok(absf(s.f[0].aim.y) > 0.1, "o corpo vira para o rival")
	s = fresh(); ev = play(s, tap.call(Sim.ATTACK), func(i): return (Sim.DODGE | Sim.UP) if i > 14 and i < 18 else 0, 70)
	ok(s.f[1].wounds == 1, "corte lateral pega o passo lateral")
	s = fresh(); ev = play(s, tap.call(Sim.ATTACK), tap.call(Sim.ATTACK), 60)
	ok("clash" in types(ev), "golpes juntos chocam as laminas")
	s = fresh(); play(s, func(i): return Sim.ATTACK if i % 56 < 2 else 0, func(_i): return Sim.BLOCK | Sim.RIGHT, 700)
	ok(s.f[0].stamina < 60, "atacar gasta folego")
	s = fresh(); ev = play(s, func(i): return Sim.ATTACK if i < 2 else (Sim.BLOCK if i > 4 and i < 9 else 0), none, 60)
	ok("feint" in types(ev) and s.f[1].wounds == 0, "finta cancela o golpe")
	var li := A.stats(bd("jian", "vento", 0).sword, "vento"); var he := A.stats(bd("montante", "pedra", 4).sword, "pedra")
	ok(li.time < he.time * 0.65 and he.cut > li.cut * 1.6, "leve %.2f/%.2f x pesada %.2f/%.2f (tempo/dano)" % [li.time, li.cut, he.time, he.cut])
	# folego: velocidade cai aos poucos e, cansado, uma acao de cada vez
	var walk := func(st: float, bits: int) -> float:
		var q := fresh(); q.f[0].x = 0.0; q.f[1].x = 3.0
		for i in 30: q.f[0].stamina = st; q.step(bits, 0)
		return absf(q.f[0].x)
	var ws := [100.0, 70.0, 45.0, 20.0, 1.0].map(func(st): return walk.call(st, Sim.LEFT))
	var falls := true
	for i in 4: falls = falls and ws[i + 1] < ws[i] - 0.02
	ok(falls and ws[4] < ws[0] * 0.6, "andar fica mais lento conforme o folego cai: %s" % [ws.map(func(v): return snappedf(v / ws[0], 0.01))])
	ok(walk.call(100.0, Sim.LEFT | Sim.BLOCK) > 0.1, "inteiro, recua com a guarda erguida")
	ok(walk.call(45.0, Sim.LEFT | Sim.BLOCK) < 0.04, "cansado, nao recua defendendo")
	var spd := func(st: float, bits: int) -> int:
		var q := fresh(); q.f[0].stamina = st; q.step(bits, 0); return q.f[0].dur
	ok(spd.call(30.0, Sim.ATTACK) > spd.call(100.0, Sim.ATTACK), "golpe cansado demora mais")
	var fe := func(st: float) -> bool:
		var q := fresh(); var out := false
		for i in 12:
			q.f[0].stamina = st; q.step(Sim.ATTACK if i < 2 else (Sim.BLOCK if i > 3 else 0), 0)
			out = out or "feint" in types(q.events)
		return out
	ok(fe.call(90.0) and not fe.call(40.0), "cansado, nao finta")
	# tempo para reagir: uma pessoa ve, entende e aperta em uns 18 quadros (300 ms, ja' com o atraso da tela)
	for who in [["gladio", 0], ["jian", 0], ["katana", 2], ["montante", 4]]:
		for dir in [0, Sim.UP, Sim.DOWN, Sim.RIGHT]:
			var q := fresh(bd(who[0], "livre", who[1]), bd("katana", "livre"))
			play(q, tap.call(Sim.ATTACK | dir), none, 2)
			var wd: int = q.f[0].wind
			var g := [0, 0]
			for m in 2:
				q = fresh(bd(who[0], "livre", who[1]), bd("katana", "livre"))
				var low := Sim.DOWN if dir == Sim.DOWN else 0
				var act: int = (Sim.BLOCK | low) if m == 0 else (Sim.DODGE | Sim.RIGHT)
				play(q, tap.call(Sim.ATTACK | dir), func(i): return act if (i >= 18 if m == 0 else (i >= maxi(18, wd - 11) and i < maxi(18, wd - 11) + 3)) else 0, 90)
				g[m] = q.f[1].wounds
			ok(g[0] == 0 and g[1] == 0, "da' tempo de defender e esquivar: %s golpe %d chega em %d quadros" % [who[0], dir, wd])
	# raspao: a esquiva atrasada so' risca, o corpo fica mais lento, e nao conta como ferida
	s = fresh(); play(s, tap.call(Sim.ATTACK | Sim.UP), none, 2)
	var wo: int = s.f[0].wind
	s = fresh(); ev = play(s, tap.call(Sim.ATTACK | Sim.UP), func(i): return (Sim.DODGE | Sim.RIGHT) if i >= wo - 3 and i < wo else 0, 90)
	ok("graze" in types(ev) and s.f[1].wounds == 0 and s.f[1].grazes == 1 and s.f[1].pace() < 0.95, "esquiva atrasada pega de raspao e deixa lento")
	# mesmo resultado com as mesmas entradas
	var h := []
	for k in 2:
		var q := fresh(bd("sabre"), bd("longa", "rio")); var b0 := Bot.new(); var b1 := Bot.new(); b0.setup(2, 0, 5); b1.setup(2, 1, 9)
		for i in 3000: q.step(b0.think(q), b1.think(q))
		h.append([q.f[0].x, q.f[1].x, q.f[0].wins, q.f[1].wins, q.clock])
	ok(h[0] == h[1], "simulacao deterministica")
	if "balance" in OS.get_cmdline_user_args(): balance()
	else: levels(150)
	# aparência: save antigo vira partes, e nada fora da lista sobrevive
	var old := {"sex": "female", "skin": 2.0, "hair": "long", "hair_color": 3.0, "beard": "none", "top": "plate", "top_color": 4.0, "inner_color": 1.0, "bottom": "slim", "bottom_color": 7.0, "shoes": "greaves", "shoes_color": 6.0, "head": "none", "cape": "none", "cape_color": 5.0, "arms": "full", "extra": "scarf", "extra_color": 3.0}
	var nw := A.fix(A.migrate_look(old), A.default_look())
	ok(nw.top == "plate" and nw.bottom == "faulds" and nw.head == "scarf" and nw.head_color == 3 and nw.hair == "long" and not nw.has("cape"), "aparencia antiga migra")
	ok(A.fix(A.migrate_look(nw), A.default_look()) == nw, "migrar de novo nao muda nada")
	var junk := A.fix({"top": "xx", "bottom": 3, "skin": 99.0, "sex": "?", "mark": "zz"}, A.default_look())
	ok(junk.top == "kosode" and junk.skin == A.SKIN_TONES.size() - 1 and junk.sex == "male" and junk.mark == "none", "aparencia estragada volta ao valido")
	var sw := A.fix({"blade": "katana", "engrave": 99.0, "ink": -4.0}, A.default_sword())
	ok(sw.engrave == A.OWN and sw.ink == 0 and sw.scab == 0, "espada antiga ganha as partes novas")
	var E = load("res://view/engrave.gd")
	var strokes := [[Vector2(3, 4), Vector2(200, 30)], [Vector2(9, 9)]]
	ok(E.decode(E.encode(strokes)) == strokes, "desenho da lamina vai e volta")
	ok(E.decode("a,b 9;;,,, 5,x").is_empty() and E.decode("999,-7")[0][0] == Vector2(256, 0), "desenho estragado nao derruba")
	for rv in load("res://game/rivals.gd").LIST:
		ok(A.fix(rv.look, A.default_look()) == rv.look and A.fix(rv.sword, A.default_sword()) == rv.sword, "rival %s com pecas validas" % rv.name)
	var Ar = load("res://view/arena.gd")
	for id in Ar.ORDER:
		ok(FileAccess.file_exists("res://assets/audio/amb_%s.ogg.import" % Ar.AMB.get(id, id)) and FileAccess.file_exists("res://assets/scenes/%s_vista.webp.import" % id), "lugar %s completo" % id)
	print("FALHAS: %d" % fails); quit(fails)

func duel(a, b, la, lb, sd) -> Array:
	var s := Sim.new(); s.setup(a, b)
	var b0 := Bot.new(); var b1 := Bot.new(); b0.setup(la, 0, sd * 2 + 1); b1.setup(lb, 1, sd * 7 + 3)
	var n := 0
	while s.phase != Sim.Ph.MATCH_END and n < 60 * 240:
		s.step(b0.think(s), b1.think(s)); n += 1
		for e in s.events: graz += int(e.type == "graze")
	return [s.last_winner if s.phase == Sim.Ph.MATCH_END else -1, n / 60.0, s.round_no]

func levels(n: int) -> void:
	for p in [[1, 0], [2, 1], [3, 2]]:
		var w := 0; var t := 0.0; var bad := 0
		for i in n:
			var r := duel(bd(), bd(), p[0], p[1], i); w += int(r[0] == 0); t += r[1]; bad += int(r[0] < 0)
		print("      raspoes por partida %.1f" % (float(graz) / n)); graz = 0
		ok(w > n * 0.55 and bad == 0, "nivel %d vence nivel %d: %d%%, partida media %.0fs, sem fim %d" % [p[0], p[1], w * 100 / n, t / n, bad])

func balance() -> void:
	var score := {}; var cnt := {}; var builds := []
	for bl in A.BLADE_ORDER:
		for st in A.STYLE_ORDER:
			for w in [0, 2, 4]: builds.append([bl, st, w])
	var r := RandomNumberGenerator.new(); r.seed = 4
	for i in 2600:
		var a = builds[r.randi() % builds.size()]; var b = builds[r.randi() % builds.size()]
		var res := duel(bd(a[0], a[1], a[2]), bd(b[0], b[1], b[2]), 2, 2, i)
		for k in 3:
			for pr in [[a, 0], [b, 1]]:
				var key := str(pr[0][k]); cnt[key] = cnt.get(key, 0) + 1; score[key] = score.get(key, 0) + int(res[0] == pr[1])
	for k in cnt: print("%-10s %3d%%  (%d)" % [k, 100 * score[k] / cnt[k], cnt[k]])

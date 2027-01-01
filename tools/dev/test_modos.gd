extends SceneTree
## Os quatro modos, lutados ate' o fim por dois robos no jogo inteiro. tools/dev/t.sh tools/dev/test_modos.gd [modo]
const Bot = preload("res://sim/bot.gd")
const Sim = preload("res://sim/duel_sim.gd")
const Arsenal = preload("res://sim/arsenal.gd")
const Visual = preload("res://real/visual.gd")
var bad := 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		bad += 1
		print("FALHA ", what)


func _wait(k: int) -> void:
	for i in k:
		await process_frame


func _strike(d: Node3D, i: int) -> void:
	d.sim.events.clear()
	d.sim._land(i)
	for e: Dictionary in d.sim.events:
		d._event(e)


## Luta ate' acabar; devolve o que aconteceu.
func _fight(m: Node, lv_me: int, lv_foe: int, sd: int) -> Dictionary:
	var d: Node3D = m.duel
	d.demo = Bot.new()
	d.demo.setup(lv_me, 0, sd)
	d.bot.setup(lv_foe, 1, sd)
	var o := {"grazes": 0, "hits": 0, "fatal": 0, "rounds": 1, "swords": [], "frames": 0}
	var was: int = d.sim.round_no
	o.swords.append([str(d.sim.f[0].stats), str(d.sim.f[1].stats)])
	while is_instance_valid(d) and d == m.duel and m.pausebox == null and o.frames < 60 * 240:
		o.frames += 1
		for e: Dictionary in d.sim.events:
			if not e.has("lido"):
				e.lido = true
				o.grazes += int(e.type == "graze")
				o.hits += int(e.type == "hit")
				o.fatal += int(e.type == "hit" and e.fatal)
		if d.sim.round_no != was and d.sim.phase_t > 2:
			was = d.sim.round_no
			o.rounds += 1
			o.swords.append([str(d.sim.f[0].stats), str(d.sim.f[1].stats)])
			for i in 2:
				_check(str(d.sim.f[i].stats) == str(Arsenal.stats(Visual.sword(d.rigs[i].visual), "livre")), "a espada na mao e' a da conta")
				_check(d.rigs[i].sword.is_inside_tree() and not d.rigs[i].sword.is_queued_for_deletion(), "espada na mao")
		await process_frame
	return o


func _initialize() -> void:
	await process_frame
	var so := OS.get_cmdline_user_args()
	var m: Node = load("res://real/main.tscn").instantiate()
	m.force = {"level": 0, "place": "campo"}
	root.add_child(m)
	await _wait(60)
	for id: String in ["tres", "um", "sorte", "seguido"]:
		if not so.is_empty() and not id in so:
			continue
		m.cfg.mode = id
		m.cfg.bot = 1
		m.fight()
		await _wait(50)
		if id != "seguido":
			var o := await _fight(m, 2, 1, 11)
			print(id, " assaltos ", o.rounds, " golpes ", o.hits, " fatais ", o.fatal, " raspoes ", o.grazes, " quadros ", o.frames)
			_check(m.pausebox != null, id + ": chegou ao fim")
			_check(o.rounds == 1 if id == "um" else o.rounds in [2, 3], id + ": assaltos")
			_check(o.fatal == o.rounds, id + ": uma morte por assalto")
			if id == "um":
				_check(o.hits == 1 and o.grazes == 0, "um: o primeiro acerto acabou com a luta")
			if id == "sorte":
				_check(o.swords[0] != o.swords[1], "sorte: espadas novas no segundo assalto")
				_check(str(Visual.sword(m.me)) == str(Visual.sword(Visual.fix(m.Save.data.get("visual")))) if m.Save.data.get("visual") else true, "sorte: a espada do jogador continua guardada")
			else:
				_check(o.swords.all(func(s: Array) -> bool: return s == o.swords[0]), id + ": a mesma espada do comeco ao fim")
			continue
		m.Save.data.best = {}
		var foes := []
		for k in 2: # vence duas, perde a terceira
			foes.append(str(m.foe))
			var d: Node3D = m.duel
			d.sim.f[1].stamina = 5.0
			await _wait(20)
			d.sim.f[1].state = Sim.St.STAGGER
			d.sim.f[0].attack = "over"
			d.sim.f[0].power = 2.0
			_strike(d, 0)
			for i in 900:
				if m.duel != d:
					break
				await process_frame
			_check(m.duel != d and m.streak == k + 1 and m.pausebox == null, "seguido: emendou na luta %d" % (k + 2))
			await _wait(50)
		_check(foes[0] != foes[1], "seguido: rival novo")
		_check(m.duel.sim.need == 1 and m.duel.hud.tag.ends_with("2"), "seguido: placar na tela")
		m.duel.sim.f[1].attack = "over"
		m.duel.sim.f[1].power = 2.0
		_strike(m.duel, 1)
		for i in 900:
			if m.pausebox:
				break
			await process_frame
		_check(m.pausebox != null and m.Save.data.best.get("1") == 2, "seguido: acabou na derrota e guardou o recorde")
		m.fight()
		await _wait(50)
		_check(m.streak == 0, "seguido: de novo comeca do zero")
	print("FALHAS: ", bad)
	quit()

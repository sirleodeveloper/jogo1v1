extends SceneTree
## Toques simulados chegam ao duelo? E o tamanho das áreas nas telas compridas de celular?
const Sim = preload("res://sim/duel_sim.gd")
var fails := 0
func ok(c, n): print(("ok    " if c else "FALHA ") + n); if not c: fails += 1
func _initialize(): run()
func t(i, p, on):
	var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = on; root.push_input(e, true)
func dr(i, p):
	var e := InputEventScreenDrag.new(); e.index = i; e.position = p; root.push_input(e, true)
func fr(n): for i in n: await process_frame
func run():
	for sz in [Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(1280, 800)]:
		root.size = sz; root.content_scale_size = Vector2i(1280, 720)
		var m = load("res://game/main.tscn").instantiate(); root.add_child(m); await fr(5)
		m.Save.data.seen_help = true
		m.fight({"mode": "training", "rival": m.random_build(), "name": "Parceiro", "level": 1, "arena": "colina"}); await fr(140)
		var tc = m.duel.touch; var s: Vector2 = tc.size
		var ins := true
		for b in tc.buttons: ins = ins and Rect2(Vector2.ZERO, s).grow(-b.r).has_point(b.pos)
		ok(ins and s.x >= 1279, "%s: botoes dentro da tela %s" % [sz, s])
		while m.duel.sim.phase == Sim.Ph.INTRO: await process_frame
		var x0: float = m.duel.sim.f[0].x
		t(0, tc.stick_home, true); dr(0, tc.stick_home + Vector2(70, 5)); await fr(25)
		ok(m.duel.sim.f[0].x > x0 + 0.3, "arrastar para a direita anda")
		dr(0, tc.stick_home + Vector2(3, -70)); await fr(2); t(1, tc.buttons[0].pos, true); await fr(4)
		ok(m.duel.sim.f[0].state == Sim.St.ATTACK and m.duel.sim.f[0].attack == "over", "cima + atacar com dois dedos = corte alto")
		t(1, tc.buttons[0].pos, false); t(0, tc.stick_home, false); await fr(90)
		t(2, tc.buttons[1].pos, true); await fr(5)
		ok(m.duel.sim.f[0].state == Sim.St.BLOCK, "bloquear"); t(2, tc.buttons[1].pos, false); await fr(20)
		t(3, tc.buttons[2].pos, true); await fr(5); ok(m.duel.sim.f[0].state == Sim.St.DODGE, "esquivar"); t(3, tc.buttons[2].pos, false)
		m._pause(true); var c: int = m.duel.sim.clock; await fr(20); ok(m.duel.sim.clock == c, "pausa para o duelo"); m._pause(false)
		await fr(5); ok(m.duel.sim.clock > c, "continuar volta ao duelo")
		m.queue_free(); await fr(3)
	print("FALHAS: %d" % fails); quit(fails)

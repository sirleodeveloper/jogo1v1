extends Node
var slow_shot := true
## Percorre as telas e tira fotos: snap.sh res://tools/dev/tour.tscn -- pasta [telas|luta|campanha]
func _ready():
	var a := OS.get_cmdline_user_args()
	var dir: String = a[0]
	var m = load("res://game/main.tscn").instantiate(); add_child(m)
	m.Save.data.seen_help = true
	m.Save.data.sword = m.Save.Arsenal.default_sword()
	await wait(1.0)
	if a[1] == "telas":
		m.menu(); await wait(1.2); await shot(dir + "/01_menu.png")
		m.Save.data.sword.engrave = 2
		for k in 7: m.part = k; m.look_screen(); await wait(1.4); await shot(dir + "/02_parte%d.png" % k)
		m.sword_tab = 1; m.Save.data.sword.engrave = 6; m.Save.data.sword.drawing = "10,16 40,8 70,24 100,8 130,24 160,8 190,24 220,16"; m.look_screen(); await wait(1.0); await shot(dir + "/03_desenho.png")
		m.sword_tab = 2; m.look_screen(); await wait(0.5); await shot(dir + "/03_cores.png")
		m.sword_tab = 3; m.look_screen(); await wait(1.0); await shot(dir + "/03_estilo.png")
		m.Save.data.journey = 2
		m.journey(); await wait(1.2); await shot(dir + "/05_campanha.png")
		m.training(); await wait(1.0); await shot(dir + "/06_treino.png")
		m.help(); await wait(0.6); await shot(dir + "/07_como_lutar.png")
		m.options(); await wait(0.6); await shot(dir + "/08_configuracao.png")
	else:
		var Bot = load("res://sim/bot.gd")
		var i := int(a[2]) if a.size() > 2 else 0
		if a[1] == "treino": m.fight({"mode": "training", "rival": m.random_build(), "name": "Parceiro", "level": 1, "arena": "colina"})
		else: m._rival_intro(i)
		await wait(0.6)
		m.duel.demo = Bot.new(); m.duel.demo.setup(3, 0, 77 + i)
		var seen := {}
		slow_shot = false
		var n := 0
		while n < 6000 and is_instance_valid(m.duel) and m.duel.end_t <= 0.0:
			await get_tree().process_frame; n += 1
			for e in m.duel.sim.events:
				var k: String = e.type + ("!" if e.get("fatal", false) else "")
				if k in ["hit!", "block", "parry", "clash", "fight", "whoosh", "guard_break", "hit"] and not seen.has(k):
					seen[k] = 1; await shot(dir + "/%s%d_%s.png" % [a[1], i, k.replace("!", "_fatal")])
					if k == "hit!": await wait(1.5); await shot(dir + "/%s%d_queda.png" % [a[1], i])
			if a[1] == "treino" and n > 600: break
		await wait(5.0); await shot(dir + "/%s%d_fim.png" % [a[1], i])
		print("desenhos ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " triangulos ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		print("placar ", m.duel.sim.f[0].wins, "x", m.duel.sim.f[1].wins)
	get_tree().quit()
# desenho desligado enquanto espera: depende de --fixed-fps 60 (ver snap.sh); remova se o jogo passar a usar GPUParticles
func wait(s):
	RenderingServer.render_loop_enabled = false
	for i in int(s * 60): await get_tree().process_frame
func shot(p):
	RenderingServer.render_loop_enabled = true
	for i in (5 if slow_shot else 2): await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(p)
	RenderingServer.render_loop_enabled = false

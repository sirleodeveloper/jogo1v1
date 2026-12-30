extends Node
## Abre, luta, pausa, sai e troca de tela sem parar, medindo o que fica preso na memória.
## snap.sh res://tools/dev/stress.tscn -- [voltas] [semente]
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	seed(int(a[1]) if a.size() > 1 else 1)
	var m = load("res://game/main.tscn").instantiate()
	add_child(m)
	m.Save.data.seen_help = true
	var Bot = load("res://sim/bot.gd")
	await wait(30)
	for i in int(a[0]) if a.size() > 0 else 6:
		m.look_screen(); await wait(3)
		for k in 4:
			m.Save.data.look.merge(m._random_look(), true); m._refresh_rig(); await wait(2)
		m.forge(); await wait(3); m.style_screen(); await wait(3); m.journey(); await wait(2); m.quick(); await wait(3)
		m.fight({"mode": "quick", "rival": m.random_build(), "name": "x", "level": i % 4, "arena": m.Arena.ORDER[i % 5]})
		await wait(40)
		m.duel.demo = Bot.new(); m.duel.demo.setup(3, 0, i)
		m._pause(true); await wait(3); m._pause(false)
		var n := 0
		while n < 1500 and m.duel and m.duel.end_t < 0.0:
			await get_tree().process_frame; n += 1
		await wait(260 if i % 2 == 0 else 20)
		m._cut(m.menu); await wait(40)
		print("volta %d  objetos %d  nos %d  orfaos %d  recursos %d  mem %.1f MB  textura %.1f MB  malha %.2f MB" % [i, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1e6, Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1e6])
	get_tree().quit()
func wait(n: int) -> void:
	for i in n: await get_tree().process_frame

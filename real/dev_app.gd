extends Node
## Percorre o app: menu, luta ate' o fim, de novo, pausa, menu. "fotos=/pasta" fotografa (Vulkan, --fixed-fps 60).
const Bot = preload("res://sim/bot.gd")
var m: Node
var out := ""
var bad := 0


func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("fotos="):
			out = a.trim_prefix("fotos=")
	m = load("res://real/main.tscn").instantiate()
	add_child(m)
	if out != "":
		await _photos()
		return
	await _wait(90)
	_ok("menu", m.home and m.duel != null)
	await _photo("app_menu")
	for r in 2:
		m.fight()
		await _wait(60)
		_ok("luta", not m.home and m.duel.hud != null)
		m.duel.demo = Bot.new()
		m.duel.demo.setup(2, 0, 5 + r)
		if r == 0:
			await _wait(100)
			await _photo("app_luta")
		var n := 0
		while m.pausebox == null and n < 60 * 90:
			n += 1
			await get_tree().process_frame
		_ok("fim em %d quadros" % n, m.pausebox != null)
		if r == 0:
			await _photo("app_fim")
	m.fight()
	await _wait(60)
	m._pause()
	_ok("pausa", get_tree().paused)
	m.menu()
	await _wait(60)
	_ok("volta ao menu", m.home and not get_tree().paused)
	print("nos ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT), " orfaos ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	print("FALHAS: ", bad)
	get_tree().quit()


func _ok(n: String, v: bool) -> void:
	print("ok    " if v else "FALHA ", n)
	bad += 0 if v else 1


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _photo(n: String) -> void:
	if out == "":
		return
	m.process_mode = Node.PROCESS_MODE_DISABLED
	RenderingServer.render_loop_enabled = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
	RenderingServer.render_loop_enabled = false
	m.process_mode = Node.PROCESS_MODE_INHERIT


## Sem placa de video cada quadro leva segundos: a luta anda por codigo e so' as fotos sao desenhadas.
func _photos() -> void:
	await _wait(40)
	m.fade.color.a = 0.0
	await _photo("app_menu")
	m.fight()
	await _wait(14)
	m.fade.color.a = 0.0
	m.duel.demo = Bot.new()
	m.duel.demo.setup(2, 0, 5)
	for i in 230:
		m.duel._process(1.0 / 60.0)
	await _photo("app_luta")
	var n := 0
	while m.pausebox == null and n < 6000:
		n += 1
		m.duel._process(1.0 / 60.0)
	await _photo("app_fim")
	get_tree().quit()

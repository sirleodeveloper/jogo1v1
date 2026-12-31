extends Node
## Luta de verdade com a camera do jogo; fotografa um exemplo de cada estado e a queda (so' para trabalhar).
## Primeiro sem tela (--headless), para descobrir os quadros; depois com tela e so-esses=n,n,... (o pano so' anda perto deles).
## godot --fixed-fps 60 res://real/dev_luta.tscn -- saida.png semente [liso]   ("liso" desliga a simulacao do pano)
const Bot = preload("res://sim/bot.gd")
const Sim = preload("res://sim/duel_sim.gd")
const W := 640
const H := 300


func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	var a := OS.get_cmdline_user_args()
	if a.has("liso"):
		load("res://real/pano.gd").use = false
	get_window().size = Vector2i(W, H)
	seed(int(a[1]))
	var only := []
	for x in a:
		if x.begins_with("so="):
			only = Array(x.trim_prefix("so=").split(",")).map(func(q: String) -> int: return int(q))
	var dry := DisplayServer.get_name() == "headless"
	var m: Node = load("res://real/main.tscn").instantiate()
	add_child(m)
	for i in 6:
		await get_tree().process_frame
	seed(int(a[1]))
	m.fight()
	for i in 14:
		await get_tree().process_frame
	m.fade.color.a = 0.0
	if a.has("leve"):
		load("res://real/quality.gd").apply(get_tree(), 0)
	m.duel.demo = Bot.new()
	m.duel.demo.setup(2, 0, int(a[1]))
	var shots := []
	var seen := {}
	var dead := -1
	m.process_mode = Node.PROCESS_MODE_DISABLED # sem placa de video cada quadro leva segundos: a luta anda por codigo
	for n in 2400:
		if m.duel and m.duel.pano and not only.is_empty():
			var near: bool = only.any(func(q: int) -> bool: return n > q - 45 and n <= q)
			if near and not m.duel.pano.ok:
				for r in m.duel.rigs:
					r.restart = true
			m.duel.pano.ok = near
		m.duel._process(1.0 / 60.0)
		if n % 60 == 0:
			print("quadro ", n, " ", Time.get_ticks_msec() / 1000, " s")
		var tag := ""
		for i in 2:
			var o = m.duel.sim.f[i]
			var key := "%d %d" % [o.state, i]
			if o.state == Sim.St.DEAD and dead < 0:
				dead = n
				print("99 caiu ", i)
			var ripe: bool = o.t >= (int(o.wind) + 3 if o.state == Sim.St.ATTACK else 6)
			if ripe and dead < 0 and not seen.has(key) and shots.size() < 8:
				seen[key] = true
				tag = "%s q%d t%d" % [Sim.St.keys()[o.state], n, o.t]
		if dead >= 0 and n - dead in [8, 26, 60, 150]:
			tag = "queda +%d" % (n - dead)
		if tag != "":
			print(shots.size(), " ", tag, " n=", n)
			if dry:
				shots.append(null)
				continue
			RenderingServer.render_loop_enabled = true
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			im.resize(W, H)
			shots.append(im)
			RenderingServer.render_loop_enabled = false
		if dead >= 0 and n - dead > 151:
			break
	if dry:
		get_tree().quit()
		return
	var sheet := Image.create(W * 3, H * ceili(shots.size() / 3.0), false, Image.FORMAT_RGB8)
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(0, 0, W, H), Vector2i(i % 3 * W, i / 3 * H))
	sheet.save_png(a[0])
	get_tree().quit()

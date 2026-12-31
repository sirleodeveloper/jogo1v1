extends Node
## A mesma cena em cada hora. -- pasta quadro horas(0,1,2.5) nivel. Numero quebrado = no meio da passagem.
func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	var a := OS.get_cmdline_user_args()
	load("res://game/save.gd").load_all()
	load("res://real/quality.gd").apply(get_tree(), int(a[3]))
	var C: GDScript = load("res://real/clima.gd")
	var k: Dictionary = load("res://real/main.gd").KATANA
	var d: Node3D = load("res://real/duel.gd").new()
	add_child(d)
	d.start({"sword": k, "style": "rio", "look": {}, "real": "ronin"}, {"sword": k.duplicate(), "style": "pedra", "look": {}, "real": "samurai"}, "capim", 2, false, 7)
	d.demo = load("res://sim/bot.gd").new()
	d.demo.setup(2, 0, 11)
	d.set_process(false)
	d.arena.set_process(false)
	for i in int(a[1]):
		d._process(1.0 / 60.0)
		d.arena._process(1.0 / 60.0)
	for h in a[2].split(","):
		C.t = float(h)
		d.arena._hour()
		if d.arena.flare: d.arena.flare.set_shader_parameter("power", d.arena.now.flare * 0.8)
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/h%s.png" % [a[0], h])
		print("foto ", h, " ", d.arena.now.name)
		RenderingServer.render_loop_enabled = false
	get_tree().quit()

extends Node
## Fotos de perto dos pes em movimento. -- pasta quadros(1,2,3) lutador
const Duel = preload("res://real/duel.gd")
func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	var a := OS.get_cmdline_user_args()
	load("res://game/save.gd").load_all()
	load("res://real/quality.gd").apply(get_tree(), 3)
	var k: Dictionary = load("res://real/main.gd").KATANA
	var d: Node3D = Duel.new()
	add_child(d)
	d.start({"sword": k, "style": "rio", "look": {}, "real": "ronin"}, {"sword": k.duplicate(), "style": "pedra", "look": {}, "real": "samurai"}, "capim", 2, false, 7)
	d.demo = load("res://sim/bot.gd").new()
	d.demo.setup(2, 0, 11)
	d.set_process(false)
	d.arena.set_process(false)
	var n := 0
	for q in a[1].split(","):
		while n < int(q):
			d._process(1.0 / 60.0)
			d.arena._process(1.0 / 60.0)
			n += 1
		var h: Vector3 = d.rigs[int(a[2])].hips_world()
		d.cam.position = h + Vector3(0.5, 0.55, 2.6)
		d.cam.look_at(h + Vector3(0.0, 0.32, 0))
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/p%s.png" % [a[0], q])
		print("foto ", q, " estado ", d.sim.f[int(a[2])].state)
		RenderingServer.render_loop_enabled = false
	get_tree().quit()

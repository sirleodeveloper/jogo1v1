extends Node
## Fotos de uma luta entre robos, sem medir tempo: -- nivel=3 quadros=100,250 pasta=/x [perto] [semente=11] [menu]
const Duel = preload("res://real/duel.gd")


func _ready() -> void:
	RenderingServer.render_loop_enabled = false # so' desenha nas fotos; Vulkan por software e' lento. Usar com --fixed-fps
	var o := {"nivel": "3", "quadros": "100", "pasta": "/tmp", "semente": "11"}
	for a in OS.get_cmdline_user_args():
		var p := a.split("=")
		o[p[0]] = p[1] if p.size() > 1 else "1"
	load("res://game/save.gd").load_all()
	var q: GDScript = load("res://real/quality.gd")
	q.apply(get_tree(), int(o.nivel))
	if q.now().px < 1080:
		get_viewport().scaling_3d_scale = q.now().px / 1080.0
	var k: Dictionary = load("res://real/main.gd").KATANA
	var d: Node3D = Duel.new()
	add_child(d)
	d.start({"sword": k, "style": "rio", "look": {}, "real": "ronin"}, {"sword": k.duplicate(), "style": "pedra", "look": {}, "real": "samurai"}, "capim", 2, false, 7)
	d.demo = load("res://sim/bot.gd").new()
	d.demo.setup(2, 0, int(o.semente))
	d.process_mode = Node.PROCESS_MODE_DISABLED
	if o.has("dura"):
		d.arena.sun.light_angular_distance = 0.0
	if o.has("semsombra"):
		d.arena.sun.shadow_enabled = false
	var n := 0
	for s: String in o.quadros.split(","):
		while n < int(s):
			d._process(1.0 / 60.0)
			d.arena._process(1.0 / 60.0)
			n += 1
		if o.has("perto"):
			var h: Vector3 = (d.rigs[0].global_position + d.rigs[1].global_position) * 0.5
			d.cam.position = h + Vector3(0.0, 1.25, 3.4)
			d.cam.look_at(h + Vector3(0, 0.95, 0))
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await RenderingServer.frame_post_draw
		print("sol aberto ", d.arena.flare.get_shader_parameter("power") if d.arena.flare else -1, " cam ", d.cam.global_position)
		get_viewport().get_texture().get_image().save_png("%s/f%s.png" % [o.pasta, s])
		print("foto ", s)
		RenderingServer.render_loop_enabled = false
	get_tree().quit()

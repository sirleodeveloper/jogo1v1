extends Node
## Fotos do teste: godot --fixed-fps 60 res://real/dev_shot.tscn -- pasta quadros=30,90 cam=wide,ronin,samurai,ronin_rosto,samurai_rosto
## So' desenha na hora da foto (precisa de --fixed-fps): sem placa de video cada quadro leva segundos.
const Duel = preload("res://real/duel.gd")
const Save = preload("res://game/save.gd")
const Bot = preload("res://sim/bot.gd")
var d: Node3D
var n := 0
var want := []
var cams := ["wide"]
var out := "/tmp"
var t0 := 0
var busy := false


func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("quadros="):
			want = Array(a.trim_prefix("quadros=").split(",")).map(func(x: String) -> int: return int(x))
		elif a.begins_with("cam="):
			cams = Array(a.trim_prefix("cam=").split(","))
		elif a.begins_with("/"):
			out = a
	Save.load_all()
	var k := {"blade": "katana", "length": 2, "weight": 2, "guard": 0, "hilt": 2, "pommel": 0, "metal": 1, "fitting": 0, "wrap": 0, "engrave": 0, "ink": 0, "scab": 2, "weave": 0, "drawing": ""}
	d = Duel.new()
	add_child(d)
	d.start({"sword": k, "style": "rio", "look": {}, "real": "ronin"}, {"sword": k.duplicate(), "style": "pedra", "look": {}, "real": "samurai"}, "capim", 2, false, 7)
	d.demo = Bot.new()
	d.demo.setup(2, 0, 11)
	t0 = Time.get_ticks_msec()


func _process(_d: float) -> void:
	if busy:
		return
	n += 1
	if n in want:
		busy = true
		_shoot()


func _shoot() -> void:
	d.process_mode = Node.PROCESS_MODE_DISABLED
	var xf: Transform3D = d.cam.transform
	RenderingServer.render_loop_enabled = true
	for mode: String in cams:
		d.cam.transform = xf
		d.cam.fov = 32
		if mode != "wide":
			var i := 1 if mode.begins_with("samurai") else 0
			var h: Vector3 = d.rigs[i].global_position + Vector3(0, 1.0, 0)
			var f: float = 1.0 - 2.0 * i
			if mode.ends_with("rosto"):
				h.y = 1.38
				h.x += 0.05 * f
				d.cam.position = h + Vector3(0.75 * f, 0.02, 1.15)
				d.cam.fov = 26
			else:
				d.cam.position = h + Vector3(0.7 * f, 0.10, 3.4)
			d.cam.look_at(h)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%03d.png" % [out, mode, n])
	print("foto ", n, " ", Time.get_ticks_msec() - t0, " ms, tri ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " video ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576)
	RenderingServer.render_loop_enabled = false
	d.cam.transform = xf
	d.cam.fov = 32
	d.process_mode = Node.PROCESS_MODE_INHERIT
	busy = false
	if n == want[-1]:
		get_tree().quit()

extends Node
## Fotos da abertura (so' para trabalhar). godot --fixed-fps 60 --resolution 1600x720 res://real/dev_abertura.tscn -- pasta 0.3,0.5 (segundos depois que a espada entra; negativo = tempo do nome)


func _ready() -> void:
	RenderingServer.render_loop_enabled = false # usar com --fixed-fps
	var a := OS.get_cmdline_user_args()
	var m: Node = load("res://real/main.tscn").instantiate()
	add_child(m)
	var o: Node = null
	while o == null:
		await get_tree().process_frame
		for c: Node in m.find_children("*", "Control", true, false):
			if c.get_script() == load("res://real/abertura.gd"):
				o = c
	for w: String in a[1].split(","):
		var f := w.to_float()
		while is_instance_valid(o) and (o.t < -f if f < 0.0 else o.s < f):
			await get_tree().process_frame
		RenderingServer.render_loop_enabled = true
		for i in 2:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/ab_%s.png" % [a[0], w])
		RenderingServer.render_loop_enabled = false
	print("foto fim t=", o.t if is_instance_valid(o) else -1.0)
	get_tree().quit()

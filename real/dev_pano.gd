extends Node
## Custo so' da simulacao do pano: tempo de um quadro com 0 e com 90 passadas. (so' para trabalhar)
const Pano = preload("res://real/pano.gd")


func _ready() -> void:
	var p := Pano.new()
	add_child(p)
	p.setup(["kimono_m", "armadura_m"])
	for i in 3:
		await RenderingServer.frame_post_draw
	for f in 2:
		p.data[f * Pano.BODY + Pano.BODY - 1] = 1.0
		p.fresh[f] = false
	for r in 3:
		for n in [0, 90]:
			await RenderingServer.frame_post_draw
			var t := Time.get_ticks_usec()
			for i in n:
				p.dts = [1 / 60.0, 1 / 60.0]
				p.run()
			for i in 3:
				await RenderingServer.frame_post_draw
			print("passadas ", n, ": ", (Time.get_ticks_usec() - t) / 1000, " ms")
	get_tree().quit()

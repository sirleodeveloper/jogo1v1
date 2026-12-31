extends Node
## O caminho do celular: menu, trocar visual, lutar; varias lutas seguidas com foto de cada uma. (so' para trabalhar)
## godot --fixed-fps 60 res://real/dev_fluxo.tscn -- saida_ lugar visual_json rival_json;rival_json;...
const Visual = preload("res://real/visual.gd")
const Clima = preload("res://real/clima.gd")


func _wait(k: int) -> void:
	for i in k:
		await get_tree().process_frame


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var m: Node = load("res://real/main.tscn").instantiate()
	m.force = {"level": 2, "res": 0.65}
	add_child(m)
	var rs := RenderingServer
	await _wait(30)
	m.me = Visual.fix(JSON.parse_string(a[2]))
	m.telas.open("visual")
	for i in 2:
		m.duel.recast(Visual.build(m.me), Visual.build(Visual.rival(3, i)))
		await _wait(2)
	var k := 0
	for r: String in a[3].split(";"):
		m.force.rival = Visual.fix(JSON.parse_string(r))
		m.cfg.place = a[1]
		m.fight()
		rs.render_loop_enabled = false # precisa de --fixed-fps
		await _wait(50)
		rs.render_loop_enabled = true
		await _wait(6)
		await rs.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s%d.png" % [a[0], k])
		k += 1
	get_tree().quit()

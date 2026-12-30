extends Node3D
## Todas as pernas com a base aberta, de frente e de costas: snap.sh res://tools/dev/legs.tscn -- saida.png peitoral
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
func _ready():
	var args := OS.get_cmdline_user_args()
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = 1; e.environment.background_color = Color("8d8a84"); add_child(e)
	load("res://view/arena.gd").light("capim")
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 30; c.position = Vector3(0, 0.95, 9.0)
	for i in 18:
		var r := Rig.new(); add_child(r); r.position = Vector3(-3.6 + (i % 9) * 0.9, 1.05 if i < 9 else -1.15, 0)
		var L := A.default_look(); L.sex = "female" if i % 2 else "male"; L.top = args[1]; L.bottom = A.BOTTOMS[i % 9][0]; L.head = "none"; L.top_color = 4; L.bottom_color = 1
		r.setup({"sword": A.default_sword(), "look": L, "style": "pedra"}); r.rotation.y = 0.5 if i < 9 else 1.57
		var o := Sim.Fighter.new(); o.stats = A.stats(A.default_sword(), "rio")
		for n in 60: r.animate(o, 1.0, 1 / 60.0)
	for k in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(args[0]); get_tree().quit()

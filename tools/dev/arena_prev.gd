extends Node3D
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
const Ar = preload("res://view/arena.gd")
func _ready():
	var a := OS.get_cmdline_user_args()
	var ar := Ar.new(); add_child(ar); ar.build(a[1])
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 32; c.position = Vector3(0, 1.55, 7.2); c.rotation.x = -0.05
	for i in 2:
		var r := Rig.new(); add_child(r); r.position.x = -1.0 + 2.0 * i; r.rotation.y = PI / 2 * (1 - 2 * i)
		var rv: Dictionary = load("res://game/rivals.gd").LIST[Ar.ORDER.find(a[1]) % 5]
		var sw: Dictionary = rv.sword if i else A.default_sword(); var look: Dictionary = rv.look if i else A.default_look(); var st: String = rv.style if i else "rio"
		r.setup({"sword": sw, "look": look, "style": st}); var o := Sim.Fighter.new(); o.stats = A.stats(sw, st)
		for n in 60: r.animate(o, 1.0, 1 / 60.0)
		ar.reflect(r); ar.step(r.foot[0], r.rotation.y); ar.step(r.foot[1], r.rotation.y)
		if a.size() > 3 and a[3] == "vazio": r.hide()
	ar.contact(get_children().filter(func(n): return n is Rig and n.visible))
	for k in (20 if OS.get_environment("Q") == "" else int(OS.get_environment("Q"))): await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	get_viewport().get_texture().get_image().save_png(a[0]); get_tree().quit()

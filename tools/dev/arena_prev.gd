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
		var look := A.default_look(); 
		if i: look.sex = "female"; look.hair = "long"; look.top = "coat"; look.top_color = 3; look.bottom = "slim"; look.shoes = "boots"
		var sw := A.default_sword(); if i: sw.blade = "longa"; sw.guard = 1; sw.pommel = 1
		var st := "pedra" if i else "rio"
		r.setup({"sword": sw, "look": look, "style": st}); var o := Sim.Fighter.new(); o.stats = A.stats(sw, st)
		for n in 60: r.animate(o, 1.0, 1 / 60.0)
	ar.contact(get_children().filter(func(n): return n is Rig))
	if a.size() > 2: ar.set_full(false)
	for k in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[0]); get_tree().quit()

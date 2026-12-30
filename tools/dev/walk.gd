extends Node3D
## Tira de filme do andar: para a frente, para trás, de lado e em diagonal, com o par completo da lógica.
## tools/dev/snap.sh res://tools/dev/walk.tscn -- saida.png [lamina]
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
func _ready():
	var args := OS.get_cmdline_user_args(); var out: String = args[0]; var blade: String = args[1] if args.size() > 1 else "longa"
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = 1; e.environment.background_color = Color("8d8a82"); add_child(e)
	load("res://view/arena.gd").light("capim")
	var c := Camera3D.new(); add_child(c); c.current = true; c.projection = 1; c.size = 8.4; c.position = Vector3(0, 1.0, 20)
	var row := 0
	for way in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0.7, -0.7)]:
		var sw := A.default_sword(); sw.blade = blade
		var b := {"sword": sw, "look": A.default_look(), "style": "rio"}
		for col in 9:
			var sim := Sim.new(); sim.setup(b, b); sim.training = true
			while sim.phase == Sim.Ph.INTRO: sim.step(0, 0)
			var o = sim.f[0]; sim.f[1].x = 4.5
			o.x = -1.0 if way.x >= 0 else 2.0; o.lane = -0.9 if way.y > 0 else (0.55 if way.y < 0 else 0.0)
			var r = Rig.new(); add_child(r); r.setup(b)
			for n in 8 + col * 4:
				sim.step(Sim.pack(0, way), 0)
				r.position = Vector3(o.x, 0, o.lane); r.rotation.y = atan2(o.aim.x, o.aim.y); r.animate(o, 1.0, 1 / 60.0)
			r.position = Vector3(-6.2 + col * 1.55, 3.05 - row * 2.05, 0)
		row += 1
	for i in 3: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out); get_tree().quit()

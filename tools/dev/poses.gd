extends Node3D
## Folha de poses: tools/dev/snap.sh res://tools/dev/poses.tscn -- saida.png [estilo]
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
func _ready():
	var args := OS.get_cmdline_user_args()
	var style: String = args[1] if args.size() > 1 else "rio"
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = 1
	e.environment.background_color = Color("c9b196"); e.environment.ambient_light_source = 2; e.environment.ambient_light_color = Color("8a86b0"); e.environment.ambient_light_energy = 0.5
	add_child(e)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35, 30, 0); l.light_color = Color("ffe0b8"); l.light_energy = 0.9; add_child(l)
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 30; c.position = Vector3(0, 0.2, 13.4)
	var list := []
	for a in ["over", "side", "thrust", "low"]:
		for q in [0.6, 1.0, 1.4]: list.append([Sim.St.ATTACK, a, q])
	list.append_array([[Sim.St.IDLE, "", 0], [Sim.St.BLOCK, "h", 0], [Sim.St.BLOCK, "l", 0], [Sim.St.STAGGER, "", 0], [Sim.St.HURT, "a", 0], [Sim.St.HURT, "l", 0], [Sim.St.DEAD, "over", 22], [Sim.St.DEAD, "over", 80], [Sim.St.DEAD, "side", 22], [Sim.St.DEAD, "side", 80], [Sim.St.WIN, "", 0], [Sim.St.DODGE, "", 8]])
	var i := 0
	for d in list:
		var r := Rig.new(); add_child(r)
		var look := A.default_look(); look.sex = "female" if i % 2 else "male"; look.hair = "ponytail" if i % 2 else "short"
		var sw := A.default_sword(); sw.blade = A.BLADE_ORDER[i % 8]; sw.guard = i % 4; sw.hilt = 2 if style in ["pedra", "rio"] else 0; sw.pommel = i % 3
		r.position = Vector3(-5.2 + (i % 6) * 2.0, 1.75 - (i / 6) * 2.1, 0); r.rotation.y = PI / 2
		r.setup({"sword": sw, "look": look, "style": style})
		var o := Sim.Fighter.new(); o.stats = A.stats(sw, style); o.state = d[0]; o.wind = 18; o.act = 4; o.rec = 24; o.dur = 46; o.dodge_dir = Vector2(-1, 0)
		if o.state == Sim.St.IDLE: pass
		for z in 2:
			for n in 90:
				o.t = 30
				if o.state == Sim.St.ATTACK: o.attack = d[1]; o.t = int(18 * d[2]) if d[2] <= 1.0 else 26; o.wind = 18
				elif o.state == Sim.St.BLOCK: o.guard_low = d[1] == "l"
				elif o.state == Sim.St.DEAD: o.death = d[1]; o.t = mini(n, d[2])
				elif o.state == Sim.St.HURT: o.leg_wound = d[1] == "l"; o.t = 4
				elif o.state in [Sim.St.STAGGER, Sim.St.DODGE]: o.t = 8
				r.animate(o, 1.0, 1 / 60.0)
		i += 1
	for k in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(args[0]); get_tree().quit()

extends Node3D
## Folha de poses: tools/dev/snap.sh res://tools/dev/poses.tscn -- saida.png lamina [estilo] [look]
## Cada golpe é tocado do início ao quadro mostrado, como no jogo. Última linha: guarda, defesas, reações, quedas.
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
func _ready():
	var args := OS.get_cmdline_user_args()
	var blade: String = args[1] if args.size() > 1 else "longa"
	var style: String = args[2] if args.size() > 2 else "rio"
	seed(args[0].hash())
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = 1
	e.environment.background_color = Color("c9b196"); e.environment.ambient_light_source = 2; e.environment.ambient_light_color = Color("8a86b0"); e.environment.ambient_light_energy = 0.5
	add_child(e)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35, 30, 0); l.light_color = Color("ffe0b8"); l.light_energy = 0.9; add_child(l)
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 30; c.position = Vector3(0, -1.0, 21.5)
	var list := []
	for a in ["over", "side", "thrust", "low"]:
		for q in [0.35, 0.72, 0.88, 1.0, 1.25, 1.9, 2.6]: list.append([Sim.St.ATTACK, a, q])
	list.append_array([[Sim.St.IDLE, "", 30], [Sim.St.BLOCK, "", 12], [Sim.St.BLOCK, "over", 12], [Sim.St.BLOCK, "side", 12], [Sim.St.BLOCK, "low", 12], [Sim.St.STAGGER, "", 7], [Sim.St.DODGE, "", 7],
		[Sim.St.HURT, "over", 8], [Sim.St.HURT, "side", 8], [Sim.St.HURT, "thrust", 8], [Sim.St.HURT, "low", 8], [Sim.St.DEAD, "over", 22], [Sim.St.DEAD, "over", 80], [Sim.St.DEAD, "side", 80]])
	var i := 0
	for d in list:
		var r := Rig.new(); add_child(r)
		var look := A.default_look()
		if args.size() > 3: look = load("res://game/main.gd")._random_look()
		var sw := A.default_sword(); sw.blade = blade
		r.position = Vector3(-7.2 + (i % 7) * 2.4, 3.0 - (i / 7) * 1.75, 0); r.rotation.y = PI / 2; r.scale = Vector3.ONE * 0.82
		r.setup({"sword": sw, "look": look, "style": style})
		var o := Sim.Fighter.new(); o.stats = A.stats(sw, style); o.wind = 20; o.act = 4; o.rec = 26; o.dur = 50; o.dodge_dir = Vector2(-1, 0)
		for n in 60: r.animate(o, 1.0, 1 / 60.0)
		o.state = d[0]
		var last: int = int(20 * d[2]) if o.state == Sim.St.ATTACK else d[2]
		if o.state == Sim.St.ATTACK: o.attack = d[1]
		if o.state == Sim.St.BLOCK: o.guard_low = d[1] == "low"; r.incoming = d[1]
		if o.state in [Sim.St.STAGGER, Sim.St.HURT, Sim.St.DODGE]: o.dur = 24
		o.hurt_by = d[1]; o.death = d[1]
		for n in last + 1:
			o.t = n; r.animate(o, 1.0, 1 / 60.0)
		i += 1
	for k in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(args[0]); get_tree().quit()

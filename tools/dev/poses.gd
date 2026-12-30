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
	e.environment.background_color = Color("c9b196")
	add_child(e); load("res://view/arena.gd").light("capim")
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 30; c.position = Vector3(0, -1.0, 21.5)
	if args[1] in ["quedas", "ferido"]: c.fov = 22; c.position.y = 0.4
	var list := []
	for a in ["over", "side", "thrust", "low"]:
		for q in [0.35, 0.72, 0.88, 1.0, 1.25, 1.9, 2.6]: list.append([Sim.St.ATTACK, a, q])
	list.append_array([[Sim.St.IDLE, "", 30], [Sim.St.BLOCK, "", 12], [Sim.St.BLOCK, "over", 12], [Sim.St.BLOCK, "side", 12], [Sim.St.BLOCK, "low", 12], [Sim.St.STAGGER, "", 7], [Sim.St.DODGE, "", 7],
		[Sim.St.HURT, "over", 8], [Sim.St.HURT, "side", 8], [Sim.St.HURT, "thrust", 8], [Sim.St.HURT, "low", 8], [Sim.St.DEAD, "over", 22], [Sim.St.DEAD, "over", 80], [Sim.St.DEAD, "side", 80]])
	var cols := 7
	if blade == "quedas": # tira de filme: uma queda por linha
		blade = args[3] if args.size() > 3 else "katana"; list = []; cols = 9
		for a in ["over", "side", "thrust", "low"]:
			for q in [5, 12, 22, 34, 50, 66, 76, 88, 120]: list.append([Sim.St.DEAD, a, q])
	if blade == "ferido":
		blade = args[3] if args.size() > 3 else "longa"; list = []
		for w in ["arm", "leg"]:
			for q in [Sim.St.IDLE, Sim.St.BLOCK, Sim.St.IDLE, Sim.St.HURT]: list.append([q, "side" if w == "arm" else "low", 10 if q == Sim.St.HURT else 60, w, 1]); list.append([q, "side" if w == "arm" else "low", 10 if q == Sim.St.HURT else 60, w, -1])
	var i := 0
	for d in list:
		var r := Rig.new(); add_child(r)
		var look := A.default_look()
		if args.size() > 4: look = load("res://game/main.gd")._random_look()
		var sw := A.default_sword(); sw.blade = blade
		r.position = Vector3(-7.2 + (i % cols) * 14.4 / (cols - 1), 3.0 - (i / cols) * 1.75, 0); var fc: int = d[4] if d.size() > 4 else 1; r.rotation.y = PI / 2 * fc; r.scale = Vector3.ONE * 0.82
		r.setup({"sword": sw, "look": look, "style": style})
		var o := Sim.Fighter.new(); o.stats = A.stats(sw, style); o.wind = 20; o.act = 4; o.rec = 26; o.dur = 50; o.dodge_dir = Vector2(-1, 0); o.facing = fc
		for n in 60: r.animate(o, 1.0, 1 / 60.0)
		o.state = d[0]
		var last: int = int(20 * d[2]) if o.state == Sim.St.ATTACK else d[2]
		if o.state == Sim.St.ATTACK: o.attack = d[1]
		if o.state == Sim.St.BLOCK: o.guard_low = d[1] == "low"; r.incoming = d[1]
		if o.state in [Sim.St.STAGGER, Sim.St.HURT, Sim.St.DODGE]: o.dur = 24
		o.hurt_by = d[1]; o.death = d[1]
		if d.size() > 3:
			o.wounds = 1; o.arm_wound = d[3] == "arm"; o.leg_wound = d[3] == "leg"; r.add_wound(d[3], d[1], o)
		if o.state == Sim.St.DEAD: r.add_wound("body", d[1], o, true); r.impact(1.6, Vector3(0, 0, -0.8), true)
		for n in last + 1:
			o.t = n; r.animate(o, 1.0, 1 / 60.0); r.rotation.y = PI / 2 * fc + r.fall_turn; r.scale = Vector3.ONE * 0.82
		i += 1
	for k in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(args[0]); get_tree().quit()

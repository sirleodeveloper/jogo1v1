extends Node3D
## Um lutador grande por quadro, de frente e de costas para a câmera, com o fundo de verdade. snap.sh res://tools/dev/close.tscn -- saida.png lamina modo
## modo: golpes | guarda | rosto | nu
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
func _ready():
	var args := OS.get_cmdline_user_args()
	var blade: String = args[1]
	var mode: String = args[2]
	seed(5)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = 1
	e.environment.background_color = Color("8d8478")
	add_child(e); load("res://view/arena.gd").light(OS.get_environment("LUGAR") if OS.get_environment("LUGAR") else "lirios")
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 24
	c.position = Vector3(0, 0.0, 12.2)
	var list := []
	var cols := 6
	if mode == "golpes":
		for a in ["over", "side", "thrust"]:
			for q in [0.5, 1.0, 1.7]:
				for f in [1, -1]: list.append([Sim.St.ATTACK, a, q, f])
		cols = 6
	elif mode == "guarda":
		for f in [1, -1]:
			for d in [[Sim.St.IDLE, "", 30], [Sim.St.BLOCK, "", 12], [Sim.St.BLOCK, "over", 12], [Sim.St.BLOCK, "low", 12], [Sim.St.STAGGER, "", 7], [Sim.St.DODGE, "", 7], [Sim.St.HURT, "over", 8], [Sim.St.HURT, "side", 8], [Sim.St.WIN, "", 60]]: list.append(d + [f])
	else:
		c.position = Vector3(0, 0.0, 2.35); cols = 5
	var looks := []
	if mode == "rosto":
		for h in 5:
			var l := A.default_look(); l.head = "none"; l.hair = ["short", "topknot", "long", "ponytail", "medium"][h % 5]; l.hair_color = h % A.HAIR_COLORS.size(); l.beard = ["none", "full", "stubble", "none", "full"][h]
			l.sex = "female" if blade == "katana" else "male"; l.skin = h % A.SKIN_TONES.size(); l.mark = A.MARKS[h + 1][0]; l.eye_color = h; l.top = "kosode" if h % 2 else "travel"; looks.append(l); list.append([Sim.St.IDLE, "", 30, 1])
	for i in list.size():
		var d: Array = list[i]
		var r := Rig.new(); add_child(r)
		var look := A.default_look()
		if args.size() > 3: look.top = "kosode"; look.head = "none"; look.hair = "topknot"; look.sex = args[3]
		if looks: look = looks[i]
		var sw := A.default_sword(); sw.blade = blade
		var f: int = d[3]
		r.rotation.y = PI / 2 * f
		r.setup({"sword": sw, "look": look, "style": "rio"})
		if mode == "rosto":
			r.position = Vector3(-0.72 + (i % 5) * 0.36, -1.58, 0); r.rotation.y = [0.0, 0.5, 1.2, 1.57, 0.4][i % 5]; r.calm = true
		else:
			r.position = Vector3(-3.6 + (i % cols) * 7.2 / (cols - 1) if cols < 9 else -4.0 + (i % 9) * 1.0, 0.75 - (i / cols) * 1.75, 0); r.scale = Vector3.ONE * 0.85
		var o := Sim.Fighter.new(); o.stats = A.stats(sw, "rio"); o.wind = 20; o.act = 4; o.rec = 26; o.dur = 50; o.dodge_dir = Vector2(-1, 0); o.facing = f
		for n in 60: r.animate(o, 1.0, 1 / 60.0)
		o.state = d[0]
		var last: int = int(20 * d[2]) if o.state == Sim.St.ATTACK else d[2]
		if o.state == Sim.St.ATTACK: o.attack = d[1]
		if o.state == Sim.St.BLOCK: o.guard_low = d[1] == "low"; r.incoming = d[1]
		if o.state in [Sim.St.STAGGER, Sim.St.HURT, Sim.St.DODGE]: o.dur = 24
		o.hurt_by = d[1]
		for n in last + 1:
			o.t = n; r.animate(o, 1.0, 1 / 60.0)
	for k in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(args[0]); get_tree().quit()

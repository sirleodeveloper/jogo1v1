extends Node3D
## Pegada de perto, uma arma por coluna: snap.sh res://tools/dev/grip.tscn -- saida.png [frente|lado|atras] [quadro] [golpe]
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = 1; e.environment.background_color = Color("8d8a84"); add_child(e)
	load("res://view/arena.gd").light("colina")
	var c := Camera3D.new(); add_child(c); c.current = true; c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 2.1 ; c.position = Vector3(0, 1.12, 6)
	var yaw: float = {"frente": 0.5, "lado": PI / 2, "atras": -PI / 2}[a[1] if a.size() > 1 else "lado"]
	var blades := ["longa", "katana", "sabre", "rapieira", "gladio"]
	for i in 5:
		var r := Rig.new(); add_child(r); r.position = Vector3(-1.55 + i * 0.78, 0, 0); r.rotation.y = yaw
		var L := A.default_look(); L.cape = "none"; L.head = "none"; L.arms = "none"; L.hair = "short"
		var sw := A.default_sword(); sw.blade = blades[i] if A.BLADES.has(blades[i]) else A.BLADE_ORDER[i]
		r.setup({"sword": sw, "look": L, "style": "rio"})
		var o := Sim.Fighter.new(); o.stats = A.stats(sw, "rio"); o.facing = 1 if yaw > 0 else -1
		for n in 80: r.animate(o, 1.0, 1 / 60.0)
		if a.size() > 3:
			o.state = Sim.St.ATTACK; o.attack = a[3]; o.wind = 20; o.act = 4; o.rec = 22; o.dur = 46
			for n in int(a[2]): o.t = n + 1; r.animate(o, 1.0, 1 / 60.0)
	if OS.get_environment("ZOOM"): # só a mão: cada boneco na sua janela
		c.size = 0.5; var j := int(OS.get_environment("ZOOM")) - 1; c.position = Vector3(get_child(2 + j).position.x, 0, 6) + (Basis(Vector3.UP, yaw) * get_child(2 + j).pos.hold) * Vector3(1, 1, 0)
		for q in 5: get_child(2 + q).visible = q == j
	for k in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[0]); get_tree().quit()

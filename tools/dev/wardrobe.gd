extends Node3D
## Guarda-roupa de perto: tools/dev/snap.sh res://tools/dev/wardrobe.tscn -- saida.png pagina
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
func _ready():
	var args := OS.get_cmdline_user_args()
	var pg: int = int(args[1]) if args.size() > 1 else 0
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = 1; e.environment.background_color = Color("8d8a84")
	add_child(e)
	load("res://view/arena.gd").light("capim")
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 26; c.position = Vector3(0, 1.0, 5.2 + 0.9)
	for i in 5:
		var r := Rig.new(); add_child(r); r.position = Vector3(-2.1 + i * 1.05, 0, 0)
		var k := pg * 5 + i
		var L := A.default_look()
		L.sex = "female" if k % 3 == 1 else "male"
		L.top = A.TOPS[k % 10][0]; L.bottom = A.BOTTOMS[(k + pg * 2) % 9][0]; L.shoes = A.SHOES[k % 3][0]; L.head = A.HEADS[(k * 3) % 8][0]
		L.beard = A.BEARDS[k % 3][0]; L.mark = A.MARKS[k % 6][0]; L.mark_color = k % 4; L.top_color = (k * 3 + 4) % 12; L.bottom_color = (k * 5 + 1) % 12; L.head_color = (k * 7) % 12; L.hair_color = k % 6; L.hair = A.HAIRS[k % 6][0]
		var sw := A.default_sword(); sw.blade = A.BLADE_ORDER[(k + pg) % 12]; sw.guard = k % 7; sw.pommel = k % 6; sw.engrave = 1 + k % 5; sw.scab = k % 6
		r.setup({"sword": sw, "look": L, "style": A.STYLES.keys()[k % 4]}); r.calm = pg % 2 == 0
		r.rotation.y = [0.35, -0.5, 0.0, 0.5, 2.7][i]
		var o := Sim.Fighter.new(); o.stats = A.stats(sw, "rio")
		for n in 60: r.animate(o, 1.0, 1 / 60.0)
	for k in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(args[0]); get_tree().quit()

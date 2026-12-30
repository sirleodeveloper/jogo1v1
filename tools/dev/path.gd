extends SceneTree
## Caminho da mão num golpe, quadro a quadro: tools/dev/t.sh tools/dev/path.gd longa thrust 9
const Rig = preload("res://view/fighter_rig.gd")
const Sim = preload("res://sim/duel_sim.gd")
const A = preload("res://sim/arsenal.gd")
func _initialize() -> void:
	create_timer(20.0).timeout.connect(quit)
	await process_frame
	var a := OS.get_cmdline_user_args()
	var sw := A.default_sword(); sw.blade = a[0]
	var r := Rig.new(); root.add_child(r); r.setup({"sword": sw, "look": A.default_look(), "style": "rio"})
	var o := Sim.Fighter.new(); o.stats = A.stats(sw, "rio"); o.wind = int(a[2]); o.act = 4; o.rec = 20; o.dur = o.wind + 24; o.facing = 1
	for n in 40: r.animate(o, 1.0, 1 / 60.0)
	o.state = Sim.St.ATTACK; o.attack = a[1]
	var last: Vector3 = r.pos.hold
	for n in o.dur:
		o.t = n; r.animate(o, 1.0, 1 / 60.0)
		print(n, " mão ", (r.pos.hold as Vector3).snappedf(0.01), " passo ", snappedf(last.distance_to(r.pos.hold), 0.01), " alvo ", (r.pose.h as Vector3).snappedf(0.01), " ombro ", (r.pos.UpArmR as Vector3).snappedf(0.01), " cot ", (r.pos.LoArmR as Vector3).snappedf(0.01))
		last = r.pos.hold
	quit()

extends "res://view/duel_view.gd"
## O mesmo duelo, com lutadores e lugar realistas.

const RealRig = preload("res://real/rig.gd")
const RealArena = preload("res://real/arena.gd")


func start(a: Dictionary, b: Dictionary, arena_id: String, level: int, training: bool, sd: int) -> void:
	arena = RealArena.new()
	add_child(arena)
	arena.build(arena_id)
	sim.training = training
	sim.setup(a, b)
	bot = Bot.new()
	bot.setup(level, 1, sd)
	for d in [a, b]:
		var r := RealRig.new()
		add_child(r)
		r.setup(d)
		rigs.append(r)
		var t := Trail.new()
		add_child(t)
		trails.append(t)
	add_child(fx)
	for c in fx.get_children():
		if c is MultiMeshInstance3D:
			c.material_override.shader = load("res://real/shaders/fleck.gdshader")
	for i in 3:
		notes.append(_note())
	add_child(cam)
	cam.fov = 32.0
	cam.near = 0.1
	cam.far = 200.0
	cam.current = true
	for i in 2:
		was[i] = Vector3(sim.f[i].x, 0, sim.f[i].lane)
	_sync(0.0, 0.0)

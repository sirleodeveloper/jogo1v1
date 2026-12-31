extends "res://view/duel_view.gd"
## O mesmo duelo, com lutadores e lugar realistas.

const RealRig = preload("res://real/rig.gd")
const RealArena = preload("res://real/arena.gd")
const RealFx = preload("res://real/fx.gd")
const Pano = preload("res://real/pano.gd")
var pano: Pano


func start(a: Dictionary, b: Dictionary, arena_id: String, level: int, training: bool, sd: int) -> void:
	arena = RealArena.new()
	add_child(arena)
	arena.build(arena_id)
	sim.training = training
	sim.setup(a, b)
	bot = Bot.new()
	bot.setup(level, 1, sd)
	if Pano.can():
		pano = Pano.new()
		add_child(pano)
		pano.setup([a.get("real", "ronin"), b.get("real", "ronin")])
	for d in [a, b]:
		var r := RealRig.new()
		r.pano = pano
		r.slot = rigs.size()
		add_child(r)
		r.setup(d)
		rigs.append(r)
		var t := Trail.new()
		add_child(t)
		trails.append(t)
	fx = RealFx.new()
	fx.marks = arena.soil
	fx.cuts = arena.cuts
	arena.fx = fx
	add_child(fx)
	for c in fx.get_children():
		if c is MultiMeshInstance3D:
			c.material_override.shader = load("res://real/shaders/fleck.gdshader")
	for i in 3:
		notes.append(_note())
	add_child(cam)
	cam.fov = 32.0
	cam.near = 0.1
	cam.far = 160.0
	cam.current = true
	for i in 2:
		was[i] = Vector3(sim.f[i].x, 0, sim.f[i].lane)
	_sync(0.0, 0.0)
	arena.twins(rigs)


func _sync(dt: float, frac: float) -> void:
	super(dt, frac)
	if pano:
		pano.run()


## Poeira tambem marca: joelho e corpo afundam a terra; a esquiva levanta folhas.
func _dust(p: Vector3, n: int) -> void:
	if not arena.hollow and not arena.me.has("wet"): # na agua nao ha poeira: quem responde e' a onda
		super(p, n)
	var i := 0 if rigs[0].global_position.distance_squared_to(p) < rigs[1].global_position.distance_squared_to(p) else 1
	if sim.f[i].state == Sim.St.DEAD:
		arena.thud(Vector3(p.x, 0, p.z), n >= 10, rigs[i].rotation.y)
	else:
		var v: Vector3 = Vector3(sim.f[i].x, 0, sim.f[i].lane) - was[i]
		arena.leaves.kick(Vector3(p.x, 0, p.z), 0.8, v * 18.0, 1.3)


## A lamina corta o ar: folhas perto se levantam no rumo do golpe.
func _event(e: Dictionary) -> void:
	super(e)
	if e.type == "round": # comeca ja' virado para o rival: se o corpo girasse depois, a perna sairia de dentro da hakama
		for i in 2:
			rigs[i].rotation.y = atan2(sim.f[i].aim.x, sim.f[i].aim.y)
			was[i] = Vector3(sim.f[i].x, 0, sim.f[i].lane)
	if e.type == "whoosh":
		var o := sim.f[e.who]
		var d := Vector3(o.aim.x, 0, o.aim.y)
		arena.leaves.kick(Vector3(o.x, 0, o.lane) + d * 0.9, 0.9, d * 0.9, 0.9 if e.attack != "low" else 1.8)

extends Node3D
## Liga a lógica do duelo à tela: passos fixos, câmera, efeitos e som.

const Sim = preload("res://sim/duel_sim.gd")
const Bot = preload("res://sim/bot.gd")
const Rig = preload("res://view/fighter_rig.gd")
const Arena = preload("res://view/arena.gd")
const Trail = preload("res://view/trail.gd")
const Mats = preload("res://view/mats.gd")
const Save = preload("res://game/save.gd")

signal finished(winner: int)

var sim := Sim.new()
var bot: Bot
var rigs: Array = []
var trails: Array = []
var cam := Camera3D.new()
var arena: Arena
var hud: Control
var touch: Control
var audio: Node
var acc := 0.0
var stop := 0.0
var slow := 0.0
var shake := 0.0
var cam_x := 0.0
var cam_z := 6.6
var focus := 0.0
var end_t := -1.0
var last_step := [0, 0]
var training_mode := 0
var train_t := 0
var player_input := Callable()
var watch_t := 0.0
var watch_n := 0
var demo: Bot ## outro robô no lugar do jogador (testes e demonstração)


func start(a: Dictionary, b: Dictionary, arena_id: String, level: int, training: bool, sd: int) -> void:
	arena = Arena.new()
	add_child(arena)
	arena.build(arena_id)
	sim.training = training
	sim.setup(a, b)
	bot = Bot.new()
	bot.setup(level, 1, sd)
	for d in [a, b]:
		var r := Rig.new()
		add_child(r)
		r.setup(d)
		rigs.append(r)
		var t := Trail.new()
		add_child(t)
		trails.append(t)
	add_child(cam)
	cam.fov = 32.0
	cam.current = true
	_sync(0.0, 0.0)


## Celular que não segura a luz completa passa sozinho para a leve.
func _watch(delta: float) -> void:
	if not Mats.full or not OS.has_feature("mobile") or sim.phase != Sim.Ph.FIGHT:
		return
	watch_t += delta
	watch_n += 1
	if watch_t > 5.0:
		if watch_n / watch_t < 40.0:
			Mats.full = false
			Save.data.light = 0
			Save.store()
			arena.set_full(false)
		watch_t = 0.0
		watch_n = 0


func _process(delta: float) -> void:
	_watch(delta)
	delta = minf(delta, 0.05)
	var dt := delta
	if stop > 0.0:
		stop -= delta
		dt = delta * 0.03
	elif slow > 0.0:
		slow -= delta
		dt = delta * 0.28
	acc += dt
	while acc >= 1.0 / 60.0:
		acc -= 1.0 / 60.0
		_tick()
	_sync(dt, acc * 60.0)
	_camera(delta)
	if end_t >= 0.0:
		end_t -= delta
		if end_t < 0.0:
			finished.emit(sim.last_winner)


func _tick() -> void:
	var a := 0
	if demo:
		a = demo.think(sim)
	elif player_input.is_valid():
		a = player_input.call()
	var b := _train_bot() if sim.training else bot.think(sim)
	sim.step(a, b)
	for e in sim.events:
		_event(e)


func _train_bot() -> int:
	train_t += 1
	match training_mode:
		1:
			return Sim.BLOCK
		2:
			return Sim.BLOCK | Sim.DOWN
		3:
			if train_t % 130 < 3 and sim.distance() < sim.threat(sim.f[1], "side"):
				return Sim.ATTACK | [0, Sim.UP, Sim.DOWN, Sim.LEFT][int(train_t / 130) % 4]
			if sim.distance() > sim.threat(sim.f[1], "side") - 0.1:
				return Sim.LEFT if sim.f[1].x > sim.f[0].x else Sim.RIGHT
		4:
			return bot.think(sim)
	return 0


func _sync(dt: float, frac: float) -> void:
	for i in 2:
		var o := sim.f[i]
		var r: Rig = rigs[i]
		var x := o.x + o.vel * frac
		r.position = Vector3(x, 0, o.lane)
		var ry := PI / 2 * o.facing
		r.rotation.y = lerp_angle(r.rotation.y, ry, 1.0 - exp(-16.0 * dt)) if dt > 0.0 else ry
		var intro := clampf(sim.phase_t / 60.0, 0, 1) if sim.phase == Sim.Ph.INTRO else 1.0
		var e := sim.f[1 - i]
		r.incoming = e.attack if e.state == Sim.St.ATTACK and e.t < e.wind + e.act + 6 else ""
		r.animate(o, intro, dt, frac)
		if r.stepped and sim.phase == Sim.Ph.FIGHT:
			_snd("step", 0.35, 1.0, 3)
		var on: bool = o.state == Sim.St.ATTACK and o.t >= o.wind * 0.55 and o.t < o.wind + o.act + o.rec * 0.4
		trails[i].push(r.base_world, r.tip_world, on, dt)
	arena.contact(rigs)


func _camera(delta: float) -> void:
	var a := sim.f[0]
	var b := sim.f[1]
	var asp := get_viewport().get_visible_rect().size.aspect()
	var half := tan(deg_to_rad(cam.fov * 0.5)) * asp
	var want_z := clampf((sim.distance() * 0.5 + 1.35) / half, 5.7, 8.6)
	var mx := (a.x + b.x) * 0.5
	var over := sim.phase >= Sim.Ph.ROUND_END
	focus = move_toward(focus, 1.0 if over else 0.0, delta * (0.9 if over else 3.0))
	var fz := ease(focus, 0.4)
	if over and sim.last_winner >= 0:
		mx = lerpf(mx, sim.f[sim.last_winner].x, 0.35 * fz)
		want_z = lerpf(want_z, 4.7, fz)
	var k := 1.0 - exp(-6.0 * delta)
	cam_x = lerpf(cam_x, mx, k)
	cam_z = lerpf(cam_z, want_z, k)
	shake = move_toward(shake, 0.0, delta * 1.6)
	var s := shake * shake * 0.16
	var tm := Time.get_ticks_msec() * 0.001
	cam.position = Vector3(cam_x + sin(tm * 71.0) * s + 0.55 * fz * (1.0 if sim.last_winner == 0 else -1.0), 1.40 + cam_z * 0.028 - 0.12 * fz + cos(tm * 83.0) * s, cam_z)
	cam.look_at(Vector3(cam_x, 1.12 - 0.16 * fz, 0))


func _snd(id: String, vol := 1.0, pitch := 1.0, variants := 0) -> void:
	if audio:
		audio.play(id, vol, pitch, variants)


func _buzz(ms: int, who := 0) -> void:
	if Save.data.get("vibrate", true) and OS.has_feature("mobile") and who == 0:
		Input.vibrate_handheld(ms)


func _say(t: String, sub := "", hold := 0.9) -> void:
	if hud:
		hud.say(t, sub, hold)


func _event(e: Dictionary) -> void:
	match e.type:
		"round":
			for r in rigs:
				r.clear_wounds()
				r.reset()
			for i in 2:
				last_step[i] = 0
			_say("Treino" if sim.training else ("Último assalto" if sim.f[0].wins == 1 and sim.f[1].wins == 1 else "Assalto %d" % e.n), "", 0.5)
			_snd("draw", 0.7)
		"fight":
			_say("Lutem!", "", 0.35)
			_snd("drum")
		"sudden":
			_say("Morte súbita", "qualquer golpe limpo decide", 1.0)
			_snd("drum", 1.0, 0.8)
		"swing":
			pass
		"whoosh":
			var m: float = sim.f[e.who].stats.time
			_snd("whoosh_%d" % (0 if m < 0.92 else (1 if m < 1.15 else 2)), 0.8)
		"dodge":
			_snd("dodge", 0.7)
			_dust(rigs[e.who].global_position, 5)
		"feint":
			_snd("dodge", 0.35, 1.4)
		"exhausted":
			_snd("tired", 0.9)
		"clash":
			_steel(0, 1, 7)
			_snd("clang", 1.0, 1.0, 3)
			stop = 0.07
			shake = maxf(shake, 0.40)
			for i in 2:
				rigs[i].rebound = 1.0
				rigs[i].impact(1.0, _force(sim.f[1 - i].attack))
			_buzz(35)
		"block":
			_steel(e.who, 1 - e.who, 4 + int(2.0 * e.power))
			_snd("block", 0.9)
			_snd("clang", 0.35, 1.1, 3)
			rigs[e.who].impact(e.power, _force(e.attack))
			rigs[1 - e.who].rebound = 1.0
			rigs[1 - e.who].impact(0.55, Vector3(0, 0.3, -0.7))
			stop = 0.04 * clampf(e.power, 0.7, 1.6)
			shake = maxf(shake, 0.26 * e.power)
			_buzz(20, e.who)
		"parry":
			_steel(e.who, 1 - e.who, 8)
			rigs[e.who].impact(0.35, _force(e.attack))
			rigs[1 - e.who].impact(1.2, Vector3(0.7, 0.4, -0.6))
			_snd("parry")
			stop = 0.10
			slow = 0.16
			shake = maxf(shake, 0.32)
			_float(rigs[e.who].global_position, "Aparou!", Color("ffe2a0"))
			_buzz(45)
		"guard_break":
			_steel(e.who, 1 - e.who, 7)
			rigs[e.who].impact(1.5, _force(e.attack), true)
			_snd("guard_break")
			stop = 0.10
			shake = maxf(shake, 0.5)
			_float(rigs[e.who].global_position, "Guarda quebrada", Color("ffb199"))
			_buzz(60)
		"hit":
			var v: int = 1 - e.who
			var low: bool = e.attack == "low"
			var p := Vector3(sim.f[v].x, 0.75 if low else 1.25, 0.18)
			_blood(p, 9 if e.fatal else 4, sim.f[e.who].facing)
			rigs[v].impact(1.4 if e.fatal else 1.0, _force(e.attack), true)
			if not sim.training:
				rigs[v].add_wound(e.limb)
			if e.fatal and not sim.training:
				_snd("fatal")
				get_tree().create_timer(0.75).timeout.connect(func() -> void: _snd("fall", 0.8))
				stop = 0.16
				slow = 0.8
				shake = 0.6
				_buzz(120)
				if audio:
					audio.duck(0.35)
			else:
				_snd("hit")
				stop = 0.08
				shake = maxf(shake, 0.36)
				_buzz(60)
			var words := {"limpo": "", "contra-ataque": "Contra-ataque", "abertura": "Abertura", "guarda errada": "Guarda errada"}
			if sim.training:
				_float(p, "%s  %d%%" % ["Fatal" if e.fatal else "Fere", roundi(e.sev * 100)], Color("ff9a80") if e.fatal else Color("ffe2a0"))
			elif words.get(e.why, "") != "":
				_float(p, words[e.why], Color("ffe2a0"))
		"round_end", "match_end":
			var me: bool = e.winner == 0
			get_tree().create_timer(1.25).timeout.connect(func() -> void:
				if is_inside_tree():
					_say("Ponto seu" if me else "Ponto do rival", "", 1.0) if e.type == "round_end" else _say("Vitória" if me else "Derrota", "", 1.6)
					if audio:
						audio.duck(1.0))
			if e.type == "match_end":
				end_t = 3.6
				get_tree().create_timer(1.3).timeout.connect(func() -> void: _snd("win" if me else "lose"))


## Para onde o golpe empurra, visto por quem recebe (+X = esquerda dele, -Z = para trás).
func _force(atk: String) -> Vector3:
	match atk:
		"over":
			return Vector3(-0.10, -0.75, -0.50)
		"side":
			return Vector3(-0.75, 0.0, -0.55)
		"low":
			return Vector3(-0.70, -0.30, -0.35)
	return Vector3(0.05, 0.05, -1.0)


## Aço no aço: acha onde as duas lâminas se cruzam, encosta uma na outra e solta poucas fagulhas ali.
func _steel(i: int, j: int, n: int) -> void:
	var a: Rig = rigs[i]
	var b: Rig = rigs[j]
	var c := Geometry3D.get_closest_points_between_segments(a.base_world, a.tip_world, b.base_world, b.tip_world)
	var gap: Vector3 = c[1] - c[0]
	a.touch(gap * 0.4)
	b.touch(-gap * 0.6)
	_sparks((c[0] + c[1]) * 0.5 + Vector3(0, 0, 0.03), n, Vector3(b.global_basis.z.x * 0.5, 0.35, 0.25))


func _burst(p: Vector3, n: int, c: Color, c2: Color, sz: Vector2, speed: float, life: float, grav: float, dir := Vector3.UP, spread := 180.0, mesh: Mesh = null) -> void:
	var q := CPUParticles3D.new()
	q.one_shot = true
	q.explosiveness = 0.95
	q.amount = n
	q.lifetime = life
	if mesh == null:
		var m := QuadMesh.new()
		m.size = sz
		mesh = m
	q.mesh = mesh
	q.direction = dir
	q.spread = spread
	q.initial_velocity_min = speed * 0.3
	q.initial_velocity_max = speed
	q.gravity = Vector3(0, -grav, 0)
	q.damping_min = 1.0
	q.damping_max = 2.5
	q.angle_max = 360.0
	q.scale_amount_min = 0.5
	q.scale_amount_max = 1.3
	var cv := Curve.new()
	cv.add_point(Vector2(0, 1))
	cv.add_point(Vector2(1, 0))
	q.scale_amount_curve = cv
	var g := Gradient.new()
	g.colors = PackedColorArray([c, c2])
	q.color_initial_ramp = g
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.vertex_color_use_as_albedo = true
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mt.billboard_keep_scale = true
	q.material_override = mt
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.position = p
	add_child(q)
	q.emitting = true
	get_tree().create_timer(life + 1.2).timeout.connect(q.queue_free)


func _sparks(p: Vector3, n: int, dir: Vector3) -> void:
	arena.spark(p, n * 0.05)
	_burst(p, n, Color("ffe9bd"), Color("d98a45"), Vector2(0.034, 0.006), 3.2, 0.24, 9.8, dir, 55.0)


func _blood(p: Vector3, n: int, dir: int) -> void:
	_burst(p, n, Color("6e1a1c"), Color("47100f"), Vector2(0.026, 0.014), 2.4, 0.5, 9.8, Vector3(dir, 0.25, 0.2), 24.0)


func _dust(p: Vector3, n: int) -> void:
	_burst(p + Vector3(0, 0.08, 0.1), n, Color(arena.theme.ground[0]).darkened(0.35), Color(arena.theme.fog).lightened(0.12), Vector2(0.14, 0.09), 1.1, 0.5, -0.4)


func _float(p: Vector3, t: String, c: Color) -> void:
	var l := Label3D.new()
	l.text = t
	l.font = load("res://assets/fonts/title.woff2")
	l.font_size = 64
	l.outline_size = 18
	l.outline_modulate = Color(0.12, 0.08, 0.1, 0.8)
	l.modulate = c
	l.pixel_size = 0.0034
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.position = Vector3(p.x, 2.05, 0.3)
	add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", 2.35, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.3).set_delay(0.65)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.3).set_delay(0.65)
	tw.tween_callback(l.queue_free)

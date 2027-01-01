extends Node3D
## Liga a lógica do duelo à tela: passos fixos, câmera, efeitos e som.

const Sim = preload("res://sim/duel_sim.gd")
const Bot = preload("res://sim/bot.gd")
const Rig = preload("res://view/fighter_rig.gd")
const Arena = preload("res://view/arena.gd")
const Trail = preload("res://view/trail.gd")
const Poses = preload("res://view/poses.gd")
const Fx = preload("res://view/fx.gd")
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
var was := [Vector3.ZERO, Vector3.ZERO] ## posição no passo anterior da lógica: a tela desliza de uma para a outra
var cam_y := 0.0
var stop := 0.0
var slow := 0.0
var shake := 0.0
const KILL_END := 1.9
var kill := -1.0 ## segundos desde o golpe fatal
var drama := 0.0 ## camera fechada em quem caiu
var cam_x := 0.0
var cam_z := 6.6
var focus := 0.0
var end_t := -1.0
var last_step := [0, 0]
var training_mode := 0
var train_t := 0
var player_input := Callable()
var fx := Fx.new()
var notes := [] ## avisos que flutuam, criados uma vez só
var bleed_t := [0.0, 0.0]
var falls := [-1.0, -1.0] ## quadros já caídos, para soar no instante em que o corpo bate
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
		arena.reflect(r)
		rigs.append(r)
		var t := Trail.new()
		add_child(t)
		trails.append(t)
	add_child(fx)
	for i in 3:
		notes.append(_note())
	add_child(cam)
	cam.fov = 32.0
	cam.current = true
	for i in 2:
		was[i] = Vector3(sim.f[i].x, 0, sim.f[i].lane)
	_sync(0.0, 0.0)


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	var dt := delta
	if kill >= 0.0:
		kill += delta
		dt = delta * _kill_rate(kill)
		if kill > KILL_END:
			kill = -1.0
	elif stop > 0.0:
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
	_bleed(dt)
	_falls(dt)
	fx.step(dt)
	_camera(delta)
	if end_t >= 0.0:
		end_t -= delta
		if end_t < 0.0:
			finished.emit(sim.last_winner)


## O golpe final: para no contato, arrasta enquanto o corpo entende, e volta aos poucos ao tempo normal.
func _kill_rate(t: float) -> float:
	if t < 0.13:
		return 0.015
	return lerpf(0.17, 1.0, smoothstep(0.75, KILL_END, t))


func _tick() -> void:
	var a := 0
	if demo:
		a = demo.think(sim)
	elif player_input.is_valid():
		a = player_input.call()
	var b := _train_bot() if sim.training else (bot.think(sim) if bot else 0)
	for i in 2:
		was[i] = Vector3(sim.f[i].x, 0, sim.f[i].lane)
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
		var here := Vector3(o.x, 0, o.lane)
		r.position = was[i].lerp(here, frac) if was[i].distance_squared_to(here) < 0.25 else here
		var ry: float = atan2(o.aim.x, o.aim.y) + r.fall_turn
		r.rotation.y = lerp_angle(r.rotation.y, ry, 1.0 - exp(-14.0 * dt)) if dt > 0.0 else ry
		var intro := clampf(sim.phase_t / 60.0, 0, 1) if sim.phase == Sim.Ph.INTRO else 1.0
		var e := sim.f[1 - i]
		r.incoming = e.attack if e.state == Sim.St.ATTACK and e.t < e.wind + e.act + 6 else ""
		r.animate(o, intro, dt, frac)
		if r.stepped:
			arena.step(r.foot[r.stepped - 1], r.rotation.y)
		if r.stepped and sim.phase == Sim.Ph.FIGHT:
			_step(i)
		var on: bool = o.state == Sim.St.ATTACK and o.t >= o.wind * 0.55 and o.t < o.wind + o.act + o.rec * 0.4
		trails[i].push(r.base_world, r.tip_world, on, dt)
	arena.contact(rigs)


func _step(i: int) -> void:
	_snd("step", 0.32 * (0.75 + 0.25 * sim.f[i].stats.mass))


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
	var fell := 1 - sim.last_winner if sim.last_winner >= 0 else 0
	var close: bool = over and sim.last_winner >= 0 and (kill >= 0.0 or rigs[fell].fall_at(sim.f[fell].t) < 112)
	if touch: # na hora da morte so' a cena importa
		touch.modulate.a = move_toward(touch.modulate.a, 0.0 if over and not sim.training else 1.0, delta * 3.0)
	drama = move_toward(drama, 1.0 if close else 0.0, delta * (4.5 if close else 0.55))
	var dr := drama * drama * (3.0 - 2.0 * drama)
	var hips: float = rigs[fell].hips_world().y if dr > 0.0 else 1.0
	mx = lerpf(mx, lerpf(a.x, b.x, 0.5 + 0.30 * (1.0 if fell == 1 else -1.0)), dr)
	want_z = lerpf(want_z, 3.75, dr)
	var k := 1.0 - exp(-(6.0 + 5.0 * dr) * delta)
	cam_x = lerpf(cam_x, mx, k)
	cam_y = lerpf(cam_y, (a.lane + b.lane) * 0.5, 1.0 - exp(-3.0 * delta))
	cam_z = lerpf(cam_z, want_z, k)
	shake = move_toward(shake, 0.0, delta * 1.6)
	var s := shake * shake * 0.16
	var tm := Time.get_ticks_msec() * 0.001
	cam.position = Vector3(cam_x + sin(tm * 71.0) * s + 0.55 * fz * (1.0 if sim.last_winner == 0 else -1.0), 1.40 + cam_z * 0.028 - 0.12 * fz + cos(tm * 83.0) * s, cam_z + cam_y * 0.35)
	cam.position.y -= 0.26 * dr
	cam.look_at(Vector3(cam_x, lerpf(1.12 - 0.16 * fz, clampf(hips * 0.50 + 0.70, 0.82, 1.16), dr), 0))
	cam.rotate_object_local(Vector3.BACK, 0.030 * dr * (1.0 if fell == 1 else -1.0))


func _snd(id: String, vol := 1.0, pitch := 1.0, who := -1) -> void:
	if audio:
		audio.play(id, vol, pitch * (rigs[who].voice if who >= 0 else 1.0), side_of(who))


## De que lado da tela vem o som: -1 esquerda, 1 direita.
func side_of(who: int) -> float:
	return clampf((rigs[who].position.x - cam_x) / 1.6, -1.0, 1.0) if who >= 0 else 0.0


func _buzz(ms: int, who := 0) -> void:
	if Save.data.get("vibrate", true) and OS.has_feature("mobile") and who == 0:
		Input.vibrate_handheld(ms)


## O que se le na entrada de cada assalto: titulo e linha de baixo.
func _heading(n: int) -> Array:
	if sim.training:
		return ["Treino", ""]
	return ["Último assalto" if sim.need > 1 and sim.f[0].wins == sim.need - 1 and sim.f[1].wins == sim.need - 1 else "Assalto %d" % n, ""]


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
			var head := _heading(e.n)
			_say(head[0], head[1], 0.5 if head[1] == "" else 1.1)
			_snd("draw", 0.55)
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
			_air(e, 0 if m < 0.92 else (1 if m < 1.15 else 2))
		"dodge":
			_slip(e)
			_dust(rigs[e.who].global_position, 5)
		"feint":
			_snd("dodge", 0.35, 1.4)
		"exhausted":
			_snd("tired", 0.8, 1.0, e.who)
		"clash":
			_steel(0, 1, 7)
			_snd("clang", 1.0)
			stop = 0.07
			shake = maxf(shake, 0.40)
			for i in 2:
				rigs[i].rebound = 1.0
				rigs[i].impact(1.0, _force(sim.f[1 - i].attack))
			_buzz(35)
		"block":
			_steel(e.who, 1 - e.who, 4 + int(2.0 * e.power))
			_snd("block", 0.95, clampf(1.12 - 0.12 * e.power, 0.85, 1.1))
			_snd("clang", 0.70)
			_snd("effort", 0.18, 1.0, e.who)
			rigs[e.who].impact(e.power, _force(e.attack))
			rigs[e.who].hold_hit(e.power)
			rigs[1 - e.who].rebound = 1.0
			rigs[1 - e.who].impact(0.55, Vector3(0, 0.3, -0.7))
			stop = 0.04 * clampf(e.power, 0.7, 1.6)
			shake = maxf(shake, 0.26 * e.power)
			_buzz(20, e.who)
		"parry":
			_steel(e.who, 1 - e.who, 8)
			rigs[e.who].impact(0.35, _force(e.attack))
			rigs[e.who].hold_hit(-0.5)
			rigs[1 - e.who].impact(1.2, Vector3(0.7, 0.4, -0.6))
			_snd("parry")
			stop = 0.10
			slow = 0.16
			shake = maxf(shake, 0.32)
			_float(rigs[e.who].global_position, "Aparou!", Color("d8cfbc"))
			_buzz(45)
		"guard_break":
			_steel(e.who, 1 - e.who, 7)
			rigs[e.who].impact(1.5, _force(e.attack), true)
			_snd("guard_break")
			stop = 0.10
			shake = maxf(shake, 0.5)
			_float(rigs[e.who].global_position, "Guarda quebrada", Color("c46a5c"))
			_buzz(60)
		"hit":
			var v: int = 1 - e.who
			var low: bool = e.attack == "low"
			var p := Vector3(sim.f[v].x, 0.75 if low else 1.25, sim.f[v].lane + 0.18)
			rigs[v].impact(2.3 if e.fatal else 1.5, _force(e.attack), true)
			if not sim.training:
				rigs[v].add_wound(e.limb, e.attack, sim.f[v], e.fatal)
				rigs[e.who].bloody(0.55 if e.fatal else 0.35)
				p = rigs[v].wound_world()
			# o sangue segue o caminho da lâmina
			var fd := float(sim.f[e.who].facing)
			var way: Vector3 = {"over": Vector3(fd * 0.5, -0.5, 0.5), "side": Vector3(fd * 0.4, 0.25, 1.0), "thrust": Vector3(-fd, 0.2, 0.3), "low": Vector3(fd * 0.6, 0.1, 0.8)}[e.attack]
			_blood(p, 20 if e.fatal else 11, way)
			if e.fatal and not sim.training:
				_snd("fatal")
				_snd("death", 0.62, 1.0, v)
				falls[v] = 1.0
				kill = 0.0
				shake = 0.85
				_buzz(160)
				if audio:
					audio.hush(2.6)
				rigs[e.who].impact(0.5, Vector3(0.0, 0.1, -0.6)) # o aco tambem encontra resistencia
			else:
				_snd("hit")
				if not sim.training:
					_snd("hurt", 0.70, 1.0, v)
				stop = 0.10
				slow = 0.22
				shake = maxf(shake, 0.42)
				_buzz(60)
			var words := {"limpo": "", "contra-ataque": "Contra-ataque", "abertura": "Abertura", "guarda errada": "Guarda errada"}
			if sim.training:
				_float(p, "%s  %d%%" % ["Fatal" if e.fatal else "Fere", roundi(e.sev * 100)], Color("c46a5c") if e.fatal else Color("d8cfbc"))
			elif words.get(e.why, "") != "" and not e.fatal:
				_float(p, words[e.why], Color("d8cfbc"))
		"graze":
			var g: int = 1 - e.who
			rigs[g].impact(0.75, _force(e.attack), true)
			var gp := Vector3(sim.f[g].x, 0.75 if e.attack == "low" else 1.25, sim.f[g].lane + 0.18)
			if not sim.training:
				rigs[g].scratch(e.attack, sim.f[g])
				rigs[e.who].bloody(0.12)
				gp = rigs[g].wound_world()
			var gd := float(sim.f[e.who].facing)
			_blood(gp, 5, Vector3(gd * 0.6, 0.3, 0.6))
			_snd("hit", 0.42, 1.28)
			_snd("hurt", 0.38, 1.1, g)
			stop = 0.045
			shake = maxf(shake, 0.20)
			_float(gp, "De raspão", Color("d8cfbc"))
			_buzz(30, g)
		"round_end", "match_end":
			var me: bool = e.winner == 0
			get_tree().create_timer(2.9).timeout.connect(func() -> void:
				if is_inside_tree():
					_say("Ponto seu" if me else "Ponto do rival", "", 1.0) if e.type == "round_end" else _say("Vitória" if me else "Derrota", "", 1.6)
					)
			if e.type == "match_end":
				end_t = 6.3
				get_tree().create_timer(2.95).timeout.connect(func() -> void: _snd("win" if me else "lose"))


func _air(e: Dictionary, w: int) -> void:
	_snd("whoosh_%d" % w, 0.9, 0.93 if e.attack == "over" else (1.12 if e.attack == "thrust" else 1.0))
	if e.attack == "over" or w == 2:
		_snd("effort", 0.30, 1.0, e.who)


func _slip(_e: Dictionary) -> void:
	_snd("dodge", 0.7)


## Joelho, corpo e espada soam quando encostam no chão, junto com a animação.
func _falls(dt: float) -> void:
	for i in 2:
		if falls[i] < 0.0:
			continue
		var o := sim.f[i]
		if o.state != Sim.St.DEAD:
			falls[i] = -1.0
			continue
		var was: float = rigs[i].fall_at(falls[i])
		falls[i] += dt * 60.0
		var now: float = rigs[i].fall_at(falls[i])
		var d: Dictionary = Poses.DEATH.get(o.death, Poses.DEATH.side)
		var n := 0
		for k in d.keys:
			if k.has("fall"):
				if was < k.t and now >= k.t:
					_snd("body" if n > 0 or o.death == "thrust" else "knee", 0.85)
					_dust(rigs[i].hips_world(), 10 if n > 0 else 5)
				n += 1
		var land: float = d.drop + 22.0
		if was < land and now >= land:
			_snd("sword_drop", 0.55, clampf(1.25 - 0.2 * o.stats.mass, 0.8, 1.15))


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


func _sparks(p: Vector3, n: int, dir: Vector3) -> void:
	fx.burst(Fx.K.SPARK, p, n, dir, 0.75, 4.2, 0.011, 0.26, Color("ffd49a"))


func _blood(p: Vector3, n: int, dir: Vector3) -> void:
	fx.burst(Fx.K.BLOOD, p, n, dir, 0.42, 3.4, 0.020, 1.4, Color("5e0d0e"))
	fx.burst(Fx.K.BLOOD, p, n / 2, dir, 0.7, 1.6, 0.034, 1.4, Color("470a0b"))


func _dust(p: Vector3, n: int) -> void:
	fx.burst(Fx.K.DUST, p + Vector3(0, 0.05, 0.05), n, Vector3(0, 0.3, 0), 1.0, 0.9, 0.09, 0.7, Color(arena.theme.dust))


## Ferimento aberto pinga enquanto a pessoa luta; caída, a poça se abre debaixo do corpo.
func _bleed(dt: float) -> void:
	for i in 2:
		var o := sim.f[i]
		if o.wounds == 0 or sim.training:
			continue
		bleed_t[i] -= dt
		if bleed_t[i] > 0.0:
			continue
		var p: Vector3 = rigs[i].wound_world()
		if o.state == Sim.St.DEAD:
			bleed_t[i] = 0.9
			if o.t > 70 and o.t < 330:
				fx.stain(p + Vector3(randf_range(-0.12, 0.12), 0, randf_range(-0.05, 0.12)), randf_range(0.16, 0.30))
		else:
			bleed_t[i] = randf_range(0.35, 0.9)
			fx.burst(Fx.K.BLOOD, p, 1, Vector3.DOWN, 0.2, 0.3, 0.010, 1.4, Color("540c0d"))


func _note() -> Label3D:
	var l := Label3D.new()
	l.text = "ãç" # prepara a letra antes da luta
	l.font = load("res://assets/fonts/title.woff2")
	l.font_size = 52
	l.outline_size = 14
	l.outline_modulate = Color(0.04, 0.04, 0.05, 0.0)
	l.modulate = Color(1, 1, 1, 0.0)
	l.pixel_size = 0.0034
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 9
	l.outline_render_priority = 8
	add_child(l)
	return l


func _float(p: Vector3, t: String, c: Color) -> void:
	var l: Label3D = notes.pop_front()
	notes.append(l)
	l.text = t
	l.modulate = c
	l.outline_modulate = Color(0.04, 0.04, 0.05, 0.75)
	l.position = Vector3(p.x, 2.02, p.z + 0.3)
	if l.has_meta("tw"):
		l.get_meta("tw").kill()
	var tw := l.create_tween()
	l.set_meta("tw", tw)
	tw.tween_property(l, "position:y", 2.20, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.3).set_delay(0.65)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.3).set_delay(0.65)

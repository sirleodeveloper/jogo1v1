extends "res://view/duel_view.gd"
## O mesmo duelo, com lutadores e lugar realistas.

const RealRig = preload("res://real/rig.gd")
const RealArena = preload("res://real/arena.gd")
const RealFx = preload("res://real/fx.gd")
const Pano = preload("res://real/pano.gd")
var pano: Pano
const Trapos = preload("res://real/trapos.gd")
const Presa = preload("res://real/presa.gd")
var trapos := Trapos.new()
var choice := -1 ## testes: 1 a lamina fica, 0 sai
var dark := 0 ## quadros em que a roupa rasgada e' desenhada com a tela escura, so' para o shader ficar pronto
var turn_ := randi() % 2 ## as duas formas se revezam, para nenhuma virar regra


func start(a: Dictionary, b: Dictionary, arena_id: String, level: int, training: bool, sd: int) -> void:
	arena = RealArena.new()
	add_child(arena)
	arena.build(arena_id)
	sim.training = training
	sim.setup(a, b)
	bot = Bot.new()
	bot.setup(level, 1, sd)
	_cast(a, b)
	for i in 2:
		var t := Trail.new()
		add_child(t)
		trails.append(t)
	fx = RealFx.new()
	fx.marks = arena.soil
	fx.cuts = arena.cuts
	arena.fx = fx
	add_child(fx)
	add_child(trapos)
	arena.sound = _snd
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
	var seen := []
	for r in rigs:
		r.cloth_points()
		for k: String in r._pts:
			var m: Material = r.parts[k].material_override
			if k != "iron" and not m in seen:
				seen.append(m)
	trapos.warm(seen)
	if not training:
		dark = 3
		for r in rigs:
			r.tearing(true)
	trapos.rise = arena.lift * 1.02
	trapos.floor_y = float(arena.me.water) if arena.me.has("water") else -9.0


func _cast(a: Dictionary, b: Dictionary) -> void:
	if Pano.can():
		pano = Pano.new()
		add_child(pano)
		pano.setup([RealRig.Visual.kind(a), RealRig.Visual.kind(b)], [RealRig.molde(a), RealRig.molde(b)])
	for d in [a, b]:
		var r := RealRig.new()
		r.pano = pano
		r.slot = rigs.size()
		add_child(r)
		r.setup(d)
		rigs.append(r)


## Troca os dois corpos sem desmontar o lugar (tela de personalizacao).
func recast(a: Dictionary, b: Dictionary) -> void:
	for r in rigs:
		remove_child(r)
		r.queue_free()
	rigs.clear()
	if pano:
		remove_child(pano)
		pano.queue_free()
		pano = null
	sim.setup(a, b)
	_cast(a, b)
	arena.twins(rigs)


func _sync(dt: float, frac: float) -> void:
	if dark > 0:
		dark -= 1
		if dark == 0:
			for r in rigs:
				r.tearing()
	for r in rigs:
		r.gap = sim.distance()
	super(dt, frac)
	for i in 2:
		if rigs[i].presa:
			rigs[i].seat_blade()
			if rigs[i].presa.kind == "thrust" and rigs[i].presa.held():
				rigs[1 - i].seat_exit(rigs[i].sword.global_transform)
			_pry(i, rigs[i].presa)
	trapos.step(dt)
	if pano:
		pano.run()


## Poeira tambem marca: joelho e corpo afundam a terra; a esquiva levanta folhas.
func _dust(p: Vector3, n: int) -> void:
	if not arena.hollow and not arena.me.has("wet"): # na agua nao ha poeira: quem responde e' a onda
		super(p, n)
	arena.brush_(p, n, Vector3.ZERO, 0.5)
	var i := 0 if rigs[0].global_position.distance_squared_to(p) < rigs[1].global_position.distance_squared_to(p) else 1
	if sim.f[i].state == Sim.St.DEAD:
		arena.thud(Vector3(p.x, 0, p.z), n >= 10, rigs[i].rotation.y)
	else:
		var v: Vector3 = Vector3(sim.f[i].x, 0, sim.f[i].lane) - was[i]
		arena.leaves.kick(Vector3(p.x, 0, p.z), 0.8, v * 18.0, 1.3)


## A lamina corta o ar: folhas perto se levantam no rumo do golpe.
func _event(e: Dictionary) -> void:
	if e.type == "hit":
		how = e.attack
		plate = rigs[1 - e.who].armoured
	super(e)
	if e.type == "round":
		trapos.clear()
	if e.type in ["hit", "graze"] and not sim.training:
		_open(e)
	if e.type == "round": # comeca ja' virado para o rival: se o corpo girasse depois, a perna sairia de dentro da hakama
		for i in 2:
			rigs[i].rotation.y = atan2(sim.f[i].aim.x, sim.f[i].aim.y)
			was[i] = Vector3(sim.f[i].x, 0, sim.f[i].lane)
	if e.type == "whoosh":
		var o := sim.f[e.who]
		var d := Vector3(o.aim.x, 0, o.aim.y)
		arena.leaves.kick(Vector3(o.x, 0, o.lane) + d * 0.9, 0.9, d * 0.9, 0.9 if e.attack != "low" else 1.8)
	if e.type == "hit" and not sim.training: # a lamina leva o sangue: fios no rumo dela, os de tras saem um pouco depois
		var v: int = 1 - e.who
		var fd := float(sim.f[e.who].facing)
		var way: Vector3 = {"over": Vector3(fd * 0.55, 0.75, 0.35), "side": Vector3(fd * 0.95, 0.75, 0.35), "thrust": Vector3(fd * 0.9, 0.45, 0.25), "low": Vector3(fd * 0.9, 0.55, 0.45)}[e.attack]
		var p: Vector3 = rigs[v].wound_world()
		var big: bool = e.fatal
		for i in 4 if big else 3: # preso na lamina, o corpo sangra pouco: o jorro vem quando ela sai
			var turn := Vector3(randf_range(-0.35, 0.35), randf_range(-0.30, 0.55), randf_range(-0.45, 0.45))
			fx.rope(p, way + turn, (34 if i < 2 else 20) if big else 20, (5.4 if big else 4.4) * randf_range(0.75, 1.1), i * 0.022)
		_snd("sangue", 0.55 if big else 0.35)
		fx.burst(RealFx.MIST_, p, 7 if big else 4, way, 0.6, 2.2, 0.050, 0.45, Color(0.22, 0.02, 0.02, 0.55))


## O corte abre a roupa: pedacos voam no rumo da lamina e uma tira fica pendurada. No golpe final, a lamina fica presa.
func _open(e: Dictionary) -> void:
	var v: int = 1 - e.who
	var big: bool = e.type == "hit" and e.fatal
	if big:
		var cut: Dictionary = rigs[v].cuts[-1]
		var stay: bool = e.attack in ["thrust", "over"]
		if stay:
			turn_ = 1 - turn_
			stay = turn_ == 1 if choice < 0 else choice == 1
		rigs[e.who].presa = Presa.new(rigs[e.who], rigs[v], e.attack, stay, cut)
		rigs[v].stuck = rigs[e.who].presa
		rigs[e.who].bloody(0.30) # o que atravessa o corpo volta vermelho de ponta a ponta
	var w: Dictionary = rigs[v].torn_at()
	if w.is_empty():
		return
	var fd := float(sim.f[e.who].facing)
	var way: Vector3 = {"over": Vector3(fd * 0.3, -0.3, 0.7), "side": Vector3(fd * 0.6, 0.35, 0.8), "thrust": Vector3(-fd * 0.5, 0.2, 0.5), "low": Vector3(fd * 0.5, 0.4, 0.8)}[e.attack]
	if e.type == "graze":
		trapos.tear(w, way, 1, 0.024, 0.0)
	elif e.attack == "thrust":
		trapos.tear(w, way, 1, 0.014, 0.0)
	elif big:
		trapos.tear(w, way, 5, 0.034, 0.12)
	else:
		trapos.tear(w, way, 3, 0.027, 0.09)
	_snd("rasgo", 0.8 if big else 0.55)
	fx.burst(RealFx.CHAFF, w.at, 9 if big else 5, way + w.n, 0.9, 1.3, 0.006, 1.2, Color(w.m.get_shader_parameter("color_a")).lightened(0.15)) # fiapos


## A forca para arrancar a lamina, batida por batida.
func _pry(i: int, h: Presa) -> void:
	var v := 1 - i
	for n: String in h.news:
		match n:
			"entra":
				_snd("osso", 0.9)
				shake = maxf(shake, 0.30)
			"puxa":
				_snd("puxa", 0.75)
				_snd("effort", 0.42, 0.94, i)
				rigs[v].impact(1.0, Vector3(0, 0.1, 1.0), true) # o corpo vem junto
				fx.rope(rigs[v].wound_world(), Vector3(-sim.f[v].facing * -0.3, 0.1, 0.6), 12, 1.6, 0.0)
				shake = maxf(shake, 0.22)
				_buzz(18, i)
			"forca":
				_snd("effort", 0.62, 0.88, i)
				_snd("puxa", 0.9, 0.9)
				rigs[v].impact(1.3, Vector3(0, 0.1, 1.0), true)
				_buzz(25, i)
			"livre":
				_snd("arranca", 1.0)
				_snd("sangue", 0.6)
				var p: Vector3 = rigs[v].wound_world()
				var back := Vector3(-float(sim.f[i].facing), 0.35, 0.35)
				for j in 7:
					fx.rope(p, back + Vector3(randf_range(-0.3, 0.3), randf_range(-0.2, 0.6), randf_range(-0.3, 0.5)), 30 if j < 2 else 18, 4.2 * randf_range(0.6, 1.1), j * 0.02)
				rigs[v].impact(1.6, Vector3(0, 0, 1.0), true)
				var c: Dictionary = rigs[v].cuts[-1]
				if h.kind == "thrust": # o pano que entrou com a lamina volta para fora com ela
					for q: Dictionary in rigs[v].cuts.slice(-2):
						q.k = 0.010
						q.v = 0.55
						q.w = 0.018
						q.f = 0.0105
				else:
					c.l *= 1.25
					c.w *= 1.15
					c.f *= 1.25
				rigs[v]._paint_cuts()
				rigs[i].bloody(0.3)
				shake = maxf(shake, 0.5)
				_buzz(70, i)
			"larga":
				_snd("tired", 0.7, 1.0, i)
	h.news.clear()


## Golpe final: jorra no compasso do coracao, cada vez mais fraco; no chao, a poca cresce devagar debaixo do corpo.
func _bleed(dt: float) -> void:
	super(dt)
	for i in 2:
		var o := sim.f[i]
		if o.state != Sim.St.DEAD or sim.training:
			pulse[i] = 0.35
			spread[i] = 0.0
			continue
		pulse[i] -= dt
		var p: Vector3 = rigs[i].wound_world()
		if pulse[i] <= 0.0 and o.t < 210:
			pulse[i] = 0.46 + o.t * 0.0012
			var k := clampf(1.0 - o.t / 230.0, 0.0, 1.0)
			var held: bool = rigs[i].stuck != null and rigs[i].stuck.held()
			var n: Vector3 = rigs[i].cut_out(rigs[i].cuts[-1])
			for j in 2:
				fx.rope(p, n * 0.8 + Vector3(randf_range(-0.25, 0.25), 0.25 * k - 0.2, randf_range(-0.1, 0.3)), int(lerpf(7, 18, k)), lerpf(0.5, 1.9, k) * (0.45 if held else 1.0), j * 0.03)
		if p.y < 0.45 and spread[i] < 1.0:
			var was: float = spread[i]
			spread[i] = minf(1.0, spread[i] + dt / 2.8)
			if int(spread[i] * 14.0) != int(was * 14.0):
				var q: float = 0.12 + 0.46 * sqrt(spread[i])
				soil_blood(p + Vector3(0.05, 0, 0.10), q)


func soil_blood(p: Vector3, r: float) -> void:
	arena.soil.stamp(p, 0.9, r, r * 0.66, 0.0, 0.0, 0.97, 0.0, 0.07)


## Poucas gotas grossas alem dos fios: o resto da forma vem de rope().
func _blood(p: Vector3, n: int, dir: Vector3) -> void:
	fx.burst(Fx.K.BLOOD, p, n * 2 / 3, dir + Vector3(0, 0.3, 0), 0.55, 2.6, 0.011, 1.4, Color("5a080a"))


## Lascas de aco: muitas, finas, espalhadas, e algumas que demoram a apagar.
func _sparks(p: Vector3, n: int, dir: Vector3) -> void:
	fx.burst(Fx.K.SPARK, p, n * 3, dir, 1.15, 5.4, 0.0062, 0.42, Color("ffe2b0"))
	fx.burst(Fx.K.SPARK, p, n, dir + Vector3(0, 0.6, 0), 1.0, 2.4, 0.0048, 0.85, Color("ffd090"))


var pulse := [0.35, 0.35]
var spread := [0.0, 0.0] ## quanto a poca ja' se abriu
var how := "" ## o golpe que acabou de acertar
var plate := false ## quem apanhou veste armadura

## A pisada soa conforme o chao; o golpe, conforme o que a lamina encontra: tinido so' de aco contra aco.
func _snd(id: String, vol := 1.0, pitch := 1.0, who := -1) -> void:
	match id:
		"step":
			id = arena.foley
			vol *= 0.85 # o passo fica atras da luta: da' o lugar, nao chama atencao
			super("roupa", vol * 1.1, pitch, who)
		"dodge": # o pe' empurra o chao com forca
			super(arena.foley, vol * 0.55, pitch * 1.05, who)
		"body": # corpo que cai no capim, na areia, na agua
			super(arena.foley, vol * 0.9, pitch * 0.72, who)
		"hit":
			id = "placa" if plate else "carne"
			if how == "thrust" and vol > 0.9:
				super("fura", vol * 0.55, pitch * 1.1, who)
		"fatal":
			id = "placaf" if plate else ("fura" if how == "thrust" else "carnef")
			if plate and how == "thrust":
				super("fura", vol * 0.7, pitch, who)
	super(id, vol, pitch, who)

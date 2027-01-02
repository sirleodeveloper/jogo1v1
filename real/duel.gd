extends "res://view/duel_view.gd"
## O mesmo duelo, com lutadores e lugar realistas.

const RealRig = preload("res://real/rig.gd")
const RealArena = preload("res://real/arena.gd")
const RealFx = preload("res://real/fx.gd")
const Pano = preload("res://real/pano.gd")
const Sonda = preload("res://real/sonda.gd")
var pano: Pano
const Trapos = preload("res://real/trapos.gd")
const Arsenal = preload("res://sim/arsenal.gd")
const Presa = preload("res://real/presa.gd")
var trapos := Trapos.new()
var mode := {} ## real/modos.gd
var entry := ["", ""] ## titulo e linha da entrada, quando a luta tem um so' assalto
var choice := -1 ## testes: 1 a lamina fica, 0 sai
var dark := 0 ## quadros em que a roupa rasgada e' desenhada com a tela escura, so' para o shader ficar pronto
var turn_ := randi() % 2 ## as duas formas se revezam, para nenhuma virar regra


func start(a: Dictionary, b: Dictionary, arena_id: String, level: int, training: bool, sd: int) -> void:
	arena = RealArena.new()
	add_child(arena)
	arena.build(arena_id)
	sim.training = training
	sim.need = int(mode.get("need", 2))
	sim.lethal = mode.get("lethal", false)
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
		if not preload("res://real/quality.gd").now().lite:
			pano.sonda = Sonda.new()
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
		arena.probe(null)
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
	for i in rigs.size():
		rigs[i].gap = sim.distance()
		rigs[i].foe = rigs[1 - i] if rigs.size() > 1 else null
		rigs[i].air = arena.breeze_at(rigs[i].global_position)
	super(dt, frac)
	for i in 2:
		if rigs[i].presa:
			rigs[i].seat_blade()
			if rigs[i].presa.kind == "thrust" and rigs[i].presa.held():
				rigs[1 - i].seat_exit(rigs[i].sword.global_transform)
			_pry(i, rigs[i].presa)
	trapos.step(dt)
	if dt > 0.0:
		_breathe(dt)
	if pano:
		pano.mid = (rigs[0].global_position + rigs[1].global_position) * 0.5
		pano.sun = arena.sun.global_transform.basis.z
		pano.run()
		if pano.sonda and pano.sonda.live and not arena.probed:
			arena.probe(pano.sonda.tex)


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


func _heading(n: int) -> Array:
	var h: Array = entry if entry[0] != "" else super(n)
	return [h[0], "%s   ×   %s" % [RealRig.Visual.blade_name(rigs[0].visual), RealRig.Visual.blade_name(rigs[1].visual)]] if mode.get("mix", false) else h


## Modo Aleatorio: assalto novo, espadas novas. O corpo e a roupa ficam como estao.
func _shuffle() -> void:
	for i in 2:
		var v: Dictionary = RealRig.Visual.any_sword(rigs[i].visual)
		rigs[i].rearm(v)
		sim.f[i].stats = Arsenal.stats(RealRig.Visual.sword(v), "livre")


## A lamina corta o ar: folhas perto se levantam no rumo do golpe.
func _event(e: Dictionary) -> void:
	if e.type == "round" and e.n > 1 and mode.get("mix", false):
		_shuffle()
	if e.type in ["hit", "graze"]:
		victim = 1 - e.who
		how = e.attack
	super(e)
	match e.type:
		"hit", "graze":
			if sim.training: # no treino ninguem se fere, mas sente
				rigs[1 - e.who].feel(e, sim.f[1 - e.who])
			rigs[1 - e.who].struck(e, rigs[e.who])
		"guard_break":
			rigs[e.who].rosto.startle(1.0)
		"parry":
			rigs[1 - e.who].rosto.startle(0.65)
		"clash":
			for r in rigs:
				r.rosto.flinch(0.8)
	if e.type in ["round_end", "match_end"] and e.winner >= 0: # so' quem ficou de pe' solta o ar
		later.append([1.5, "alivio_" + rigs[e.winner].sex, 0.38, 0.86, int(e.winner)])
	if e.type == "round":
		later.clear()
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
	fx.burst(RealFx.CHAFF, w.at, 9 if big else 5, way + w.n, 0.9, 1.3, 0.006, 1.2, Color(w.m.get_shader_parameter("color_a")).lightened(0.15)) # fiapos


## A forca para arrancar a lamina, batida por batida.
func _pry(i: int, h: Presa) -> void:
	var v := 1 - i
	for n: String in h.news:
		match n:
			"entra":
				_snd("osso", 0.9, 1.0, v)
				shake = maxf(shake, 0.30)
			"puxa":
				_snd("puxa", 0.75, 1.0, v)
				_snd("effort", 0.30, 0.84, i)
				rigs[v].impact(1.0, Vector3(0, 0.1, 1.0), true) # o corpo vem junto
				fx.rope(rigs[v].wound_world(), Vector3(-sim.f[v].facing * -0.3, 0.1, 0.6), 12, 1.6, 0.0)
				shake = maxf(shake, 0.22)
				_buzz(18, i)
			"forca":
				_snd("effort", 0.44, 0.80, i)
				_snd("torce", 0.9, 1.0, v)
				rigs[v].impact(1.3, Vector3(0, 0.1, 1.0), true)
				_buzz(25, i)
			"livre":
				_snd("arranca", 1.0, 1.0, v)
				later.append([0.30, "sangue", 0.6, 1.0, v])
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
				_snd("alivio_" + rigs[i].sex, 0.42, 0.86, i)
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
			_snd("jorro", lerpf(0.06, 0.34, k), 1.0, i)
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

## ---------------------------------------------------------------- sons (game/audio.gd)
## Cada som responde ao que o corpo fez: o passo ao rumo e a' pressa, a espada ao peso e ao golpe, o corte ao que havia debaixo do fio.
const VOZ := {"effort": "esforco", "hurt": "dor", "death": "morre", "tired": "folego"}
var lung := [2.0, 2.0] ## segundos ate' o proximo folego que se ouve
var prev := [0, 0] ## estado do quadro anterior, para ouvir o pouso da esquiva
var flip := [0, 0]
var quiet_ := [0.0, 0.0]
var later := [] ## sons marcados para daqui a pouco: [segundos, nome, volume, tom, quem]


func soil_id(kind: String) -> String:
	return kind + "_" + String(arena.foley).trim_prefix("step_")


## O jeito de pisar: recuar tateia e arrasta, avancar bate inteiro, de lado os dois se alternam, ferido puxa a perna.
func _step(i: int) -> void:
	var o: Sim.Fighter = sim.f[i]
	var v: Vector2 = o.vel * 60.0
	var go := v.dot(o.aim)
	var fast := v.length()
	var mass: float = o.stats.mass
	var vol := 0.18 * (0.72 + 0.28 * mass)
	var tone := 1.06 - 0.07 * mass
	if o.state == Sim.St.DODGE or quiet_[i] > 0.0: # o pe' que so' se ajeita logo depois do outro nao bate de novo
		return # quem soa e' o empurrao e o pouso
	flip[i] += 1
	quiet_[i] = 0.17
	if o.state == Sim.St.ATTACK:
		_snd(soil_id("corre"), vol * 1.30, tone * 0.96, i) # o pe' que leva o golpe entra com o peso todo
	elif o.state in [Sim.St.HURT, Sim.St.STAGGER]:
		_snd(soil_id("recua"), vol * 1.45, tone * 0.94, i)
		_snd(soil_id("corre"), vol * 0.55, tone * 0.90, i)
	elif go < -0.30:
		_snd(soil_id("recua"), vol * lerpf(0.75, 1.15, clampf(fast / 1.6, 0.0, 1.0)), tone, i)
	elif go > 1.45:
		_snd(soil_id("corre"), vol * lerpf(0.72, 1.10, clampf((fast - 1.4) / 0.8, 0.0, 1.0)), tone * lerpf(0.98, 1.05, clampf(fast - 1.4, 0.0, 1.0)), i)
	elif fast > 0.45 and absf(go) < fast * 0.6 and flip[i] % 2 == 0:
		_snd(soil_id("recua"), vol * 0.85, tone * 1.04, i)
	else:
		_snd(arena.foley, vol * lerpf(0.55, 0.95, clampf(fast / 1.3, 0.0, 1.0)), tone, i)
	if (o.leg_wound and flip[i] % 2 == 0) or (o.breath() < 0.35 and flip[i] % 3 == 0): # a perna que nao levanta
		_snd(soil_id("recua"), vol * 0.7, tone * 0.88, i)
	_snd("malha" if rigs[i].armoured else "roupa", (0.15 if rigs[i].armoured else 0.20) * clampf(0.35 + fast * 0.45, 0.35, 1.1), 1.0, i)


func _slip(e: Dictionary) -> void:
	var o: Sim.Fighter = sim.f[e.who]
	var tired: bool = o.dur > 24
	_snd(soil_id("salta"), 0.40 if not tired else 0.30, 1.05 - 0.06 * float(o.stats.mass), e.who)
	_snd("gira" if absf(e.dir.y) > 0.5 else "dodge", 0.62, 0.94 if tired else 1.0, e.who)
	if rigs[e.who].armoured:
		_snd("malha", 0.42, 0.95, e.who)


## Ferro leve risca, ferro pesado empurra o ar; a estocada e' um sopro reto. A voz so' sai no golpe que custa.
func _air(e: Dictionary, w: int) -> void:
	var o: Sim.Fighter = sim.f[e.who]
	var hard := clampf(float(o.power), 0.7, 1.5)
	if e.attack == "thrust":
		_snd("estoca_%d" % w, 0.80 * lerpf(0.85, 1.1, hard - 0.7), 1.0, e.who)
	else:
		_snd("whoosh_%d" % w, 0.84 * lerpf(0.85, 1.15, hard - 0.7), {"over": 0.92, "side": 1.0, "low": 1.07}[e.attack], e.who)
	_snd("roupa", 0.40, 1.1, e.who)
	if e.attack == "over" or w == 2 or o.tired or randf() < 0.22:
		_snd("effort", 0.24 if e.attack != "over" else 0.32, 1.0, e.who)


## Folego que se ouve so' quando falta: sobe devagar com o cansaco e a ferida, e cala no meio do golpe.
func _breathe(d: float) -> void:
	for i in 2:
		var o: Sim.Fighter = sim.f[i]
		var s: int = prev[i]
		quiet_[i] -= d
		prev[i] = o.state
		if s == Sim.St.DODGE and o.state != Sim.St.DODGE and o.state != Sim.St.DEAD:
			_snd(soil_id("pousa"), 0.28 * (0.72 + 0.28 * float(o.stats.mass)), 1.05 - 0.06 * float(o.stats.mass), i)
			_snd("malha" if rigs[i].armoured else "roupa", 0.35, 0.95, i)
		if sim.phase != Sim.Ph.FIGHT or o.state == Sim.St.DEAD:
			lung[i] = 1.2 + 0.5 * i
			continue
		var need: float = 1.0 if o.exhausted else maxf(smoothstep(0.35, 1.0, 1.0 - o.breath()), 0.30 if o.wounds > 0 else 0.0)
		lung[i] -= d * lerpf(0.55, 1.0, need)
		if need < 0.08 or lung[i] > 0.0 or o.state in [Sim.St.ATTACK, Sim.St.DODGE, Sim.St.HURT]:
			continue
		lung[i] = lerpf(2.1, 1.35, need) * randf_range(0.92, 1.12)
		_snd("tired", lerpf(0.16, 0.72, need) * (1.0 if i == 0 else 0.75), lerpf(0.96, 1.10, need), i)
	for q: Array in later.duplicate():
		q[0] -= d
		if q[0] <= 0.0:
			later.erase(q)
			_snd(q[1], q[2], q[3], q[4])


## O que a lamina encontrou: "ferro", "malha", "couro", "pano" ou "pele". No treino ninguem se fere, e vale a roupa que veste.
func _under(v: int) -> String:
	var r: Node3D = rigs[v]
	if sim.training or r.cuts.is_empty():
		return "malha" if r.armoured else "pano"
	var c: Dictionary = r.cuts[-1]
	for q: Dictionary in r.cuts: # a roupa ja' estava aberta ali: desta vez e' so' a pele
		if not is_same(q, c) and q.bone == c.bone and (q.p as Vector3).distance_to(c.p) < 0.055:
			return "pele"
	return {"": "pele", "iron": "ferro", "malha": "malha", "couro": "couro"}.get(c.on, "pano")


## Golpe que entrou, raspao ou morte. So' ferro e argola tinem; couro rasga surdo, como pano grosso.
func _cut_snd(kind: String) -> void:
	var v := victim
	var m := _under(v)
	var metal := m in ["ferro", "malha"]
	match kind:
		"graze": # so' o pano, ou so' a pele
			match m:
				"ferro", "malha": _snd("placa", 0.40, 1.08, v)
				"couro": _snd("cpano", 0.70, 0.84, v)
				"pano": _snd("cpano", 0.72, 1.06, v)
				_: _snd("cpele", 0.55, 1.08, v)
		"hit":
			if metal:
				_snd("placa", 0.75 if m == "ferro" else 0.50, 1.0, v)
			if how == "thrust":
				_snd("fura", 0.72, 1.08, v)
			elif m == "pele":
				_snd("cpele", 1.0, 1.0, v)
			elif m != "ferro":
				_snd("cambos", 0.95 if m == "pano" else 0.85, 0.88 if m == "couro" else 1.0, v)
			_snd("sangue", 0.34, 1.0, v)
		"fatal":
			if metal:
				_snd("placaf" if how != "thrust" else "placa", 0.75 if m == "ferro" else 0.50, 0.94, v)
			_snd("fura" if how == "thrust" else "cfundo", 1.0, 0.94 if m == "couro" else 1.0, v)
			if how == "thrust":
				later.append([0.13, "vara", 0.80, 1.0, v]) # a ponta aparece do outro lado
			later.append([0.24, "sangue", 0.55, 1.0, v])


var victim := 1


func _snd(id: String, vol := 1.0, pitch := 1.0, who := -1) -> void:
	if audio == null:
		return
	match id:
		"fatal", "hit":
			_cut_snd("graze" if id == "hit" and vol < 0.9 else id)
			return
		"body", "knee": # corpo que cai no capim, na areia, na agua
			who = victim
			_snd(soil_id("pousa"), vol * (0.75 if id == "body" else 0.45), pitch * 0.80, who)
			if rigs[who].armoured:
				_snd("malha", 0.7, 0.85, who)
		"hurt":
			if vol < 0.5: # raspao nao arranca grito: so' o ar entre os dentes
				id = "susto_" + rigs[who].sex
				vol = 0.42
			else:
				vol *= 0.80
		"effort":
			if vol < 0.2 and randf() < 0.55: # nem toda defesa tira som da garganta
				return
		"sword_drop":
			who = victim
	if VOZ.has(id):
		id = VOZ[id] + "_" + rigs[who].sex
	if id.begins_with("morre"): # so' ar que sai do peito: fica grave em qualquer pessoa
		audio.play(id, vol, minf(pitch, 1.0) * randf_range(0.94, 1.0), side_of(who))
		return
	if who >= 0 and (id.ends_with("_m") or id.ends_with("_f")): # cada pessoa na sua altura
		pitch *= rigs[who].voice
	audio.play(id, vol, pitch, side_of(who))

extends RefCounted
## Rival controlado pelo jogo. Só enxerga o que o jogador faria: vê o golpe com atraso e pode errar.

const Sim = preload("res://sim/duel_sim.gd")

const LEVELS := [
	{"name": "Aprendiz", "react": 28, "jitter": 8, "defend": 0.42, "right": 0.62, "parry": 0.03, "aggr": 0.011, "punish": 0.30, "feint": 0.0, "care": 0.3},
	{"name": "Duelista", "react": 22, "jitter": 6, "defend": 0.66, "right": 0.80, "parry": 0.12, "aggr": 0.018, "punish": 0.58, "feint": 0.05, "care": 0.6},
	{"name": "Veterano", "react": 17, "jitter": 4, "defend": 0.78, "right": 0.88, "parry": 0.20, "aggr": 0.024, "punish": 0.80, "feint": 0.12, "care": 0.85},
	{"name": "Mestre", "react": 12, "jitter": 3, "defend": 0.95, "right": 0.98, "parry": 0.46, "aggr": 0.034, "punish": 1.0, "feint": 0.18, "care": 1.0},
]

var rng := RandomNumberGenerator.new()
var lv: Dictionary
var me := 1
var plan := "" ## defesa escolhida para o golpe que está vindo
var plan_at := 0
var seen := -1
var hold := 0
var hold_bits := 0
var wander := 0
var wander_dir := 0
var circle := 0.0 ## rodeia o rival enquanto mede a distância
var feint_at := -1
var habits := {"over": 1.0, "side": 1.0, "thrust": 1.0, "low": 1.0}
var tick := 0


func setup(level: int, side: int, sd: int) -> void:
	lv = LEVELS[clampi(level, 0, 3)]
	me = side
	rng.seed = sd


func think(sim: Sim) -> int:
	tick += 1
	var o: Sim.Fighter = sim.f[me]
	var e: Sim.Fighter = sim.f[1 - me]
	if sim.phase != Sim.Ph.FIGHT:
		seen = -1
		hold = 0
		return 0
	var fwd := Sim.RIGHT if o.facing > 0 else Sim.LEFT
	var back := Sim.LEFT if o.facing > 0 else Sim.RIGHT
	var d := sim.distance()

	if o.state == Sim.St.ATTACK and feint_at >= 0:
		if o.t >= feint_at:
			feint_at = -1
			hold = 8
			hold_bits = Sim.BLOCK
	if hold > 0:
		hold -= 1
		return hold_bits

	# --- ver o golpe chegando ---
	if e.state == Sim.St.ATTACK and e.phase() == "wind":
		if seen != tick - 1:
			habits[e.attack] += 1.0
			_choose_defense(sim, o, e)
		seen = tick
	elif e.state == Sim.St.ATTACK and e.phase() == "act":
		seen = tick if seen == tick - 1 else -1
	else:
		plan = ""
	if plan != "" and seen == tick:
		var threat := d <= sim.reach_of(e, e.attack) + 0.55
		if threat and e.t >= plan_at:
			match plan:
				"high":
					return Sim.BLOCK
				"low":
					return Sim.BLOCK | Sim.DOWN
				"back":
					plan = "gone"
					return Sim.DODGE | back
				"side":
					plan = "gone"
					return Sim.DODGE | (Sim.UP if rng.randf() < 0.5 else Sim.DOWN)
				"hit":
					plan = "gone"
					return _attack(sim, o, "thrust", fwd)
		if plan == "none":
			pass
		elif plan != "gone":
			return 0

	if o.state != Sim.St.IDLE and o.state != Sim.St.BLOCK:
		return 0

	# --- castigar abertura ---
	var open := 0
	if e.state == Sim.St.STAGGER or e.state == Sim.St.HURT:
		open = e.dur - e.t
	elif e.state == Sim.St.ATTACK and e.phase() == "rec":
		open = e.dur - e.t
	if open > 0 and rng.randf() < lv.punish * 0.35:
		var best := ""
		for a in (["thrust", "over", "side", "low"] if o.stats.thrust > o.stats.cut * 1.15 else ["over", "side", "thrust", "low"]):
			var w: float = Sim.ATTACKS[a].wind * o.stats.time
			if d <= sim.threat(o, a) and w <= open + 3:
				best = a
				break
		if best != "":
			return _attack(sim, o, best, fwd)
		if d > sim.reach_of(o, "side"):
			return fwd

	# --- distância e ritmo ---
	var my_reach := sim.threat(o, "thrust" if o.stats.thrust > o.stats.cut * 1.15 else "side")
	var low_st := o.stamina < lerpf(12.0, 42.0, lv.care) or o.exhausted
	if low_st:
		if d < sim.threat(e, "thrust") + 0.15:
			return back if absf(o.x) < Sim.ARENA - 0.1 else (Sim.BLOCK if rng.randf() < 0.9 else 0)
		return 0
	if d <= sim.threat(o, "thrust") - 0.03 and rng.randf() < lv.aggr * (1.6 if sim.sudden else 1.0) * (1.5 if e.exhausted else 1.0):
		var opts := []
		for a in ["over", "side", "thrust", "low"]:
			if d <= sim.threat(o, a) - 0.02:
				opts.append(a)
				# prefere o que a própria espada faz melhor
				var pw: float = Sim.ATTACKS[a].power * (o.stats.thrust if a == "thrust" else o.stats.cut)
				if pw >= 0.95:
					opts.append(a)
				if a == "thrust" and o.stats.thrust > o.stats.cut * 1.15:
					opts.append(a)
					opts.append(a)
		if not opts.is_empty():
			var a: String = opts[rng.randi() % opts.size()]
			# contra guarda alta parada, procurar as pernas
			if e.state == Sim.St.BLOCK and not e.guard_low and opts.has("low") and rng.randf() < lv.right * 0.7:
				a = "low"
			elif e.state == Sim.St.BLOCK and e.guard_low and opts.has("over"):
				a = "over"
			if o.can_combine() and rng.randf() < lv.feint:
				feint_at = roundi(Sim.ATTACKS[a].wind * o.stats.time * 0.35)
			return _attack(sim, o, a, fwd)
	if wander <= 0:
		wander = rng.randi_range(14, 44)
		var want := my_reach + rng.randf_range(-0.25, 0.45)
		wander_dir = 1 if d > want else -1
		if rng.randf() < 0.22:
			wander_dir = 0
		circle = [0.0, 0.0, 0.55, -0.55, 0.9, -0.9][rng.randi() % 6]
	wander -= 1
	var way := o.aim * float(wander_dir)
	if d > my_reach + 1.0:
		way = o.aim
	# no canto, sai girando em vez de ficar encurralado
	if o.lane < Sim.LANE_FAR + 0.15:
		circle = absf(circle)
	elif o.lane > Sim.LANE_NEAR - 0.15:
		circle = -absf(circle)
	way += Vector2(0, circle)
	return Sim.pack(0, way) if way != Vector2.ZERO else 0


func _attack(_sim: Sim, _o: Sim.Fighter, a: String, fwd: int) -> int:
	# solta o botão no quadro seguinte para o próximo aperto valer
	hold = 1
	hold_bits = 0
	match a:
		"over":
			return Sim.ATTACK | Sim.UP
		"low":
			return Sim.ATTACK | Sim.DOWN
		"thrust":
			return Sim.ATTACK | fwd
	return Sim.ATTACK


func _choose_defense(sim: Sim, o: Sim.Fighter, e: Sim.Fighter) -> void:
	plan = "none"
	plan_at = lv.react + rng.randi_range(-lv.jitter, lv.jitter)
	if rng.randf() > lv.defend:
		return
	var knows: bool = rng.randf() < lv.right
	var atk := e.attack
	if not knows:
		# chuta pelo que o jogador mais usa
		var tot := 0.0
		for k in habits:
			tot += habits[k]
		var r := rng.randf() * tot
		for k in habits:
			r -= habits[k]
			if r <= 0.0:
				atk = k
				break
	if rng.randf() < lv.parry:
		plan = "low" if atk == "low" else "high"
		plan_at = maxi(plan_at, e.wind - rng.randi_range(1, 6))
		return
	var r2 := rng.randf()
	if (o.exhausted or o.stamina < 30.0 or r2 < 0.24) and o.stamina > 12.0:
		plan = "side" if (atk == "over" or atk == "thrust") and rng.randf() < 0.55 else "back"
		plan_at = maxi(plan_at, e.wind - 11 + rng.randi_range(-1, lv.jitter + 2)) # atrasado, leva de raspao
	elif r2 > 0.93 and sim.threat(o, "thrust") > sim.distance() and e.wind - plan_at > 28:
		plan = "hit"
	else:
		plan = "low" if atk == "low" else "high"

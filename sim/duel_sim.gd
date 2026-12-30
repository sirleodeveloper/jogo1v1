extends RefCounted
## Lógica do duelo a 60 quadros por segundo. Não conhece cenas, som nem toque:
## recebe os botões dos dois lados e devolve estado e eventos. Mesma entrada, mesmo resultado.

const Arsenal = preload("res://sim/arsenal.gd")

const LEFT := 1
const RIGHT := 2
const UP := 4
const DOWN := 8
const ATTACK := 16
const BLOCK := 32
const DODGE := 64

enum St { IDLE, ATTACK, BLOCK, DODGE, STAGGER, HURT, DEAD, WIN }
enum Ph { INTRO, FIGHT, ROUND_END, MATCH_END }

const ARENA := 4.6
const BODY_GAP := 1.08
const MAX_STAMINA := 100.0
const COMBO_STAMINA := 50.0 ## abaixo disso o corpo só faz uma coisa de cada vez
const SLOW_FROM := 85.0 ## acima disso ainda está inteiro
const SLOW_WALK := 0.52 ## andar com o fôlego zerado
const SLOW_DODGE := 0.72
const SLOW_ATTACK := 1.16 ## tempo do golpe com o fôlego zerado
const BLEED := 0.045 ## fôlego máximo perdido por quadro com ferida aberta
const BLEED_MIN := 55.0
const ROUND_LIMIT := 40 * 60 ## depois disso todo golpe limpo é fatal
const WINS_NEEDED := 2

const ATTACKS := {
	"over": {"wind": 25, "act": 4, "rec": 26, "power": 1.38, "reach": -0.05, "cost": 25.0, "lunge": 0.42, "kind": "cut"},
	"side": {"wind": 17, "act": 5, "rec": 20, "power": 1.0, "reach": -0.02, "cost": 18.0, "lunge": 0.30, "kind": "cut"},
	"thrust": {"wind": 15, "act": 4, "rec": 24, "power": 0.98, "reach": 0.16, "cost": 17.0, "lunge": 0.46, "kind": "thrust"},
	"low": {"wind": 18, "act": 5, "rec": 22, "power": 0.80, "reach": -0.02, "cost": 17.0, "lunge": 0.28, "kind": "cut"},
}


class Fighter:
	var stats: Dictionary
	var x := 0.0
	var lane := 0.0 ## deslocamento em profundidade durante o passo lateral
	var facing := 1
	var state: int = 0
	var t := 0
	var dur := 0
	var attack := ""
	var wind := 0
	var act := 0
	var rec := 0
	var power := 1.0
	var tired := false
	var hit_done := false
	var guard_low := false
	var block_age := 0
	var block_lock := 0
	var stun := 0
	var dodge_dir := Vector2.ZERO
	var dodge_k := 1.0
	var stamina := 100.0
	var max_stamina := 100.0 ## cai devagar enquanto sangra
	var regen_wait := 0
	var exhausted := false
	var arm_wound := false
	var leg_wound := false
	var wounds := 0
	var wins := 0
	var vel := 0.0
	var want := 0.0 ## velocidade pedida; o corpo chega nela em poucos quadros
	var push := 0.0
	var prev := 0
	var buf := ""
	var buf_dir := 0
	var buf_t := 0
	var death := ""
	var hurt_by := "" ## último golpe recebido, para a reação do corpo

	func phase() -> String:
		if state != St.ATTACK:
			return ""
		if t < wind:
			return "wind"
		return "act" if t < wind + act else "rec"

	## 0 sem fôlego, 1 inteiro. Cai aos poucos, junto com a barra.
	func breath() -> float:
		return clampf(stamina / SLOW_FROM, 0.0, 1.0)

	## Ainda consegue juntar duas ações (andar com a guarda, emendar passo e golpe, fintar)?
	func can_combine() -> bool:
		return stamina >= COMBO_STAMINA and not exhausted


var f: Array[Fighter] = []
var phase: int = Ph.INTRO
var phase_t := 0
var clock := 0
var round_no := 1
var sudden := false
var last_winner := -1
var events: Array[Dictionary] = []
var training := false


func setup(build_a: Dictionary, build_b: Dictionary) -> void:
	f.clear()
	for b in [build_a, build_b]:
		var n := Fighter.new()
		n.stats = Arsenal.stats(b.sword, b.style)
		f.append(n)
	round_no = 1
	_start_round()


func _start_round() -> void:
	for i in 2:
		var o := f[i]
		var keep := Fighter.new()
		keep.stats = o.stats
		keep.wins = o.wins
		keep.prev = o.prev
		keep.x = -1.55 if i == 0 else 1.55
		keep.facing = 1 if i == 0 else -1
		f[i] = keep
	phase = Ph.INTRO
	phase_t = 0
	clock = 0
	sudden = false
	events.append({"type": "round", "n": round_no})


func distance() -> float:
	return absf(f[1].x - f[0].x)


func reach_of(o: Fighter, atk: String) -> float:
	var r: float = o.stats.reach + ATTACKS[atk].reach
	if atk == "thrust":
		r += o.stats.thrust_reach
	return r


## Distância em que o golpe ainda acerta contando o passo à frente.
func threat(o: Fighter, atk: String) -> float:
	return reach_of(o, atk) + ATTACKS[atk].lunge * o.stats.lunge * 0.8


func step(in_a: int, in_b: int) -> void:
	events.clear()
	phase_t += 1
	match phase:
		Ph.INTRO:
			f[0].prev = in_a
			f[1].prev = in_b
			if phase_t >= 80:
				phase = Ph.FIGHT
				phase_t = 0
				events.append({"type": "fight"})
			return
		Ph.ROUND_END:
			for o in f:
				_advance_passive(o)
			if phase_t >= 190:
				round_no += 1
				_start_round()
			return
		Ph.MATCH_END:
			for o in f:
				_advance_passive(o)
			return
	clock += 1
	if clock == ROUND_LIMIT and not training:
		sudden = true
		events.append({"type": "sudden"})
	var inp := [in_a, in_b]
	for i in 2:
		_read_input(f[i], inp[i])
	for i in 2:
		_update(i, inp[i])
	_separate()
	_resolve_hits()
	for i in 2:
		f[i].prev = inp[i]


func _advance_passive(o: Fighter) -> void:
	o.t += 1
	o.vel = 0.0
	o.x = clampf(o.x + o.push, -ARENA, ARENA)
	o.push *= 0.86
	o.lane *= 0.9
	if o.state == St.ATTACK and o.t >= o.dur:
		o.state = St.WIN
		o.t = 0


func _read_input(o: Fighter, now: int) -> void:
	var pressed := now & ~o.prev
	if pressed & ATTACK:
		o.buf = "attack"
		o.buf_dir = now
		o.buf_t = 9
	elif pressed & DODGE:
		o.buf = "dodge"
		o.buf_dir = now
		o.buf_t = 9
	elif o.buf_t > 0:
		o.buf_t -= 1
		# aceita a direção apertada logo depois do botão (dedo no celular nunca é perfeito)
		if o.buf_t > 4 and not (o.buf_dir & (LEFT | RIGHT | UP | DOWN)):
			o.buf_dir = now
		if o.buf_t == 0:
			o.buf = ""


func attack_from_dir(o: Fighter, bits: int) -> String:
	if bits & UP:
		return "over"
	if bits & DOWN:
		return "low"
	var fwd := RIGHT if o.facing > 0 else LEFT
	if bits & fwd:
		return "thrust"
	return "side"


func _update(i: int, now: int) -> void:
	var o := f[i]
	var e := f[1 - i]
	o.t += 1
	if o.block_lock > 0:
		o.block_lock -= 1
	o.x += o.push
	o.push *= 0.84
	o.want = 0.0
	match o.state:
		St.IDLE:
			o.facing = 1 if e.x >= o.x else -1
			if _try_action(i, now):
				pass
			elif now & BLOCK:
				_enter_block(o, now)
			else:
				_walk(o, now, 1.0)
		St.BLOCK:
			o.facing = 1 if e.x >= o.x else -1
			o.block_age += 1
			o.guard_low = (now & DOWN) != 0
			if o.stun > 0:
				o.stun -= 1
			elif o.buf != "" and _try_action(i, now):
				pass
			elif not (now & BLOCK):
				_enter(o, St.IDLE)
				o.block_lock = 14
			elif o.can_combine():
				_walk(o, now, 0.42)
			# cansado, defender é defender: os pés ficam no lugar
		St.ATTACK:
			_update_attack(i, now)
		St.DODGE:
			_update_dodge(o)
			if o.t >= o.dur:
				_enter(o, St.IDLE)
			elif o.can_combine() and o.t > o.dur * 0.72 and o.buf == "attack":
				_try_action(i, now)
		St.STAGGER, St.HURT:
			if o.t >= o.dur:
				_enter(o, St.IDLE)
	_momentum(o)
	if o.state != St.DODGE:
		o.lane = move_toward(o.lane, 0.0, 0.035)
	_regen(o, now)
	o.x = clampf(o.x, -ARENA, ARENA)


## O passo ganha e perde velocidade em 4 a 6 quadros; lâmina pesada demora um pouco mais.
func _momentum(o: Fighter) -> void:
	if o.state == St.DODGE:
		o.vel = 0.0
		return
	var a: float = 0.034 * o.stats.accel * (1.0 if o.want != 0.0 else 1.35)
	o.vel = move_toward(o.vel, o.want, a)
	o.x += o.vel


func _enter(o: Fighter, s: int, dur := 0) -> void:
	o.state = s
	o.t = 0
	o.dur = dur


func _walk(o: Fighter, now: int, k: float) -> void:
	var d := int((now & RIGHT) != 0) - int((now & LEFT) != 0)
	if d == 0:
		return
	var sp: float = 0.034 * o.stats.move * k * lerpf(SLOW_WALK, 1.0, o.breath())
	if d != o.facing:
		sp *= 0.80
	if o.leg_wound:
		sp *= 0.62
	if o.exhausted:
		sp *= 0.85
	o.want = d * sp


func _enter_block(o: Fighter, now: int) -> void:
	_enter(o, St.BLOCK)
	o.guard_low = (now & DOWN) != 0
	# apertar bloqueio sem parar não dá aparo de graça
	o.block_age = 100 if o.block_lock > 0 else 0
	o.stun = 0


func _spend(o: Fighter, c: float) -> bool:
	var ok := o.stamina >= c and not o.exhausted
	o.stamina = maxf(0.0, o.stamina - c)
	o.regen_wait = 26
	if o.stamina <= 0.0 and not o.exhausted:
		o.exhausted = true
		events.append({"type": "exhausted", "who": f.find(o)})
	return ok


func _try_action(i: int, now: int) -> bool:
	var o := f[i]
	if o.buf == "attack":
		_start_attack(i, attack_from_dir(o, o.buf_dir | (now & (UP | DOWN | LEFT | RIGHT))))
		return true
	if o.buf == "dodge":
		_start_dodge(i, o.buf_dir | (now & (UP | DOWN | LEFT | RIGHT)))
		return true
	return false


func _start_attack(i: int, atk: String) -> void:
	var o := f[i]
	var a: Dictionary = ATTACKS[atk]
	var chained := o.can_combine() and (o.state == St.ATTACK or o.state == St.BLOCK or o.state == St.DODGE)
	var slow := lerpf(SLOW_ATTACK, 1.0, o.breath())
	var fresh := _spend(o, a.cost * o.stats.cost)
	var k: float = o.stats.time * slow
	if o.arm_wound:
		k *= 1.18
	if not fresh:
		k *= 1.22
	var kw := k * (0.86 if chained else 1.0)
	if atk == "thrust" and o.stats.thrust_reach > 0.0:
		kw *= 0.92
	_enter(o, St.ATTACK)
	o.attack = atk
	o.wind = maxi(8, roundi(a.wind * kw))
	o.act = a.act
	o.rec = roundi(a.rec * k)
	o.dur = o.wind + o.act + o.rec
	o.power = a.power * (o.stats.thrust if a.kind == "thrust" else o.stats.cut) * (1.0 if fresh else 0.74) * (0.86 if o.arm_wound else 1.0)
	o.tired = not fresh
	o.hit_done = false
	o.buf = ""
	events.append({"type": "swing", "who": i, "attack": atk, "wind": o.wind})


func _update_attack(i: int, now: int) -> void:
	var o := f[i]
	var a: Dictionary = ATTACKS[o.attack]
	# finta: largar o golpe no começo da preparação
	if o.can_combine() and o.t < o.wind * 0.45 and (now & BLOCK) and not (o.prev & BLOCK):
		events.append({"type": "feint", "who": i})
		_enter_block(o, now)
		return
	var l0 := o.wind * 0.6
	var l1 := float(o.wind + o.act * 0.5)
	if o.t > l0 and o.t <= l1 and distance() > BODY_GAP + 0.12:
		var lunge: float = a.lunge * o.stats.lunge * (0.68 if o.leg_wound else 1.0)
		o.x += o.facing * lunge / (l1 - l0)
	if o.t == int(o.wind * 0.84):
		events.append({"type": "whoosh", "who": i, "attack": o.attack})
	if o.t > o.wind + o.act + o.rec * 0.62 and o.buf != "":
		_try_action(i, now)
		return
	if o.t >= o.dur:
		_enter(o, St.IDLE)


func _start_dodge(i: int, bits: int) -> void:
	var o := f[i]
	o.dodge_k = lerpf(SLOW_DODGE, 1.0, o.breath())
	var fresh := _spend(o, 19.0 * o.stats.dodge_cost)
	var d := Vector2.ZERO
	var fwd := RIGHT if o.facing > 0 else LEFT
	if bits & UP:
		d = Vector2(0.15, -1)
	elif bits & DOWN:
		d = Vector2(0.15, 1)
	elif bits & fwd:
		d = Vector2(1, 0)
	else:
		d = Vector2(-1, 0)
	_enter(o, St.DODGE, 24 if fresh else 32)
	o.dodge_dir = d
	o.buf = ""
	events.append({"type": "dodge", "who": i, "dir": d})


func _update_dodge(o: Fighter) -> void:
	var p := float(o.t) / o.dur
	var k: float = (0.72 if o.leg_wound else 1.0) * lerpf(1.0, o.stats.move, 0.5) * o.dodge_k
	var bell := sin(PI * minf(1.0, p * 1.25))
	if o.dodge_dir.y != 0.0:
		o.lane = o.dodge_dir.y * 0.62 * sin(PI * minf(1.0, p * 1.05)) * k
		o.x += o.facing * 0.006
	else:
		var sp := 0.075 if o.dodge_dir.x < 0 else 0.066
		o.x += o.facing * o.dodge_dir.x * sp * bell * k


## O passo atual evita este golpe?
func evades(o: Fighter, atk: String) -> bool:
	if o.state != St.DODGE:
		return false
	var p := float(o.t) / o.dur
	if o.dodge_dir.y != 0.0:
		return p > 0.10 and p < 0.78 and (atk == "over" or atk == "thrust")
	if o.dodge_dir.x < 0:
		return p > 0.12 and p < 0.50
	return false


func _regen(o: Fighter, now: int) -> void:
	if o.wounds > 0 and not training:
		o.max_stamina = maxf(BLEED_MIN, o.max_stamina - BLEED)
		o.stamina = minf(o.stamina, o.max_stamina)
	if o.regen_wait > 0:
		o.regen_wait -= 1
		return
	var r := 0.0
	match o.state:
		St.IDLE:
			r = 0.52 if o.want == 0.0 else 0.36
		St.BLOCK:
			r = 0.10
		St.HURT, St.STAGGER:
			r = 0.20
	if o.exhausted:
		r *= 0.8
	o.stamina = minf(o.max_stamina, o.stamina + r)
	if o.exhausted and o.stamina >= 32.0:
		o.exhausted = false


func _separate() -> void:
	var a := f[0]
	var b := f[1]
	var d := b.x - a.x
	var s := 1.0 if d >= 0.0 else -1.0
	var need := BODY_GAP - absf(d)
	if need > 0.0:
		a.x -= s * need * 0.5
		b.x += s * need * 0.5
		if absf(a.x) > ARENA:
			var over := absf(a.x) - ARENA
			a.x = clampf(a.x, -ARENA, ARENA)
			b.x += s * over
		if absf(b.x) > ARENA:
			var over2 := absf(b.x) - ARENA
			b.x = clampf(b.x, -ARENA, ARENA)
			a.x -= s * over2


func _resolve_hits() -> void:
	var hit := [false, false]
	for i in 2:
		var o := f[i]
		if o.state == St.ATTACK and not o.hit_done and o.phase() == "act":
			if distance() <= reach_of(o, o.attack) and not evades(f[1 - i], o.attack):
				hit[i] = true
	# lâminas que chegam juntas se chocam
	for i in 2:
		if hit[i]:
			var o := f[i]
			var e := f[1 - i]
			var e_close := e.state == St.ATTACK and not e.hit_done and e.t >= e.wind - 3 and e.t < e.wind + e.act \
					and distance() <= reach_of(e, e.attack)
			if hit[1 - i] or (e_close and (o.attack == "low") == (e.attack == "low")):
				_clash()
				return
	for i in 2:
		if hit[i]:
			_land(i)


func _clash() -> void:
	var pa: float = f[0].power * f[0].stats.mass
	var pb: float = f[1].power * f[1].stats.mass
	events.append({"type": "clash", "x": (f[0].x + f[1].x) * 0.5, "power": maxf(pa, pb)})
	for i in 2:
		var mine: float = pa if i == 0 else pb
		var other: float = pb if i == 0 else pa
		var ratio := clampf(other / maxf(mine, 0.01), 0.4, 2.5)
		f[i].hit_done = true
		f[i].push = -f[i].facing * 0.055 * ratio
		_enter(f[i], St.STAGGER, roundi(clampf(16.0 * ratio, 12.0, 34.0)))


func _guard_covers(o: Fighter, atk: String) -> bool:
	if atk == "thrust":
		return true
	return (atk == "low") == o.guard_low


func _land(i: int) -> void:
	var o := f[i]
	var e := f[1 - i]
	o.hit_done = true
	if e.state == St.DEAD:
		return
	if e.state == St.BLOCK and _guard_covers(e, o.attack):
		if e.block_age <= e.stats.parry and e.stun == 0:
			events.append({"type": "parry", "who": 1 - i, "attack": o.attack})
			_enter(o, St.STAGGER, roundi(clampf(38.0 * lerpf(1.0, o.stats.time, 0.5), 32.0, 50.0)))
			o.push = -o.facing * 0.03
			e.stamina = minf(e.max_stamina, e.stamina + 14.0)
			e.exhausted = false if e.stamina >= 32.0 else e.exhausted
			e.stun = 0
			return
		var cost: float = 24.0 * o.power * lerpf(1.0, o.stats.mass, 0.45) / e.stats.block * (1.22 if e.arm_wound else 1.0)
		e.regen_wait = 34
		e.stamina -= cost
		e.push = -e.facing * clampf(0.028 * o.power * o.stats.mass / e.stats.block, 0.015, 0.09)
		if e.stamina <= 0.0:
			e.stamina = 0.0
			e.exhausted = true
			_enter(e, St.STAGGER, 56)
			events.append({"type": "guard_break", "who": 1 - i, "attack": o.attack})
		else:
			e.stun = roundi(clampf(11.0 * o.power, 7.0, 18.0))
			o.rec = roundi(o.rec * 1.12)
			o.dur = o.wind + o.act + o.rec
			events.append({"type": "block", "who": 1 - i, "attack": o.attack, "power": o.power})
		return
	# golpe limpo
	e.hurt_by = o.attack
	var sev := o.power
	var why := "limpo"
	if e.state == St.STAGGER:
		sev *= e_factor(o, 1.12)
		why = "abertura"
	elif e.state == St.ATTACK:
		sev *= o.stats.counter
		why = "contra-ataque"
	elif e.state == St.BLOCK:
		sev *= 0.92
		why = "guarda errada"
	elif e.state == St.HURT:
		sev *= 0.80
	var fatal: bool = sev >= 1.0 or e.wounds >= 1 or sudden
	if training:
		events.append({"type": "hit", "who": i, "attack": o.attack, "sev": sev, "fatal": fatal, "why": why, "limb": "arm"})
		_enter(e, St.HURT, 34)
		e.push = -e.facing * 0.05
		return
	e.wounds += 1
	if fatal:
		e.death = o.attack
		_enter(e, St.DEAD)
		e.push = -e.facing * 0.045 * clampf(sev, 0.7, 1.6)
		o.wins += 1
		last_winner = i
		events.append({"type": "hit", "who": i, "attack": o.attack, "sev": sev, "fatal": true, "why": why, "limb": "body"})
		phase_t = 0
		if o.wins >= WINS_NEEDED:
			phase = Ph.MATCH_END
			events.append({"type": "match_end", "winner": i})
		else:
			phase = Ph.ROUND_END
			events.append({"type": "round_end", "winner": i})
	else:
		var limb := "leg" if o.attack == "low" else "arm"
		if limb == "leg":
			e.leg_wound = true
		else:
			e.arm_wound = true
		_enter(e, St.HURT, 36)
		e.push = -e.facing * 0.07
		events.append({"type": "hit", "who": i, "attack": o.attack, "sev": sev, "fatal": false, "why": why, "limb": limb})


func e_factor(o: Fighter, base: float) -> float:
	return maxf(base, o.stats.counter)

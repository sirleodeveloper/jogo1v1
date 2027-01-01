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
## Direcional completo: dois números de -7 a 7 dentro do mesmo inteiro (x para a direita, y para a câmera).
const STICK := 128
const SX := 8
const SY := 12

enum St { IDLE, ATTACK, BLOCK, DODGE, STAGGER, HURT, DEAD, WIN }
enum Ph { INTRO, FIGHT, ROUND_END, MATCH_END }

const ARENA := 4.6
const BODY_GAP := 1.08
const LANE_FAR := -0.95 ## fundo e frente do chão de luta
const LANE_NEAR := 0.60
const WIDE := {"over": 0.40, "side": 0.95, "thrust": 0.34, "low": 0.85} ## quanto o golpe cobre para os lados
const WIND_MIN := 21 ## nem a espada mais leve, emendada, chega antes disso
const LATE := 0.25 ## esquiva que mal comecou: o golpe pega de raspao
const TIP := 0.11 ## so' a ponta alcanca quem esta' recuando
const GRAZES := 3 ## raspoes que o corpo aguenta; o seguinte ja' vale como ferida
const GRAZE_SLOW := 0.09 ## cada raspao tira isto do passo ate' o fim do assalto
const SORE := 80 ## quadros de dor logo depois do raspao
const MAX_STAMINA := 100.0
const COMBO_STAMINA := 50.0 ## abaixo disso o corpo só faz uma coisa de cada vez
const SLOW_FROM := 85.0 ## acima disso ainda está inteiro
const SLOW_WALK := 0.52 ## andar com o fôlego zerado
const SLOW_DODGE := 0.72
const SLOW_ATTACK := 1.16 ## tempo do golpe com o fôlego zerado
const BLEED := 0.045 ## fôlego máximo perdido por quadro com ferida aberta
const BLEED_MIN := 55.0
const ROUND_LIMIT := 40 * 60 ## depois disso todo golpe limpo é fatal
const ROUND_REST := 292 ## quadros da queda ate' o proximo assalto
const WINS_NEEDED := 2 ## no melhor de tres; cada modo pode mudar (need)

## wind: quadros ate' o contato. Quem defende precisa ver, entender (uns 15 quadros) e ainda apertar o botao.
const ATTACKS := {
	"over": {"wind": 40, "act": 4, "rec": 36, "power": 1.38, "reach": -0.05, "cost": 25.0, "lunge": 0.42, "kind": "cut"},
	"side": {"wind": 31, "act": 5, "rec": 29, "power": 1.0, "reach": -0.02, "cost": 18.0, "lunge": 0.30, "kind": "cut"},
	"thrust": {"wind": 29, "act": 4, "rec": 33, "power": 0.98, "reach": 0.16, "cost": 17.0, "lunge": 0.46, "kind": "thrust"},
	"low": {"wind": 32, "act": 5, "rec": 31, "power": 0.80, "reach": -0.02, "cost": 17.0, "lunge": 0.28, "kind": "cut"},
}


class Fighter:
	var stats: Dictionary
	var x := 0.0
	var lane := 0.0 ## posição em profundidade: - fundo, + câmera
	var aim := Vector2(1, 0) ## para onde o corpo aponta no chão (x, profundidade)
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
	var dodge_way := Vector2.ZERO ## o mesmo rumo, no chão da tela
	var dodge_k := 1.0
	var stamina := 100.0
	var max_stamina := 100.0 ## cai devagar enquanto sangra
	var regen_wait := 0
	var exhausted := false
	var arm_wound := false
	var leg_wound := false
	var wounds := 0
	var grazes := 0
	var sore := 0
	var wins := 0
	var vel := Vector2.ZERO
	var want := Vector2.ZERO ## velocidade pedida; o corpo chega nela em poucos quadros
	var push := 0.0 ## empurrão ao longo de aim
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

	## Quanto o corpo cortado ainda rende: pior logo depois do raspao, e um pouco menos dali em diante.
	func pace() -> float:
		return (1.0 - GRAZE_SLOW * mini(grazes, GRAZES)) * (1.0 - 0.28 * float(sore) / SORE)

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
var need := WINS_NEEDED ## assaltos para vencer a luta
var lethal := false ## modo One Hit: qualquer acerto mata, ate' o de raspao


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
		keep.aim = Vector2(keep.facing, 0)
		f[i] = keep
	phase = Ph.INTRO
	phase_t = 0
	clock = 0
	sudden = false
	events.append({"type": "round", "n": round_no})


func distance() -> float:
	return Vector2(f[1].x - f[0].x, f[1].lane - f[0].lane).length()


## Junta botões e direcional num inteiro só. v: comprimento até 1.
static func pack(bits: int, v: Vector2) -> int:
	v = v.limit_length(1.0)
	return bits | STICK | (roundi(v.x * 7.0) + 7) << SX | (roundi(v.y * 7.0) + 7) << SY


## Direção pedida. Sem direcional completo (teclado, robô), valem os botões.
static func stick(now: int) -> Vector2:
	if now & STICK:
		return Vector2(((now >> SX) & 15) - 7, ((now >> SY) & 15) - 7).limit_length(7.0) / 7.0
	return Vector2(int((now & RIGHT) != 0) - int((now & LEFT) != 0), int((now & DOWN) != 0) - int((now & UP) != 0)).limit_length(1.0)


## Vira para o rival.
func _face(o: Fighter, e: Fighter) -> void:
	var d := Vector2(e.x - o.x, e.lane - o.lane)
	if absf(d.x) > 0.02:
		o.facing = 1 if d.x > 0.0 else -1
	if d.length() > 0.01:
		o.aim = d.normalized()


func _move(o: Fighter, v: Vector2) -> void:
	o.x = clampf(o.x + v.x, -ARENA, ARENA)
	o.lane = clampf(o.lane + v.y, LANE_FAR, LANE_NEAR)


## O golpe está apontado para o rival? Quem sai da linha na hora certa escapa.
func _in_line(o: Fighter, e: Fighter, atk: String) -> bool:
	var d := Vector2(e.x - o.x, e.lane - o.lane)
	return d.dot(o.aim) > 0.0 and absf(d.cross(o.aim)) <= WIDE[atk]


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
			if phase_t >= ROUND_REST:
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
	o.vel = Vector2.ZERO
	_move(o, o.aim * o.push)
	o.push *= 0.86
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
	o.sore = maxi(0, o.sore - 1)
	if o.block_lock > 0:
		o.block_lock -= 1
	_move(o, o.aim * o.push)
	o.push *= 0.84
	o.want = Vector2.ZERO
	match o.state:
		St.IDLE:
			_face(o, e)
			if _try_action(i, now):
				pass
			elif now & BLOCK:
				_enter_block(o, now)
			else:
				_walk(o, now, 1.0)
		St.BLOCK:
			_face(o, e)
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
	_regen(o, now)


## O passo ganha e perde velocidade em 4 a 6 quadros; lâmina pesada demora um pouco mais.
func _momentum(o: Fighter) -> void:
	if o.state == St.DODGE:
		return # a esquiva cuida da própria velocidade e a entrega no fim
	var a: float = 0.034 * o.stats.accel * (0.85 if o.want != Vector2.ZERO else 1.0)
	# arranca firme e assenta macio: a diferença some em curva, nunca de uma vez
	var gap := o.want - o.vel
	o.vel += gap.limit_length(maxf(minf(a, gap.length()) * 0.45, minf(gap.length() * 0.22, a)))
	if o.want == Vector2.ZERO and o.vel.length() < 0.0006:
		o.vel = Vector2.ZERO
	_move(o, o.vel)


func _enter(o: Fighter, s: int, dur := 0) -> void:
	o.state = s
	o.t = 0
	o.dur = dur


func _walk(o: Fighter, now: int, k: float) -> void:
	var d := stick(now)
	if o.state == St.BLOCK and now & DOWN and not now & (LEFT | RIGHT):
		d.y = 0.0 # defendendo, para baixo é a guarda das pernas
	if d.length() < 0.12:
		return
	var sp: float = 0.034 * o.stats.move * k * lerpf(SLOW_WALK, 1.0, o.breath())
	# de frente, ritmo inteiro; de lado um pouco menos; recuando, o mais lento
	sp *= lerpf(0.90, 1.0, maxf(0.0, d.normalized().dot(o.aim))) if d.dot(o.aim) >= 0.0 else lerpf(0.90, 0.80, -d.normalized().dot(o.aim))
	sp *= o.pace()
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
	k *= lerpf(1.0, 1.0 / o.pace(), 0.45) # cortado, o braco tambem demora
	if o.arm_wound:
		k *= 1.18
	if not fresh:
		k *= 1.22
	var kw := k * (0.88 if chained else 1.0)
	if atk == "thrust" and o.stats.thrust_reach > 0.0:
		kw *= 0.92
	_enter(o, St.ATTACK)
	o.attack = atk
	o.wind = maxi(WIND_MIN, roundi(a.wind * kw))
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
	if o.t < o.wind * 0.62: # acompanha o rival até soltar a lâmina
		_face(o, f[1 - i])
	var l0 := o.wind * 0.6
	var l1 := float(o.wind + o.act * 0.5)
	if o.t > l0 and o.t <= l1 and distance() > BODY_GAP + 0.12:
		var lunge: float = a.lunge * o.stats.lunge * (0.68 if o.leg_wound else 1.0)
		_move(o, o.aim * lunge / (l1 - l0))
	if o.t == int(o.wind * 0.84):
		events.append({"type": "whoosh", "who": i, "attack": o.attack})
	if o.t > o.wind + o.act + o.rec * 0.62 and o.buf != "":
		_try_action(i, now)
		return
	if o.t >= o.dur:
		_enter(o, St.IDLE)


func _start_dodge(i: int, bits: int) -> void:
	var o := f[i]
	o.dodge_k = lerpf(SLOW_DODGE, 1.0, o.breath()) * o.pace()
	var fresh := _spend(o, 19.0 * o.stats.dodge_cost)
	# qualquer rumo: solto, recua
	var way := stick(bits)
	way = way.normalized() if way.length() > 0.25 else -o.aim
	# encostado no limite do chão, o passo de lado vai para o outro lado
	if (o.lane <= LANE_FAR + 0.05 and way.y < -0.7) or (o.lane >= LANE_NEAR - 0.05 and way.y > 0.7):
		way.y = -way.y
	_enter(o, St.DODGE, 24 if fresh else 32)
	o.dodge_way = way
	# visto do corpo: x para a frente, y para o lado (o sinal acompanha a tela)
	var d := Vector2(way.dot(o.aim), way.y)
	d.y = 0.0 if absf(d.y) < 0.5 else signf(d.y)
	if d.y != 0.0:
		d.x = clampf(d.x, -0.3, 0.3)
	o.dodge_dir = d
	o.buf = ""
	events.append({"type": "dodge", "who": i, "dir": d})


func _update_dodge(o: Fighter) -> void:
	var p := float(o.t) / o.dur
	var k: float = (0.72 if o.leg_wound else 1.0) * lerpf(1.0, o.stats.move, 0.5) * o.dodge_k
	var bell := sin(PI * minf(1.0, p * 1.25))
	var sp := lerpf(0.066, 0.075, maxf(0.0, -o.dodge_dir.x)) * lerpf(1.0, 0.82, absf(o.dodge_dir.y))
	o.vel = o.dodge_way * sp * bell * k
	_move(o, o.vel)


## O passo atual evita este golpe?
func evades(o: Fighter, atk: String) -> bool:
	if o.state != St.DODGE:
		return false
	var p := float(o.t) / o.dur
	if o.dodge_dir.y != 0.0:
		return p > LATE and p < 0.80 and (atk == "over" or atk == "thrust")
	if o.dodge_dir.x < -0.4:
		return p > LATE and p < 0.60
	return false


## O golpe alcanca, mas so' risca: a esquiva saiu um instante tarde (ou cedo demais), ou so' a ponta chegou em quem recuava.
func grazes(o: Fighter, e: Fighter) -> bool:
	if e.state == St.DODGE:
		var p := float(e.t) / e.dur
		if e.dodge_dir.y != 0.0:
			return o.attack == "over" or o.attack == "thrust"
		return e.dodge_dir.x < -0.4 and p < 0.80
	return e.state == St.IDLE and e.vel.dot(o.aim) > 0.008 and distance() > reach_of(o, o.attack) - TIP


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
			r = 0.52 if o.want == Vector2.ZERO else 0.36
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
	for pass_ in 2: # a segunda volta cobra de um o que o limite do chão segurou no outro
		var d := Vector2(b.x - a.x, b.lane - a.lane)
		var need := BODY_GAP - d.length()
		if need <= 0.0:
			return
		var n := d.normalized() if d.length() > 0.01 else Vector2(1, 0)
		_move(a, -n * need * (0.5 if pass_ == 0 else 1.0))
		d = Vector2(b.x - a.x, b.lane - a.lane)
		_move(b, n * maxf(0.0, BODY_GAP - d.length()))


func _resolve_hits() -> void:
	var hit := [false, false]
	for i in 2:
		var o := f[i]
		if o.state == St.ATTACK and not o.hit_done and o.phase() == "act":
			if distance() <= reach_of(o, o.attack) and _in_line(o, f[1 - i], o.attack) and not evades(f[1 - i], o.attack):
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
		f[i].push = -0.055 * ratio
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
			_enter(o, St.STAGGER, roundi(clampf(50.0 * lerpf(1.0, o.stats.time, 0.5), 42.0, 62.0)))
			o.push = -0.03
			e.stamina = minf(e.max_stamina, e.stamina + 14.0)
			e.exhausted = false if e.stamina >= 32.0 else e.exhausted
			e.stun = 0
			return
		var cost: float = 24.0 * o.power * lerpf(1.0, o.stats.mass, 0.45) / e.stats.block * (1.22 if e.arm_wound else 1.0)
		e.regen_wait = 34
		e.stamina -= cost
		e.push = -clampf(0.028 * o.power * o.stats.mass / e.stats.block, 0.015, 0.09)
		if e.stamina <= 0.0:
			e.stamina = 0.0
			e.exhausted = true
			_enter(e, St.STAGGER, 64)
			events.append({"type": "guard_break", "who": 1 - i, "attack": o.attack})
		else:
			e.stun = roundi(clampf(11.0 * o.power, 7.0, 18.0))
			o.rec = roundi(o.rec * 1.12)
			o.dur = o.wind + o.act + o.rec
			events.append({"type": "block", "who": 1 - i, "attack": o.attack, "power": o.power})
		return
	if not lethal and grazes(o, e) and not sudden and e.grazes < GRAZES:
		events.append({"type": "graze", "who": i, "attack": o.attack})
		e.hurt_by = o.attack
		if training:
			return
		e.grazes += 1
		e.sore = SORE
		if e.state == St.DODGE:
			e.dur += 8 # termina o passo, mas pousa mal
		else:
			_enter(e, St.HURT, 18)
			e.push = -0.03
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
	var fatal: bool = sev >= 1.0 or e.wounds >= 1 or sudden or lethal
	if training:
		events.append({"type": "hit", "who": i, "attack": o.attack, "sev": sev, "fatal": fatal, "why": why, "limb": "arm"})
		_enter(e, St.HURT, 34)
		e.push = -0.05
		return
	e.wounds += 1
	if fatal:
		e.death = o.attack
		_enter(e, St.DEAD)
		e.push = -0.014 * clampf(sev, 0.7, 1.6) # corpo tem peso: o golpe entra nele, nao o arremessa
		o.wins += 1
		last_winner = i
		events.append({"type": "hit", "who": i, "attack": o.attack, "sev": sev, "fatal": true, "why": why, "limb": "body"})
		phase_t = 0
		if o.wins >= need:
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
		_enter(e, St.HURT, 42)
		e.push = -0.07
		events.append({"type": "hit", "who": i, "attack": o.attack, "sev": sev, "fatal": false, "why": why, "limb": limb})


func e_factor(o: Fighter, base: float) -> float:
	return maxf(base, o.stats.counter)

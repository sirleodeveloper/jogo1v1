extends RefCounted
## O que o corpo faz fora do golpe: esquiva, defesa, guardas de espera, dor e fim de luta.
## Esquiva e espera sao diferencas somadas 'a guarda, entao servem para qualquer espada.
const Golpes = preload("res://real/golpes.gd")
const Poses = preload("res://view/poses.gd")

## Defesa. De perfil so' se le a lamina que sobe ou atravessa na frente do corpo: por isso ela sai da guarda de vez,
## os bracos empurram o aco para longe, o quadril senta na perna de tras e a cabeca fica atras da espada.
const TWO := {
	"": {"hip": Vector3(0, -0.19, -0.10), "hr": Vector3(0, 0.02, 0), "ch": Vector3(0.16, -0.06, 0), "h": Vector3(0.0, 1.16, 0.56), "b": Vector3(0.20, 0.97, -0.10), "e": Vector3(0.1, 0.1, 1)},
	"over": {"hip": Vector3(0, -0.23, -0.07), "hr": Vector3(0, 0.02, 0), "ch": Vector3(0.02, -0.10, 0), "h": Vector3(-0.17, 1.56, 0.44), "b": Vector3(0.66, 0.24, 0.70), "e": Vector3(0, 0.95, -0.30)},
	"side": {"hip": Vector3(0.02, -0.20, -0.10), "hr": Vector3(0, 0.10, 0), "ch": Vector3(0.14, 0.30, -0.04), "h": Vector3(0.13, 1.08, 0.50), "b": Vector3(0.06, 0.99, 0.02), "e": Vector3(0.8, 0, 0.6)},
	"thrust": {"hip": Vector3(0.02, -0.20, -0.14), "hr": Vector3(0, 0.16, 0), "ch": Vector3(0.10, 0.36, 0), "h": Vector3(0.16, 1.00, 0.46), "b": Vector3(-0.16, 0.90, 0.38), "e": Vector3(0.9, 0.1, 0.1)},
}
const ONE := {
	"": {"hip": Vector3(0, -0.18, -0.10), "hr": Vector3(0, 0.15, 0), "ch": Vector3(0.14, 0.10, 0), "h": Vector3(-0.08, 1.16, 0.52), "b": Vector3(0.24, 0.96, -0.06), "e": Vector3(0, 0, 1), "o": Vector3(0.20, 1.14, 0.20)},
	"over": {"hip": Vector3(0, -0.22, -0.07), "hr": Vector3(0, 0.12, 0), "ch": Vector3(0.0, 0.02, 0), "h": Vector3(-0.24, 1.55, 0.42), "b": Vector3(0.68, 0.24, 0.68), "e": Vector3(0, 0.95, -0.3), "o": Vector3(0.22, 1.20, 0.14)},
	"side": {"hip": Vector3(0.02, -0.19, -0.10), "hr": Vector3(0, 0.10, 0), "ch": Vector3(0.12, 0.32, -0.04), "h": Vector3(0.08, 1.08, 0.46), "b": Vector3(0.04, 0.99, 0.02), "e": Vector3(0.8, 0, 0.6), "o": Vector3(0.28, 1.10, 0.0)},
	"thrust": {"hip": Vector3(0.02, -0.19, -0.14), "hr": Vector3(0, 0.28, 0), "ch": Vector3(0.08, 0.48, 0), "h": Vector3(0.08, 1.02, 0.44), "b": Vector3(-0.10, 0.90, 0.40), "e": Vector3(0.9, 0.1, 0.1), "o": Vector3(0.28, 1.14, -0.06)},
}
const LOW := {"hip": Vector3(0, -0.29, -0.08), "hr": Vector3(0, 0.12, 0), "ch": Vector3(0.30, 0.10, 0), "h": Vector3(-0.04, 0.98, 0.52), "b": Vector3(0.14, -0.96, 0.22), "e": Vector3(0, 0.2, 1), "o": Vector3(0.28, 1.00, 0.12)}

## Esquiva em tempos: junta, sai, pousa afundando e so' entao se levanta. t de 0 a 2. bl: giro da lamina (ponta baixa, vira, tomba).
## No passo de lado, x e z sao para o lado em que se vai.
const STEP := {
	"back": [
		{"t": 0.24, "hip": Vector3(0, -0.055, 0.01), "hr": Vector3.ZERO, "ch": Vector3(0.08, 0, 0), "h": Vector3(0, -0.02, 0.02), "bl": Vector3(0.04, 0, 0)},
		{"t": 0.66, "hip": Vector3(0, -0.07, -0.18), "hr": Vector3(-0.08, 0.04, 0), "ch": Vector3(-0.24, 0.14, 0.04), "h": Vector3(0.02, 0.05, -0.16), "bl": Vector3(-0.42, 0, 0.10)},
		{"t": 1.06, "hip": Vector3(0, -0.18, -0.15), "hr": Vector3(0.04, 0.10, 0), "ch": Vector3(0.22, 0.18, -0.03), "h": Vector3(0.02, -0.13, -0.07), "bl": Vector3(0.34, 0, 0.14)},
		{"t": 1.50, "hip": Vector3(0, -0.10, -0.05), "hr": Vector3(0, 0.05, 0), "ch": Vector3(0.12, 0.06, 0), "h": Vector3(0, -0.07, 0.03), "bl": Vector3(0.16, 0, 0.05)}],
	"fwd": [
		{"t": 0.16, "hip": Vector3(0, -0.11, -0.04), "hr": Vector3.ZERO, "ch": Vector3(0.14, 0, 0), "h": Vector3(0, -0.04, 0.03), "bl": Vector3(0.05, 0, 0)},
		{"t": 0.60, "hip": Vector3(0, -0.19, 0.17), "hr": Vector3(0.08, 0.10, 0), "ch": Vector3(0.38, 0.18, 0), "h": Vector3(-0.02, -0.07, 0.10), "bl": Vector3(-0.20, 0, 0.12)},
		{"t": 1.05, "hip": Vector3(0, -0.20, 0.08), "hr": Vector3(0.04, 0.06, 0), "ch": Vector3(0.24, 0.02, 0), "h": Vector3(0, -0.09, 0.09), "bl": Vector3(0.22, 0, 0)},
		{"t": 1.50, "hip": Vector3(0, -0.07, 0.02), "hr": Vector3.ZERO, "ch": Vector3(0.08, 0, 0), "h": Vector3(0, -0.03, 0.02), "bl": Vector3(0.08, 0, 0)}],
	"side": [
		{"t": 0.24, "hip": Vector3(-0.02, -0.07, 0), "hr": Vector3.ZERO, "ch": Vector3(0.08, -0.06, -0.06), "h": Vector3(0, -0.02, 0), "bl": Vector3(0.05, 0, 0)},
		{"t": 0.64, "hip": Vector3(0.09, -0.19, 0.01), "hr": Vector3(0, 0.12, 0.05), "ch": Vector3(0.18, 0.24, 0.24), "h": Vector3(-0.01, -0.01, 0.12), "bl": Vector3(-0.22, 0.10, -0.25)},
		{"t": 1.06, "hip": Vector3(0.05, -0.23, 0), "hr": Vector3(0, 0.04, -0.03), "ch": Vector3(0.28, -0.04, -0.10), "h": Vector3(0.02, -0.11, 0.06), "bl": Vector3(0.28, 0, 0.12)},
		{"t": 1.45, "hip": Vector3(0.0, -0.10, 0), "hr": Vector3.ZERO, "ch": Vector3(0.12, -0.04, -0.03), "h": Vector3(0, -0.06, 0.02), "bl": Vector3(0.12, 0, 0.03)}],
}

## Guardas de espera: longe do rival ninguem fica parado como estatua.
const MOODS := [
	{"hip": Vector3.ZERO, "hr": Vector3.ZERO, "ch": Vector3.ZERO, "h": Vector3.ZERO, "bl": Vector3.ZERO},
	{"hip": Vector3(0, 0.025, 0), "hr": Vector3(0, 0.05, 0), "ch": Vector3(-0.02, 0.06, 0.02), "h": Vector3(0.0, -0.09, -0.02), "bl": Vector3(0.72, 0, 0.06)}, # ponta baixa, convida
	{"hip": Vector3(0, 0.01, -0.03), "hr": Vector3(0, -0.16, 0), "ch": Vector3(-0.02, -0.26, -0.02), "h": Vector3(-0.17, 0.25, -0.17), "bl": Vector3(-0.60, 0, -0.10)}, # junto ao ombro
	{"hip": Vector3(-0.02, 0.015, 0.02), "hr": Vector3(0, -0.08, 0), "ch": Vector3(0.03, -0.12, -0.03), "h": Vector3(-0.07, -0.03, -0.03), "bl": Vector3(0.20, -0.10, 0.34)}, # de lado, solta
	{"hip": Vector3(0, -0.035, 0.03), "hr": Vector3(0, 0.06, 0), "ch": Vector3(0.07, 0.05, 0), "h": Vector3(0.0, 0.02, 0.06), "bl": Vector3(0.20, 0, 0)}, # mede a distancia com a ponta
]

## Depois do golpe final: fica em guarda sobre o caido, sacode o sangue da lamina e so' entao relaxa.
const AFTER := [
	{"t": 0.0, "hip": Vector3(0, -0.15, 0.03), "hr": Vector3(0, 0.16, 0), "ch": Vector3(0.18, 0.12, 0), "h": Vector3(-0.02, 0.92, 0.50), "b": Vector3(0.04, 0.10, 0.99), "e": Vector3(0, -0.99, 0.10), "two": 1.0},
	{"t": 46.0, "hip": Vector3(0, -0.10, 0.0), "hr": Vector3(0, 0.14, 0), "ch": Vector3(0.11, 0.08, 0), "h": Vector3(-0.03, 0.93, 0.47), "b": Vector3(0.02, 0.06, 0.99), "e": Vector3(0, -0.99, 0.06), "two": 1.0},
	{"t": 68.0, "hip": Vector3(0, -0.06, -0.02), "hr": Vector3(0, 0.02, 0), "ch": Vector3(0.02, -0.06, 0), "h": Vector3(-0.22, 1.16, 0.38), "b": Vector3(0.10, 0.84, 0.52), "e": Vector3(-0.2, -0.50, 0.84), "two": 0.0},
	{"t": 78.0, "hip": Vector3(0, -0.07, 0.0), "hr": Vector3(0, 0.14, 0), "ch": Vector3(0.10, 0.10, -0.04), "h": Vector3(-0.44, 0.86, 0.26), "b": Vector3(-0.46, -0.56, 0.69), "e": Vector3(-0.3, -0.65, -0.70), "two": 0.0},
]


## Soma 'a guarda uma diferenca. k: quanto | side: -1 espelha | spin: vira a lamina
static func add(st: Dictionary, d: Dictionary, k: float, side := 1.0) -> Dictionary:
	var o := st.duplicate()
	var m := Vector3(side, 1, 1)
	var t := Vector3(1, side, side)
	o.hip += d.hip * m * k
	o.hr += d.hr * t * k
	o.ch += d.ch * t * k
	o.h += d.h * m * k
	var q := Basis.from_euler(d.bl * t * k)
	o.b = (q * (o.b as Vector3)).normalized()
	o.e = q * (o.e as Vector3)
	return o


static func at(ks: Array, x: float) -> Dictionary:
	var o := {}
	for n in ["hip", "hr", "ch", "h", "bl"]:
		o[n] = Golpes._val(ks, Vector3.ZERO, n, x)
	return o


static func dodge(st: Dictionary, dir: Vector2, facing: int, q: float) -> Dictionary:
	var kind := "side" if dir.y != 0.0 else ("fwd" if dir.x > 0.4 else "back")
	return add(st, at(STEP[kind], clampf(q, 0.0, 1.0) * 2.0), 1.0, signf(dir.y) * facing if dir.y != 0.0 else 1.0)


## A lamina acabou de sair: o corpo vai para tras com ela, e so' depois vem a calma.
const ARRANCOU := {"hip": Vector3(0, -0.20, -0.11), "hr": Vector3(0, 0.12, 0), "ch": Vector3(-0.10, 0.02, 0.03), "h": Vector3(-0.10, 1.06, 0.33), "b": Vector3(0.05, 0.28, 0.96), "e": Vector3(0, -0.96, 0.28)}
## A espada ficou no outro: as maos abrem, recuam, e a pessoa se endireita desarmada.
const VAZIO := [
	{"t": 0.0, "hip": Vector3(0, -0.20, 0.02), "hr": Vector3(0, 0.26, 0), "ch": Vector3(0.16, 0.22, 0), "h": Vector3(-0.17, 1.02, 0.47), "o": Vector3(0.14, 1.00, 0.46), "two": 0.0},
	{"t": 18.0, "hip": Vector3(0, -0.15, -0.09), "hr": Vector3(0, 0.16, 0), "ch": Vector3(-0.05, 0.08, 0.02), "h": Vector3(-0.28, 0.99, 0.33), "o": Vector3(0.26, 0.98, 0.33), "two": 0.0},
	{"t": 46.0, "hip": Vector3(0, -0.10, -0.05), "hr": Vector3(0, 0.12, 0), "ch": Vector3(0.13, 0.10, 0), "h": Vector3(-0.29, 0.86, 0.25), "o": Vector3(0.27, 0.85, 0.23), "two": 0.0},
	{"t": 96.0, "hip": Vector3(0, -0.02, 0), "hr": Vector3(0, 0.10, 0), "ch": Vector3(0.05, 0.10, 0), "h": Vector3(-0.285, 0.775, 0.10), "o": Vector3(0.265, 0.775, 0.045), "two": 0.0},
]


static func empty(st: Dictionary, t: float) -> Dictionary:
	var i := 0
	while i < VAZIO.size() and t >= float(VAZIO[i].t):
		i += 1
	var b := Poses.over(st, VAZIO[mini(i, VAZIO.size() - 1)])
	b.b = Vector3(-0.22, -0.80, 0.50).normalized()
	b.e = Vector3(0, -0.6, -0.8)
	if i >= VAZIO.size():
		return b
	var a := Poses.over(st, VAZIO[i - 1])
	a.b = b.b
	a.e = b.e
	var q := clampf((t - float(VAZIO[i - 1].t)) / (float(VAZIO[i].t) - float(VAZIO[i - 1].t)), 0.0, 1.0)
	return Poses.mix(a, b, q * q * (3.0 - 2.0 * q))


static func freed(st: Dictionary, two: bool, t: float) -> Dictionary:
	if t >= 34.0:
		return after(st, two, t - 34.0)
	var a := Poses.over(st, ARRANCOU)
	if not two:
		a.two = 0.0
	return Poses.mix(a, after(st, two, 0.0), smoothstep(12.0, 34.0, t))


static func after(st: Dictionary, two: bool, t: float) -> Dictionary:
	var i := 0
	while i < AFTER.size() and t >= float(AFTER[i].t):
		i += 1
	var a := Poses.over(st, AFTER[i - 1])
	var b := Poses.over(st, AFTER[i] if i < AFTER.size() else Poses.VICTORY)
	var t1: float = AFTER[i].t if i < AFTER.size() else 122.0
	var q := clampf((t - float(AFTER[i - 1].t)) / (t1 - float(AFTER[i - 1].t)), 0.0, 1.0)
	q = pow(q, 1.6) if i == 3 else q * q * (3.0 - 2.0 * q) # o estalo do pulso
	var o := Poses.mix(a, b, q)
	if not two:
		o.two = 0.0
	return o

extends RefCounted
## O corpo sente o golpe: cada regiao responde de um jeito, no rumo de onde a lamina veio e com a forca dela.
## Tres tempos: o tranco (molas chutadas no contato), a protecao (o corpo se fecha em volta do lugar) e a volta.
## Tudo e' somado 'a animacao que estiver tocando. So' se ve: a luta (sim/) nao muda.

const Poses = preload("res://view/poses.gd")
## As tabelas valem para o lado direito do corpo; o que tem -1 em SIDE troca de sinal quando o golpe pega o esquerdo.
## ch: tronco (x dobra para a frente, y gira, z tomba) | hip, hr: bacia | h, o: maos | head: cabeca | b: ponta da lamina
const TRANCO := { ## velocidade dada no contato
	"rosto": {"head": Vector3(-6.5, 7.5, -4.0), "ch": Vector3(-1.9, 2.2, -1.1), "hip": Vector3(0.35, 0, -0.55), "h": Vector3(0, 0.25, -0.5), "b": Vector3(0, 0.8, -1.2)},
	"ombro": {"head": Vector3(2.4, -2.2, 3.4), "ch": Vector3(2.8, -2.0, 2.6), "hip": Vector3(0, -0.95, -0.25), "h": Vector3(0, -1.1, -0.2), "b": Vector3(0, -2.2, 0.8)},
	"tronco": {"head": Vector3(4.2, 1.6, 1.4), "ch": Vector3(4.6, -1.8, 2.0), "hip": Vector3(0.35, -0.40, -1.05), "h": Vector3(0, -0.5, -0.75), "b": Vector3(0, -1.5, 0.6)},
	"braco": {"head": Vector3(0.8, 2.6, 2.2), "ch": Vector3(0.9, -4.2, 2.1), "hip": Vector3(0.30, -0.2, -0.35), "h": Vector3(-0.35, -0.9, -1.15), "o": Vector3(-0.35, -0.9, -1.15), "b": Vector3(-0.6, -2.8, 0.5)},
	"perna": {"head": Vector3(2.0, 0.9, -1.8), "ch": Vector3(2.4, 0.8, -2.6), "hip": Vector3(0.55, -1.25, 0.1), "hr": Vector3(0.3, 0.9, 1.9), "h": Vector3(0, -0.55, 0.15), "b": Vector3(0, -1.0, 0.3)},
	"costas": {"head": Vector3(-7.5, 1.2, 0.8), "ch": Vector3(-3.6, 1.4, 1.0), "hip": Vector3(0, -0.25, 1.25), "h": Vector3(0, 0.35, 0.95), "b": Vector3(0, -0.9, 1.1)},
}
const GUARDA := { ## para onde o corpo vai enquanto doi
	"rosto": {"head": Vector3(0.10, 0.26, -0.13), "ch": Vector3(0.06, 0.14, -0.06), "hip": Vector3(0.015, -0.02, -0.035), "h": Vector3(0, 0.05, -0.06)},
	"ombro": {"head": Vector3(0.10, -0.06, 0.17), "ch": Vector3(0.15, -0.10, 0.15), "hip": Vector3(0, -0.055, -0.01), "h": Vector3(0, -0.07, -0.04)},
	"tronco": {"head": Vector3(0.20, 0.05, 0.05), "ch": Vector3(0.30, -0.08, 0.12), "hip": Vector3(0.02, -0.06, -0.075), "h": Vector3(0, -0.07, -0.085)},
	"braco": {"head": Vector3(0.12, 0.16, 0.08), "ch": Vector3(0.10, -0.24, 0.12), "hip": Vector3(0.02, -0.03, -0.03), "h": Vector3(-0.02, -0.06, -0.09), "o": Vector3(-0.02, -0.06, -0.09)},
	"perna": {"head": Vector3(0.16, 0.06, -0.07), "ch": Vector3(0.20, 0.06, -0.12), "hip": Vector3(0.050, -0.10, 0.0), "hr": Vector3(0.03, 0.05, 0.11), "h": Vector3(0, -0.04, 0)},
	"costas": {"head": Vector3(-0.16, 0.05, 0.02), "ch": Vector3(-0.15, 0.08, 0.05), "hip": Vector3(0, -0.03, 0.055), "h": Vector3(0, 0.02, 0.05)},
}
const SIDE := {"head": Vector3(1, -1, -1), "ch": Vector3(1, -1, -1), "hip": Vector3(-1, 1, 1), "hr": Vector3(1, -1, -1), "h": Vector3(-1, 1, 1), "o": Vector3(-1, 1, 1), "b": Vector3(-1, 1, 1)}
const MOLA := {"head": [19.0, 0.42], "ch": [14.0, 0.50], "hip": [12.0, 0.62], "hr": [12.0, 0.55], "h": [15.0, 0.55], "o": [15.0, 0.55], "b": [17.0, 0.40]}

var s := {}
var zone := ""
var side := 1.0
var power := 0.0
var t := 99.0
var tight := 0.0 ## quanto do corpo esta' fechado agora


func _init() -> void:
	for k: String in MOLA:
		s[k] = [Vector3.ZERO, Vector3.ZERO]


func reset() -> void:
	t = 99.0
	tight = 0.0
	for k: String in s:
		s[k][0] = Vector3.ZERO
		s[k][1] = Vector3.ZERO


## where: regiao | lado: +1 esquerda do corpo | push: para onde a lamina empurra, no corpo (unitario) | k: raspao 0.5, corte 1, fatal 1.5
func hit(where: String, lado: float, push: Vector3, k: float) -> void:
	zone = where
	side = lado
	power = k
	t = 0.0
	var j: Dictionary = TRANCO[where]
	for n: String in j:
		s[n][1] += (j[n] as Vector3) * _side(n) * k
	# e o empurrao puro da lamina, seja qual for a regiao
	s.hip[1] += Vector3(push.x, 0.0, push.z) * 0.55 * k
	s.ch[1] += Vector3(push.z, 0.0, -push.x) * 1.3 * k


func _side(n: String) -> Vector3:
	var m: Vector3 = SIDE[n]
	return m if side > 0.0 else Vector3.ONE


## busy: o corpo esta' no meio de um golpe ou de uma defesa: a lamina tem que chegar onde a luta manda
func apply(p: Dictionary, delta: float, busy: float) -> Vector3:
	t += delta
	var stay := 0.16 + 0.34 * power
	var want := 1.0 if t < stay else 0.0
	tight = lerpf(tight, want, 1.0 - exp(-(20.0 if want > tight else 3.4) * delta))
	var soft := 1.0 - 0.75 * busy
	for n: String in s:
		_mola(s[n], MOLA[n][0], MOLA[n][1], delta)
	if zone == "":
		return Vector3.ZERO
	var g: Dictionary = GUARDA[zone]
	var out := Vector3.ZERO
	var k := tight * clampf(power, 0.0, 1.15)
	for n: String in s:
		var v: Vector3 = s[n][0]
		if g.has(n):
			v += (g[n] as Vector3) * _side(n) * k
		if n == "head":
			out = v
		elif n == "b":
			p.b = ((p.b as Vector3) + v * soft).normalized()
		elif n in ["h", "o"]:
			p[n] += v * soft
		else:
			p[n] += v * (soft if n == "ch" else 1.0)
	return Vector3(clampf(out.x, -0.55, 0.60), clampf(out.y, -0.75, 0.75), clampf(out.z, -0.45, 0.45))


static func _mola(a: Array, w: float, z: float, dt: float) -> void:
	var n := maxi(1, ceili(dt / 0.012))
	var h := dt / n
	for i in n:
		a[1] += (-(a[0] as Vector3) * w * w - (a[1] as Vector3) * 2.0 * z * w) * h
		a[0] += (a[1] as Vector3) * h

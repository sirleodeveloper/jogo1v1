extends RefCounted
## Golpes de katana em momentos, como numa filmagem: cada linha e' uma foto do corpo e o caminho entre elas e' curvo.
## t vai de 0 (guarda) a 1 (contato) e de 1 a 2 (volta 'a guarda). Mesmos canais de view/poses.gd.
## Regra do corpo: o pe' e o quadril saem antes, o peito vem atras e a lamina chega por ultimo.
const Poses = preload("res://view/poses.gd")

## step: quanto do avanco do pe' ja' foi dado
const CUTS := {
	# corte de cima: ergue pela frente do rosto, a ponta cai atras das costas, o passo puxa o quadril e so' entao a lamina desce
	"over": [
		{"t": 0.17, "hip": Vector3(0, -0.125, -0.035), "hr": Vector3(0, 0.10, 0), "ch": Vector3(0.10, 0.02, 0), "h": Vector3(-0.03, 1.02, 0.42), "b": Vector3(0.0, 0.70, 0.71), "e": Vector3(0, -0.71, 0.70), "step": 0.0},
		{"t": 0.38, "hip": Vector3(0, -0.065, -0.055), "hr": Vector3(0, -0.06, 0), "ch": Vector3(-0.02, -0.12, 0.02), "h": Vector3(-0.06, 1.40, 0.34), "b": Vector3(-0.03, 0.99, 0.10), "e": Vector3(0, -0.10, 0.99), "step": 0.0},
		{"t": 0.60, "hip": Vector3(0, -0.045, -0.045), "hr": Vector3(0, -0.16, 0), "ch": Vector3(-0.15, -0.20, 0.03), "h": Vector3(-0.08, 1.63, 0.12), "b": Vector3(-0.09, 0.50, -0.86), "e": Vector3(0, 0.86, 0.50), "step": 0.05},
		{"t": 0.76, "hip": Vector3(0, -0.085, 0.030), "hr": Vector3(0, 0.02, 0), "ch": Vector3(-0.13, -0.12, 0.02), "h": Vector3(-0.07, 1.65, 0.16), "b": Vector3(-0.07, 0.30, -0.95), "e": Vector3(0, 0.95, 0.30), "step": 0.55},
		{"t": 0.89, "hip": Vector3(0, -0.135, 0.095), "hr": Vector3(0, 0.17, 0), "ch": Vector3(0.10, 0.06, 0), "h": Vector3(-0.05, 1.56, 0.50), "b": Vector3(-0.02, 0.96, 0.27), "e": Vector3(0, -0.27, 0.96), "step": 0.92},
		{"t": 1.0, "hip": Vector3(0, -0.185, 0.135), "hr": Vector3(0, 0.25, 0), "ch": Vector3(0.36, 0.22, 0), "h": Vector3(-0.03, 1.22, 0.88), "b": Vector3(0.0, 0.22, 0.98), "e": Vector3(0, -0.98, 0.22), "step": 1.0},
		{"t": 1.13, "hip": Vector3(0, -0.225, 0.140), "hr": Vector3(0, 0.30, 0), "ch": Vector3(0.50, 0.32, 0), "h": Vector3(0.02, 0.90, 0.68), "b": Vector3(0.10, -0.42, 0.90), "e": Vector3(0, -0.90, -0.42), "step": 1.0},
		{"t": 1.24, "hip": Vector3(0, -0.245, 0.130), "hr": Vector3(0, 0.33, 0), "ch": Vector3(0.52, 0.36, 0), "h": Vector3(0.04, 0.82, 0.60), "b": Vector3(0.15, -0.55, 0.82), "e": Vector3(0, -0.82, -0.55), "step": 1.0},
		{"t": 1.46, "hip": Vector3(0, -0.215, 0.110), "hr": Vector3(0, 0.29, 0), "ch": Vector3(0.40, 0.31, 0), "h": Vector3(0.03, 0.82, 0.57), "b": Vector3(0.13, -0.38, 0.91), "e": Vector3(0, -0.91, -0.38), "step": 0.95},
		{"t": 1.74, "hip": Vector3(0, -0.140, 0.030), "hr": Vector3(0, 0.20, 0), "ch": Vector3(0.18, 0.16, 0), "h": Vector3(0.0, 0.90, 0.50), "b": Vector3(0.05, 0.18, 0.98), "e": Vector3(0, -0.98, 0.18), "step": 0.35}],
	# corte lateral: carrega sobre o ombro direito, o quadril abre primeiro e a lamina varre na altura do peito, terminando 'a frente
	"side": [
		{"t": 0.18, "hip": Vector3(-0.01, -0.125, -0.030), "hr": Vector3(0, -0.06, 0), "ch": Vector3(0.05, -0.20, 0.01), "h": Vector3(-0.12, 1.10, 0.38), "b": Vector3(-0.12, 0.90, 0.42), "e": Vector3(-0.1, -0.42, 0.90), "step": 0.0},
		{"t": 0.42, "hip": Vector3(-0.03, -0.095, -0.075), "hr": Vector3(0, -0.40, 0), "ch": Vector3(0.0, -0.66, 0.04), "h": Vector3(-0.32, 1.33, 0.12), "b": Vector3(-0.24, 0.90, -0.36), "e": Vector3(-0.30, 0.30, 0.90), "step": 0.0},
		{"t": 0.62, "hip": Vector3(-0.03, -0.115, -0.050), "hr": Vector3(0, -0.46, 0), "ch": Vector3(0.0, -0.84, 0.05), "h": Vector3(-0.37, 1.37, 0.02), "b": Vector3(-0.42, 0.50, -0.76), "e": Vector3(-0.72, 0.28, 0.63), "step": 0.12},
		{"t": 0.79, "hip": Vector3(-0.01, -0.140, 0.050), "hr": Vector3(0, -0.12, 0), "ch": Vector3(0.08, -0.55, 0.03), "h": Vector3(-0.36, 1.31, 0.24), "b": Vector3(-0.80, 0.24, -0.55), "e": Vector3(-0.55, 0.05, 0.83), "step": 0.70},
		{"t": 0.91, "hip": Vector3(0, -0.155, 0.105), "hr": Vector3(0, 0.16, 0), "ch": Vector3(0.15, -0.08, 0), "h": Vector3(-0.20, 1.24, 0.68), "b": Vector3(-0.72, 0.20, 0.66), "e": Vector3(0.67, 0.0, 0.74), "step": 0.96},
		{"t": 1.0, "hip": Vector3(0, -0.165, 0.125), "hr": Vector3(0, 0.30, 0), "ch": Vector3(0.18, 0.28, 0), "h": Vector3(-0.05, 1.19, 0.87), "b": Vector3(-0.08, 0.16, 0.98), "e": Vector3(1, -0.08, 0.08), "step": 1.0},
		{"t": 1.13, "hip": Vector3(0.01, -0.180, 0.125), "hr": Vector3(0, 0.45, 0), "ch": Vector3(0.21, 0.60, -0.03), "h": Vector3(0.17, 1.08, 0.67), "b": Vector3(0.70, -0.04, 0.71), "e": Vector3(0.71, -0.10, -0.70), "step": 1.0},
		{"t": 1.25, "hip": Vector3(0.015, -0.190, 0.115), "hr": Vector3(0, 0.50, 0), "ch": Vector3(0.22, 0.70, -0.04), "h": Vector3(0.24, 1.02, 0.55), "b": Vector3(0.88, -0.16, 0.44), "e": Vector3(0.44, -0.10, -0.88), "step": 1.0},
		{"t": 1.46, "hip": Vector3(0.01, -0.170, 0.095), "hr": Vector3(0, 0.43, 0), "ch": Vector3(0.19, 0.58, -0.03), "h": Vector3(0.20, 0.97, 0.53), "b": Vector3(0.76, -0.12, 0.64), "e": Vector3(0.40, -0.75, -0.50), "step": 0.92},
		{"t": 1.74, "hip": Vector3(0, -0.125, 0.025), "hr": Vector3(0, 0.26, 0), "ch": Vector3(0.12, 0.26, 0), "h": Vector3(0.06, 0.96, 0.49), "b": Vector3(0.28, 0.24, 0.93), "e": Vector3(0.1, -0.95, 0.25), "step": 0.30}],
	# o mesmo corte voltando, da esquerda para a direita: emenda no fim do golpe anterior sem refazer o caminho
	"back": [
		{"t": 0.24, "hip": Vector3(0.02, -0.160, 0.0), "hr": Vector3(0, 0.42, 0), "ch": Vector3(0.12, 0.66, -0.03), "h": Vector3(0.24, 1.10, 0.42), "b": Vector3(0.72, 0.50, 0.30), "e": Vector3(-0.35, -0.10, 0.92), "step": 0.0},
		{"t": 0.55, "hip": Vector3(0.02, -0.140, -0.030), "hr": Vector3(0, 0.52, 0), "ch": Vector3(0.04, 0.86, -0.05), "h": Vector3(0.26, 1.26, 0.26), "b": Vector3(0.60, 0.68, -0.42), "e": Vector3(0.45, 0.10, 0.88), "step": 0.10},
		{"t": 0.77, "hip": Vector3(0.01, -0.150, 0.050), "hr": Vector3(0, 0.34, 0), "ch": Vector3(0.10, 0.66, -0.03), "h": Vector3(0.24, 1.26, 0.44), "b": Vector3(0.90, 0.30, 0.10), "e": Vector3(-0.10, 0.02, 0.99), "step": 0.70},
		{"t": 0.91, "hip": Vector3(0, -0.160, 0.105), "hr": Vector3(0, 0.18, 0), "ch": Vector3(0.16, 0.36, 0), "h": Vector3(0.10, 1.22, 0.74), "b": Vector3(0.62, 0.20, 0.76), "e": Vector3(-0.77, 0.0, 0.63), "step": 0.96},
		{"t": 1.0, "hip": Vector3(0, -0.170, 0.125), "hr": Vector3(0, 0.06, 0), "ch": Vector3(0.18, 0.08, 0), "h": Vector3(-0.05, 1.18, 0.87), "b": Vector3(0.04, 0.16, 0.98), "e": Vector3(-1, -0.08, 0.05), "step": 1.0},
		{"t": 1.13, "hip": Vector3(-0.01, -0.180, 0.120), "hr": Vector3(0, -0.10, 0), "ch": Vector3(0.20, -0.22, 0.03), "h": Vector3(-0.27, 1.10, 0.64), "b": Vector3(-0.70, 0.02, 0.71), "e": Vector3(-0.71, -0.10, -0.70), "step": 1.0},
		{"t": 1.26, "hip": Vector3(-0.015, -0.185, 0.110), "hr": Vector3(0, -0.15, 0), "ch": Vector3(0.20, -0.32, 0.04), "h": Vector3(-0.35, 1.05, 0.50), "b": Vector3(-0.90, -0.08, 0.42), "e": Vector3(-0.42, -0.15, -0.90), "step": 1.0},
		{"t": 1.48, "hip": Vector3(-0.01, -0.165, 0.090), "hr": Vector3(0, -0.10, 0), "ch": Vector3(0.17, -0.24, 0.03), "h": Vector3(-0.30, 1.00, 0.48), "b": Vector3(-0.74, 0.0, 0.67), "e": Vector3(-0.35, -0.80, -0.38), "step": 0.92},
		{"t": 1.76, "hip": Vector3(0, -0.125, 0.025), "hr": Vector3(0, 0.08, 0), "ch": Vector3(0.12, 0.0, 0), "h": Vector3(-0.12, 0.98, 0.47), "b": Vector3(-0.22, 0.32, 0.92), "e": Vector3(0, -0.93, 0.32), "step": 0.30}],
	# estocada: recolhe junto ao quadril direito, mira, e o corpo inteiro empurra atras da ponta; sai pelo mesmo caminho
	"thrust": [
		{"t": 0.24, "hip": Vector3(0, -0.135, -0.055), "hr": Vector3(0, -0.10, 0), "ch": Vector3(0.05, -0.28, 0), "h": Vector3(-0.13, 1.08, 0.42), "b": Vector3(0.06, 0.24, 0.97), "e": Vector3(0.45, -0.86, 0.20), "step": 0.0},
		{"t": 0.52, "hip": Vector3(0, -0.155, -0.115), "hr": Vector3(0, -0.28, 0), "ch": Vector3(0.05, -0.46, 0), "h": Vector3(-0.19, 1.10, 0.40), "b": Vector3(0.17, 0.05, 0.98), "e": Vector3(0.92, -0.35, -0.10), "step": 0.0},
		{"t": 0.70, "hip": Vector3(0, -0.175, -0.060), "hr": Vector3(0, -0.20, 0), "ch": Vector3(0.10, -0.42, 0), "h": Vector3(-0.19, 1.12, 0.42), "b": Vector3(0.15, 0.03, 0.99), "e": Vector3(0.93, -0.33, -0.10), "step": 0.42},
		{"t": 0.87, "hip": Vector3(0, -0.200, 0.110), "hr": Vector3(0, 0.18, 0), "ch": Vector3(0.20, 0.06, 0), "h": Vector3(-0.13, 1.18, 0.68), "b": Vector3(0.06, 0.03, 1.0), "e": Vector3(0.90, -0.42, -0.05), "step": 0.90},
		{"t": 1.0, "hip": Vector3(0, -0.220, 0.200), "hr": Vector3(0, 0.30, 0), "ch": Vector3(0.30, 0.26, 0), "h": Vector3(-0.02, 1.24, 1.03), "b": Vector3(0.0, 0.03, 1.0), "e": Vector3(0.82, -0.57, 0), "step": 1.0},
		{"t": 1.11, "hip": Vector3(0, -0.235, 0.215), "hr": Vector3(0, 0.34, 0), "ch": Vector3(0.34, 0.31, 0), "h": Vector3(-0.01, 1.23, 1.06), "b": Vector3(0.0, 0.05, 1.0), "e": Vector3(0.78, -0.62, 0), "step": 1.0},
		{"t": 1.30, "hip": Vector3(0, -0.215, 0.165), "hr": Vector3(0, 0.34, 0), "ch": Vector3(0.24, 0.22, 0), "h": Vector3(-0.06, 1.13, 0.78), "b": Vector3(0.03, 0.07, 1.0), "e": Vector3(0.66, -0.75, 0.05), "step": 0.98},
		{"t": 1.50, "hip": Vector3(0, -0.180, 0.095), "hr": Vector3(0, 0.22, 0), "ch": Vector3(0.14, 0.12, 0), "h": Vector3(-0.08, 1.03, 0.58), "b": Vector3(0.05, 0.20, 0.98), "e": Vector3(0.30, -0.93, 0.20), "step": 0.78},
		{"t": 1.76, "hip": Vector3(0, -0.125, 0.020), "hr": Vector3(0, 0.18, 0), "ch": Vector3(0.10, 0.09, 0), "h": Vector3(-0.05, 0.98, 0.49), "b": Vector3(0.03, 0.42, 0.91), "e": Vector3(0.05, -0.91, 0.42), "step": 0.25}],
	# corte nas pernas: a espada some atras do quadril, o corpo afunda sobre o joelho da frente e a lamina varre rente ao capim
	"low": [
		{"t": 0.20, "hip": Vector3(-0.01, -0.165, -0.030), "hr": Vector3(0, -0.08, 0), "ch": Vector3(0.16, -0.24, 0), "h": Vector3(-0.16, 0.94, 0.36), "b": Vector3(-0.30, 0.42, 0.86), "e": Vector3(-0.2, -0.88, 0.40), "step": 0.0},
		{"t": 0.46, "hip": Vector3(-0.03, -0.215, -0.070), "hr": Vector3(0, -0.40, 0), "ch": Vector3(0.20, -0.72, 0.03), "h": Vector3(-0.34, 0.92, 0.10), "b": Vector3(-0.72, 0.05, -0.20), "e": Vector3(-0.30, -0.70, 0.65), "step": 0.0},
		{"t": 0.64, "hip": Vector3(-0.03, -0.245, -0.045), "hr": Vector3(0, -0.46, 0), "ch": Vector3(0.26, -0.86, 0.04), "h": Vector3(-0.36, 0.90, 0.02), "b": Vector3(-0.66, -0.18, -0.73), "e": Vector3(-0.72, -0.25, 0.64), "step": 0.15},
		{"t": 0.80, "hip": Vector3(-0.01, -0.290, 0.055), "hr": Vector3(0, -0.12, 0), "ch": Vector3(0.42, -0.50, 0.02), "h": Vector3(-0.33, 0.83, 0.30), "b": Vector3(-0.90, -0.32, -0.20), "e": Vector3(-0.20, -0.10, 0.97), "step": 0.72},
		{"t": 0.92, "hip": Vector3(0, -0.325, 0.115), "hr": Vector3(0, 0.14, 0), "ch": Vector3(0.54, 0.0, 0), "h": Vector3(-0.17, 0.77, 0.68), "b": Vector3(-0.66, -0.36, 0.66), "e": Vector3(0.70, -0.05, 0.70), "step": 0.97},
		{"t": 1.0, "hip": Vector3(0, -0.335, 0.130), "hr": Vector3(0, 0.26, 0), "ch": Vector3(0.56, 0.32, 0), "h": Vector3(-0.04, 0.75, 0.86), "b": Vector3(-0.06, -0.33, 0.94), "e": Vector3(1, 0, 0.06), "step": 1.0},
		{"t": 1.13, "hip": Vector3(0.01, -0.330, 0.125), "hr": Vector3(0, 0.42, 0), "ch": Vector3(0.50, 0.62, 0), "h": Vector3(0.17, 0.78, 0.68), "b": Vector3(0.70, -0.16, 0.70), "e": Vector3(0.70, 0.10, -0.70), "step": 1.0},
		{"t": 1.26, "hip": Vector3(0.015, -0.300, 0.115), "hr": Vector3(0, 0.48, 0), "ch": Vector3(0.42, 0.70, 0), "h": Vector3(0.25, 0.86, 0.54), "b": Vector3(0.88, 0.10, 0.46), "e": Vector3(0.45, 0.10, -0.89), "step": 1.0},
		{"t": 1.48, "hip": Vector3(0.01, -0.240, 0.090), "hr": Vector3(0, 0.40, 0), "ch": Vector3(0.30, 0.54, 0), "h": Vector3(0.20, 0.92, 0.50), "b": Vector3(0.72, 0.18, 0.67), "e": Vector3(0.45, -0.70, -0.40), "step": 0.90},
		{"t": 1.76, "hip": Vector3(0, -0.150, 0.025), "hr": Vector3(0, 0.25, 0), "ch": Vector3(0.15, 0.24, 0), "h": Vector3(0.06, 0.95, 0.47), "b": Vector3(0.26, 0.36, 0.90), "e": Vector3(0.1, -0.92, 0.38), "step": 0.28}],
}
## adianto (+) ou atraso (-) de cada parte do corpo, em fracao da preparacao
const LEAD := {"hip": 0.045, "hr": 0.055, "ch": 0.018, "h": 0.0, "blade": -0.012}
## quem luta pesado carrega mais fundo e deixa o corpo ir mais longe
const HEAVY := {"load": 1.16, "sink": -0.022, "lean": 0.05}

static var _q := {} ## orientacao da lamina de cada momento, sempre pelo caminho curto


static func _quats(name: String) -> Array:
	if not _q.has(name):
		var l := []
		var last := Quaternion.IDENTITY
		for k: Dictionary in CUTS[name]:
			var q := Poses.blade_q(k)
			if not l.is_empty() and q.dot(last) < 0.0:
				q = -q
			l.append(q)
			last = q
		_q[name] = l
	return _q[name]


## O valor de um canal no tempo x, por uma curva que passa em todas as fotos. st e' a guarda (comeco e fim).
static func _val(ks: Array, st: Variant, n: String, x: float) -> Variant:
	var a := _at(ks, x)
	var p := [a - 1, a, a + 1, a + 2]
	var v := []
	var t := []
	for i: int in p:
		var j := clampi(i, -1, ks.size())
		v.append(ks[j][n] if j >= 0 and j < ks.size() else st)
		t.append(float(ks[j].t) if j >= 0 and j < ks.size() else (0.0 if j < 0 else 2.0))
	var u := clampf((x - t[1]) / maxf(t[2] - t[1], 0.001), 0.0, 1.0)
	return hermite(v, t, u)


## Curva que nao passa do ponto: a inclinacao em cada foto e' contida pelos trechos vizinhos.
static func hermite(v: Array, t: Array, u: float) -> Variant:
	var d: float = t[2] - t[1]
	var s: Variant = (v[2] - v[1]) / d
	var s0: Variant = (v[1] - v[0]) / maxf(t[1] - t[0], 0.001) if t[1] > t[0] else s * 0.0
	var s1: Variant = (v[3] - v[2]) / maxf(t[3] - t[2], 0.001) if t[3] > t[2] else s * 0.0
	var m0: Variant = _slope(s0, s)
	var m1: Variant = _slope(s, s1)
	var u2 := u * u
	var u3 := u2 * u
	return v[1] * (2.0 * u3 - 3.0 * u2 + 1.0) + m0 * d * (u3 - 2.0 * u2 + u) + v[2] * (3.0 * u2 - 2.0 * u3) + m1 * d * (u3 - u2)


static func _slope(a: Variant, b: Variant) -> Variant:
	if a is Vector3:
		return Vector3(_s1(a.x, b.x), _s1(a.y, b.y), _s1(a.z, b.z))
	return _s1(a, b)


static func _s1(a: float, b: float) -> float:
	return 0.0 if a * b <= 0.0 else 2.0 * a * b / (a + b) # media harmonica


static func _at(ks: Array, x: float) -> int:
	var i := -1
	while i + 1 < ks.size() and float(ks[i + 1].t) <= x:
		i += 1
	return i


static func _blade(name: String, st: Dictionary, x: float) -> Quaternion:
	var ks: Array = CUTS[name]
	var qs := _quats(name)
	var a := _at(ks, x)
	var get_q := func(i: int) -> Quaternion:
		return qs[i] if i >= 0 and i < qs.size() else Poses.blade_q(st)
	var get_t := func(i: int) -> float:
		return float(ks[i].t) if i >= 0 and i < ks.size() else (0.0 if i < 0 else 2.0)
	var q1: Quaternion = get_q.call(a)
	var q2: Quaternion = get_q.call(a + 1)
	var t1: float = get_t.call(a)
	var t2: float = get_t.call(a + 1)
	var u := clampf((x - t1) / maxf(t2 - t1, 0.001), 0.0, 1.0)
	# velocidade de giro contida, no mesmo espirito da curva das maos
	var w := [Vector3.ZERO, _turn(q1, q2) / maxf(t2 - t1, 0.001), Vector3.ZERO]
	if a >= 0:
		w[0] = _turn(get_q.call(a - 1), q1) / maxf(t1 - float(get_t.call(a - 1)), 0.001)
	if a + 1 < ks.size():
		w[2] = _turn(q2, get_q.call(a + 2)) / maxf(float(get_t.call(a + 2)) - t2, 0.001)
	var d := t2 - t1
	var m0: Vector3 = _slope(w[0], w[1])
	var m1: Vector3 = _slope(w[1], w[2])
	var u2 := u * u
	var u3 := u2 * u
	var r: Vector3 = m0 * d * (u3 - 2.0 * u2 + u) + (w[1] as Vector3) * d * (3.0 * u2 - 2.0 * u3) + m1 * d * (u3 - u2)
	return (Quaternion(r.normalized(), r.length()) * q1 if r.length() > 0.0001 else q1).normalized()


static func _turn(a: Quaternion, b: Quaternion) -> Vector3:
	var d := b * a.inverse()
	if d.w < 0.0:
		d = -d
	return d.get_axis() * d.get_angle() if d.get_angle() > 0.0001 else Vector3.ZERO


## Corpo inteiro no tempo x. heavy 0..1. Devolve a pose; "step" vai junto.
static func pose(name: String, st: Dictionary, x: float, heavy: float) -> Dictionary:
	var ks: Array = CUTS[name]
	var o := st.duplicate()
	var fade := smoothstep(0.0, 0.10, x) * smoothstep(1.0, 0.94, x) # no contato tudo se encontra
	for n in ["hip", "hr", "ch", "h"]:
		var y := clampf(x + float(LEAD[n]) * fade * (1.0 + heavy * 0.5), 0.0, 2.0)
		o[n] = _val(ks, st[n], n, y)
	var q := _blade(name, st, clampf(x + float(LEAD.blade) * fade * (1.0 + heavy), 0.0, 2.0))
	o.b = q * Vector3.UP
	o.e = q * Vector3.RIGHT
	o["step"] = _val(ks, 0.0, "step", x)
	if heavy > 0.0:
		var load := heavy * smoothstep(0.1, 0.6, x) * smoothstep(1.0, 0.7, x)
		var body := heavy * smoothstep(0.7, 1.1, x) * smoothstep(1.9, 1.4, x)
		o.ch = Vector3(o.ch.x, lerpf(o.ch.y, o.ch.y * HEAVY.load, load), o.ch.z) + Vector3(HEAVY.lean * body, 0, 0)
		o.hip += Vector3(0, HEAVY.sink * body, 0)
	return o

extends RefCounted
## Poses de guarda, golpe e queda. Espaço do personagem: +Z = rival, +X = esquerda dele, metros.
## hip: deslocamento do quadril | hr: giro do quadril | ch: giro do peito (inclina, vira, tomba)
## fl/fr: pés | h: centro da pegada | b: direção da lâmina | e: direção do fio | o: mão livre | two: 1 = duas mãos

const STANCE := {
	"vento": {"hip": Vector3(0, -0.075, 0.0), "hr": Vector3(0, 0.45, 0), "ch": Vector3(0.10, 0.55, 0), "fl": Vector3(0.17, 0, -0.26), "fr": Vector3(-0.09, 0, 0.27), "yl": 1.0, "yr": 0.1,
		"h": Vector3(-0.20, 1.00, 0.36), "b": Vector3(0.12, -0.34, 0.93), "e": Vector3(0, -1, -0.3), "o": Vector3(0.36, 1.08, -0.10), "two": 0.0},
	"pedra": {"hip": Vector3(0, -0.12, 0.0), "hr": Vector3(0, -0.40, 0), "ch": Vector3(0.10, -0.42, 0), "fl": Vector3(0.13, 0, 0.28), "fr": Vector3(-0.17, 0, -0.28), "yl": -0.1, "yr": -0.9,
		"h": Vector3(-0.20, 1.33, 0.20), "b": Vector3(-0.10, 0.93, -0.32), "e": Vector3(0, 0.3, 1), "o": Vector3.ZERO, "two": 1.0},
	"rio": {"hip": Vector3(0, -0.08, 0.0), "hr": Vector3(0, 0.22, 0), "ch": Vector3(0.05, 0.20, 0), "fl": Vector3(0.12, 0, -0.24), "fr": Vector3(-0.10, 0, 0.24), "yl": 0.5, "yr": 0.0,
		"h": Vector3(-0.03, 1.04, 0.40), "b": Vector3(0.03, 0.52, 0.84), "e": Vector3(0, -0.85, 0.5), "o": Vector3.ZERO, "two": 1.0},
	"agulha": {"hip": Vector3(0, -0.10, -0.03), "hr": Vector3(0, 0.85, 0), "ch": Vector3(0.0, 1.05, 0), "fl": Vector3(0.10, 0, -0.32), "fr": Vector3(-0.04, 0, 0.30), "yl": 1.4, "yr": 0.0,
		"h": Vector3(-0.10, 1.18, 0.52), "b": Vector3(0.03, 0.10, 0.99), "e": Vector3(0, -1, 0), "o": Vector3(0.22, 1.42, -0.42), "two": 0.0},
}

const OVER := [
	{"hip": Vector3(0, -0.03, -0.05), "hr": Vector3(0, 0.05, 0), "ch": Vector3(-0.20, 0.05, 0), "h": Vector3(-0.08, 1.70, 0.04), "b": Vector3(0.05, 0.42, -0.90), "e": Vector3(0, 0.9, 0.4), "o": Vector3(0.40, 1.30, 0.20)},
	{"hip": Vector3(0, -0.16, 0.12), "hr": Vector3(0, 0.25, 0), "ch": Vector3(0.38, 0.30, 0), "h": Vector3(-0.04, 1.22, 0.60), "b": Vector3(0.0, 0.10, 0.99), "e": Vector3(0, -1, 0.1), "o": Vector3(0.36, 1.05, -0.15)},
	{"hip": Vector3(0, -0.20, 0.13), "hr": Vector3(0, 0.30, 0), "ch": Vector3(0.52, 0.38, 0), "h": Vector3(0.04, 0.84, 0.50), "b": Vector3(0.10, -0.62, 0.78), "e": Vector3(0, -0.8, -0.6), "o": Vector3(0.38, 1.00, -0.25)}]
const SIDE := [
	{"hip": Vector3(0, -0.09, -0.06), "hr": Vector3(0, -0.45, 0), "ch": Vector3(0.02, -0.85, 0.05), "h": Vector3(-0.42, 1.34, -0.06), "b": Vector3(-0.42, 0.42, -0.80), "e": Vector3(-0.8, 0, 0.5), "o": Vector3(0.30, 1.16, 0.34)},
	{"hip": Vector3(0, -0.12, 0.10), "hr": Vector3(0, 0.25, 0), "ch": Vector3(0.14, 0.40, 0.0), "h": Vector3(-0.08, 1.22, 0.60), "b": Vector3(-0.06, 0.02, 1.0), "e": Vector3(1, -0.1, 0), "o": Vector3(0.40, 1.10, -0.10)},
	{"hip": Vector3(0, -0.13, 0.10), "hr": Vector3(0, 0.55, 0), "ch": Vector3(0.18, 0.95, 0.0), "h": Vector3(0.34, 1.10, 0.34), "b": Vector3(0.86, -0.12, 0.10), "e": Vector3(0.1, -0.1, -1), "o": Vector3(0.40, 1.12, -0.30)}]
const THRUST := [
	{"hip": Vector3(0, -0.13, -0.12), "hr": Vector3(0, 0.05, 0), "ch": Vector3(0.05, -0.30, 0), "h": Vector3(-0.27, 1.14, 0.02), "b": Vector3(0.10, 0.06, 0.99), "e": Vector3(0, -1, 0), "o": Vector3(0.26, 1.22, 0.38)},
	{"hip": Vector3(0, -0.24, 0.20), "hr": Vector3(0, 0.75, 0), "ch": Vector3(0.22, 1.05, 0), "h": Vector3(-0.05, 1.20, 0.86), "b": Vector3(0.0, 0.04, 1.0), "e": Vector3(0, -1, 0), "o": Vector3(0.24, 1.16, -0.42)},
	{"hip": Vector3(0, -0.23, 0.19), "hr": Vector3(0, 0.72, 0), "ch": Vector3(0.22, 1.00, 0), "h": Vector3(-0.05, 1.18, 0.82), "b": Vector3(0.0, 0.02, 1.0), "e": Vector3(0, -1, 0), "o": Vector3(0.26, 1.10, -0.40)}]
const LOW := [
	{"hip": Vector3(0, -0.20, -0.04), "hr": Vector3(0, -0.40, 0), "ch": Vector3(0.26, -0.75, 0), "h": Vector3(-0.42, 0.96, -0.04), "b": Vector3(-0.45, -0.18, -0.87), "e": Vector3(-0.8, -0.2, 0.4), "o": Vector3(0.28, 1.00, 0.34)},
	{"hip": Vector3(0, -0.32, 0.12), "hr": Vector3(0, 0.25, 0), "ch": Vector3(0.52, 0.42, 0), "h": Vector3(-0.08, 0.76, 0.64), "b": Vector3(-0.05, -0.38, 0.92), "e": Vector3(1, 0, 0), "o": Vector3(0.40, 0.92, -0.10)},
	{"hip": Vector3(0, -0.30, 0.12), "hr": Vector3(0, 0.55, 0), "ch": Vector3(0.44, 0.90, 0), "h": Vector3(0.34, 0.80, 0.36), "b": Vector3(0.88, -0.10, 0.10), "e": Vector3(0, 0, -1), "o": Vector3(0.40, 0.95, -0.30)}]
const ATK := {"over": OVER, "side": SIDE, "thrust": THRUST, "low": LOW}
## passo do pé da frente em cada golpe
const STEP := {"over": 0.16, "side": 0.10, "thrust": 0.34, "low": 0.16}

const BLOCK_HIGH := {"hip": Vector3(0, -0.11, -0.05), "hr": Vector3(0, 0.15, 0), "ch": Vector3(-0.04, 0.10, 0), "h": Vector3(-0.20, 1.30, 0.42), "b": Vector3(0.52, 0.82, 0.12), "e": Vector3(0, 0.1, 1), "o": Vector3(0.20, 1.50, 0.40)}
const BLOCK_LOW := {"hip": Vector3(0, -0.24, -0.04), "hr": Vector3(0, 0.15, 0), "ch": Vector3(0.24, 0.10, 0), "h": Vector3(-0.16, 0.98, 0.44), "b": Vector3(0.24, -0.92, 0.26), "e": Vector3(0, 0, 1), "o": Vector3(0.36, 1.04, 0.10)}
const STAGGER := {"hip": Vector3(0, -0.10, -0.16), "hr": Vector3(0, 0.0, 0), "ch": Vector3(-0.36, -0.25, 0.10), "h": Vector3(-0.50, 1.36, 0.10), "b": Vector3(-0.60, 0.72, -0.30), "e": Vector3(0, 0.2, 1), "o": Vector3(0.46, 1.24, 0.16), "two": 0.0}
const HURT_ARM := {"hip": Vector3(0, -0.14, -0.14), "hr": Vector3(0, 0.40, 0), "ch": Vector3(0.40, 0.50, 0.12), "h": Vector3(-0.24, 0.90, 0.28), "b": Vector3(-0.10, -0.60, 0.78), "e": Vector3(0, -1, 0), "o": Vector3(-0.12, 1.14, 0.24), "two": 0.0}
const HURT_LEG := {"hip": Vector3(0.02, -0.30, -0.10), "hr": Vector3(0.1, 0.30, 0), "ch": Vector3(0.62, 0.35, 0.0), "h": Vector3(-0.32, 0.84, 0.30), "b": Vector3(-0.15, -0.55, 0.80), "e": Vector3(0, -1, 0), "o": Vector3(0.12, 0.62, 0.30), "two": 0.0}
const DODGE_BACK := {"hip": Vector3(0, -0.10, -0.16), "hr": Vector3(0, 0.1, 0), "ch": Vector3(0.30, 0.2, 0)}
const DODGE_FWD := {"hip": Vector3(0, -0.20, 0.14), "hr": Vector3(0.1, 0.2, 0), "ch": Vector3(0.42, 0.3, 0)}
const DODGE_SIDE := {"hip": Vector3(0, -0.20, 0.0), "hr": Vector3(0, 0.0, 0), "ch": Vector3(0.22, 0.0, 0)}
const VICTORY := {"hip": Vector3(0, -0.01, 0), "hr": Vector3(0, 0.25, 0), "ch": Vector3(0.0, 0.25, 0), "h": Vector3(-0.40, 0.86, 0.16), "b": Vector3(-0.25, -0.76, 0.40), "e": Vector3(0, -0.4, -1), "o": Vector3(0.30, 0.86, 0.06), "two": 0.0}
const REST := {"hip": Vector3(0, -0.01, 0), "hr": Vector3(0, 0.10, 0), "ch": Vector3(0.0, 0.10, 0), "fl": Vector3(0.12, 0, -0.04), "fr": Vector3(-0.12, 0, 0.06), "yl": 0.35, "yr": -0.25, "h": Vector3(-0.34, 0.84, 0.16), "b": Vector3(-0.12, -0.70, 0.62), "e": Vector3(0, -0.6, -0.8), "o": Vector3(0.29, 0.84, 0.06), "two": 0.0}

## quedas: ajoelha, tomba. fl/fr aqui são relativos ao corpo e valem mesmo com o pé no ar
const DEATH_FWD := [
	{"hip": Vector3(0, -0.46, 0.02), "hr": Vector3(0.15, 0.15, 0), "ch": Vector3(0.55, 0.2, 0.1), "fl": Vector3(0.14, 0.02, -0.34), "fr": Vector3(-0.13, 0.02, -0.30), "o": Vector3(0.12, 0.92, 0.28), "h": Vector3(-0.36, 0.55, 0.28)},
	{"hip": Vector3(0.0, -0.81, 0.10), "hr": Vector3(1.45, 0.10, 0.06), "ch": Vector3(1.52, 0.16, 0.05), "fl": Vector3(0.16, 0.06, -0.74), "fr": Vector3(-0.13, 0.05, -0.70), "o": Vector3(0.34, 0.08, 0.86), "h": Vector3(-0.42, 0.07, 0.62)}]
const DEATH_BACK := [
	{"hip": Vector3(0, -0.34, -0.24), "hr": Vector3(-0.30, -0.2, 0), "ch": Vector3(-0.35, -0.3, 0.1), "fl": Vector3(0.14, 0.0, 0.22), "fr": Vector3(-0.14, 0.0, 0.10), "o": Vector3(0.50, 1.05, 0.0), "h": Vector3(-0.52, 1.0, 0.05)},
	{"hip": Vector3(0.0, -0.82, -0.52), "hr": Vector3(-1.50, -0.12, 0.0), "ch": Vector3(-1.52, -0.2, 0.0), "fl": Vector3(0.20, 0.03, 0.18), "fr": Vector3(-0.18, 0.03, 0.28), "o": Vector3(0.52, 0.07, -0.90), "h": Vector3(-0.50, 0.08, -0.84)}]


static func mix(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	var o := a.duplicate()
	for k in b:
		if not a.has(k):
			o[k] = b[k]
		elif k == "b" or k == "e":
			o[k] = dir_mix(a[k], b[k], t)
		else:
			o[k] = lerp(a[k], b[k], t)
	return o


static func dir_mix(a: Vector3, b: Vector3, t: float) -> Vector3:
	var u := a.normalized()
	var v := b.normalized()
	if u.dot(v) < -0.995:
		v = (v + Vector3(0.12, 0.05, 0)).normalized()
	return u.slerp(v, t)


static func over(base: Dictionary, p: Dictionary) -> Dictionary:
	var o := base.duplicate()
	o.merge(p, true)
	return o

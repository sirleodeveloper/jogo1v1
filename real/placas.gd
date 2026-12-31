extends RefCounted
## Saia de laminas, ombreiras e cordoes: pendulos com peso de verdade, no tempo da luta.
## A mola dos ossos do motor puxava cada placa para a pose de repouso do corpo: quem se inclinava ficava com a saia espetada no ar.

const STEP := 1.0 / 120.0
const G := 9.8
## corpo que as placas nao atravessam: osso, osso, raio
const TUBES := [["UpLegL", "LoLegL", 0.098], ["UpLegR", "LoLegR", 0.098], ["UpArmL", "LoArmL", 0.066], ["UpArmR", "LoArmR", 0.066]]

var chains := []
var rest: Dictionary
var fresh := true
var left := 0.0


func setup(extra: Array, rest_: Dictionary, skel: Skeleton3D) -> void:
	rest = rest_
	var at := {}
	for e in extra:
		at[e[0]] = Vector3(e[2][0], e[2][1], e[2][2])
	var kid := {}
	for e in extra:
		kid[e[1]] = e[0]
	for e in extra:
		var n: String = e[0]
		if at.has(e[1]) or not (n.begins_with("Kz") or n.begins_with("Sode") or n.begins_with("Tie")):
			continue
		var c := {"own": e[1], "kind": "saia" if n.begins_with("Kz") else ("ombro" if n.begins_with("Sode") else "cordao"), "ids": [], "r": [at[n]], "x": [], "v": [], "len": []}
		c.side = 1.0 if n.ends_with("L") else -1.0
		while kid.has(n):
			c.ids.append(skel.find_bone(n))
			n = kid[n]
			c.r.append(at[n])
			c.len.append((c.r[-1] as Vector3).distance_to(c.r[-2]))
			c.x.append(Vector3.ZERO)
			c.v.append(Vector3.ZERO)
		var o: Vector3 = c.r[1] - c.r[0]
		c.out = Vector3(o.x, 0, o.z).normalized()
		if c.kind == "ombro": # para fora do braco, na pose de repouso
			var ax: Vector3 = (rest["LoArm" + ("L" if c.side > 0 else "R")] - rest["UpArm" + ("L" if c.side > 0 else "R")]).normalized()
			var up := Vector3(c.side, 0.55, 0)
			c.out = (up - ax * up.dot(ax)).normalized()
		chains.append(c)


## bones/pos: giro e lugar de cada osso no espaco do lutador | g: lutador no mundo
func run(bones: Dictionary, pos: Dictionary, g: Transform3D, wind: Vector3, t: float, dt: float, skel: Skeleton3D) -> void:
	left = minf(left + dt, 0.05)
	var n := int(left / STEP)
	left -= n * STEP
	if fresh:
		n = 1
	var tubes := []
	for q in TUBES:
		tubes.append([g * (pos[q[0]] as Vector3), g * (pos[q[1]] as Vector3), q[2]])
	var chest: Basis = g.basis * (bones.Chest as Basis)
	for c in chains:
		var b: Basis = g.basis * (bones[c.own] as Basis)
		var head: Vector3 = g * ((pos[c.own] as Vector3) + (bones[c.own] as Basis) * ((c.r[0] as Vector3) - (rest[c.own] as Vector3)))
		if c.kind == "ombro": # amarrada no ombro da couraca, nao no braco: nao roda quando o braco torce
			var s := "L" if c.side > 0 else "R"
			var joint: Vector3 = g * (pos["UpArm" + s] as Vector3)
			var fix: Vector3 = joint + chest * ((c.r[0] as Vector3) - (rest["UpArm" + s] as Vector3))
			head = head.lerp(fix, 0.65)
			head = joint + (head - joint).normalized() * (c.r[0] as Vector3).distance_to(rest["UpArm" + s])
			b = chest
		for i in c.x.size():
			if fresh:
				c.x[i] = head + b * ((c.r[i + 1] as Vector3) - (c.r[0] as Vector3))
				c.v[i] = Vector3.ZERO
		var own: Vector3 = c.get("h0", head)
		if fresh or own.distance_to(head) > 0.6:
			own = head
		for k in n:
			var h: Vector3 = own.lerp(head, float(k + 1) / n)
			_step(c, h, b, wind * (0.6 + 0.4 * sin(t * 2.3 + h.x * 3.0)), tubes)
		if n > 0:
			c.h0 = head
		_pose(c, head, b, bones, pos, g, skel)
	fresh = false


func _step(c: Dictionary, head: Vector3, b: Basis, wind: Vector3, tubes: Array) -> void:
	var last := head
	var plate: bool = c.kind != "cordao"
	var out: Vector3 = b * (c.out as Vector3)
	for i in c.x.size():
		var x: Vector3 = c.x[i]
		var v: Vector3 = c.v[i]
		var l: float = c.len[i]
		var want: Vector3 = last + b * ((c.r[i + 1] as Vector3) - (c.r[i] as Vector3))
		# a amarracao segura um pouco a forma; o resto e' peso
		v += (Vector3(0, -G, 0) + (want - x) * ({"saia": 7.0, "ombro": 5.0}.get(c.kind, 0.0)) + (wind - v) * (0.25 if plate else 1.3)) * STEP
		v *= exp(-(4.2 if plate else 2.0) * STEP)
		var y := x + v * STEP
		y = last + (y - last).normalized() * l
		if c.kind == "saia": # do cos para fora: nunca entra na bacia, nem sobe acima do cinto
			var o := (y - last).dot(out)
			var low := l * 0.10
			if o < low:
				y += out * (low - o)
		elif c.kind == "ombro":
			var sd: Vector3 = b * Vector3(c.side, 0, 0)
			var o := (y - last).dot(sd)
			if o < l * 0.16:
				y += sd * (l * 0.16 - o)
		else:
			var o := (y - last).dot(b.z)
			if o < 0.0:
				y -= b.z * o
		for q in tubes:
			var a: Vector3 = q[0]
			var d: Vector3 = q[1] - a
			var m := a + d * clampf((y - a).dot(d) / d.length_squared(), 0.0, 1.0)
			var e := y - m
			var r: float = q[2] + (0.0 if plate else -0.012)
			if e.length() < r:
				if e.dot(out) < 0.0 and plate:
					e = (e - out * e.dot(out) * 1.6)
				y = m + e.normalized() * r
		y = last + (y - last).normalized() * l
		v = (y - x) / STEP
		c.v[i] = v.limit_length(6.0)
		c.x[i] = y
		last = y


func _pose(c: Dictionary, head: Vector3, b: Basis, bones: Dictionary, pos: Dictionary, g: Transform3D, skel: Skeleton3D) -> void:
	var inv := g.basis.transposed()
	var up: Basis = bones[c.own]
	var last := head
	var own: Basis = up
	for i in c.x.size():
		var r: Vector3 = ((c.r[i + 1] as Vector3) - (c.r[i] as Vector3)).normalized()
		var d: Vector3 = ((c.x[i] as Vector3) - last).normalized()
		var w: Basis
		if c.kind == "ombro": # a face da placa olha para fora do ombro
			var n: Vector3 = b * Vector3(c.side, 0.25, 0)
			w = _frame(d, n) * _frame(r, c.out).transposed()
		else:
			w = Basis(Quaternion((b * r).normalized(), d)) * b
		var mine: Basis = (inv * w).orthonormalized()
		skel.set_bone_pose_rotation(c.ids[i], (own.transposed() * mine).get_rotation_quaternion())
		if i == 0 and c.kind == "ombro":
			skel.set_bone_pose_position(c.ids[i], own.transposed() * (g.affine_inverse() * head - (pos[c.own] as Vector3)))
		own = mine
		last = c.x[i]


func _frame(y: Vector3, z: Vector3) -> Basis:
	z = (z - y * z.dot(y)).normalized()
	return Basis(y.cross(z), y, z)

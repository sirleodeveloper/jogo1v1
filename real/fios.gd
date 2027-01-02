extends RefCounted
## Cabelo e barba que pendem: correntes com peso, mola, vento e colisao (cabeca, pescoco, ombros e costas). tools/real/correntes.py diz que ponto segue que corrente.
## A mola puxa para o penteado como foi esculpido; a gravidade so' conta pelo quanto a cabeca saiu do prumo. Por isso, parado, ninguem muda.

const G := 9.8
## tipo -> rigidez da raiz e da ponta (1/s2), amortecimento, vento, quanto pode se afastar do penteado (fracao do comprimento)
const KIND := {"leque": [190.0, 70.0, 6.0, 1.0, 0.55], "cauda": [80.0, 22.0, 4.6, 0.8, 0.95], "fina": [150.0, 110.0, 6.0, 1.3, 0.8], "barba": [150.0, 60.0, 6.0, 0.6, 0.6]}

var chains := []
var fresh := true
var hold := 1.0 ## capuz e turbante seguram o cabelo
var last := Vector3.ZERO
var pull := [Vector3.ZERO, Vector3.ZERO] ## inercia de todas as mechas, para o shader
var mats: Array[ShaderMaterial] = []


## c: nos da corrente [x, y, z, pescoco, peito] no molde | ids: ossos | corpo: medidas da pessoa
func add(c: Array, kind: String, ids: Array, corpo: RefCounted) -> void:
	var e := {"k": KIND[kind], "ids": ids, "h": [], "n": [], "c": [], "w": [], "x": [], "v": [], "len": [0.0], "cap": []}
	for q: Array in c:
		var p := Vector3(q[0], q[1], q[2])
		e.h.append(corpo.place(p, "Head") - corpo.joint.Head)
		e.n.append(corpo.place(p, "Neck") - corpo.joint.Neck)
		e.c.append(corpo.place(p, "Chest") - corpo.joint.Chest)
		e.w.append(Vector2(q[3], q[4]))
		e.x.append(Vector3.ZERO)
		e.v.append(Vector3.ZERO)
	for i in range(1, c.size()):
		e.len.append((e.h[i] as Vector3).distance_to(e.h[i - 1]))
	chains.append(e)


## hb, hp: cabeca no mundo | nb, np: pescoco | cb, cp: peito | caps: [a, b, raio] no mundo
func run(hb: Basis, hp: Vector3, nb: Basis, np: Vector3, cb: Basis, cp: Vector3, caps: Array, wind: Vector3, t: float, dt: float, skel: Skeleton3D) -> void:
	if fresh or last.distance_squared_to(hp) > 0.5:
		last = hp
		pull[0] = Vector3.ZERO
		pull[1] = Vector3.ZERO
	var n := clampi(ceili(dt * 55.0), 1, 3)
	var h := maxf(dt / n, 0.0001)
	var go := (hp - last).limit_length(0.25)
	if dt > 0.0: # as mechas curtas: so' a ponta atrasa
		var hv := (hp - last) / dt
		for s in n:
			pull[1] += ((-hv * 0.0042 + wind * 0.0009 * (1.0 + 0.6 * sin(t * 3.1))) - pull[0]) * 210.0 * h - pull[1] * 9.0 * h
			pull[0] += pull[1] * h
		pull[0] = (pull[0] as Vector3).limit_length(0.014)
		for m in mats:
			m.set_shader_parameter("puxa", pull[0])
		last = hp
	if chains.is_empty():
		fresh = false
		return
	# em pe' a raiz segura o peso do penteado; com a cabeca tombada ela perde e o cabelo escorre para o chao
	var pre := smoothstep(0.68, 0.97, hb.y.y)
	var tilt := Vector3(0, -G, 0) + hb.y * G * pre
	var firm := lerpf(0.35, 1.0, pre)
	var inv := hb.transposed()
	var ca := PackedVector3Array()
	var cd := PackedVector3Array()
	var ci2 := PackedFloat32Array()
	for q: Array in caps:
		var d: Vector3 = (q[1] as Vector3) - (q[0] as Vector3)
		ca.append(q[0])
		cd.append(d)
		ci2.append(1.0 / maxf(d.length_squared(), 0.00001))
	for ci in chains.size():
		var c: Dictionary = chains[ci]
		var k: Array = c.k
		var m: int = c.x.size()
		var goal := PackedVector3Array()
		var far := 0.0
		for i in m:
			var w: Vector2 = c.w[i]
			var g: Vector3 = hp + hb * (c.h[i] as Vector3)
			if w.x > 0.0 or w.y > 0.0:
				g = g * (1.0 - w.x - w.y) + (np + nb * (c.n[i] as Vector3)) * w.x + (cp + cb * (c.c[i] as Vector3)) * w.y
			goal.append(g)
		if fresh:
			c.cap.clear()
			for i in m:
				c.x[i] = goal[i]
				c.v[i] = Vector3.ZERO
				var r := [] # o penteado encosta no corpo: a colisao nunca o empurra parado
				for q: Array in caps:
					r.append(minf(q[2], _far(goal[i], q[0], q[1]) - 0.001))
				c.cap.append(r)
		c.x[0] = goal[0]
		for i in range(1, m): # preso a um corpo que anda: metade do caminho ele ja' vai junto, o resto e' inercia
			c.x[i] += go * 0.5
		var near := [] # so' o que esta' ao alcance desta mecha
		var all := 0.03
		for l: float in c.len:
			all += l
		for q in caps.size():
			var d := goal[0] - ca[q]
			if (d - cd[q] * clampf(d.dot(cd[q]) * ci2[q], 0.0, 1.0)).length() < all + float(caps[q][2]):
				near.append(q)
		for s in n if dt > 0.0 else 0:
			far = 0.0
			for i in range(1, m):
				var u := float(i) / (m - 1)
				far += c.len[i]
				var x: Vector3 = c.x[i]
				var v: Vector3 = c.v[i]
				var gust := 0.55 + 0.45 * sin(t * 2.3 + ci * 1.3 - i * 0.7) * sin(t * 0.9 + ci)
				v += ((goal[i] - x) * lerpf(k[0], k[1], u) * hold * (firm if hold < 1.5 else 1.0) + tilt * (1.0 if hold < 1.5 else 0.2) + wind * (gust * float(k[3]) * u / hold)) * h
				v.y -= G * clampf((x.y - goal[i].y) / 0.05, 0.0, 1.0) * h # acima do penteado nada o sustenta: cai
				v *= exp(-float(k[2]) * h)
				var y := x + v * h
				var p: Vector3 = c.x[i - 1]
				var off := y - goal[i]
				var lim := far * float(k[4]) / hold
				if off.length_squared() > lim * lim:
					y = goal[i] + off.normalized() * lim
				y = p + (y - p).normalized() * float(c.len[i])
				var r: Array = c.cap[i]
				var hit := false
				for q in near:
					var a: Vector3 = ca[q]
					var d: Vector3 = cd[q]
					var z := y - a - d * clampf((y - a).dot(d) * ci2[q], 0.0, 1.0)
					var l2 := z.length_squared()
					var rr: float = r[q]
					if rr > 0.0 and l2 < rr * rr and l2 > 0.00000001:
						y += z * (rr / sqrt(l2) - 1.0)
						hit = true
				if hit:
					y = p + (y - p).normalized() * float(c.len[i])
				c.v[i] = ((y - x) / h).limit_length(4.5)
				c.x[i] = y
		# ossos: cada trecho gira o que for preciso a partir do penteado
		for i in m - 1:
			var r0: Vector3 = hb * ((c.h[i + 1] as Vector3) - (c.h[i] as Vector3)).normalized()
			var d0: Vector3 = ((c.x[i + 1] as Vector3) - (c.x[i] as Vector3)).normalized()
			var q0 := Quaternion(r0, d0) if r0.dot(d0) > -0.999 else Quaternion.IDENTITY
			skel.set_bone_pose_rotation(c.ids[i], (inv * Basis(q0) * hb).get_rotation_quaternion())
			skel.set_bone_pose_position(c.ids[i], inv * ((c.x[i] as Vector3) - hp))
	fresh = false


static func _far(p: Vector3, a: Vector3, b: Vector3) -> float:
	var d := b - a
	return (p - a - d * clampf((p - a).dot(d) / maxf(d.length_squared(), 0.00001), 0.0, 1.0)).length()

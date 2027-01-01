extends "res://view/fx.gd"
## Fagulha, sangue, poeira, gota e palha num desenho so', cada um com a sua forma (canal INSTANCE_CUSTOM, ver solto.gdshader).
## O sangue sai em fios que seguem a lamina, se partem em gotas no ar e ficam gravados na memoria do chao (marks.gd).

const Real = preload("res://real/mats.gd")
const CLOD := 3 ## torrao de neve, gota: cai e some no chao, sem poeira nem mancha
const CHAFF := 4 ## petala, semente, pluma, folhinha: leve, vai com o vento
const MIST_ := 5 ## borrifo fino que some no ar
const NN := 300
const G := [9.8, 9.8, -0.25, 9.8, 1.1, 2.0]
const DRAG := [1.6, 0.55, 3.0, 0.6, 2.4, 4.5]
var marks: RefCounted
var cuts: RefCounted
var gust := 0.6 ## vento de agora, para a palha
var dim := 1.0 ## claridade do lugar: sangue e palha nao brilham no escuro
var top := 0 ## quantos vivos: com nenhum, nada e' calculado
var ropes := [] ## fios de sangue ainda saindo: [ponto, rumo, faltam, tempo, forca, giro]


func _ready() -> void:
	for a: Variant in ["kind", "at", "vel", "col", "life", "full", "size"]:
		var v: Variant = get(a)
		v.resize(NN)
		set(a, v)
	var q := QuadMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = NN
	mm.custom_aabb = AABB(Vector3(-12, -1, -6), Vector3(24, 6, 12))
	for i in NN:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (0.01 if i == 0 else 0.0)), Vector3(0, 1, 0)))
		mm.set_instance_color(i, Color(0, 0, 0, 0.02))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Real.make("solto")
	mi.material_override.render_priority = 5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _one(k: int, p: Vector3, v: Vector3, sz: float, t: float, c: Color) -> void:
	var j := next
	next = (next + 1) % NN
	kind[j] = k
	at[j] = p
	vel[j] = v
	size[j] = sz
	life[j] = t
	full[j] = t
	col[j] = c
	top += 1
	mm.set_instance_custom_data(j, Color(k / 8.0, randf(), 0, 0))


func burst(k: int, p: Vector3, n: int, dir: Vector3, spread: float, speed: float, sz: float, t: float, c: Color) -> void:
	for i in n:
		var d := (dir.normalized() + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * spread).normalized()
		var h := c
		h.g = clampf(c.g * randf_range(0.8, 1.1), 0, 1)
		_one(k, p + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * sz * 1.5, d * speed * randf_range(0.35, 1.0), sz * randf_range(0.5, 1.3), t * randf_range(0.6, 1.0), h)


## Fio de sangue: gotas em fila com quase a mesma velocidade. A ponta sai depressa e o rabo devagar, entao ele estica ate' se partir.
func rope(p: Vector3, dir: Vector3, n: int, speed: float, wait := 0.0) -> void:
	n = n * 8 / 5
	ropes.append([p, dir.normalized(), n, -wait, speed, Vector3(randf_range(-1, 1), randf_range(-0.4, 0.8), randf_range(-1, 1)) * 0.35, n])


func chaff(p: Vector3, n: int, v: Vector3, r: float, a: Color, b: Color, sz := 0.022) -> void:
	for i in n:
		var c := a.lerp(b, randf()) * dim
		c.a = 0.95
		_one(CHAFF, p + Vector3(randf_range(-r, r), randf_range(-0.10, 0.16), randf_range(-r, r)), v * randf_range(0.3, 1.0) + Vector3(randf_range(-0.6, 0.6), randf_range(0.3, 1.5), randf_range(-0.5, 0.5)), sz * randf_range(0.55, 1.4), randf_range(1.2, 2.8), c)


func stain(p: Vector3, r: float) -> void:
	if marks:
		marks.stamp(p, randf() * TAU, r, r * randf_range(0.6, 0.9), 0.0, 0.0, 0.95, 0.0, 0.08)


## Respingo: a mancha estica no rumo em que a gota vinha e solta uma ou duas menores na frente.
func spat(p: Vector3, v: Vector3, r: float) -> void:
	if marks == null:
		return
	var f := Vector3(v.x, 0, v.z)
	var s := f.length()
	var yaw := atan2(f.x, f.z)
	marks.stamp(p, yaw, r * (1.0 + minf(s, 4.0) * 0.55), r * randf_range(0.6, 0.95), 0.0, 0.0, randf_range(0.75, 1.0), 0.0, 0.10)
	if s > 0.8 and randf() < 0.5:
		marks.stamp(p + f / s * r * randf_range(2.6, 5.0) + Vector3(randf_range(-r, r), 0, randf_range(-r, r)), yaw, r * 0.55, r * 0.35, 0.0, 0.0, 0.8, 0.0, 0.0)


func clean() -> void:
	ropes.clear()
	if marks:
		marks.clear()
	if cuts:
		cuts.clear()


func step(d: float) -> void:
	for q: Array in ropes.duplicate():
		q[3] += d
		while q[3] > 0.0 and q[2] > 0:
			q[3] -= 0.004
			q[2] -= 1
			var u: float = float(q[2]) / q[6] # 1 = ponta, 0 = rabo
			var w: Vector3 = (q[1] + q[5] * (1.0 - u) + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.05).normalized()
			var c := Color("5c080a").lerp(Color("2e0307"), randf())
			c.a = 0.96
			_one(K.BLOOD, q[0] + w * randf_range(0.0, 0.03), w * q[4] * (0.30 + 0.70 * u) * randf_range(0.94, 1.06), lerpf(0.0036, 0.0125, randf() * randf()) * (0.7 + 0.5 * u), 1.6, c)
		if q[2] <= 0:
			ropes.erase(q)
	if top <= 0:
		return
	top = 0
	for i in NN:
		if life[i] <= 0.0:
			continue
		life[i] -= d
		var k := kind[i]
		if life[i] <= 0.0:
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		top += 1
		var v := vel[i]
		v.y -= G[k] * d
		v *= exp(-DRAG[k] * d)
		if k == CHAFF: # cai pousando de um lado para o outro e o vento leva
			var w := life[i] * 5.0 + i
			v.x += (0.9 * gust + sin(w) * 1.6) * d * 2.2
			v.z += cos(w * 0.8) * 1.3 * d
		vel[i] = v
		at[i] += v * d
		if at[i].y < 0.0 and k != K.DUST:
			if k == K.BLOOD:
				spat(at[i], v, clampf(size[i] * randf_range(1.8, 4.2), 0.010, 0.11))
			elif k == K.SPARK and absf(v.y) > 0.6: # fagulha quica uma vez
				vel[i] = Vector3(v.x * 0.5, -v.y * 0.3, v.z * 0.5)
				at[i].y = 0.001
				life[i] *= 0.5
				continue
			life[i] = 0.0001
		var q := life[i] / full[i]
		var sp := v.length()
		var a := atan2(v.y, v.x)
		var s := Vector2(size[i], size[i])
		var c := col[i]
		match k:
			K.SPARK: # lasca comprida e fina, de branca a laranja
				s = Vector2(size[i] * (2.0 + sp * 2.6), size[i] * 0.42)
				c = c.lerp(Color(0.95, 0.42, 0.12, c.a), clampf(1.25 - q * 1.5, 0.0, 1.0))
				c.a *= smoothstep(0.0, 0.35, q)
			K.BLOOD: # gota esticada; juntas na fila, viram fio
				s = Vector2(size[i] * (1.3 + minf(sp, 3.5) * 1.1), size[i] * 0.95)
			CLOD:
				s = Vector2(size[i] * (1.0 + sp * 0.5), size[i] * 0.9)
			CHAFF:
				a = life[i] * 6.0 + i
				s = Vector2(size[i], size[i] * (0.25 + 0.65 * absf(sin(life[i] * 7.0 + i * 1.7))))
				c.a *= smoothstep(0.0, 0.2, q)
			_:
				s *= 1.0 + 2.4 * (1.0 - q)
				a = i
				c.a *= q * 0.5
		var x := Vector3(cos(a), sin(a), 0)
		mm.set_instance_transform(i, Transform3D(Basis(x * s.x, Vector3(-x.y, x.x, 0) * s.y, Vector3(0, 0, 1)), at[i]))
		mm.set_instance_color(i, c)

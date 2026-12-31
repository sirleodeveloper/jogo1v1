extends Node3D
## Fagulha, sangue e poeira num único desenho, com lugares reservados desde o começo:
## nada é criado no meio da luta, então nenhum golpe trava a tela.

const Mats = preload("res://view/mats.gd")
const N := 110 ## pedaços soltos
const M := 40 ## manchas no chão

enum K { SPARK, BLOOD, DUST }

var mm := MultiMesh.new()
var mg := MultiMesh.new()
var life := PackedFloat32Array()
var full := PackedFloat32Array()
var kind := PackedInt32Array()
var size := PackedFloat32Array()
var at := PackedVector3Array()
var vel := PackedVector3Array()
var col := PackedColorArray()
var next := 0
var spot := 0
var spots := [] ## [posição, raio atual, raio final, giro]


func _ready() -> void:
	kind.resize(N)
	at.resize(N)
	vel.resize(N)
	col.resize(N)
	life.resize(N)
	full.resize(N)
	size.resize(N)
	_make(mm, N, 5, false)
	_make(mg, M, -5, true)
	for i in M:
		spots.append([Vector3.ZERO, 0.0, 0.0, 0.0])


func _make(m: MultiMesh, n: int, order: int, flat: bool) -> void:
	var q := QuadMesh.new()
	if flat:
		q.orientation = PlaneMesh.FACE_Y
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.mesh = q
	m.instance_count = n
	m.custom_aabb = AABB(Vector3(-12, -1, -6), Vector3(24, 6, 12))
	for i in n:
		# um pedaço quase invisível já na abertura: o aparelho prepara o material atrás do escuro
		m.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (0.01 if i == 0 else 0.0)), Vector3(0, 1, 0)))
		m.set_instance_color(i, Color(0, 0, 0, 0.02))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = m
	mi.material_override = Mats.make("fleck")
	mi.material_override.render_priority = order
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func burst(k: int, p: Vector3, n: int, dir: Vector3, spread: float, speed: float, sz: float, t: float, c: Color) -> void:
	var green := c.g
	for i in n:
		var j := next
		next = (next + 1) % N
		kind[j] = k
		at[j] = p + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * sz * 1.5
		var d := (dir.normalized() + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * spread).normalized()
		vel[j] = d * speed * randf_range(0.35, 1.0)
		size[j] = sz * randf_range(0.5, 1.3)
		life[j] = t * randf_range(0.6, 1.0)
		full[j] = life[j]
		c.g = clampf(green * randf_range(0.8, 1.1), 0, 1)
		col[j] = c


## Mancha que se abre no chão e fica até o fim da partida.
func stain(p: Vector3, r: float) -> void:
	var s: Array = spots[spot]
	s[0] = Vector3(p.x, 0.001, p.z)
	s[1] = r * 0.35
	s[2] = r
	s[3] = randf() * TAU
	mg.set_instance_color(spot, Color(0.085, 0.010, 0.010, 0.86))
	spot = (spot + 1) % M


func clean() -> void:
	for i in M:
		spots[i][2] = 0.0
		spots[i][1] = 0.0
		mg.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))


func step(d: float) -> void:
	for i in N:
		if life[i] <= 0.0:
			continue
		life[i] -= d
		var k := kind[i]
		if life[i] <= 0.0:
			mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		var q := life[i] / full[i]
		if k == K.DUST:
			vel[i] *= exp(-3.0 * d)
			vel[i].y += 0.25 * d
		else:
			vel[i].y -= 9.8 * d
			vel[i] *= exp(-(2.2 if k == K.SPARK else 0.6) * d)
		at[i] += vel[i] * d
		if k == K.BLOOD and at[i].y < 0.0:
			stain(at[i], size[i] * randf_range(1.0, 2.6))
			life[i] = 0.0001
		var a := atan2(vel[i].y, vel[i].x)
		var sp := vel[i].length()
		var s := Vector2(size[i], size[i])
		var c := col[i]
		match k:
			K.SPARK:
				s = Vector2(size[i] * (1.0 + sp * 1.6), size[i] * 0.45) * (0.4 + 0.6 * q)
			K.BLOOD:
				s = Vector2(size[i] * (1.0 + sp * 0.45), size[i] * 0.75)
			K.DUST:
				s *= 1.0 + 2.4 * (1.0 - q)
				a = i
				c.a *= q * 0.5
		var x := Vector3(cos(a), sin(a), 0)
		mm.set_instance_transform(i, Transform3D(Basis(x * s.x, Vector3(-x.y, x.x, 0) * s.y, Vector3(0, 0, 1)), at[i]))
		mm.set_instance_color(i, c)
	for i in M:
		var s: Array = spots[i]
		if s[2] > 0.0 and s[2] - s[1] > 0.0005:
			s[1] = lerpf(s[1], s[2], 1.0 - exp(-2.2 * d))
			mg.set_instance_transform(i, Transform3D(Basis(Vector3.UP, s[3]).scaled(Vector3(s[1] * 2.0, 1, s[1] * 1.3)), s[0]))

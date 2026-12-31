extends Node3D
## Ponte de corda sobre a garganta: tabuas soltas, cabos torcidos e um guarda-corpo frouxo. Tudo ondula com o peso de quem pisa.
## A tabua sob o lutador fica sempre no zero (a menos de 1 cm): quem balanca de verdade e' o resto.

const RM = preload("res://real/mats.gd")
const T := "res://assets/real/lugar/"
const HALF := 1.28 ## meia largura
const FLAT := 4.8 ## ate' aqui a ponte e' plana
var wood: ShaderMaterial
var rope: ShaderMaterial
var hits: Array[Vector4] = [] ## x, quando, forca
var age := 0.0


static func sag(x: float) -> float:
	var d := maxf(absf(x) - FLAT, 0.0)
	return 0.034 * d * d


func build(marks: Texture2D) -> void:
	for i in 6:
		hits.append(Vector4(0, -99, 0, 0))
	wood = RM.make("tabua", {"tex": load(T + "ponte_tabua.png"), "tex_n": load(T + "ponte_tabua_n.png"), "marks": marks})
	rope = RM.make("corda", {})
	var g := RandomNumberGenerator.new()
	g.seed = 17
	_planks(g)
	_ropes(g)


func _planks(g: RandomNumberGenerator) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x := -17.0
	var n := 0
	while x < 17.0:
		var w := g.randf_range(0.17, 0.27)
		var gap := g.randf_range(0.012, 0.036)
		if absf(x) > FLAT + 0.6 and g.randf() < 0.10: # la' longe falta tabua
			x += w + gap
			continue
		var c := x + w * 0.5
		var z0 := -HALF - g.randf_range(-0.05, 0.10)
		var z1 := HALF + g.randf_range(-0.05, 0.10)
		var yaw := g.randf_range(-0.020, 0.020)
		var y := sag(c) - g.randf_range(0.0, 0.007)
		var roll := g.randf_range(-0.018, 0.018)
		var thick := g.randf_range(0.032, 0.046)
		var u0 := float(g.randi() % 8) / 8.0
		var v0 := g.randf()
		var flip := -1.0 if g.randf() < 0.5 else 1.0
		var tint := Color(g.randf(), g.randf(), g.randf())
		# corte da tabua, com quina gasta: cima, dois chanfros, dois lados
		var hw := w * 0.5
		var pr := [Vector2(-hw, -thick), Vector2(-hw, -0.007), Vector2(-hw + 0.009, 0.0), Vector2(hw - 0.009, 0.0), Vector2(hw, -0.007), Vector2(hw, -thick)]
		var nm := [Vector3(-1, 0, 0), Vector3(-0.7, 0.7, 0), Vector3(0, 1, 0), Vector3(0.7, 0.7, 0), Vector3(1, 0, 0)]
		var put := func(p: Vector2, z: float) -> Vector3:
			return Vector3(c + p.x + z * yaw, y + p.y + p.x * roll, z)
		for i in 5:
			var a: Vector2 = pr[i]
			var b: Vector2 = pr[i + 1]
			for j in 6: # ao comprido, para a onda dobrar a tabua
				var za := lerpf(z0, z1, j / 6.0)
				var zb := lerpf(z0, z1, (j + 1) / 6.0)
				for q: Array in [[a, za], [b, za], [b, zb], [a, za], [b, zb], [a, zb]]:
					st.set_normal(nm[i])
					st.set_color(tint)
					st.set_uv(Vector2(u0 + (0.5 + flip * clampf(q[0].x / 0.27, -0.5, 0.5)) * 0.120 + 0.0025, v0 + q[1] / 2.2))
					st.set_uv2(Vector2(c, 1.0 if i in [1, 2, 3] else 0.35))
					st.add_vertex(put.call(q[0], q[1]))
		for s: float in [z0, z1]: # topo serrado, escuro
			var d := signf(s)
			var f := [put.call(Vector2(-hw, -thick), s), put.call(Vector2(-hw, 0), s), put.call(Vector2(hw, 0), s), put.call(Vector2(hw, -thick), s)]
			for k: int in ([0, 1, 2, 0, 2, 3] if d > 0.0 else [0, 2, 1, 0, 3, 2]):
				st.set_normal(Vector3(0, 0, d))
				st.set_color(tint)
				st.set_uv(Vector2(u0 + 0.06 + (f[k].x - c) * 0.1, v0 + (f[k].y - y) * 0.45))
				st.set_uv2(Vector2(c, 0.6))
				st.add_vertex(f[k])
		x += w + gap
		n += 1
	_show(st, wood)


## Tubo que segue os pontos. COLOR.r = quanto ele balanca, COLOR.g = quanto acompanha a onda.
func _tube(st: SurfaceTool, p: PackedVector3Array, r: float, sway: float, twist := 9.0, sides := 6) -> void:
	var l := 0.0
	var ring := []
	for i in p.size():
		var t := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
		var u := t.cross(Vector3.UP if absf(t.y) < 0.9 else Vector3.RIGHT).normalized()
		var v := u.cross(t)
		if i > 0:
			l += p[i].distance_to(p[i - 1])
		var o := []
		for k in sides + 1:
			var a := TAU * k / sides
			var n := u * cos(a) + v * sin(a)
			o.append([p[i] + n * r, n, Vector2(float(k) / sides, l * twist)])
		ring.append(o)
	for i in ring.size() - 1:
		for k in sides:
			for q: Array in [ring[i][k], ring[i][k + 1], ring[i + 1][k], ring[i][k + 1], ring[i + 1][k + 1], ring[i + 1][k]]:
				st.set_normal(q[1])
				st.set_uv(q[2])
				st.set_color(Color(sway, 1, 0))
				st.add_vertex(q[0])


func _ropes(g: RandomNumberGenerator) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var line := func(z: float, h: Callable, step: float) -> PackedVector3Array:
		var o := PackedVector3Array()
		var x := -17.0
		while x <= 17.01:
			o.append(Vector3(x, sag(x) + h.call(x), z))
			x += step
		return o
	# cabos que seguram as tabuas, um par de cada lado
	for z: float in [-1.16, 1.16]:
		_tube(st, line.call(z, func(_x: float) -> float: return -0.062, 0.34), 0.026, 0.0, 7.0)
		_tube(st, line.call(z + signf(z) * 0.055, func(x: float) -> float: return -0.074 + 0.012 * sin(x * 3.1), 0.34), 0.020, 0.05, 9.0)
	# corrimao de tras, na altura do quadril; o da frente e' baixo e frouxo para nao cruzar a luta
	var back := func(x: float) -> float: return 0.90 - 0.045 * absf(sin(x * PI / 2.6)) + 0.02 * sin(x * 0.7)
	var front := func(x: float) -> float: return 0.36 - 0.10 * absf(sin(x * PI / 3.4)) + 0.03 * sin(x * 0.9 + 1.0)
	_tube(st, line.call(-1.42, back, 0.2), 0.024, 0.8, 8.0)
	_tube(st, line.call(-1.40, func(x: float) -> float: return back.call(x) * 0.52 - 0.03 * absf(sin(x * PI / 1.3)), 0.2), 0.015, 0.6, 11.0)
	_tube(st, line.call(1.44, front, 0.2), 0.021, 0.9, 8.0)
	# amarras: descem do corrimao, dao a volta no cabo e sobra uma ponta
	for side in 2:
		var z := -1.42 if side == 0 else 1.44
		var x := -16.5
		while x < 16.5:
			var top: float = (back if side == 0 else front).call(x)
			var p := PackedVector3Array()
			var lean := g.randf_range(-0.05, 0.05)
			for i in 6:
				var u := i / 5.0
				p.append(Vector3(x + lean * sin(u * PI) + lean * u, sag(x) + lerpf(top + 0.02, -0.10, u), lerpf(z, signf(z) * 1.20, u * u)))
			_tube(st, p, 0.0105, 0.5, 14.0, 5)
			for y: float in [top, -0.062]: # no'
				var kp := PackedVector3Array()
				for i in 7:
					var a := i / 6.0 * TAU * 1.5
					kp.append(Vector3(x + (i - 3) * 0.010, sag(x) + y + sin(a) * 0.033, (z if y > 0.0 else signf(z) * 1.17) + cos(a) * 0.033))
				_tube(st, kp, 0.011, 0.5, 14.0, 5)
			if g.randf() < 0.45: # ponta solta que o vento leva
				var e := PackedVector3Array()
				var len := g.randf_range(0.18, 0.60)
				for i in 7:
					e.append(Vector3(x + 0.02 * sin(i * 1.1), sag(x) - 0.06 - len * i / 6.0, signf(z) * 1.21))
				_tube(st, e, 0.008, 1.6, 14.0, 4)
			x += g.randf_range(0.70, 1.15) if side == 0 else g.randf_range(1.1, 1.9)
	# amarracao de cada tabua no cabo
	var x := -16.0
	while x < 16.0:
		for z: float in [-1.16, 1.16]:
			var p := PackedVector3Array()
			for i in 5:
				var a := PI * i / 4.0
				p.append(Vector3(x + 0.02 * cos(a * 2.0), sag(x) - 0.03 + sin(a) * 0.046, z + cos(a) * 0.052))
			_tube(st, p, 0.0085, 0.0, 14.0, 4)
		x += g.randf_range(0.16, 0.30)
	_show(st, rope)


func _show(st: SurfaceTool, m: Material) -> void:
	st.index()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-18, -1.2, -2), Vector3(36, 6, 4))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if m == rope else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Peso que cai na ponte em x: nasce uma onda que corre para os dois lados.
func hit(x: float, k: float) -> void:
	hits.pop_front()
	hits.append(Vector4(x, age, k, 0))


func step(d: float) -> void:
	age += d
	for m: ShaderMaterial in [wood, rope]:
		m.set_shader_parameter("clock", age)
		m.set_shader_parameter("hits", hits)

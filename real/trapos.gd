extends Node3D
## Pano arrancado pelo corte: pedacos que caem, batem no chao e ali ficam, e tiras que continuam penduradas na roupa.
## Cada um e' um paninho de 4 x 5 pontos com peso e mola, calculado em coordenadas do mundo (ver a nota de rig.gd sobre o Adreno).

const RM = preload("res://real/mats.gd")
const Arena = preload("res://real/arena.gd")
const NX := 4
const NY := 5
const MAX := 14
var all := [] ## {p, q, pin, rig, bone, n, rest, mi, mesh, uv, still, hard, t}
var ix := PackedInt32Array()
static var strip: ArrayMesh
var links := [] ## [ponto, ponto, largura, altura]
var la := PackedInt32Array() ## as mesmas ligacoes em listas tipadas (a conta roda a cada quadro); primeiro as do pano, depois as de dobra
var lb := PackedInt32Array()
var ls := PackedFloat32Array()
var soft := 0 ## quantas sao do pano
var pool := {} ## material da roupa -> materiais ja' prontos, feitos no escuro: no golpe nao ha tempo para isso
var gust := 0.6
var rise := 0.0 ## neve fofa por cima do chao
var floor_y := -9.0 ## espelho d'agua: o pano boia


func _init() -> void:
	for j in NY - 1:
		for i in NX - 1:
			var a := j * NX + i
			ix.append_array([a, a + 1, a + NX, a + 1, a + NX + 1, a + NX])
	for j in NY:
		for i in NX:
			var a := j * NX + i
			if i + 1 < NX:
				links.append([a, a + 1, 1.0, 0.0, 1.0])
			if j + 1 < NY:
				links.append([a, a + NX, 0.0, 1.0, 1.0])
			if i + 1 < NX and j + 1 < NY:
				links.append([a, a + NX + 1, 1.0, 1.0, 0.6])
				links.append([a + 1, a + NX, 1.0, 1.0, 0.6])
			if i + 2 < NX:
				links.append([a, a + 2, 2.0, 0.0, 0.0]) # dobra: a forca vem do quanto a peca e' dura
			if j + 2 < NY:
				links.append([a, a + 2 * NX, 0.0, 2.0, 0.0])
	links.sort_custom(func(a: Array, b: Array) -> bool: return a[4] > b[4])
	for l: Array in links:
		la.append(l[0])
		lb.append(l[1])
		ls.append(l[4])
		soft += int(l[4] > 0.0)


## Malha unica para todos: a cada quadro so' mudam os pontos entregues ao material.
func _ready() -> void:
	if strip:
		return
	var P := PackedVector3Array()
	var uv := PackedVector2Array()
	var col := PackedColorArray()
	var nn := PackedVector3Array()
	var tg := PackedFloat32Array()
	for j in NY:
		for i in NX:
			P.append(Vector3(i, j, 0))
			uv.append(Vector2(float(i) / (NX - 1) * 2.0 - 1.0, float(j) / (NY - 1) * 2.0 - 1.0))
			col.append(Color(1, 0.5, 0.5, 1.0 if i in [0, NX - 1] or j in [0, NY - 1] else 0.0))
			nn.append(Vector3.BACK)
			tg.append_array([1, 0, 0, 1])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = P
	a[Mesh.ARRAY_NORMAL] = nn
	a[Mesh.ARRAY_TANGENT] = tg
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_TEX_UV2] = uv
	a[Mesh.ARRAY_COLOR] = col
	a[Mesh.ARRAY_INDEX] = ix
	strip = ArrayMesh.new()
	strip.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)


## O mesmo tecido da roupa, em pedaco solto.
func _mat(m: ShaderMaterial) -> ShaderMaterial:
	if pool.has(m) and not pool[m].is_empty():
		var o: ShaderMaterial = pool[m].pop_back()
		for u: String in ["cuts", "cut_p", "cut_d"]: # o sangue e' o de agora
			o.set_shader_parameter(u, m.get_shader_parameter(u))
		return o
	return _new_mat(m)


## Tira o pedaco do mundo e guarda o material para o proximo corte.
func _free(c: Dictionary) -> void:
	if pool.has(c.of):
		pool[c.of].append(c.mi.material_override)
	c.mi.queue_free()


func _new_mat(m: ShaderMaterial) -> ShaderMaterial:
	var o := RM.make("cloth", {}, ["SHINE", "TRAPO", "RASGO", "PAT"] if "#define SHINE" in m.shader.code else ["TRAPO", "RASGO", "PAT"])
	for u: Dictionary in m.shader.get_shader_uniform_list():
		var v: Variant = m.get_shader_parameter(u.name)
		if v != null and not String(u.name).begins_with("pano") and not String(u.name) in ["slim", "splash", "hem_h", "neck", "tuck", "cut_n", "cut_k"]:
			o.set_shader_parameter(u.name, v)
	o.set_shader_parameter("hem_h", 0.1)
	o.set_shader_parameter("hem", -9.0)
	o.render_priority = -60
	return o


## No escuro, antes da luta: desenha um retalho minusculo de cada tecido, para o aparelho ja' ter tudo pronto na hora do corte.
func warm(list: Array) -> void:
	for m: ShaderMaterial in list:
		var mi := _piece(Vector3(0, 1.0, -0.4), Vector3.RIGHT * 0.004, Vector3.UP * 0.004, {"m": m, "uv": Vector2.ZERO, "p": Vector3(0.6, 1, 0), "r": 0.0, "hard": 0.2})
		mi.t = 1000.0
		mi.still = true
		mi.brief = 1.2
		pool[m] = []
		for i in 8:
			pool[m].append(_new_mat(m))


func clear() -> void:
	for c: Dictionary in all:
		_free(c)
	all.clear()


## at: meio | ax, up: meia largura e meia altura, no mundo | s: tecido {m material, uv, p ponto no molde, r encharcado, hard dureza}
func _piece(at: Vector3, ax: Vector3, up: Vector3, s: Dictionary) -> Dictionary:
	if all.size() >= MAX:
		for i in all.size(): # sai o mais velho que nao esteja pendurado
			if all[i].pin == 0:
				_free(all[i])
				all.remove_at(i)
				break
	var P := PackedVector3Array()
	for j in NY:
		for i in NX:
			var u := float(i) / (NX - 1) * 2.0 - 1.0
			var v := 1.0 - float(j) / (NY - 1) * 2.0
			# contorno torto: cada ponta sai de um jeito
			if i in [0, NX - 1]:
				u *= randf_range(0.55, 1.12)
			if j in [0, NY - 1]:
				v *= randf_range(0.70, 1.15)
			P.append(at + ax * u + up * v)
	var mi := MeshInstance3D.new()
	mi.mesh = strip
	mi.custom_aabb = AABB(Vector3(-12, -1, -6), Vector3(24, 5, 12))
	mi.layers = 3
	var mt := _mat(s.m)
	mt.set_shader_parameter("piece", Vector4(s.uv.x, s.uv.y, ax.length(), up.length()))
	mt.set_shader_parameter("born", s.p)
	mi.material_override = mt
	add_child(mi)
	var rest := PackedFloat32Array()
	for l: Array in links:
		rest.append((P[l[0]] as Vector3).distance_to(P[l[1]]))
	var c := {"of": s.m, "p": P, "q": P.duplicate(), "pin": 0, "mi": mi, "rest": rest, "still": false, "hard": s.hard, "t": 0.0, "low": 0.0, "brief": 0.0, "ph": randf() * 9.0, "fall": randf_range(3.0, 4.6) * (1.0 - 0.6 * s.hard)}
	all.append(c)
	_draw(c)
	return c


## Rasga a roupa. w: o que rig.torn_at() devolve | way: rumo da lamina | n: quantos pedacos caem | size: meia largura | flap: tira pendurada
func tear(w: Dictionary, way: Vector3, n: int, size: float, flap: float) -> void:
	var s := {"m": w.m, "uv": w.uv, "r": w.r, "hard": w.hard}
	for i in n:
		var k := (float(i) + 0.5) / n * 2.0 - 1.0
		var at: Vector3 = w.at + w.d * (w.l * k * 0.8) + w.n * (0.012 + 0.004 * i)
		s.p = w.p + w.across * (w.r + 0.045 + 0.05 * randf()) * (1.0 if randf() < 0.5 else -1.0) + Vector3(0, 0, 0)
		var z := size * (randf_range(1.5, 1.8) if i == 0 and n > 2 else randf_range(0.65, 1.15)) # um pedaco grande puxa o olho
		var a: Vector3 = (w.d as Vector3).rotated(w.n, randf_range(-0.6, 0.6))
		var c := _piece(at, a * z * randf_range(0.8, 1.5), (w.n as Vector3).cross(a) * z, s)
		var v: Vector3 = way * randf_range(0.35, 1.1) + w.n * randf_range(0.5, 1.3) + Vector3(randf_range(-0.2, 0.2), randf_range(0.2, 0.9), randf_range(0.0, 0.35))
		v *= 1.0 - 0.4 * w.hard
		var spin := Vector3(randf_range(-5, 5), randf_range(-5, 5), randf_range(-5, 5))
		for j in c.p.size():
			c.q[j] = c.p[j] - (v + spin.cross(c.p[j] - at)) / 60.0
	if flap > 0.0:
		# a tira pende da beira de baixo do corte, presa por cima
		var down: Vector3 = (Vector3.DOWN - w.n * Vector3.DOWN.dot(w.n)).normalized()
		var ax: Vector3 = (w.n as Vector3).cross(down).normalized()
		s.p = w.p + Vector3(0, -0.03, 0)
		var tall := flap * randf_range(0.85, 1.15)
		var c := _piece(w.at + down * (w.w * 0.7 + tall * 0.5) + w.n * 0.008, ax * size * 0.75, -down * tall * 0.5, s)
		c.pin = NX
		c.rig = w.rig
		c.bone = w.bone
		c.hold = []
		var inv: Transform3D = (w.rig.bone_xf(w.bone) as Transform3D).affine_inverse()
		for j in NX:
			c.hold.append(inv * (c.p[j] as Vector3))
		c.out = inv.basis * (w.n as Vector3)
		c.base = inv * (w.at as Vector3)
		for j in range(NX, c.p.size()):
			c.q[j] = c.p[j] - (way * 0.6 + w.n * 1.4) / 60.0


func step(dt: float) -> void:
	var i := 0
	while i < all.size():
		var c: Dictionary = all[i]
		c.t += dt
		if c.brief > 0.0 and c.t > 1000.0 + c.brief:
			_free(c)
			all.remove_at(i)
			continue
		if not c.still and dt > 0.0:
			_move(c, minf(dt, 1.0 / 30.0))
			_draw(c)
		i += 1


func _move(c: Dictionary, dt: float) -> void:
	c["last"] = lerpf(c.get("last", dt), dt, 0.35) # a camera lenta muda o passo sem dar tranco
	var p: PackedVector3Array = c.p
	var q: PackedVector3Array = c.q
	var n := p.size()
	var pin: int = c.pin
	var drag := exp(-float(c.fall) * dt)
	var t: float = c.t
	var mid := (p[NX * 2 + 1] + p[NX * 2 + 2]) * 0.5
	var flat: Vector3 = (p[NX * 2] - p[NX * 2 + 3]).cross(p[1] - p[n - 2]).normalized()
	# o pano plana: o ar segura a face e ele escorrega de lado
	var air: Vector3 = Vector3(sin(t * 5.1 + c.ph) * 1.5, 0, cos(t * 4.3 + c.ph) * 1.2) * (1.0 - c.hard) + Vector3(1.6, 0, 0.35) * gust * (1.0 - c.hard) * 0.7
	var k := dt / maxf(c.get("was", dt), 0.0001)
	c["was"] = dt
	var g := Vector3(0, -9.8, 0) * dt * dt
	for j in range(pin, n):
		var v := (p[j] - q[j]) * k
		v = v * drag - flat * flat.dot(v) * (1.0 - exp(-4.0 * (1.0 - c.hard) * dt))
		q[j] = p[j]
		p[j] += v + g + air * dt * dt * (1.0 + 0.5 * sin(t * 9.0 + j * 1.3))
	var out := Vector3.ZERO
	var base := Vector3.ZERO
	if pin > 0:
		if not is_instance_valid(c.rig):
			c.still = true
			return
		var xf: Transform3D = c.rig.bone_xf(c.bone)
		for j in pin:
			p[j] = xf * (c.hold[j] as Vector3)
		out = (xf.basis * (c.out as Vector3)).normalized()
		base = xf * (c.base as Vector3)
	var hard: float = 0.10 + 0.85 * c.hard
	var rest: PackedFloat32Array = c.rest
	var many := soft if c.hard < 0.25 else la.size() # pano fino dobra livre
	for it in 3:
		for l in many:
			var a := la[l]
			var b := lb[l]
			var d := p[b] - p[a]
			var len := d.length()
			var s := ls[l] if l < soft else hard * (1.0 if len < rest[l] else 0.4)
			d *= (len - rest[l]) / maxf(len, 0.0001) * s
			if a < pin:
				if b >= pin:
					p[b] -= d
			else:
				p[a] += d * 0.5
				p[b] -= d * 0.5
	var low := true
	for j in range(pin, n):
		if pin > 0: # encosta no corpo, nunca entra
			var h := (p[j] - base).dot(out)
			if h < 0.006:
				p[j] += out * (0.006 - h)
		var y := maxf(Arena.height(p[j].x, p[j].z) + rise, floor_y) + 0.006 + 0.004 * (j % 3)
		if p[j].y < y:
			p[j].y = y
			q[j] = p[j].lerp(Vector3(q[j].x, y, q[j].z), 0.25) # agarra no chao
		elif p[j].y > y + 0.05:
			low = false
	c.p = p
	c.q = q
	if pin == 0 and low:
		c.low += dt
		if c.low > 1.1:
			c.still = true
	elif mid.y < -2.0:
		c.still = true


func _draw(c: Dictionary) -> void:
	var v := PackedVector4Array()
	for p: Vector3 in c.p:
		v.append(Vector4(p.x, p.y, p.z, 1))
	c.mi.material_override.set_shader_parameter("nodes", v)

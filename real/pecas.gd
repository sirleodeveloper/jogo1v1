extends RefCounted
## Pecas montadas na hora: pessoas, cabelo e barba (pessoas.bin, tools/real/exporta.py) e espadas (espadas.bin, tools/real/espadas.py).

const Visual = preload("res://real/visual.gd")
const Quality = preload("res://real/quality.gd")
const R := "res://assets/real/"
const CONE := {"palha": [0.262, 0.118, 1.12, "straw_palha"]} ## raio, altura e curva do chapeu (tools/real/dress.py)
const FIT := {"nasal": [0.97, -0.14], "turbante": [0.99, -0.02], "capuz": [0.99, -0.20]} ## folga e ate' onde aperta
static var _esp := {}
static var _cut := {}


static func _open(e: Array, at: String, how := FileAccess.COMPRESSION_BROTLI) -> Array:
	var f := FileAccess.open(R + at, FileAccess.READ)
	f.seek(int(e[0]))
	var n := int(e[2])
	var tri := int(e[3])
	for l: Array in e[4]:
		tri += int(l[1])
	var b := f.get_buffer(int(e[1])).decompress(n * 104 + tri * 12, how)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	var pts := b.slice(0, n * 12).to_vector3_array()
	var ix := b.slice(n * 104).to_int32_array()
	if e.size() > 5: # cabelo e barba: cada valor e' a diferenca para o anterior (exporta.py, passo)
		var p := Vector3.ZERO
		for k in n:
			p += pts[k]
			pts[k] = p
		var v := 0
		for k in ix.size():
			v += ix[k]
			ix[k] = v
	a[Mesh.ARRAY_VERTEX] = pts
	a[Mesh.ARRAY_NORMAL] = b.slice(n * 12, n * 24).to_vector3_array()
	a[Mesh.ARRAY_TANGENT] = b.slice(n * 24, n * 40).to_float32_array()
	a[Mesh.ARRAY_TEX_UV] = b.slice(n * 40, n * 48).to_vector2_array()
	a[Mesh.ARRAY_TEX_UV2] = b.slice(n * 48, n * 56).to_vector2_array()
	a[Mesh.ARRAY_COLOR] = b.slice(n * 56, n * 72).to_color_array()
	a[Mesh.ARRAY_BONES] = b.slice(n * 72, n * 88).to_int32_array()
	a[Mesh.ARRAY_WEIGHTS] = b.slice(n * 88, n * 104).to_float32_array()
	var i := int(e[3]) * 3
	a[Mesh.ARRAY_INDEX] = ix.slice(0, i)
	var lods := {}
	for l: Array in e[4]:
		lods[float(l[0])] = ix.slice(i, i + int(l[1]) * 3)
		i += int(l[1]) * 3
	return [a, lods]


static func _wear(name: String, a: Array, lods: Dictionary, bones: Array, skel: Skeleton3D, shapes := [], names := []) -> MeshInstance3D:
	var m := ArrayMesh.new()
	m.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	for n: String in names:
		m.add_blend_shape(n)
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, shapes, lods)
	var sk := Skin.new()
	for nm: String in bones:
		var i := skel.find_bone(nm)
		sk.add_bind(i, skel.get_bone_global_rest(i).affine_inverse())
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = m
	mi.skin = sk
	mi.extra_cull_margin = 1.0
	mi.layers = 3
	mi.lod_bias = Quality.now().hair # no Alto a mecha chega inteira a' distancia da luta
	skel.add_child(mi)
	mi.skeleton = NodePath("..")
	return mi


## Rosto, pescoco e maos de uma das pessoas do jogo (tools/real/pessoas.py).
static func pessoa(id: String, skel: Skeleton3D) -> MeshInstance3D:
	var p := Visual.pessoas()
	var o := _open(p.pessoas[id], "pessoas.bin")
	return _wear("pele", o[0], o[1], p.ossos, skel, _faces(p.rosto[id], o[0]), p.formas)


## Expressoes deste rosto (tools/real/rostos.py): so' os pontos que mudam foram guardados.
static func _faces(e: Array, a: Array) -> Array:
	var f := FileAccess.open(R + "rostos.bin", FileAccess.READ)
	f.seek(int(e[0]))
	var all := 0
	for n in e[2]:
		all += int(n)
	var b := f.get_buffer(int(e[1])).decompress(all * 11, FileAccess.COMPRESSION_BROTLI)
	var out := []
	var at := 0
	for n_ in e[2]:
		var n := int(n_)
		var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX].duplicate()
		var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL].duplicate()
		var v := 0
		var q := at + n * 8
		for i in n:
			v += b.decode_u16(at + i * 2)
			var k := at + n * 2 + i * 2
			P[v] += Vector3(b.decode_s16(k), b.decode_s16(k + n * 2), b.decode_s16(k + n * 4)) / 20000.0
			N[v] = (N[v] + Vector3(b.decode_s8(q + i), b.decode_s8(q + n + i), b.decode_s8(q + n * 2 + i)) / 63.0).normalized()
		at += n * 11
		var s := []
		s.resize(Mesh.ARRAY_MAX)
		s[Mesh.ARRAY_VERTEX] = P
		s[Mesh.ARRAY_NORMAL] = N
		s[Mesh.ARRAY_TANGENT] = a[Mesh.ARRAY_TANGENT]
		out.append(s)
	return out


## Cabelo (um cranio por sexo) ou barba (feita para aquele rosto). hat: o cabelo cede debaixo do que esta' na cabeca.
## bones: ossos que esta peca usa, na ordem do arquivo (rig.gd, _strands).
static func hair(e: Array, skel: Skeleton3D, hat: String, parts: Dictionary, hc: Vector3, bones: Array) -> MeshInstance3D:
	var o := _open(e, "pessoas.bin")
	var P: PackedVector3Array = o[0][Mesh.ARRAY_VERTEX]
	if CONE.has(hat):
		var c: Array = CONE[hat]
		var bx: AABB = parts[c[3]].mesh.get_aabb()
		var mid := bx.get_center()
		var y0: float = bx.end.y - c[1]
		for i in P.size():
			var q := Vector2(P[i].x - mid.x, P[i].z - mid.z).length()
			if q < c[0]:
				P[i].y = minf(P[i].y, y0 + c[1] * (1.0 - pow(q / c[0], c[2])) - 0.009)
	elif hat == "faixa":
		_band(P, parts["obi_faixa"].mesh)
	elif FIT.has(hat):
		_fit(P, hc, FIT[hat])
	o[0][Mesh.ARRAY_VERTEX] = P
	return _wear("fio", o[0], o[1], bones, skel)


## Elmo, turbante e capuz fecham a cabeca: o cabelo de cima se acomoda dentro e o que sobra cai por baixo.
static func _fit(P: PackedVector3Array, hc: Vector3, k: Array) -> void:
	var r: Vector3 = Vector3(0.098, 0.140, 0.122) * float(k[0])
	for i in P.size():
		var d := (P[i] - hc) / r
		var l := d.length() if d.y > 0.0 else Vector2(d.x, d.z).length()
		var w := smoothstep(float(k[1]) - 0.035, float(k[1]), P[i].y - hc.y) # abaixo disto o cabelo e' livre
		if l > 1.0 and w > 0.0:
			var to := d / l * (1.0 - 0.02 / l)
			if d.y <= 0.0:
				to.y = d.y
			P[i] = P[i].lerp(hc + to * r, w)


## A faixa aperta o cabelo contra a cabeca.
static func _band(P: PackedVector3Array, m: Mesh) -> void:
	var v: PackedVector3Array = m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var bx := m.get_aabb()
	var mid := Vector3(0, 0, 0)
	var top := PackedVector3Array()
	for p in v:
		if p.y > bx.end.y - 0.055:
			top.append(p)
			mid += p
	mid /= maxi(1, top.size())
	var K := 48
	var r := PackedFloat32Array()
	var y := PackedFloat32Array()
	var q := PackedInt32Array()
	r.resize(K)
	y.resize(K)
	q.resize(K)
	for p in top:
		var s := Vector2(p.x - mid.x, p.z - mid.z)
		var i := int(fposmod(s.angle() / TAU, 1.0) * K) % K
		r[i] = maxf(r[i], minf(s.length(), 0.125))
		y[i] += p.y
		q[i] += 1
	for j in P.size():
		var s := Vector2(P[j].x - mid.x, P[j].z - mid.z)
		var i := int(fposmod(s.angle() / TAU, 1.0) * K) % K
		if q[i] == 0:
			continue
		var w := smoothstep(0.050, 0.020, absf(P[j].y - y[i] / q[i]))
		var lim := r[i] - 0.004
		var l := s.length()
		if w > 0.0 and l > lim and l < lim + 0.06:
			s *= lerpf(1.0, lim / l, w)
			P[j].x = mid.x + s.x
			P[j].z = mid.z + s.y


static func _load() -> void:
	if _esp.is_empty():
		_esp = JSON.parse_string(FileAccess.get_file_as_string(R + "espadas.json"))


static func _arrays(name: String) -> Array:
	_load()
	var e: Dictionary = _esp[name]
	var n := int(e.n)
	var f := FileAccess.open(R + "espadas.bin", FileAccess.READ)
	f.seek(int(e.at))
	var b := f.get_buffer(n * 64 + int(e.f) * 12)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	var pts := b.slice(0, n * 12).to_vector3_array()
	var ix := b.slice(n * 104).to_int32_array()
	if e.size() > 5: # cabelo e barba: cada valor e' a diferenca para o anterior (exporta.py, passo)
		var p := Vector3.ZERO
		for k in n:
			p += pts[k]
			pts[k] = p
		var v := 0
		for k in ix.size():
			v += ix[k]
			ix[k] = v
	a[Mesh.ARRAY_VERTEX] = pts
	a[Mesh.ARRAY_NORMAL] = b.slice(n * 12, n * 24).to_vector3_array()
	a[Mesh.ARRAY_TANGENT] = b.slice(n * 24, n * 40).to_float32_array()
	a[Mesh.ARRAY_TEX_UV] = b.slice(n * 40, n * 48).to_vector2_array()
	a[Mesh.ARRAY_CUSTOM0] = b.slice(n * 48, n * 64).to_float32_array() # largura, meio, parte
	a[Mesh.ARRAY_INDEX] = b.slice(n * 64).to_int32_array()
	return a


## Malha da espada no comprimento pedido. Devolve [malha, ponta em y].
static func sword(v: Dictionary) -> Array:
	var s: Dictionary = Visual.SWORDS[v.model]
	var id := "%s|%d|%s" % [s.id, v.length, v.tsuba]
	if _cut.has(id):
		return _cut[id]
	var a := _arrays(s.mesh)
	var e: Dictionary = _esp[s.mesh]
	var want: float = Visual.Arsenal.BLADES[s.blade].len * Visual.Arsenal.LENGTHS[v.length].k
	if s.mesh == "katana":
		want *= 0.696 / 0.73 # o numero do arsenal conta a guarda
	var k := want / float(e.tip)
	var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var X: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM0]
	var C := PackedColorArray()
	C.resize(P.size())
	for i in P.size():
		var part := X[i * 4 + 2]
		C[i] = Color(X[i * 4] * 0.5 + 0.5, part * 0.5, 0.5)
		if s.mesh == "estoque" and part < 1.5: # o cabo veio com 45 mm: afina para caber na mao (o mesmo em tools/real/maos.py)
			var fino := 1.0 - 0.26 * smoothstep(-0.307, -0.277, P[i].y) * smoothstep(-0.022, -0.042, P[i].y)
			P[i].x *= fino
			P[i].z *= fino
		if part > 1.5:
			P[i].y = 0.02 + (P[i].y - 0.02) * (want - 0.02) / (float(e.tip) - 0.02)
			if s.has("straight"):
				P[i].x -= X[i * 4 + 1]
			elif k > 1.15: # lamina comprida: a curva cresce junto e a largura um pouco
				P[i].x = X[i * 4 + 1] * k + (P[i].x - X[i * 4 + 1]) * 1.12
		elif v.tsuba != "" and e.guard and P[i].y > float(e.guard[0]) and P[i].y < float(e.guard[1]):
			var r := Vector2(P[i].x, P[i].z).length()
			if r > 0.012:
				P[i].x *= 0.012 / r
				P[i].z *= 0.012 / r
	a[Mesh.ARRAY_VERTEX] = P
	a[Mesh.ARRAY_CUSTOM0] = null
	a[Mesh.ARRAY_COLOR] = C
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	_cut[id] = [m, want]
	return _cut[id]


static func tsuba(id: String) -> ArrayMesh:
	if not _cut.has(id):
		var a := _arrays(id)
		a[Mesh.ARRAY_CUSTOM0] = null
		var c := PackedColorArray()
		c.resize(a[Mesh.ARRAY_VERTEX].size())
		c.fill(Color(1, 0.62, 0.5))
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_TEX_UV2] = a[Mesh.ARRAY_TEX_UV]
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		_cut[id] = m
	return _cut[id]

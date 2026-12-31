extends RefCounted
## Pecas montadas na hora: cabelo e barba (pelo_*.bin, tools/real/pelo.py) e espadas (espadas.bin, tools/real/espadas.py).

const Visual = preload("res://real/visual.gd")
const R := "res://assets/real/"
const CONE := {"palha": [0.262, 0.118, 1.12, "straw_palha"], "jingasa": [0.190, 0.105, 1.55, "lacquer_jingasa"]} ## raio, altura e curva do chapeu (tools/real/dress.py)
static var _tex := {}
static var _esp := {}
static var _cut := {}


static func _item(id: String) -> Dictionary:
	for l: String in ["cabelo", "barba"]:
		for h: Dictionary in Visual.pelo()[l]:
			if h.id == id:
				return h
	return {}


static func hair_tex(id: String) -> Texture2D:
	if not _tex.has(id):
		var t: Array = _item(id).tex
		var f := FileAccess.open(R + "pelo_tex.bin", FileAccess.READ)
		f.seek(int(t[0]))
		var im := Image.new()
		im.load_webp_from_buffer(f.get_buffer(int(t[1])))
		im.generate_mipmaps()
		_tex[id] = ImageTexture.create_from_image(im)
	return _tex[id]


## hat = "palha"/"jingasa"/"faixa": o cabelo cede debaixo dela. parts: nome -> MeshInstance3D do corpo.
static func hair(who: String, id: String, skel: Skeleton3D, hat: String, parts: Dictionary) -> MeshInstance3D:
	var body := who.replace("samurai_f", "ronin_f")
	var e: Array = Visual.pelo().corpo[body].get(id, [])
	if e.is_empty():
		return null
	var f := FileAccess.open(R + "pelo_%s.bin" % body, FileAccess.READ)
	f.seek(int(e[0]))
	var n := int(e[2])
	var tri := int(e[3])
	var b := f.get_buffer(int(e[1])).decompress(n * 52 + tri * 12, FileAccess.COMPRESSION_DEFLATE)
	var fl := b.slice(0, n * 52).to_float32_array()
	var P := b.slice(0, n * 12).to_vector3_array()
	var N := b.slice(n * 12, n * 24).to_vector3_array()
	var U := b.slice(n * 24, n * 32).to_vector2_array()
	var W := fl.slice(n * 9, n * 13)
	var C := PackedColorArray()
	C.resize(n)
	for i in n:
		C[i] = Color(fl[n * 8 + i], 1.0 - W[i * 4], 0.5)
	if CONE.has(hat):
		var c: Array = CONE[hat]
		var bx: AABB = parts[c[3]].mesh.get_aabb()
		var mid := bx.get_center()
		var y0: float = bx.end.y - c[1]
		for i in n:
			var q := Vector2(P[i].x - mid.x, P[i].z - mid.z).length()
			if q < c[0]:
				P[i].y = minf(P[i].y, y0 + c[1] * (1.0 - pow(q / c[0], c[2])) - 0.009)
	elif hat == "faixa":
		_band(P, parts["obi_faixa"].mesh)
	var bo := PackedInt32Array()
	bo.resize(n * 4)
	for i in n:
		for k in 4:
			bo[i * 4 + k] = k
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = P
	a[Mesh.ARRAY_NORMAL] = N
	a[Mesh.ARRAY_TEX_UV] = U
	a[Mesh.ARRAY_COLOR] = C
	a[Mesh.ARRAY_BONES] = bo
	a[Mesh.ARRAY_WEIGHTS] = W
	a[Mesh.ARRAY_INDEX] = b.slice(n * 52).to_int32_array()
	var st := SurfaceTool.new()
	st.create_from_arrays(a)
	st.generate_tangents()
	var m := st.commit()
	var sk := Skin.new()
	for nm: String in ["Head", "Neck", "Chest", "Spine"]:
		var i := skel.find_bone(nm)
		sk.add_bind(i, skel.get_bone_global_rest(i).affine_inverse())
	var mi := MeshInstance3D.new()
	mi.name = "fio_" + id
	mi.mesh = m
	mi.skin = sk
	skel.add_child(mi)
	mi.skeleton = NodePath("..")
	return mi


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
	a[Mesh.ARRAY_VERTEX] = b.slice(0, n * 12).to_vector3_array()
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

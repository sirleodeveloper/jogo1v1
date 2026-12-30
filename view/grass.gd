extends Node3D
## Campo de capim vivo. Moitas repetidas num desenho só por faixa de distância; a curva de cada folha é feita no vídeo.

const Mats = preload("res://view/mats.gd")
## faixa: [z perto, z longe, moitas por m², folhas, pedaços por folha, largura]
const BANDS := [[2.7, -3.0, 15.0, 15, 4, 0.0085], [-3.0, -9.0, 10.5, 13, 3, 0.0125], [-9.0, -21.0, 5.6, 11, 2, 0.022]]
static var density := 1.0 ## o aparelho que não acompanha desenha menos moitas
static var _mesh := {}

var mats: Array = []
var fields: Array = [] ## [MultiMesh, total]
var spec := {}
var who := [Vector4(0, 0, 0.6, 0.0), Vector4(0, 0, 0.6, 0.0)]


## s: h altura, low/mid/tip/bloom cores, kinds [[tipo, parte, altura]], z0 fundo, dens, lane altura no chão de luta, relief Callable(x, z)
func build(s: Dictionary, sun: Color, wind: Vector2) -> void:
	spec = s
	add_to_group("grass")
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var relief: Callable = s.relief
	for k in s.kinds:
		var mat := Mats.make("grass", {"low_c": Color(s.low), "mid_c": Color(s.mid), "tip_c": Color(s.tip), "bloom_c": Color(s.get("bloom", s.tip)), "haze_c": Color(s.haze),
			"haze_z": s.get("haze_z", Vector2(9, 30)), "haze_max": s.get("haze_max", 0.7), "gale": wind, "force": s.get("force", 1.0), "lean": s.get("lean", 0.35), "sheen": s.get("sheen", 0.4), "sun": s.get("sun", Vector3(0, 0.4, 0))})
		mat.set_shader_parameter("key_col", Vector3(sun.r, sun.g, sun.b))
		mat.set_shader_parameter("who", who)
		mats.append(mat)
		for i in BANDS.size():
			var b: Array = BANDS[i]
			var far: float = maxf(b[1], s.z0)
			if far >= b[0]:
				continue
			var spots: Array[Transform3D] = []
			var mid: float = 8.6 - (b[0] + far) * 0.5
			var n := int((b[0] - far) * 2.0 * (mid * 0.66 + 4.2) * b[2] * k[1] * s.get("dens", 1.0))
			for j in n:
				var z := rng.randf_range(far, b[0])
				var x := rng.randf_range(-1, 1) * ((8.6 - z) * 0.66 + 4.2)
				var t := tall(z, x)
				if k[0] != "grass" and (rng.randf() > (0.25 + 0.75 * smoothstep(-0.4, 0.5, sin(x * 0.7 + z * 0.9) + 0.5 * sin(x * 1.9 - z * 0.6))) * clampf(t * 1.5, 0.06, 1.0)):
					continue
				var h: float = t * k[2] * rng.randf_range(0.75, 1.2)
				if k[0] != "grass" and t < 0.5: # flor baixa no chão de luta não chega ao joelho
					h = minf(h, 0.34)
				var w := rng.randf_range(0.85, 1.2) * (1.0 if k[0] == "grass" else 1.0)
				var bs := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(w, h, w))
				spots.append(Transform3D(bs, Vector3(x, relief.call(x, z) - 0.01, z)))
			if spots.is_empty():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = _tuft(k[0], i)
			mm.instance_count = spots.size()
			for j in spots.size():
				mm.set_instance_transform(j, spots[j])
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.custom_aabb = AABB(Vector3(-40, -3, -30), Vector3(80, 9, 36))
			add_child(mi)
			fields.append([mm, spots.size()])
	if s.get("ground", true):
		_ground(relief, s)
	thin()


## Altura do capim: baixo onde se luta, alto atrás e médio na frente.
func tall(z: float, x: float) -> float:
	var lane: float = spec.get("lane", 0.28)
	var v := lerpf(lane, 1.0, smoothstep(-1.15, -2.9, z)) if z < 0.0 else lerpf(lane, spec.get("front", 0.52), smoothstep(0.85, 2.3, z))
	return v * (1.0 + 0.16 * sin(x * 0.9 + z * 1.7) + 0.10 * sin(x * 2.3 - z))


func thin() -> void:
	for f in fields:
		f[0].visible_instance_count = int(f[1] * density)


func part(i: int, p: Vector3, r: float, low := 0.32) -> void:
	who[i] = Vector4(p.x, p.z, r, low)
	for m in mats:
		m.set_shader_parameter("who", who)


func _ground(relief: Callable, s: Dictionary) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 48
	var nz := 26
	for j in nz + 1:
		var z: float = lerpf(3.0, s.z0 - 1.5, pow(j / float(nz), 1.3))
		for i in nx + 1:
			var x: float = lerpf(-1, 1, i / float(nx)) * ((8.6 - z) * 0.8 + 6.0)
			st.add_vertex(Vector3(x, relief.call(x, z) - 0.02, z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for k in [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]:
				st.add_index(k)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = Mats.make("ground", {"low_c": Color(s.low), "haze_c": Color(s.haze), "haze_z": s.get("haze_z", Vector2(9, 30)), "haze_max": s.get("haze_max", 0.7)})
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Uma moita. Os pontos guardam só de que folha são; a posição sai no vídeo.
static func _tuft(kind: String, band: int) -> ArrayMesh:
	var key := kind + str(band)
	if _mesh.has(key):
		return _mesh[key]
	var r := RandomNumberGenerator.new()
	r.seed = 5 + band
	var b: Array = BANDS[band]
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var cu := PackedFloat32Array()
	var ix := PackedInt32Array()
	var put := func(root: Vector2, t: float, rnd: float, bloom: float, h: float, off: Vector3) -> void:
		v.append(Vector3(root.x, t, root.y))
		c.append(Color(t, rnd, bloom, h))
		uv.append(root)
		cu.append_array([off.x, off.y, off.z, r.randf()])
	var blade := func(root: Vector2, h: float, w: float, seg: int, rnd: float, thin_top := true) -> void:
		var at := v.size()
		for i in seg + 1:
			var t := i / float(seg)
			var ww: float = w * (1.0 - pow(t, 1.7)) if thin_top else w
			if i == seg and thin_top:
				put.call(root, t, rnd, 0.0, h, Vector3.ZERO)
			else:
				put.call(root, t, rnd, 0.0, h, Vector3(-ww, 0, 0))
				put.call(root, t, rnd, 0.0, h, Vector3(ww, 0, 0))
		for i in seg:
			var a := at + i * 2
			if i == seg - 1 and thin_top:
				ix.append_array([a, a + 1, a + 2])
			else:
				ix.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])
	if kind == "grass":
		for i in b[3]:
			var a := r.randf() * TAU
			var d := sqrt(r.randf()) * (0.17 + 0.07 * band)
			blade.call(Vector2(cos(a), sin(a)) * d, r.randf_range(0.45, 1.0), b[5] * r.randf_range(0.65, 1.25), b[4], r.randf())
	else:
		var heads: int = {"lily": [2, 2, 3][band], "plume": [3, 3, 3][band]}[kind]
		for i in heads:
			var a := r.randf() * TAU
			var root := Vector2(cos(a), sin(a)) * r.randf_range(0.03, 0.20)
			var h := r.randf_range(0.72, 1.0)
			var rnd := r.randf()
			blade.call(root, h, 0.0035 + 0.002 * band, [4, 3, 2][band], rnd, false)
			if kind == "lily": # pétalas viradas para trás e fios compridos
				var np: int = [11, 8, 6][band]
				for k in np:
					var pa := TAU * k / np + r.randf_range(-0.2, 0.2)
					var fine := k % 2 == 1 and band < 2
					var o := Vector3(cos(pa), 0, sin(pa))
					var side := Vector3(-o.z, 0, o.x) * (0.0014 if fine else 0.0105 + 0.0045 * band)
					var pts := [Vector3(0, 0, 0), o * 0.052 + Vector3(0, 0.044, 0), o * (0.125 if fine else 0.098) + Vector3(0, 0.095 if fine else 0.020, 0)]
					var at := v.size()
					for q in 3:
						var kk: float = [0.5, 1.0, 0.15][q]
						put.call(root, 1.0, rnd, 1.0, h, pts[q] - side * kk)
						put.call(root, 1.0, rnd, 1.0, h, pts[q] + side * kk)
					for q in 2:
						var e := at + q * 2
						ix.append_array([e, e + 1, e + 2, e + 1, e + 3, e + 2])
			else: # pluma: fios macios que abrem do lado do vento
				var np: int = [30, 16, 9][band]
				for k in np:
					var t := lerpf(0.66, 1.0, k / float(np))
					var pa := r.randf() * TAU
					var l: float = 0.085 * sin(PI * lerpf(0.18, 0.95, k / float(np))) + 0.02
					var o := Vector3(cos(pa) * 0.34 + 0.16, 1.0, sin(pa) * 0.3).normalized() * l
					var side := Vector3(o.y, -o.x, 0).normalized() * (0.0030 + 0.0032 * band)
					var at := v.size()
					put.call(root, t, rnd, 1.0, h, -side)
					put.call(root, t, rnd, 1.0, h, side)
					put.call(root, t, rnd, 1.0, h, o)
					ix.append_array([at, at + 1, at + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_CUSTOM0] = cu
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	_mesh[key] = m
	return m

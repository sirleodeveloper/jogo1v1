extends RefCounted
## Monta a espada a partir das peças escolhidas. Origem = centro da pegada, lâmina em +Y, fio em +X.

const Arsenal = preload("res://sim/arsenal.gd")
const Mats = preload("res://view/mats.gd")
const Engrave = preload("res://view/engrave.gd")


static func build(sw: Dictionary) -> Node3D:
	var root := Node3D.new()
	var b: Dictionary = Arsenal.BLADES[sw.blade]
	var l: float = b.len * Arsenal.LENGTHS[sw.length].k
	var fat: float = lerpf(0.80, 1.32, sw.weight / 4.0)
	var hilt: Dictionary = Arsenal.HILTS[sw.hilt].duplicate()
	if b.class != "duas" and hilt.id != "long": # arma de uma mão tem cabo de uma mão
		hilt.len = 0.118 if hilt.id == "short" else 0.138
	var g: Dictionary = Arsenal.GUARDS[sw.guard]
	var gy := 0.062
	var metal := Color(Arsenal.METALS[sw.metal])
	var fit := Mats.flat(Color(Arsenal.FITTINGS[sw.fitting]), {"spec_amount": 0.5, "brush_scale": 9.0})
	var wc := Color(Arsenal.WRAPS[sw.wrap])
	var weave: int = sw.get("weave", 0)
	var wrap := Mats.flat(wc, {"pattern": [2.0, 5.0, 2.0][weave], "color_c": wc.darkened(0.45) if weave < 2 else Color("8b8f94"), "brush_scale": 9.0, "spec_amount": [0.0, 0.08, 0.35][weave]})
	var steel := Mats.make("blade", {"color_a": metal, "ink": Color(Arsenal.INKS[sw.get("ink", 0)]), "carve": Engrave.texture(sw), "carved": 1.0 if Engrave.any(sw) else 0.0})
	_mi(root, _blade(b, l, fat), steel, Vector3(0, gy, 0))
	root.set_meta("steel", steel)
	# cabo
	var c := CylinderMesh.new()
	c.top_radius = 0.0145
	c.bottom_radius = 0.0155
	c.height = hilt.len
	c.radial_segments = 10
	_mi(root, c, wrap, Vector3(0, gy - hilt.len * 0.5, 0))
	# guarda
	match g.id:
		"disc":
			var d := CylinderMesh.new()
			d.top_radius = 0.043
			d.bottom_radius = 0.043
			d.height = 0.008
			d.radial_segments = 20
			_mi(root, d, fit, Vector3(0, gy, 0))
		"cross":
			var d := BoxMesh.new()
			d.size = Vector3(0.20, 0.016, 0.022)
			_mi(root, d, fit, Vector3(0, gy, 0))
			for s in [-1, 1]:
				_ball(root, fit, 0.014, Vector3(0.10 * s, gy, 0))
		"basket":
			var d := CylinderMesh.new()
			d.top_radius = 0.052
			d.bottom_radius = 0.030
			d.height = 0.020
			d.radial_segments = 16
			_mi(root, d, fit, Vector3(0, gy, 0))
			for a in [-0.6, 0.0, 0.6]:
				_mi(root, _bow(0.050, gy, 0.115, a), fit, Vector3.ZERO)
		"crescent":
			_mi(root, _crescent(gy), fit, Vector3.ZERO)
		"bar":
			var d := CapsuleMesh.new()
			d.radius = 0.013
			d.height = 0.115
			d.radial_segments = 10
			d.rings = 3
			_mi(root, d, fit, Vector3(0, gy, 0), Vector3(0, 0, PI / 2), Vector3(1, 1, 1.25))
		"wings":
			for s in [-1.0, 1.0]:
				_mi(root, _tube([Vector3(0, gy - 0.002, 0), Vector3(0.05 * s, gy + 0.012, 0), Vector3(0.115 * s, gy + 0.048, 0)], 0.0085), fit, Vector3.ZERO)
				for k in 4: # quatro folhas na ponta
					_ball(root, fit, 0.0095, Vector3(0.122 * s + cos(k * PI / 2) * 0.010, gy + 0.053 + sin(k * PI / 2) * 0.010, 0))
		"rings":
			_mi(root, _tube([Vector3(-0.115, gy + 0.006, 0), Vector3(-0.05, gy, 0), Vector3(0.05, gy, 0), Vector3(0.115, gy + 0.006, 0)], 0.0075), fit, Vector3.ZERO)
			for s in [-1.0, 1.0]:
				var pts := []
				for i in 11:
					var a := PI * i / 10.0
					pts.append(Vector3(cos(a) * 0.040, gy + 0.004, s * sin(a) * 0.045))
				_mi(root, _tube(pts, 0.0050), fit, Vector3.ZERO)
	# pomo
	var py: float = gy - hilt.len
	match Arsenal.POMMELS[sw.pommel].id:
		"none":
			_ball(root, fit, 0.016, Vector3(0, py, 0))
		"round":
			_ball(root, fit, 0.024, Vector3(0, py - 0.012, 0))
		"heavy":
			var d := CylinderMesh.new()
			d.top_radius = 0.030
			d.bottom_radius = 0.024
			d.height = 0.034
			d.radial_segments = 8
			_mi(root, d, fit, Vector3(0, py - 0.014, 0))
		"wheel":
			var d := CylinderMesh.new()
			d.top_radius = 0.027
			d.bottom_radius = 0.027
			d.height = 0.020
			d.radial_segments = 20
			_mi(root, d, fit, Vector3(0, py - 0.018, 0), Vector3(PI / 2, 0, 0))
			for s in [-1.0, 1.0]:
				var e := CylinderMesh.new()
				e.top_radius = 0.013
				e.bottom_radius = 0.018
				e.height = 0.007
				e.radial_segments = 16
				_mi(root, e, fit, Vector3(0, py - 0.018, 0.0125 * s), Vector3(PI / 2 * s, 0, 0))
		"lobed":
			for k in 3:
				_ball(root, fit, [0.017, 0.021, 0.017][k], Vector3((k - 1) * 0.022, py - 0.014 - (0.004 if k == 1 else 0.0), 0))
			_mi(root, _box(Vector3(0.062, 0.010, 0.024)), fit, Vector3(0, py - 0.003, 0))
		"fish":
			var d := PrismMesh.new()
			d.size = Vector3(0.062, 0.050, 0.018)
			_mi(root, d, fit, Vector3(0, py - 0.016, 0))
			_ball(root, fit, 0.012, Vector3(0, py + 0.004, 0))
	if b.get("lugs", false):
		# ganchos acima da pegada longa, para prender a lâmina rival
		for s in [-1.0, 1.0]:
			_mi(root, _tube([Vector3(0.012 * s, gy + 0.150, 0), Vector3(0.045 * s, gy + 0.172, 0)], 0.0065), steel, Vector3.ZERO)
	root.set_meta("tip", gy + l)
	root.set_meta("base", gy + 0.05)
	root.set_meta("off_hand", -clampf(hilt.len - 0.098, 0.092, 0.125))
	_merge(root)
	return root


static func _mi(p: Node3D, m: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO, sc := Vector3.ONE) -> void:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.position = pos
	n.rotation = rot
	n.scale = sc
	p.add_child(n)


static func _box(s: Vector3) -> Mesh:
	var b := BoxMesh.new()
	b.size = s
	return b


## Bainha para a cintura. Origem na boca, desce em -Y. Espada grande demais não vai na cintura: devolve null.
static func scabbard(sw: Dictionary) -> Node3D:
	var b: Dictionary = Arsenal.BLADES[sw.blade]
	var l: float = b.len * Arsenal.LENGTHS[sw.length].k + 0.03
	if l > 1.0:
		return null
	var root := Node3D.new()
	root.set_meta("len", l)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := []
	for i in 9:
		var t := i / 8.0
		var w: float = (b.width * 0.5 + 0.007) * (1.0 - 0.30 * t) * (0.55 if i == 8 else 1.0)
		var ring := []
		for k in 8:
			var a := TAU * k / 8.0
			ring.append([Vector3(cos(a) * w - b.curve * l * t * t * 1.3, -l * t, sin(a) * 0.011), Vector3(cos(a) * 0.5, 0, sin(a)).normalized()])
		rings.append(ring)
	for i in 8:
		for k in 8:
			var q := [rings[i][k], rings[i + 1][k], rings[i + 1][(k + 1) % 8], rings[i][(k + 1) % 8]]
			for j in [0, 2, 1, 0, 3, 2]:
				st.set_normal(q[j][1])
				st.add_vertex(q[j][0])
	var wrap := Color(Arsenal.SCABBARDS[sw.get("scab", 0)])
	_mi(root, st.commit(), Mats.flat(wrap, {"pattern": 5.0, "brush_scale": 7.0}), Vector3.ZERO)
	var fit := Mats.flat(Color(Arsenal.FITTINGS[sw.fitting]), {"spec_amount": 0.4, "brush_scale": 9.0})
	_mi(root, _box(Vector3(b.width + 0.022, 0.030, 0.028)), fit, Vector3(0, -0.012, 0))
	_mi(root, _box(Vector3(b.width + 0.010, 0.050, 0.024)), fit, Vector3(-b.curve * l * 1.2, -l + 0.03, 0))
	_merge(root)
	return root


static func _ball(p: Node3D, mat: Material, r: float, pos: Vector3) -> void:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 12
	s.rings = 6
	_mi(p, s, mat, pos)


static func _blade(b: Dictionary, l: float, fat: float) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 22
	var w: float = b.width * lerpf(1.0, fat, 0.7) * 0.5
	var th: float = 0.0045 * fat * b.get("thick", 1.0)
	var single: bool = b.curve > 0.0
	var rows := []
	for i in n + 1:
		var t := float(i) / n
		var w_e := w
		var w_b := w
		match b.tip:
			"taper":
				w_e = w * (1.0 - 0.45 * t) * (1.0 - smoothstep(0.90, 1.0, t))
				w_b = w_e
			"needle":
				w_e = w * (1.0 - 0.72 * t) * (1.0 - smoothstep(0.96, 1.0, t))
				w_b = w_e
			"round":
				w_e = w * (1.0 - 0.22 * t) * sqrt(maxf(0.0, 1.0 - pow(smoothstep(0.90, 1.0, t), 2.0)))
				w_b = w_e
			"leaf":
				w_e = w * (0.86 + 0.22 * sin(PI * clampf(t * 1.15 - 0.2, 0.0, 1.0))) * (1.0 - smoothstep(0.78, 1.0, t))
				w_b = w_e
			"slant":
				w_e = w * (1.0 - 0.15 * t) * (1.0 - 2.0 * smoothstep(0.90, 1.0, t))
			"clip":
				w_e = w * (1.0 + 0.45 * t) * (1.0 - smoothstep(0.93, 1.0, t) * 0.7)
				w_b = w * (1.0 - 1.3 * smoothstep(0.76, 1.0, t))
		var cx: float = -b.curve * l * t * t * 1.3
		rows.append([cx + w_e, cx - w_b, l * t, th * (1.0 - 0.45 * t)])
	for i in n:
		var a: Array = rows[i]
		var c: Array = rows[i + 1]
		for s in [1.0, -1.0]:
			# lado plano + fio: 3 pontos por linha (fio, crista, costas)
			var ra: float = lerpf(a[1], a[0], 0.30 if single else 0.5)
			var rc: float = lerpf(c[1], c[0], 0.30 if single else 0.5)
			var bk: float = 0.7 if single else 0.0
			var pa := [Vector3(a[0], a[2], 0), Vector3(ra, a[2], a[3] * s), Vector3(a[1], a[2], a[3] * s * bk)]
			var pc := [Vector3(c[0], c[2], 0), Vector3(rc, c[2], c[3] * s), Vector3(c[1], c[2], c[3] * s * bk)]
			for k in 2:
				var nrm := Vector3(0.45 if k == 0 else (-0.45 if not single else -0.05), 0, s).normalized()
				var q := [pa[k], pc[k], pc[k + 1], pa[k + 1]]
				var uv := [0.0, 0.0, 1.0, 1.0]
				for j in ([0, 1, 2, 0, 2, 3] if s > 0 else [0, 2, 1, 0, 3, 2]):
					st.set_normal(nrm)
					var mid: float = (uv[j] if k == 0 else 1.0 - uv[j]) * (1.0 if q[j].y < l * b.groove else 0.0)
					st.set_color(Color(1.0 - uv[j] if k == 0 else (uv[j] if not single else 0.0), float(k), mid))
					st.set_uv(Vector2(uv[j], q[j].y))
					# por onde passa a gravura: x ao longo da lâmina, y das costas ao fio
					st.set_uv2(Vector2(q[j].y / l, (k + uv[j]) * 0.5))
					st.add_vertex(q[j])
	return st.commit()


static func _tube(pts: Array, r: float) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := []
	for i in pts.size():
		var t: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var u := t.cross(Vector3(0.3, 0.2, 1)).normalized()
		var v := t.cross(u)
		var ring := []
		for k in 6:
			var d := u * cos(TAU * k / 6.0) + v * sin(TAU * k / 6.0)
			ring.append([pts[i] + d * r, d])
		rings.append(ring)
	for i in pts.size() - 1:
		for k in 6:
			var q := [rings[i][k], rings[i + 1][k], rings[i + 1][(k + 1) % 6], rings[i][(k + 1) % 6]]
			for j in [0, 1, 2, 0, 2, 3]:
				st.set_normal(q[j][1])
				st.add_vertex(q[j][0])
	return st.commit()


static func _bow(r: float, gy: float, h: float, a: float) -> Mesh:
	var pts := []
	for i in 9:
		var t := i / 8.0
		var o := r * (sin(PI * (0.25 + 0.75 * t)) * 1.15)
		pts.append(Vector3(cos(a) * o, gy - h * t, sin(a) * o))
	return _tube(pts, 0.0035)


static func _crescent(gy: float) -> Mesh:
	var pts := []
	for i in 13:
		var t := i / 12.0 * 2.0 - 1.0
		pts.append(Vector3(t * 0.085, gy + 0.045 * t * t, 0))
	return _tube(pts, 0.008)


## Uma malha só por material: a espada inteira sai em três desenhos.
static func _merge(root: Node3D) -> void:
	var by := {}
	for n in root.get_children():
		if not by.has(n.material_override):
			by[n.material_override] = []
		by[n.material_override].append(n)
	for m in by:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for n in by[m]:
			for i in n.mesh.get_surface_count():
				var one := SurfaceTool.new()
				one.create_from(n.mesh, i)
				one.deindex()
				st.append_from(one.commit(), 0, n.transform)
			root.remove_child(n)
			n.free()
		_mi(root, st.commit(), m, Vector3.ZERO)
		root.get_child(-1).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

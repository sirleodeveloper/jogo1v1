extends RefCounted
## Monta a espada a partir das peças escolhidas. Origem = centro da pegada, lâmina em +Y, fio em +X.

const Arsenal = preload("res://sim/arsenal.gd")
const Mats = preload("res://view/mats.gd")


static func build(sw: Dictionary) -> Node3D:
	var root := Node3D.new()
	var b: Dictionary = Arsenal.BLADES[sw.blade]
	var l: float = b.len * Arsenal.LENGTHS[sw.length].k
	var fat: float = lerpf(0.80, 1.32, sw.weight / 4.0)
	var hilt: Dictionary = Arsenal.HILTS[sw.hilt]
	var g: Dictionary = Arsenal.GUARDS[sw.guard]
	var gy := 0.052
	var metal := Color(Arsenal.METALS[sw.metal])
	var fit := Mats.flat(Color(Arsenal.FITTINGS[sw.fitting]), {"spec_amount": 0.5, "brush_scale": 9.0})
	var wrap := Mats.flat(Color(Arsenal.WRAPS[sw.wrap]), {"pattern": 2.0, "color_c": Color(Arsenal.WRAPS[sw.wrap]).darkened(0.45), "brush_scale": 9.0})
	_mi(root, _blade(b, l, fat), Mats.make("blade", {"color_a": metal}), Vector3(0, gy, 0))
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
	root.set_meta("tip", gy + l)
	root.set_meta("base", gy + 0.05)
	root.set_meta("off_hand", -minf(hilt.len - 0.055, 0.115))
	return root


static func _mi(p: Node3D, m: Mesh, mat: Material, pos: Vector3) -> void:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.position = pos
	p.add_child(n)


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
	var th := 0.0045 * fat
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
					st.set_color(Color(1.0 - uv[j] if k == 0 else 0.0, float(k), 0))
					st.set_uv(Vector2(uv[j], q[j].y))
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

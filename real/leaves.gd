extends MultiMeshInstance3D
## Folhas caidas na clareira: descansam no chao e voam quando um pe' chega, um corpo cai ou a lamina passa rente.
var at := PackedVector3Array()
var vel := PackedVector3Array()
var rot := PackedVector3Array()
var spin := PackedVector3Array()
var big := PackedFloat32Array()
var live := {}
var slim := 0.8 ## largura em relacao ao comprimento
var next := 0


func fill(n: int, mat: Material, a := 0.045, b := 0.085, hid := false) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 21
	var q := QuadMesh.new()
	q.orientation = PlaneMesh.FACE_Y
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = q
	multimesh.instance_count = n
	material_override = mat
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-8, -0.2, -3), Vector3(16, 3, 7))
	for i in n:
		at.append(Vector3(r.randf_range(-5.6, 5.6), -9.0 if hid else 0.006, r.randf_range(-1.5, 2.2)))
		vel.append(Vector3.ZERO)
		rot.append(Vector3(r.randf_range(-0.25, 0.25), r.randf() * TAU, r.randf_range(-0.25, 0.25)))
		spin.append(Vector3.ZERO)
		big.append(r.randf_range(a, b))
		multimesh.set_instance_custom_data(i, Color(r.randf(), r.randf(), 0, 0))
		_put(i)


func _put(i: int) -> void:
	multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(rot[i]).scaled_local(Vector3(big[i], big[i], big[i] * slim)), at[i]))


## Solta um pedaco que estava guardado (capim cortado).
func toss(p: Vector3, v: Vector3) -> void:
	if at.is_empty():
		return
	var i := next
	next = (next + 1) % at.size()
	at[i] = p
	vel[i] = v
	rot[i] = Vector3(randf_range(-1, 1), randf() * TAU, randf_range(-1, 1))
	spin[i] = Vector3(randf_range(-12, 12), randf_range(-8, 8), randf_range(-12, 12))
	live[i] = true
	_put(i)


func kick(p: Vector3, reach: float, push: Vector3, up: float) -> void:
	for i in at.size():
		var d := at[i] - p
		d.y = 0.0
		var l := d.length()
		if l > reach or at[i].y > 0.5 or at[i].y < -1.0:
			continue
		var f := 1.0 - l / reach
		vel[i] += d.normalized() * f * 0.8 + push * f + Vector3(randf_range(-0.2, 0.2), up * f * randf_range(0.6, 1.3), randf_range(-0.2, 0.2))
		spin[i] = Vector3(randf_range(-9, 9), randf_range(-5, 5), randf_range(-9, 9)) * f
		live[i] = true


func step(dt: float) -> void:
	for i: int in live.keys():
		vel[i].y -= 2.6 * dt
		vel[i] *= exp(-1.6 * dt)
		vel[i].x += 0.35 * dt
		at[i] += vel[i] * dt
		rot[i] += spin[i] * dt
		if at[i].y <= 0.006:
			at[i].y = 0.006
			vel[i] *= Vector3(0.5, 0, 0.5)
			rot[i].x *= 0.6
			rot[i].z *= 0.6
			spin[i] *= 0.5
			if vel[i].length() < 0.05:
				live.erase(i)
		_put(i)

extends MeshInstance3D
## Arco discreto na ponta da lâmina. A força acompanha a velocidade real do aço: golpe lento quase não marca.
## A fita é uma malha fixa, criada uma vez; a cada quadro só mudam os pontos entregues ao material.
const Mats = preload("res://view/mats.gd")
const N := 12
const LIFE := 0.075
const FROM := 0.72 ## só o último pedaço da lâmina marca o ar
const V_MIN := 7.0
const V_MAX := 24.0
static var strip: ArrayMesh
var pts := []
var last := Vector3.INF


func _ready() -> void:
	if strip == null:
		strip = ArrayMesh.new()
		var v := PackedVector3Array()
		var uv := PackedVector2Array()
		for i in N:
			for s in 2:
				v.append(Vector3(i, s, 0))
				uv.append(Vector2(i, s))
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_TEX_UV] = uv
		strip.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, a)
	mesh = strip
	material_override = Mats.make("trail")
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-20, -5, -20), Vector3(40, 10, 40))
	top_level = true
	visible = false


func push(a: Vector3, b: Vector3, on: bool, dt: float) -> void:
	for p in pts:
		p[2] -= dt
	while not pts.is_empty() and pts[0][2] <= 0.0:
		pts.pop_front()
	if on and dt > 0.0:
		var v: float = pts[-1][1].distance_to(b) / dt if not pts.is_empty() else 0.0
		pts.append([a, b, LIFE, clampf((v - V_MIN) / (V_MAX - V_MIN), 0.0, 1.0)])
		if pts.size() > N:
			pts.pop_front()
	visible = pts.size() > 1
	if not visible:
		return
	var lo := PackedVector4Array()
	var hi := PackedVector4Array()
	for i in N:
		var p: Array = pts[mini(i, pts.size() - 1)]
		var k: float = clampf(p[2] / LIFE, 0, 1) * p[3]
		var q: Vector3 = p[0].lerp(p[1], lerpf(1.0, FROM, k))
		lo.append(Vector4(q.x, q.y, q.z, k))
		hi.append(Vector4(p[1].x, p[1].y, p[1].z, k))
	material_override.set_shader_parameter("lo", lo)
	material_override.set_shader_parameter("hi", hi)

extends MeshInstance3D
## Arco discreto na ponta da lâmina. A força acompanha a velocidade real do aço: golpe lento quase não marca.
const Mats = preload("res://view/mats.gd")
const LIFE := 0.075
const FROM := 0.72 ## só o último pedaço da lâmina marca o ar
const V_MIN := 7.0
const V_MAX := 24.0
var pts := []
var im := ImmediateMesh.new()

func _ready() -> void:
	mesh = im
	material_override = Mats.make("trail")
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true

func push(a: Vector3, b: Vector3, on: bool, dt: float) -> void:
	for p in pts:
		p[2] -= dt
	while not pts.is_empty() and pts[0][2] <= 0.0:
		pts.pop_front()
	if on and dt > 0.0:
		var v: float = pts[-1][1].distance_to(b) / dt if not pts.is_empty() else 0.0
		pts.append([a, b, LIFE, clampf((v - V_MIN) / (V_MAX - V_MIN), 0.0, 1.0)])
	im.clear_surfaces()
	if pts.size() < 2:
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in pts.size():
		var p: Array = pts[i]
		var k: float = clampf(p[2] / LIFE, 0, 1) * p[3]
		im.surface_set_color(Color(1, 1, 1, k))
		im.surface_set_uv(Vector2(i * 0.12, 0.0))
		im.surface_add_vertex(p[0].lerp(p[1], lerpf(1.0, FROM, k)))
		im.surface_set_color(Color(1, 1, 1, k))
		im.surface_set_uv(Vector2(i * 0.12, 1.0))
		im.surface_add_vertex(p[1])
	im.surface_end()

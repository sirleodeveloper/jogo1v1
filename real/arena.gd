extends "res://view/arena.gd"
## Campo ao entardecer: ceu fotografico, sol baixo de tras, sombra de verdade.

const RM = preload("res://real/mats.gd")
const R := "res://assets/real/"
const SUN_U := 0.6064 ## onde o sol esta' na foto do ceu
const AZ := -30.0 ## para onde queremos o sol, em graus a partir do fundo (negativo = esquerda)
const EL := 9.5
const FAR := {"fundo": -90.0, "mata": -34.0, "perto": -9.0}
const RECT := [-1.12, 1.12, 0.32, -0.38] ## o que a foto do fundo cobre: tangentes da camera de referencia

var sun := DirectionalLight3D.new()
var env := Environment.new()
var reeds: ShaderMaterial
var reed_mm: MultiMesh
var reed_n := 0
static var density := 1.0


func build(_id: String) -> void:
	theme = THEMES["capim"].duplicate()
	light("capim")
	var we := WorldEnvironment.new()
	var sky := Sky.new()
	var pm := PanoramaSkyMaterial.new()
	pm.panorama = load(R + "sky.hdr")
	pm.energy_multiplier = 1.0
	sky.sky_material = pm
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	var az_photo := (SUN_U - 0.5) * 360.0
	env.sky_rotation = Vector3(0, deg_to_rad(az_photo - AZ), 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 0.92
	env.tonemap_agx_contrast = 1.35
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color("b59a80")
	env.fog_density = 0.0045
	env.fog_sun_scatter = 0.35
	env.fog_sky_affect = 0.0
	we.environment = env
	add_child(we)
	var a := deg_to_rad(AZ)
	var e := deg_to_rad(EL)
	var to := Vector3(sin(a) * cos(e), sin(e), -cos(a) * cos(e))
	add_child(sun)
	sun.look_at_from_position(to * 10.0, Vector3.ZERO)
	sun.light_color = Color("ffc48c")
	sun.light_energy = 3.2
	sun.light_angular_distance = 0.6
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 16.0
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.0
	sun.shadow_blur = 1.0
	# claridade do ceu aberto atras da camera
	var fill := DirectionalLight3D.new()
	add_child(fill)
	fill.look_at_from_position(Vector3(4, 5, 8), Vector3.ZERO)
	fill.light_color = Color("a9b8cc")
	fill.light_energy = 0.40
	fill.light_specular = 0.6
	# contorno quente so' nos lutadores (camada 2): separa a silhueta do capim
	var rim := DirectionalLight3D.new()
	add_child(rim)
	rim.look_at_from_position(Vector3(-7.0, 3.6, -3.2), Vector3.ZERO)
	rim.light_color = Color("ffbd85")
	rim.light_energy = 2.4
	rim.light_cull_mask = 2
	rim.shadow_enabled = false
	for n in FAR:
		_photo(n)
	_glare(to)
	_ground_()
	_field()
	_sheet({"z": -16.0, "y": 0.0, "h": 3.2, "w": 60.0, "tint": "e8c39a", "power": 0.16, "drift": Vector2(0.008, 0.0), "thin": 0.30, "order": -4})
	_fall({"n": 46, "color_a": "8e3018", "color_b": "5e2412", "size": 0.075, "slim": 0.85, "fall": 0.55, "gale": Vector2(0.75, 0.10), "sway": 0.6, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)})


## Foto do fundo num plano: vista da camera de referencia ela encaixa no chao de verdade.
func _photo(n: String) -> void:
	var z: float = FAR[n]
	var k := CAM.z - z
	var q := QuadMesh.new()
	q.size = Vector2((RECT[1] - RECT[0]) * k, (RECT[2] - RECT[3]) * k)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = Vector3(0, CAM.y + (RECT[2] + RECT[3]) * 0.5 * k, z)
	mi.material_override = RM.make("back" if n == "fundo" else "layer", {"tex": load(R + "scene/%s.webp" % n), "shiver": 0.0 if n == "fundo" else 1.0})
	mi.material_override.render_priority = -10 if n == "fundo" else -5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Halo do sol, entre a mata e o portal.
func _glare(to: Vector3) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(30, 30)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.position = CAM + to * (30.0 / -to.z)
	mi.material_override = RM.make("glare", {})
	mi.material_override.render_priority = -4
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Desenha menos tufos quando o celular pede (a ordem ja e' embaralhada).
func thin() -> void:
	if reed_mm:
		reed_mm.visible_instance_count = int(reed_n * density)


## Tufos de susuki: altos no fundo, baixos na beira da area de luta.
func _field() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var xf := []
	var cu := []
	var put := func(x: float, z: float, h: float) -> void:
		var b := Basis(Vector3.UP, r.randf_range(-0.55, 0.55)).scaled(Vector3(h * r.randf_range(0.42, 0.62) * (1.5 if h < 0.75 else 1.0) * (1.0 if r.randf() < 0.5 else -1.0), h, 1.0))
		xf.append(Transform3D(b, Vector3(x, -0.10, z)))
		cu.append(Color(r.randf(), r.randf(), 1.0 if h < 0.75 else 0.0, 0))
	var n := int(2300)
	for i in n:
		var t := pow(r.randf(), 1.35)
		var z := lerpf(-2.6, -27.0, t)
		var half := 1.12 * (8.6 - z) + 1.0
		var x := r.randf_range(-half, half)
		if z > -11.0 and absf(x + 2.9 + (z + 10.5) * 0.12) < 0.95 and z > -10.5 - 6.0: # trilha ate' o portal
			continue
		put.call(x, z, r.randf_range(1.05, 1.65) * smoothstep(-1.6, -4.6, z) + 0.34)
	for i in int(420): # moitas baixas na beira
		put.call(r.randf_range(-9.5, 9.5), r.randf_range(-3.1, -1.5), r.randf_range(0.22, 0.55))
	for i in 34: # primeiro plano
		put.call(r.randf_range(-6.0, 6.0), r.randf_range(2.3, 3.3), r.randf_range(0.30, 0.58))
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	q.center_offset = Vector3(0, 0.5, 0)
	q.subdivide_depth = 4
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = xf.size()
	var ord := range(xf.size())
	seed(4)
	ord.shuffle()
	randomize()
	for j in xf.size():
		var i: int = ord[j]
		mm.set_instance_transform(j, xf[i])
		mm.set_instance_custom_data(j, cu[i])
	reeds = RM.make("susuki", {"tex": load(R + "tex/susuki.png")})
	add_to_group("reeds")
	reed_mm = mm
	reed_n = xf.size()
	thin()
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = reeds
	mi.custom_aabb = AABB(Vector3(-45, -1, -30), Vector3(90, 5, 36))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _ground_() -> void:
	var g := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(130, 60)
	q.subdivide_width = 40
	q.subdivide_depth = 30
	g.mesh = q
	g.position.z = -18
	g.material_override = RM.make("ground", {"a_c": load(R + "tex/mud.jpg"), "a_n": load(R + "tex/mud_n.png"), "a_m": load(R + "tex/mud_m.jpg"), "b_c": load(R + "tex/dry.jpg"), "b_n": load(R + "tex/dry_n.png"), "b_m": load(R + "tex/dry_m.jpg"), "tint": Color(0.86, 0.72, 0.58)})
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)


func reflect(_rig: Node3D) -> void:
	pass


func contact(rigs: Array) -> void:
	if reeds:
		reeds.set_shader_parameter("push_a", rigs[0].hips_world())
		reeds.set_shader_parameter("push_b", rigs[1].hips_world())


func step(_p: Vector3, _yaw: float, _k := 1.0) -> void:
	pass


func _process(_d: float) -> void:
	pass

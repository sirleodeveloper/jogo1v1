extends Node3D
func mat(sh, d := {}):
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh)
	m.set_shader_parameter("brush", load("res://assets/textures/brush.png"))
	for k in d: m.set_shader_parameter(k, d[k])
	return m
func ch(sex, vis, x, ry, hair):
	var n = load("res://assets/characters/%s.glb" % sex).instantiate(); add_child(n)
	n.position.x = x; n.rotation.y = ry
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var nm := String(m.name)
		m.visible = nm.begins_with("skin") or nm in ["eyes","lashes"] or nm in vis
		if nm.begins_with("skin"): m.material_override = mat("skin", {"face": load("res://assets/characters/face_%s.png" % sex), "is_face": 1.0 if nm=="skin_head" else 0.0})
		elif nm == "eyes": m.material_override = mat("eye")
		elif nm == "lashes": m.material_override = mat("hair", {"color_a": Color("1a1010")})
		elif nm.begins_with("hair_"): m.material_override = mat("hair", {"color_a": hair})
		elif nm.begins_with("pants") or nm=="hakama": m.material_override = mat("cloth", {"color_a": Color("3c4658"), "color_c": Color("2c3344")})
		elif nm in ["shoes","boots"]: m.material_override = mat("cloth", {"color_a": Color("6b3f2c"), "color_c": Color("d8cdb8")})
		else: m.material_override = mat("cloth", {"color_a": Color("9c4a3a"), "color_b": Color("8c4436"), "color_c": Color("5a2c28"), "color_in": Color("cfc6b4"), "open_front": 0.6})
func _ready():
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = 1
	e.environment.background_color = Color("d8b48c"); e.environment.tonemap_mode = 2; e.environment.tonemap_white = 1.6; e.environment.ambient_light_source = 2; e.environment.ambient_light_color = Color("8a86b0"); e.environment.ambient_light_energy = 0.5
	add_child(e)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35, 40, 0); l.light_color = Color("ffe0b8"); l.light_energy = 0.85; l.shadow_enabled = true; add_child(l)
	var c := Camera3D.new(); add_child(c); c.current = true
	ch("male", ["top_long","hood","pants","shoes","hair_short"], -1.2, 0.3, Color("2a1a14"))
	ch("female", ["top_short","collar","pants_slim","boots","hair_ponytail","belt"], -0.3, -0.3, Color("6a3420"))
	ch("male", ["top_long","coat","pants","boots","hair_topknot","scarf"], 0.6, 0.9, Color("1a1414"))
	ch("female", ["top_vest","hakama","shoes","hair_long","belt"], 1.4, 0.0, Color("20181c"))
	c.fov = 30; c.position = Vector3(0.1, 1.0, 4.4)
	await shot("a")
	c.position = Vector3(-0.75, 1.55, 1.55); c.fov = 38
	await shot("b")
	c.position = Vector3(1.0, 1.55, 1.55)
	await shot("c")
	get_tree().quit()
func shot(n):
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/claude-0/s/157389084541/scratchpad/p_%s.png" % n)

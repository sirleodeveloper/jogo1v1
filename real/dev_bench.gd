extends Node
## Mede o custo de desenho por nivel (Vulkan por software: vale para comparar, nao para prever fps). -- nivel=0..3 [foto=/x.png]
const Duel = preload("res://real/duel.gd")
const Save = preload("res://game/save.gd")
var lv := 2
var foto := ""
var quadro := 100


func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("nivel="):
			lv = int(a.trim_prefix("nivel="))
		elif a.begins_with("quadro="):
			quadro = int(a.trim_prefix("quadro="))
		elif a.begins_with("foto="):
			foto = a.trim_prefix("foto=")
	Save.load_all()
	if ResourceLoader.exists("res://real/quality.gd"):
		load("res://real/quality.gd").apply(get_tree(), lv)
		get_viewport().scaling_3d_scale = load("res://real/quality.gd").now().px / 1080.0 # como numa tela de 1080
	else:
		var l: Array = load("res://real/main.gd").LEVELS[lv]
		get_viewport().scaling_3d_scale = l[1]
		get_viewport().msaa_3d = Viewport.MSAA_2X if l[3] else Viewport.MSAA_DISABLED
		load("res://real/arena.gd").density = l[2]
	var k: Dictionary = load("res://real/main.gd").KATANA
	var d: Node3D = Duel.new()
	add_child(d)
	d.start({"sword": k, "style": "rio", "look": {}, "real": "ronin"}, {"sword": k.duplicate(), "style": "pedra", "look": {}, "real": "samurai"}, "capim", 2, false, 7)
	d.demo = load("res://sim/bot.gd").new()
	d.demo.setup(2, 0, 11)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bias="):
			for mi in d.find_children("*", "MeshInstance3D", true, false):
				if mi.skin:
					mi.lod_bias = float(a.trim_prefix("bias="))
	if "dura" in OS.get_cmdline_user_args():
		d.arena.sun.light_angular_distance = 0.0
	if "s2" in OS.get_cmdline_user_args():
		RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	for i in quadro:
		d._process(1.0 / 60.0)
		d.arena._process(1.0 / 60.0)
	d.process_mode = Node.PROCESS_MODE_DISABLED
	RenderingServer.render_loop_enabled = true
	var ms := await _time(true)
	var ri := func(x: int) -> int: return RenderingServer.get_rendering_info(x)
	print("nivel %d: %.0f ms, tri %d, chamadas %d, video %d MB" % [lv, ms, ri.call(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), ri.call(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), ri.call(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576])
	if "partes" in OS.get_cmdline_user_args():
		await _parts(d, ms)
	if "ab" in OS.get_cmdline_user_args(): # alterna as opcoes no mesmo processo e fica com o menor tempo de processador
		var sun: Light3D = d.arena.sun
		var soft := func(sq: int, ang: float) -> void:
			RenderingServer.directional_soft_shadow_filter_set_quality(sq)
			sun.light_angular_distance = ang
		var op := {"atual": func() -> void: soft.call(3, 1.1), "pcss menor": func() -> void: soft.call(2, 1.1), "filtro 3": func() -> void: soft.call(3, 0.0), "filtro 2": func() -> void: soft.call(2, 0.0), "sem sombra": func() -> void: sun.shadow_enabled = false, "sem lutadores": func() -> void:
			for r in d.rigs:
				r.visible = false, "meia escala": func() -> void: get_viewport().scaling_3d_scale = 0.5, "vazio": func() -> void: d.visible = false}
		var best := {}
		for turn in 2:
			for o: String in op:
				sun.shadow_enabled = true
				d.visible = true
				get_viewport().scaling_3d_scale = 1.0
				for r in d.rigs:
					r.visible = true
				op[o].call()
				await _one()
				var c0 := _cpu()
				await _one()
				await _one()
				best[o] = minf(best.get(o, 1e9), (_cpu() - c0) / 2.0)
		print("nivel ab ", best)
	if "pes" in OS.get_cmdline_user_args(): # close no chao
		var h: Vector3 = d.rigs[0].global_position
		d.cam.position = h + Vector3(0.6, 1.0, 2.6)
		d.cam.look_at(h + Vector3(0.5, 0.1, 0))
		await _one()
		await _one()
	if foto != "":
		get_viewport().get_texture().get_image().save_png(foto)
	get_tree().quit()


## Tira uma peca por vez e ve quanto o quadro encolhe.
func _parts(d: Node3D, full: float) -> void:
	var g := {"lutadores": d.rigs, "chao": [], "capim": [], "folhas": [], "ar": [], "fundo": [], "portal": []}
	for c in d.arena.get_children():
		if c is GeometryInstance3D and c.material_override is ShaderMaterial:
			var n: String = c.material_override.shader.code
			for k in [["float tone = INSTANCE_CUSTOM.x", "folhas"], ["uniform sampler2D c_tex", "chao"], ["b_c :", "chao"], ["tex_l", "capim"], ["far_tex", "fundo"], ["root", "portal"], ["blend_add", "ar"]]:
				if n.contains(k[0]):
					g[k[1]].append(c)
					break
	for k in g:
		for c in g[k]:
			c.visible = false
		var p := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		var m := await _time(false)
		print("nivel   sem %s: -%d%%, tri -%d" % [k, roundi(100.0 - 100.0 * m / full), p - RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		for c in g[k]:
			c.visible = true
		await RenderingServer.frame_post_draw


## Le a imagem de volta para esperar o desenho acabar de fato; no comeco repete ate' o tempo parar de cair (materiais preparados).
func _time(warm: bool) -> float:
	var last := 1e9
	for n in (12 if warm else 1):
		await _one()
		var a := await _one()
		var b := await _one()
		var m := minf(a, b)
		if not warm or m > last * 0.93:
			return minf(m, last) if warm else m
		last = m
	return last


func _cpu() -> float:
	var p := FileAccess.open("/proc/self/stat", FileAccess.READ).get_line().split(") ")[1].split(" ")
	return (float(p[11]) + float(p[12])) * 10.0


func _one() -> float:
	var t := Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image()
	return (Time.get_ticks_usec() - t) / 1000.0

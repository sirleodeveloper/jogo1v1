extends Node
## Folha de provas da personalizacao (so' para trabalhar).
## godot res://real/dev_visual.tscn -- saida_%d.png lugar hora [rosto|corpo|espada] '{"head":"palha"};{"sex":"f"}' ...  cada foto mostra dois lutadores
const Visual = preload("res://real/visual.gd")
const Clima = preload("res://real/clima.gd")


func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	var a := OS.get_cmdline_user_args()
	load("res://real/quality.gd").apply(get_tree(), 2)
	Clima.hold = int(a[2])
	if "semlod" in a:
		get_tree().root.mesh_lod_threshold = 0.0
	if "sempano" in a:
		load("res://real/pano.gd").use = false
	var looks := []
	for x in a[4].split(";"):
		if x.begins_with("rival"):
			looks.append(Visual.rival(1, int(x.trim_prefix("rival"))))
			continue
		var j: Dictionary = JSON.parse_string(x)
		var v := Visual.base(j.get("quem", "kenji"))
		v.merge(j, true)
		looks.append(Visual.fix(v))
	var n := 0
	while n < looks.size():
		var d: Node3D = load("res://real/duel.gd").new()
		add_child(d)
		var t0 := Time.get_ticks_msec()
		d.start(Visual.build(looks[n]), Visual.build(looks[mini(n + 1, looks.size() - 1)]), a[1], 1, true, 7)
		d.set_process(false)
		var t1 := Time.get_ticks_msec()
		d.rigs[0].dress(looks[n])
		print("foto vestir ", Time.get_ticks_msec() - t1, " ms de ", t1 - t0)
		for r in d.rigs:
			r.calm = a[3] != "luta"
		for x in a: # expr=DOR,SUSTO: prende uma expressao em cada um (real/rosto.gd)
			if x.begins_with("expr="):
				var ex := x.trim_prefix("expr=").split(",")
				for i in 2:
					d.rigs[i].rosto.hold = ex[mini(i, ex.size() - 1)]
		for k in 40:
			for i in 2:
				d.rigs[i].position = Vector3([-0.55, 0.55][i], 0, 0)
				d.rigs[i].rotation.y = ([1.35, -1.35][i] if "lado" in a else [0.25, -0.25][i]) + (PI if "costas" in a else 0.0)
				d.rigs[i].animate(d.sim.f[i], 1.0, 1.0 / 60.0, 0.0)
			if d.pano:
				d.pano.run()
			if k % 10 == 0:
				await get_tree().process_frame
		d.arena.contact(d.rigs)
		d.arena._process(1.0 / 60.0)
		var c: Camera3D = d.cam
		c.fov = 30
		c.position = Vector3(0, 1.1, 4.2)
		c.look_at(Vector3(0, 0.95, 0))
		if a[3] == "rosto":
			c.fov = 17
			c.position = Vector3(0, 1.5, 3.4)
			c.look_at(Vector3(0, 1.42, 0))
		if a[3] == "cara": # so' o rosto do primeiro
			var h: Vector3 = d.rigs[0].global_transform * d.rigs[0].pos.Head + Vector3(0, 0.07, 0)
			c.fov = 11
			c.position = h + d.rigs[0].global_transform.basis * Vector3(0.18 if not "lado" in a else 1.2, 0.0, 1.0).normalized() * 1.9
			c.look_at(h)
		if a[3] == "saia":
			c.fov = 14
			c.position = Vector3(0, 0.9, 4.2)
			c.look_at(Vector3(0, 0.62, 0))
		if "maos" in a: # as duas maos no cabo, de perto (lutador n%2; "costas"/"lado" mudam a vista)
			var sw: Node3D = d.rigs[0].sword
			var at_: Vector3 = sw.global_transform * Vector3(0, -0.05, 0)
			c.fov = 13
			var dir := Vector3(0.0, 0.15, 1.0)
			if "de_cima" in a: dir = Vector3(0.2, 1.0, 0.35)
			if "de_tras" in a: dir = Vector3(0.0, 0.15, -1.0)
			c.position = at_ + dir.normalized() * 1.7
			c.look_at(at_)
		if a[3] == "espada":
			var s: Node3D = d.rigs[0].sword
			var m: Vector3 = s.global_transform * Vector3(0, 0.16, 0)
			c.fov = 20
			c.position = m + Vector3(0.1, 0.25, 1.6)
			c.look_at(m)
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(a[0] % (n / 2))
		RenderingServer.render_loop_enabled = false
		d.free()
		n += 2
	OS.kill(OS.get_process_id())

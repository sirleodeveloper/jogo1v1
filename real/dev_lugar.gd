extends Node
## Um lugar visto do menu ou no meio de uma luta (so' para trabalhar).
## godot --fixed-fps 60 res://real/dev_lugar.tscn -- saida.png lugar hora(0..4) nivel menu|luta quadros=60,200 [cam=x,y,z,ax,ay,az,fov] [semente=7] [golpe = fotos logo depois do primeiro ferimento] [vence = de perto em quem venceu] [fraco = o samurai costuma vencer] [tras = pelas costas] [mede] [semui] [vazio] [tela=treino|visual:corpo:hair] [modo=tres|um|sorte|seguido]
const Bot = preload("res://sim/bot.gd")


func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	var a := OS.get_cmdline_user_args()
	var want := [40]
	var cam := []
	var sd := 7
	for x in a:
		if x.begins_with("quadros="):
			want = Array(x.trim_prefix("quadros=").split(",")).map(func(q: String) -> int: return int(q))
		elif x.begins_with("cam="):
			cam = Array(x.trim_prefix("cam=").split(",")).map(func(q: String) -> float: return float(q))
		elif x.begins_with("semente="):
			sd = int(x.trim_prefix("semente="))
	if "liso" in a: # como num aparelho com o pano desligado
		load("res://real/pano.gd").use = false
	seed(sd)
	var t0 := Time.get_ticks_msec()
	var m: Node = load("res://real/main.tscn").instantiate()
	m.set("force", {"level": int(a[3]), "place": a[1], "hour": int(a[2]), "auto": false, "res": 1.0})
	for x in a:
		if x.begins_with("modo="): # modo=sorte
			m.force.mode = x.trim_prefix("modo=")
	add_child(m)
	while m.duel == null:
		await get_tree().process_frame
	for x in a:
		if x.begins_with("tela="): # tela=visual:espada
			while m.telas == null:
				await get_tree().process_frame
			m.telas.tab = x.get_slice(":", 1) if ":" in x else "corpo"
			m.telas.part[m.telas.tab] = x.get_slice(":", 2) if x.count(":") > 1 else m.telas.part[m.telas.tab]
			m.telas.open(x.trim_prefix("tela=").get_slice(":", 0))
			m.telas.body.modulate.a = 1.0
	print("montou ", Time.get_ticks_msec() - t0)
	if a[4] == "luta":
		m.fight()
		var old: Node3D = m.duel
		while m.duel == null or m.duel == old:
			await get_tree().process_frame
		m.duel.demo = Bot.new()
		m.duel.demo.setup(0 if "fraco" in a else 2, 0, sd)
	m.fade.color.a = 0.0
	m.process_mode = Node.PROCESS_MODE_DISABLED
	if m.telas:
		m.telas.process_mode = Node.PROCESS_MODE_ALWAYS # carrossel e vento andam
		m.telas.body.modulate.a = 1.0
	var d: Node3D = m.duel
	var n := -1
	while n < want.max():
		n += 1
		if a[4] == "luta":
			d._process(1.0 / 60.0)
		else:
			m._process(1.0 / 60.0)
			m.telas.body.modulate.a = 1.0
			if d.pano:
				d.pano.run()
		d.arena._process(1.0 / 60.0)
		if d.arena.bits and d.arena.bits.live.size() > 6 and not m.has_meta("ceifou"):
			m.set_meta("ceifou", n)
			print("foto ceifou ", n)
			if "ceifa" in a:
				want.append(n + 5)
				want.append(n + 60)
		if "golpe" in a and not m.has_meta("feriu") and d.sim.f[0].wounds + d.sim.f[1].wounds > 0:
			m.set_meta("feriu", n)
			want = [n + 3, n + 8, n + 16, n + 60]
		if "fraco" in a and d.sim.f[0].state != 6:
			d.sim.f[0].stamina = minf(d.sim.f[0].stamina, 8.0)
		if "vence" in a and not m.has_meta("fim"):
			for i in 2:
				if d.sim.f[i].state == 6: # DEAD
					m.set_meta("fim", 1 - i)
					want = [n + 12, n + 50, n + 110, n + 200]
		if n % int(m.get_meta('passo', 12)) == 0: # o pano roda na fila do video
			await get_tree().process_frame
		if n in want:
			var xf: Transform3D = d.cam.transform
			var fv: float = d.cam.fov
			if m.has_meta("fim"): # de perto em quem venceu
				var w: Vector3 = d.rigs[m.get_meta("fim")].global_position
				d.cam.position = w + Vector3(0.5, 1.1, 3.3 if not "tras" in a else -3.3)
				d.cam.look_at(w + Vector3(0, 0.85, 0))
				m.ui.visible = false
				m.fps.visible = false
			if "semui" in a:
				m.ui.visible = false
				m.fps.visible = false
			if "vazio" in a: # so' o lugar
				for r in d.rigs:
					r.visible = false
			if not cam.is_empty():
				d.cam.position = Vector3(cam[0], cam[1], cam[2])
				d.cam.look_at(Vector3(cam[3], cam[4], cam[5]))
				d.cam.fov = cam[6]
				if d.arena.twin:
					d.arena._look_up()
				m.ui.visible = false
				m.fps.visible = false
			RenderingServer.render_loop_enabled = true
			for i in 3:
				await RenderingServer.frame_post_draw
			if "mede" in a: # menor tempo de um quadro inteiro (so' para comparar versoes)
				var best := 1 << 40
				for i in 6:
					var u := Time.get_ticks_usec()
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image()
					best = mini(best, Time.get_ticks_usec() - u)
				print("foto mede ", best / 1000)
			if "partes" in a:
				await _parts(m, d)
			var f: String = a[0]
			if want.size() > 1:
				f = f.replace(".png", "_%d.png" % n)
			get_viewport().get_texture().get_image().save_png(f)
			print("foto ", n, " ", Time.get_ticks_msec() - t0, " ms", " tri ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " desenhos ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " mem ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576)
			RenderingServer.render_loop_enabled = false
			d.cam.transform = xf
			d.cam.fov = fv
	OS.kill(OS.get_process_id()) # sair do jeito normal trava com o desenho parado


## Quanto cada material pesa no quadro: some com ele e mede de novo (video por software: so' vale para comparar).
func _parts(m: Node, d: Node3D) -> void:
	var g := {}
	for c: Node in d.find_children("*", "GeometryInstance3D", true, false):
		if not (c as GeometryInstance3D).is_visible_in_tree():
			continue
		var mt: Material = c.material_override
		var k := "?"
		if d.rigs[0].is_ancestor_of(c) or d.rigs[1].is_ancestor_of(c):
			k = "lutadores"
		elif mt is ShaderMaterial:
			k = mt.shader.resource_path.get_file()
			if k == "":
				k = mt.shader.code.left(300).get_slice("\n", 3).left(40)
				for w: String in ["planta", "ground", "folha"]:
					if ("tops[24]" if w == "planta" else ("uniform sampler2D c_tex" if w == "ground" else "float tone = INSTANCE_CUSTOM")) in mt.shader.code:
						k = w + (" NEAR" if "#define NEAR" in mt.shader.code else "")
		if not g.has(k):
			g[k] = []
		g[k].append(c)
	var full := await _best()
	var tri := func() -> int: return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var t0: int = tri.call()
	print("foto tudo %.0f ms tri %d" % [full, t0])
	for k: String in g:
		for c: Node3D in g[k]:
			c.visible = false
		var x := await _best()
		print("foto sem %s: -%.0f ms (%d%%), tri -%d, pecas %d" % [k, full - x, roundi((full - x) / full * 100), t0 - int(tri.call()), g[k].size()])
		for c: Node3D in g[k]:
			c.visible = true


func _best() -> float:
	var best := 1 << 40
	await RenderingServer.frame_post_draw
	for i in 4:
		var u := Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image()
		best = mini(best, Time.get_ticks_usec() - u)
	return best / 1000.0

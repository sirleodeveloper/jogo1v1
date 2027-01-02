extends Node
## Golpe final (ou ferida) entre duas pessoas, com a luta de verdade: fotografa de perto cada momento (so' para trabalhar).
## godot --fixed-fps 60 res://real/dev_final.tscn -- saida.png quem_bate quem_cai over|side|thrust|low t1,t2,... cam [fica|sai] [fere|raspa] [vira] [mapa=x] [v:outfit=cota,...] [d=1.35]
## t em quadros da tela depois do contato. cam: jogo, perto, frente, costas, ferida
const Sim = preload("res://sim/duel_sim.gd")
const Duel = preload("res://real/duel.gd")
const V = preload("res://real/visual.gd")
const W := 480
const H := 400


func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	var a := OS.get_cmdline_user_args()
	get_window().size = Vector2i(W, H)
	seed(7)
	var ts: Array = Array(a[4].split(",")).map(func(x: String) -> int: return int(x))
	var hit := 1 if a.has("vira") else 0
	var place := "capim"
	var gap := 0.0
	var more := {}
	for x in a:
		if x.begins_with("mapa="):
			place = x.substr(5)
		if x.begins_with("d="):
			gap = float(x.substr(2))
		if x.begins_with("v:"):
			for q in x.substr(2).split(","):
				more[q.get_slice("=", 0)] = int(q.get_slice("=", 1)) if q.get_slice("=", 1).is_valid_int() else q.get_slice("=", 1)
	var one := V.build(V.base(a[1]))
	var two := V.build(V.fix(V.base(a[2]).merged(more, true)))
	var d := Duel.new()
	add_child(d)
	d.start(one if hit == 0 else two, two if hit == 0 else one, place, 0, false, 3)
	d.process_mode = Node.PROCESS_MODE_DISABLED
	d.demo = null
	if a.has("semgi"): # compara com a luz fixa de antes
		d.pano.sonda = null
	d.player_input = func() -> int: return 0
	d.bot = null
	var s: Sim = d.sim
	if "choice" in d:
		d.choice = 1 if a.has("fica") else (0 if a.has("sai") else -1)
	var cols := mini(ts.size(), 4)
	var sheet := Image.create(W * cols, H * ceili(ts.size() / 4.0), false, Image.FORMAT_RGB8)
	s.phase = Sim.Ph.FIGHT
	if gap == 0.0:
		gap = s.reach_of(s.f[hit], a[3]) - 0.10
	print("distancia ", gap)
	s.f[0].x = -gap * 0.5 - 0.25
	s.f[1].x = gap * 0.5 + 0.25
	var at := -1
	var n := 0
	var v := 1 - hit
	for t in 900:
		if t == 40:
			s._start_attack(hit, a[3])
			if a.has("raspa"):
				s.f[v].state = Sim.St.DODGE
				s.f[v].dur = 24
				s.f[v].dodge_dir = Vector2(-1, 0)
				s.f[v].t = 0
			elif not a.has("fere"):
				s.f[v].wounds = 1
		if at < 0 and t > 40:
			for i in 2: # na distancia pedida quando a lamina chega
				s.f[i].vel = Vector2.ZERO
			var mid := (s.f[0].x + s.f[1].x) * 0.5
			s.f[0].x = mid - gap * 0.5
			s.f[1].x = mid + gap * 0.5
			if a.has("raspa"):
				s.f[v].t = 2 if s.f[hit].t < s.f[hit].wind else 16
			if a.has("fere") or a.has("raspa"):
				s.f[hit].power = minf(s.f[hit].power, 0.8)
		if d.pano: # sem placa de video a simulacao do pano e' lenta: so' anda perto das fotos
			var near := (at < 0 and t > 66) or (at >= 0 and ts.any(func(q: int) -> bool: return q >= t - at and q < t - at + 14))
			near = near and not a.has("liso")
			if near and not d.pano.ok:
				for r in d.rigs:
					r.restart = true
			d.pano.ok = near
		d._process(1.0 / 60.0)
		for z in 3: # o lugar nao anda sozinho aqui: grava as marcas do chao
			d.arena.soil.flush()
		if d.arena.cuts: # e o capim cortado e deitado
			d.arena.cuts.flush()
		if a.has("diz") and t % 20 == 0:
			print("ms ", Time.get_ticks_msec())
		if a.has("diz") and t % 10 == 0:
			print(t, " fase ", s.phase, " ", s.f[hit].state, " ", s.f[hit].t, " ", s.f[v].state, " d ", s.distance(), " ", d.acc)
		if at < 0:
			for e in s.events:
				if a.has("diz"):
					print(t, " ", e)
				if e.type in ["hit", "graze"]:
					at = t
		await get_tree().process_frame
		if at >= 0 and (t - at) in ts:
			var w: Vector3 = d.rigs[v].wound_world()
			var f := 1.0 if hit == 0 else -1.0
			match a[5]:
				"perto":
					_cam(d, Vector3((w.x + s.f[v].x) * 0.5 - 0.25 * f, 1.05, 2.7), Vector3((w.x + s.f[v].x) * 0.5 - 0.25 * f, 0.95, 0))
				"baixo":
					_cam(d, Vector3(w.x, 1.0, 2.4), Vector3(w.x, 0.45, 0))
				"corpo": # quem caiu, inteiro
					var q: Vector3 = d.rigs[v].global_transform * ((d.rigs[v].pos.Hips + d.rigs[v].pos.Head) * 0.5)
					_cam(d, q + Vector3(0, 1.35, 2.3), q)
				"lupa": # a ferida de frente, a um palmo
					var nn: Vector3 = d.rigs[v].cut_out(d.rigs[v].cuts[-1]).normalized()
					_cam(d, w + nn * 0.55 + Vector3(0, 0.08, 0), w)
				"saida": # por onde a ponta saiu
					var q: Vector3 = d.rigs[v].cut_at(d.rigs[v].cuts[0])
					_cam(d, q + d.rigs[v].cut_out(d.rigs[v].cuts[0]).normalized() * 0.7 + Vector3(0, 0.05, 0.2), q)
				"barriga":
					var q: Vector3 = d.rigs[v].global_transform * d.rigs[v].pos.Hips
					_cam(d, q + Vector3(-0.1, 0.7, 0.9), q + Vector3(0, 0.1, 0))
				"cima":
					var q: Vector3 = d.rigs[v].global_transform * ((d.rigs[v].pos.Hips + d.rigs[v].pos.Head) * 0.5)
					_cam(d, q + Vector3(0, 2.7, 0.7), q)
				"chao":
					_cam(d, Vector3(w.x - 0.5 * f, 0.9, 1.9), Vector3(w.x - 0.3 * f, 0.05, 0.1))
				"frente":
					_cam(d, w + Vector3(-1.5 * f, 0.35, 1.3), w)
				"costas":
					_cam(d, w + Vector3(1.7 * f, 0.35, 1.5), w)
				"ferida":
					_cam(d, w + Vector3(-0.50 * f, 0.10, 0.85), w)
			RenderingServer.render_loop_enabled = true
			var t0 := Time.get_ticks_msec()
			for z in 2:
				await RenderingServer.frame_post_draw
				if a.has("diz"):
					print("desenho ms ", Time.get_ticks_msec() - t0)
			var im := get_viewport().get_texture().get_image()
			RenderingServer.render_loop_enabled = false
			im.convert(Image.FORMAT_RGB8)
			im.resize(W, H)
			sheet.blit_rect(im, Rect2i(0, 0, W, H), Vector2i(n % 4 * W, n / 4 * H))
			n += 1
			if a.has("sonda") and d.pano.sonda: # o que as sondas dizem, para conferir
				var g := RenderingServer.get_rendering_device().texture_get_data(d.pano.sonda._r.out, 0)
				var q := Image.create_from_data(32, 67, false, Image.FORMAT_RGBAH, g)
				for row in [8, 14, 32 + 6, 62, 66]:
					print("sonda ", d.pano.sonda.live, " ", d.arena.probed, " ", row, " ", range(0, 32, 4).map(func(x: int) -> Color: return q.get_pixel(x, row)))
			print("t ", t - at, " queda ", s.f[v].t, " dist ", snappedf(s.distance(), 0.01))
			if n == ts.size():
				break
	print("tempo ", Time.get_ticks_msec() / 1000)
	sheet.save_png(a[0])
	OS.kill(OS.get_process_id()) # sair do jeito normal trava nesta cena


func _cam(d: Duel, p: Vector3, to: Vector3) -> void:
	d.cam.position = p
	d.cam.look_at(to)

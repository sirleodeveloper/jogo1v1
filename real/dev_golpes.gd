extends Node
## Tira de um golpe, quadro a quadro, no lugar de verdade (so' para trabalhar).
## godot --fixed-fps 60 res://real/dev_golpes.tscn -- saida.png kenji|eirik|... over|side|thrust|low t1,t2,... [cam] [lamina_lenta]
const Rig = preload("res://real/rig.gd")
const Arena = preload("res://real/arena.gd")
const Sim = preload("res://sim/duel_sim.gd")
const W := 420
const H := 440


func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	var a := OS.get_cmdline_user_args()
	var kind: String = a[1]
	var ts: Array = Array(a[3].split(",")).map(func(x: String) -> int: return int(x))
	var view: String = a[4] if a.size() > 4 else "lado"
	get_window().size = Vector2i(W, H)
	var plain := view.begins_with("x")
	if plain:
		view = view.substr(1)
	var ar := Arena.new()
	add_child(ar)
	ar.build("capim")
	var k := {"blade": "katana", "length": 2, "weight": 2, "guard": 0, "hilt": 2, "pommel": 0, "metal": 1, "fitting": 0, "wrap": 0, "engrave": 0, "ink": 0, "scab": 2, "weave": 0, "drawing": ""}
	var b: Dictionary = Rig.Visual.build(Rig.Visual.base({"ronin": "kenji", "samurai": "tadao"}.get(kind, kind)))
	for x in a.slice(5): # traje=cota capuz=capuz lado=1
		if x.begins_with("v:"):
			var vv: Dictionary = b.get("visual", {})
			for q in x.substr(2).split(","):
				vv[q.get_slice("=", 0)] = q.get_slice("=", 1)
			b = Rig.Visual.build(Rig.Visual.fix(Rig.Visual.base(kind).merged(vv, true)))
	b.sword = k
	var sim := Sim.new()
	sim.setup(b, b.duplicate())
	sim.phase = Sim.Ph.FIGHT
	var i := 1 if kind == "samurai" or a.has("vira") else 0
	var o = sim.f[i]
	o.x = -0.9 if i == 0 else 0.9
	sim.f[1 - i].x = -o.x + (0.6 if i == 0 else -0.6)
	var r := Rig.new()
	var pn: Rig.Pano = null
	if Rig.Pano.can():
		pn = Rig.Pano.new()
		add_child(pn)
		pn.setup([Rig.Visual.kind(b), Rig.Visual.kind(b)])
		pn.alone = true
	r.pano = pn
	add_child(r)
	r.setup(b)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 30
	cam.current = true
	var all := a[2].split("+") # varios atos numa foto so': BLOCK-over+BLOCK-side
	var rows := ceili(ts.size() / 6.0)
	var sheet := Image.create(W * mini(ts.size(), 6), H * rows * all.size(), false, Image.FORMAT_RGB8)
	for q in all.size():
		var n := 0
		if q > 0:
			sim.phase = Sim.Ph.FIGHT
			o.state = Sim.St.IDLE
			o.t = 0
			o.x = -0.9 if i == 0 else 0.9
			r.incoming = ""
			r.reset()
		var act := all[q].get_slice("-", 0) # ESTADO-detalhe: BLOCK-over, DODGE-back, DEAD-thrust, HURT-low
		var how := all[q].get_slice("-", 1) if "-" in all[q] else ""
		for t in range(-50, 200):
			if t == 0:
				if Sim.St.has(act):
					o.state = Sim.St[act]
					o.t = 0
					o.dur = {"DODGE": 24, "HURT": 42, "STAGGER": 50}.get(act, 0)
					o.death = how
					o.hurt_by = how
					o.dodge_dir = {"fwd": Vector2(1, 0), "side": Vector2(0, 1), "side2": Vector2(0, -1)}.get(how, Vector2(-1, 0))
					if act == "DEAD":
						r.impact(2.3, Vector3(0, -0.2, -1), true)
				else:
					sim._start_attack(i, all[q])
			sim.step(0, 0)
			sim.f[1 - i].state = Sim.St.IDLE
			if o.state == Sim.St.ATTACK:
				o.hit_done = true
			r.position = Vector3(o.x, 0, o.lane)
			r.rotation.y = atan2(o.aim.x, o.aim.y)
			if act == "BLOCK" and t >= 0:
				o.state = Sim.St.BLOCK
				o.guard_low = how == "low"
				r.incoming = how if how != "low" else ""
				if t == 20:
					r.impact(1.2, Vector3(0, 0, -1))
					r.hold_hit(1.2)
			r.animate(o, 1.0, 1 / 60.0)
			if pn:
				pn.run()
			await get_tree().process_frame
			if t in ts:
				var f := 1.0 - 2.0 * i
				var c := Vector3(o.x + 0.25 * f, 1.0, o.lane)
				cam.position = c + {"lado": Vector3(0.5 * f, 0.25, 4.6), "frente": Vector3(3.6 * f, 0.3, 2.6), "perto": Vector3(0.4 * f, 0.1, 2.9), "costas": Vector3(-3.4 * f, 0.4, 2.8)}[view]
				cam.look_at(c)
				RenderingServer.render_loop_enabled = true
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var im := get_viewport().get_texture().get_image()
				RenderingServer.render_loop_enabled = false
				im.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(im, Rect2i(0, 0, W, H), Vector2i(n % 6 * W, (n / 6 + q * rows) * H))
				n += 1
				print("t ", t, " fase ", o.phase(), " ", o.t, "/", o.wind, "+", o.act, "+", o.rec)
				if n == ts.size():
					break
	sheet.save_png(a[0])
	get_tree().quit()

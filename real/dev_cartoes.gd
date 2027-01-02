extends Node
## Fotos dos cartoes da personalizacao (so' para trabalhar). Uma por opcao, todas na mesma luz.
## godot --fixed-fps 60 --resolution 400x580 res://real/dev_cartoes.tscn -- pasta grupo,grupo   (grupos: quem corpo altura cabelo barba roupa cabeca rosto pano espada tamanho peso aco guarda metal)
const Visual = preload("res://real/visual.gd")
const Clima = preload("res://real/clima.gd")
const Arsenal = preload("res://sim/arsenal.gd")
## camera: altura do olho, distancia, altura para onde olha, abertura
const CAM := {"busto": [1.56, 2.30, 1.47, 19.5], "cabeca": [1.60, 1.75, 1.585, 15.5], "inteiro": [1.05, 4.6, 0.93, 23.5], "peito": [1.30, 1.9, 1.20, 19.0], "pernas": [0.75, 2.5, 0.62, 22.0]}


func _jobs(g: String) -> Array:
	var o := [] # [arquivo, aparencia, camera, giro]
	var who := [["m", "kenji"], ["f", "aiko"]]
	match g:
		"quem":
			for p: Dictionary in Visual.GENTE:
				o.append(["quem_" + p.id, Visual.base(p.id), "busto", 0.42])
		"cabelo":
			for s: Array in who:
				for h: Array in Visual.hairs():
					var v := Visual.base("rodrigo" if s[0] == "m" else "leila")
					v.merge({"hair": h[0], "hair_c": 2, "beard": "", "outfit": "kimono", "c_top": 6, "c_bottom": 1, "c_det": 0, "p_top": 0}, true)
					o.append(["hair_%s_%s" % [h[0], s[0]], v, "cabeca", 0.95])
		"barba":
			for h: Array in Visual.beards():
				var v := Visual.base("rodrigo")
				v.merge({"beard": h[0], "outfit": "kimono", "c_top": 6}, true)
				o.append(["beard_" + h[0], v, "cabeca", 0.55])
		"corpo", "altura":
			for s: Array in who:
				for t: Array in (Visual.Corpo.TIPOS if g == "corpo" else Visual.Corpo.ALTURAS):
					var v := Visual.base(s[1])
					v.merge({"corpo": "medio", "altura": "media", "outfit": "gibao" if g == "corpo" else "tunica", "c_top": 6, "c_bottom": 1, "c_det": 0, "c_belt": 10}, true)
					v[g] = t[0]
					o.append(["%s_%s_%s" % [g, t[0], s[0]], v, "inteiro", 0.35])
		"roupa":
			for s: Array in who:
				for t: Array in Visual.OUTFIT:
					var v := Visual.base(s[1])
					v.merge({"outfit": t[0], "c_top": 0, "c_bottom": 0, "c_belt": 0, "p_top": 0, "p_bottom": 0}, true)
					o.append(["outfit_%s_%s" % [t[0], s[0]], v, "inteiro", 0.35])
		"cabeca", "rosto":
			for s: Array in who:
				for t: Array in (Visual.HEAD if g == "cabeca" else Visual.FACE):
					var v := Visual.base(s[1])
					v["head" if g == "cabeca" else "face"] = t[0]
					o.append(["%s_%s_%s" % ["head" if g == "cabeca" else "face", t[0], s[0]], v, "busto", 0.45])
		"pano":
			for i in Visual.PAT.size():
				var v := Visual.base("kenji")
				v.merge({"c_top": 3, "p_top": i}, true)
				o.append(["pat_%d" % i, v, "peito", 0.30])
		"espada":
			for i in Visual.SWORDS.size():
				o.append(["model_%d" % i, {"model": i}, "ajusta", 0.0])
		"tamanho":
			for i in Arsenal.LENGTHS.size():
				o.append(["length_%d" % i, {"length": i}, "igual", 0.0])
		"peso":
			for i in Arsenal.WEIGHTS.size():
				o.append(["weight_%d" % i, {"weight": i}, "lamina", 0.0])
		"aco":
			for i in Visual.FINISH.size():
				o.append(["finish_%d" % i, {"finish": i}, "lamina", 0.0])
		"guarda":
			for t: Array in Visual.TSUBA:
				o.append(["tsuba_" + t[0], {"tsuba": t[0], "metal": 1 if t[0] != "" else 0}, "guarda", 0.0])
		"abertura": # a espada que corta a cortina: --resolution 2000x360
			o.append(["lamina", {"model": 0, "tsuba": "flor", "metal": 1, "finish": 0}, "deitada", 0.0])
		"metal":
			for i in Visual.METAL.size():
				o.append(["metal_%d" % i, {"tsuba": "flor", "metal": i}, "guarda", 0.0])
	return o


func _ready() -> void:
	RenderingServer.render_loop_enabled = false # usar com --fixed-fps
	var a := OS.get_cmdline_user_args()
	load("res://real/quality.gd").apply(get_tree(), 2)
	Clima.hold = 3
	seed(7)
	var d: Node3D = load("res://real/duel.gd").new()
	add_child(d)
	var b := Visual.build(Visual.base("kenji"))
	d.start(b, b, "inicio", 1, true, 7)
	d.process_mode = Node.PROCESS_MODE_DISABLED
	# estudio: some o lugar, fica a luz; o fundo sai transparente e tools/real/cartoes.py poe o dele
	get_viewport().transparent_bg = true
	var cam: Camera3D = d.cam
	for g: String in a[1].split(","):
		for j: Array in _jobs(g):
			if a.size() > 2 and not a[2] in j[0]:
				continue
			var blade: Node3D = null
			var r: Node3D = d.rigs[0]
			if CAM.has(j[2]):
				d.recast(Visual.build(j[1]), b)
				r = d.rigs[0]
				r.calm = true
				r.rosto.hold = "CALMO" # sem piscar na hora da foto
				d.rigs[1].visible = false
				r.visible = true
				var near: bool = j[2] in ["busto", "cabeca"]
				for k in 50:
					d.sim.f[0].x = 0.0
					r.position = Vector3.ZERO
					r.rotation.y = j[3]
					r.animate(d.sim.f[0], 1.0, 1.0 / 60.0, 0.0)
					if d.pano:
						d.pano.run()
					if k % 10 == 0:
						await get_tree().process_frame
				var c: Array = CAM[j[2]]
				var up := 0.0
				var side: float = (r.skel.global_transform * r.skel.get_bone_global_pose(r.ids.Head).origin).x
				if near: # a cabeca sempre no mesmo lugar da foto
					up = (r.skel.global_transform * r.skel.get_bone_global_pose(r.ids.Head).origin).y - 1.50
				cam.fov = c[3]
				cam.position = Vector3(side, c[0] + up, c[1])
				cam.look_at(Vector3(side, c[2] + up, 0.0))
			else:
				var v := Visual.base("kenji")
				v.merge(j[1], true)
				for x in d.rigs:
					x.visible = false
				var hold: ShaderMaterial = r.steel
				blade = r._blade(v)
				r.steel = hold
				d.add_child(blade)
				var l: float = blade.get_meta("tip")
				var y := Vector3(0.20, 0.98, 0.0).normalized()
				if j[2] == "guarda":
					y = Vector3(0.18, 0.80, -0.57).normalized()
				blade.basis = Basis(y, 0.55 if j[2] != "guarda" else 0.2) * Basis(y.cross(Vector3.BACK).normalized(), y, y.cross(Vector3.BACK).normalized().cross(y))
				if j[2] == "deitada":
					y = Vector3.LEFT
					blade.basis = Basis(y, 0.16) * Basis(Vector3.UP, y, Vector3.UP.cross(y))
				var mid := Vector3(0, 1.35, 0.9)
				match j[2]:
					"ajusta": blade.position = mid - y * (l - 0.29) * 0.5; cam.fov = rad_to_deg(2.0 * atan((l + 0.29) * 0.56 / 2.6))
					"deitada": blade.position = mid - y * (l - 0.29) * 0.5; cam.fov = rad_to_deg(2.0 * atan((l + 0.29) * 0.5 * 1.04 / 2.6 * 360.0 / 2000.0))
					"igual": blade.position = mid - y * 0.44; cam.fov = rad_to_deg(2.0 * atan(0.80 / 2.6))
					"lamina": blade.position = mid - y * 0.22; cam.fov = 8.5
					"guarda": blade.position = mid - y * 0.02; cam.fov = 6.6
				cam.position = mid + Vector3(0, 0, 2.6)
				cam.look_at(mid)
			cam.h_offset = 0.0
			d.arena._process(1.0 / 60.0)
			for x: Node in d.arena.find_children("*", "GeometryInstance3D", true, false):
				x.visible = false
			d.arena.env.background_mode = Environment.BG_CLEAR_COLOR
			d.arena.env.fog_enabled = false
			RenderingServer.render_loop_enabled = true
			for i in 3:
				await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a[0], j[0]])
			print("foto ", j[0], " ", r.rosto.put if CAM.has(j[2]) else "", r.rosto.gaze if CAM.has(j[2]) else "")
			RenderingServer.render_loop_enabled = false
			if blade:
				blade.queue_free()
	OS.kill(OS.get_process_id()) # sair do jeito normal trava com o desenho parado

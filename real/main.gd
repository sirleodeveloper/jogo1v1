extends Node
## Teste realista: um duelo so', com medidor de quadros e tres niveis de imagem.

const Save = preload("res://game/save.gd")
const Audio = preload("res://game/audio.gd")
const Duel = preload("res://real/duel.gd")
const Field = preload("res://real/arena.gd")
const Hud = preload("res://ui/hud.gd")
const Touch = preload("res://ui/touch.gd")
const Kit = preload("res://ui/kit.gd")
const KATANA := {"blade": "katana", "length": 2, "weight": 2, "guard": 0, "hilt": 2, "pommel": 0, "metal": 1, "fitting": 0, "wrap": 0, "engrave": 0, "ink": 0, "scab": 2, "weave": 0, "drawing": ""}
const CFG := "user://real.json"
const LEVELS := [["Leve", 0.60, 0.45, 0], ["Média", 0.80, 0.75, 1], ["Alta", 1.0, 1.0, 1]] ## nome, nitidez, capim, suavizacao

var audio: Node
var layer := CanvasLayer.new()
var ui := Control.new()
var duel: Node3D
var fade := ColorRect.new()
var fps := Label.new()
var pausebox: Control
var cfg := {"level": 2, "auto": true, "side": 0}
var t := 0.0
var n := 0
var low := 0
var home := true
var spin := 0.0


func _ready() -> void:
	randomize()
	Save.load_all()
	if FileAccess.file_exists(CFG):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG))
		if v is Dictionary:
			cfg.merge(v, true)
	cfg.level = clampi(int(cfg.level), 0, 2)
	cfg.side = clampi(int(cfg.side), 0, 1)
	audio = Audio.new()
	add_child(audio)
	add_child(layer)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.theme = Kit.theme()
	layer.add_child(ui)
	var top := CanvasLayer.new()
	top.layer = 10
	add_child(top)
	fade.color = Color(0.03, 0.028, 0.03)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(fade)
	fps.position = Vector2(24, 8)
	fps.add_theme_font_size_override("font_size", 18)
	fps.add_theme_color_override("font_color", Color(1, 1, 1, 0.75))
	fps.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	fps.add_theme_constant_override("outline_size", 5)
	top.add_child(fps)
	Engine.max_fps = 60
	apply()
	menu()
	var f := FileAccess.open("user://update_ok", FileAccess.WRITE) # a abertura deu certo
	if f:
		f.store_string("ok")


func apply() -> void:
	var l: Array = LEVELS[cfg.level]
	var h := mini(DisplayServer.window_get_size().x, DisplayServer.window_get_size().y)
	var v := get_tree().root
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	v.scaling_3d_scale = minf(1.0, 1080.0 / maxf(1.0, h)) * l[1]
	v.msaa_3d = Viewport.MSAA_2X if l[3] else Viewport.MSAA_DISABLED
	Field.density = l[2]
	get_tree().call_group("reeds", "thin")


func _store() -> void:
	var f := FileAccess.open(CFG, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(cfg))


func _clear() -> void:
	for c in ui.get_children():
		c.queue_free()
	pausebox = null
	if duel:
		duel.queue_free()
		duel = null


func _cut(cb: Callable) -> void:
	get_tree().paused = false
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.20)
	tw.tween_callback(cb)
	tw.tween_interval(0.10)
	tw.tween_property(fade, "color:a", 0.0, 0.45)


func _btn(txt: String, cb: Callable, w := 300.0) -> Button:
	return Kit.button(txt, func() -> void:
		audio.play("ui_tap", 0.6)
		cb.call(), true, int(w))


func _world(training := false) -> void:
	_clear()
	duel = Duel.new()
	duel.audio = null
	add_child(duel)
	var a := {"sword": KATANA.duplicate(), "style": "rio", "look": {}, "real": ["ronin", "samurai"][cfg.side]}
	var b := {"sword": KATANA.duplicate(), "style": "pedra", "look": {}, "real": ["samurai", "ronin"][cfg.side]}
	duel.start(a, b, "capim", 1, training, randi())


func menu() -> void:
	_cut(func() -> void:
		home = true
		_world(true)
		duel.set_process(false)
		for r in duel.rigs:
			r.calm = true
		audio.set_music("")
		audio.set_ambience("amb_capim", 0.6)
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
		v.offset_left = 90
		v.offset_top = -210
		v.add_theme_constant_override("separation", 14)
		ui.add_child(v)
		v.add_child(Kit.label("Um Golpe", 64, Kit.CREAM, true))
		var sub := Kit.label("Teste de gráfico realista", 24)
		sub.add_theme_color_override("font_outline_color", Color(0.10, 0.07, 0.05, 0.75))
		sub.add_theme_constant_override("outline_size", 7)
		v.add_child(sub)
		if RenderingServer.get_current_rendering_method() == "gl_compatibility":
			v.add_child(Kit.label("Este celular não tem Vulkan: a imagem sai simplificada.", 20))
		v.add_child(_btn("LUTAR", fight))
		var who := _btn("", func() -> void: pass)
		var name_ := func() -> String: return "Você: %s" % ["Ronin", "Samurai"][cfg.side]
		who.text = name_.call()
		who.pressed.connect(func() -> void:
			cfg.side = 1 - cfg.side
			_store()
			who.text = name_.call())
		v.add_child(who)
		var q := _btn("", func() -> void: pass)
		q.text = "Imagem: %s" % LEVELS[cfg.level][0]
		q.pressed.connect(func() -> void:
			cfg.level = (cfg.level + 1) % 3
			cfg.auto = false
			_store()
			apply()
			q.text = "Imagem: %s" % LEVELS[cfg.level][0])
		v.add_child(q))


func fight() -> void:
	_cut(func() -> void:
		home = false
		_world()
		duel.audio = audio
		var hud := Hud.new()
		hud.names = ["Você", "Rival"]
		hud.sim = duel.sim
		var touch := Touch.new()
		ui.add_child(touch)
		ui.add_child(hud)
		duel.hud = hud
		duel.touch = touch
		duel.player_input = touch.read
		duel.finished.connect(_result)
		var b := Kit.button("II", func() -> void: _pause(), false, 64)
		b.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		b.position += Vector2(-32, 8)
		b.custom_minimum_size.y = 44
		ui.add_child(b)
		audio.refresh())


func _box(title: String) -> VBoxContainer:
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.03, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.add_child(dim)
	dim.add_child(c)
	pausebox = dim
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	c.add_child(v)
	var l := Kit.label(title, 52, Kit.CREAM, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	return v


func _pause() -> void:
	if pausebox or home:
		return
	get_tree().paused = true
	var v := _box("Pausa")
	v.add_child(_btn("Continuar", func() -> void:
		get_tree().paused = false
		pausebox.queue_free()
		pausebox = null))
	v.add_child(_btn("Menu", menu))


func _result(w: int) -> void:
	duel.touch.visible = false
	var v := _box("Você venceu" if w == 0 else "Você caiu")
	v.add_child(_btn("De novo", fight))
	v.add_child(_btn("Menu", menu))


func _notification(w: int) -> void:
	if w in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_GO_BACK_REQUEST]:
		if home and w == NOTIFICATION_WM_GO_BACK_REQUEST:
			get_tree().quit()
		elif not home and (w == NOTIFICATION_WM_GO_BACK_REQUEST or OS.has_feature("mobile")):
			_pause()


func _process(d: float) -> void:
	if home and duel: # vitrine: os dois parados no vento, camera que passeia devagar
		spin += d
		for i in 2:
			duel.sim.f[i].x = [-0.15, 1.75][i]
			duel.rigs[i].position = Vector3(duel.sim.f[i].x, 0, [0.25, -0.2][i])
			duel.rigs[i].rotation.y = [0.55, -0.75][i]
			duel.rigs[i].animate(duel.sim.f[i], 1.0, d, 0.0)
		var c: Camera3D = duel.cam
		c.fov = 30
		c.position = Vector3(0.15 + sin(spin * 0.15) * 0.25, 1.25, 4.6)
		c.look_at(Vector3(-0.15, 1.10, 0))
		duel.arena.contact(duel.rigs)
	t += d
	n += 1
	if t < 1.0:
		return
	var f := n / t
	fps.text = "%d fps  %s" % [roundi(f), LEVELS[cfg.level][0]]
	# o celular nao acompanha: desce um nivel sozinho
	low = low + 1 if f < 45.0 and OS.has_feature("mobile") and cfg.auto and fade.color.a < 0.1 else 0
	t = 0.0
	n = 0
	if low >= 4 and cfg.level > 0:
		low = 0
		cfg.level -= 1
		_store()
		apply()

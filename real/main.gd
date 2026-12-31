extends Node
## Teste realista: um duelo so', com medidor de quadros e tres niveis de imagem.

const Save = preload("res://game/save.gd")
const Audio = preload("res://game/audio.gd")
const Duel = preload("res://real/duel.gd")
const Hud = preload("res://ui/hud.gd")
const Touch = preload("res://ui/touch.gd")
const Kit = preload("res://ui/kit.gd")
const KATANA := {"blade": "katana", "length": 2, "weight": 2, "guard": 0, "hilt": 2, "pommel": 0, "metal": 1, "fitting": 0, "wrap": 0, "engrave": 0, "ink": 0, "scab": 2, "weave": 0, "drawing": ""}
const Clock = preload("res://real/clock.gd")
const Atualiza = preload("res://real/atualiza.gd")
const CFG := "user://real.json"
const Quality = preload("res://real/quality.gd")
const Clima = preload("res://real/clima.gd")
const Lugares = preload("res://real/lugares.gd")

var audio: Node
var layer := CanvasLayer.new()
var ui := Control.new()
var duel: Node3D
var fade := ColorRect.new()
var fps := Label.new()
var pausebox: Control
var cfg := {"level": 3, "auto": true, "side": 0, "res": 1.0, "cap": 1.0, "hour": -1, "place": "campo"}
var t := 0.0
var n := 0
var low := 0
var gpu := 0.0
var cpu := 0.0
var goal := 60.0
var pending := false
var high := 0 ## segundos seguidos com folga
var clock := Clock.new()
var fresh := Atualiza.new() ## baixa a proxima versao com o jogo aberto
var home := true
var spin := 0.0
var force := {} ## so' para fotos de trabalho: vale por cima do que esta' guardado


func _ready() -> void:
	randomize()
	Save.load_all()
	if FileAccess.file_exists(CFG):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG))
		if v is Dictionary:
			cfg.merge(v, true)
	if int(cfg.get("v", 0)) < 5: # cada lugar tem o seu peso: a nitidez passa a ser medida e guardada por lugar
		cfg.merge({"level": 3, "auto": true, "v": 5, "calm": false, "by": {}}, true)
	cfg.merge(force, true)
	cfg.level = clampi(int(cfg.level), 0, 3)
	cfg.side = clampi(int(cfg.side), 0, 1)
	cfg.hour = clampi(int(cfg.hour), -1, Clima.HOURS.size() - 1)
	Clima.hold = cfg.hour
	if not Lugares.ALL.has(cfg.place):
		cfg.place = "campo"
	_tune()
	add_child(clock)
	add_child(fresh)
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
	fps.position = Vector2(34, 112) # embaixo da barra de folego e dos avisos de ferimento
	fps.add_theme_font_size_override("font_size", 18)
	fps.add_theme_color_override("font_color", Color(1, 1, 1, 0.75))
	fps.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	fps.add_theme_constant_override("outline_size", 5)
	top.add_child(fps)
	_beat()
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	apply()
	menu()
	var f := FileAccess.open("user://update_ok", FileAccess.WRITE) # a abertura deu certo
	if f:
		f.store_string("ok")


## Nitidez deste lugar neste nivel; lugar novo comeca num ponto seguro.
func _tune() -> void:
	var a: Array = cfg.by.get("%s%d" % [cfg.place, cfg.level], [0.70 if cfg.level > 1 else 1.0, 1.0])
	if not force.has("res"):
		cfg.res = float(a[0])
		cfg.cap = float(a[1])


func apply() -> void:
	Quality.res = clampf(cfg.res, 0.55, 1.0)
	Quality.apply(get_tree(), cfg.level)


func _store() -> void:
	cfg.by["%s%d" % [cfg.place, cfg.level]] = [cfg.res, cfg.cap]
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
	tw.tween_callback(_settle)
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
	duel.start(a, b, cfg.place, 1, training, randi())


func menu() -> void:
	fps.position = Vector2(34, 6)
	_cut(func() -> void:
		home = true
		_world(true)
		duel.set_process(false)
		for r in duel.rigs:
			r.calm = true
		audio.set_music("")
		audio.set_ambience(Lugares.now().amb, 0.6)
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
		v.offset_left = 90
		v.offset_top = -280
		v.add_theme_constant_override("separation", 14)
		ui.add_child(v)
		v.add_child(Kit.label("Um Golpe", 64, Kit.CREAM, true))
		var sub := Kit.label("Teste de gráfico realista · %s" % fresh.title(), 24)
		fresh.label = sub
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
		q.text = "Imagem: %s" % Quality.LEVELS[cfg.level].name
		q.pressed.connect(func() -> void:
			cfg.level = (cfg.level + 1) % 4
			cfg.auto = false
			_tune()
			cfg.calm = false
			_beat()
			_store()
			pending = true # troca com a tela escura
			menu())
		v.add_child(q)
		var p := _btn("", func() -> void: pass)
		p.text = "Lugar: %s" % Lugares.now().name
		p.pressed.connect(func() -> void:
			cfg.place = Lugares.ORDER[(Lugares.ORDER.find(cfg.place) + 1) % Lugares.ORDER.size()]
			_tune()
			pending = true
			_store()
			menu())
		v.add_child(p)
		var h := _btn("", func() -> void: pass)
		h.text = "Luz do dia: %s" % Clima.names()[cfg.hour + 1]
		h.pressed.connect(func() -> void:
			cfg.hour = -1 if cfg.hour >= Clima.HOURS.size() - 1 else cfg.hour + 1
			_store()
			h.text = "Luz do dia: %s" % Clima.names()[cfg.hour + 1]
			Clima.go(cfg.hour))
		v.add_child(h))


func fight() -> void:
	fps.position = Vector2(34, 112)
	_cut(func() -> void:
		home = false
		Clima.skip(0.35) # cada luta pega outro pedaco do dia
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
	_govern(d)


## Quadros que dividem certo a taxa da tela: 60 em 60 e 120 Hz, 72 em 144. Pedir 60 numa tela de 144 Hz pode virar 48.
func _beat() -> void:
	var hz := DisplayServer.screen_get_refresh_rate()
	goal = 60.0
	if hz > 61.0 and not cfg.get("calm", false):
		goal = hz / floorf(hz / 60.0)
		if goal > 75.0:
			goal = 60.0
	Engine.max_fps = roundi(goal)


## Segura os 60: se o video nao acompanha, tira nitidez (nunca efeito); se sobra folga, devolve. So' troca com a tela escura.
## 'cap' guarda a nitidez que ja' falhou, para nao ficar indo e voltando.
func _govern(d: float) -> void:
	if d > 0.5 or get_tree().paused:
		clock.sum = 0.0
		return
	var id := get_viewport().get_viewport_rid()
	gpu += RenderingServer.viewport_get_measured_render_time_gpu(id)
	cpu += RenderingServer.viewport_get_measured_render_time_cpu(id) + RenderingServer.get_frame_setup_time_cpu()
	t += d
	n += 1
	if t < 1.0:
		return
	var f := n / t
	var g := gpu / n
	cpu += clock.sum
	clock.sum = 0.0
	fps.text = "%d fps  %s %d%%\nvídeo %.1f ms  jogo %.1f ms  tela %d Hz" % [roundi(f), Quality.LEVELS[cfg.level].name, roundi(get_viewport().scaling_3d_scale * 100.0), g, cpu / n, maxi(0, roundi(DisplayServer.screen_get_refresh_rate()))]
	t = 0.0
	n = 0
	gpu = 0.0
	cpu = 0.0
	if not OS.has_feature("mobile") or fade.color.a > 0.05:
		return
	if home: # a vitrine e' mais leve que a luta: nao serve de medida
		return
	high = high + 1 if f >= goal * 0.975 and g < 740.0 / goal else 0
	low = low + (2 if f < goal * 0.85 else 1) if f < goal * 0.95 else maxi(0, low - 1)
	if pending:
		return
	if high >= 12 and cfg.res + 0.05 < float(cfg.cap):
		high = 0
		low = 0
		# a placa baixa a propria velocidade quando sobra folga: o tempo lido e' um teto, entao sobe um degrau por vez
		cfg.res = minf(cfg.res + 0.06, float(cfg.cap) - 0.03 if cfg.cap < 1.0 else 1.0)
		pending = true
		_store()
		return
	if low < 4:
		return
	low = 0
	var res: float = cfg.res
	if res > 0.56:
		cfg.cap = minf(float(cfg.cap), res)
		# o custo do video segue o numero de pontos: ja' desce para onde deve caber
		var want := res * sqrt(0.75 * 1000.0 / goal / g) if g > 1.0 else res - 0.08 # o pano e o resto do video nao entram na medida: 12,5 ms lidos sao 16 de verdade
		cfg.res = maxf(0.55, clampf(want, res - 0.22, res - 0.05))
		pending = true
	elif goal > 61.0:
		cfg.calm = true
		_beat()
	elif cfg.auto and cfg.level > 0:
		cfg.level -= 1
		_tune()
		pending = true
	_store()


## Chamado com a tela escura.
func _settle() -> void:
	if pending:
		pending = false
		low = 0
		apply()

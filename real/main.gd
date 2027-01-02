extends Node
## ONE HIT FINISH: menu, treino, personalizacao, configuracoes e a luta. As telas estao em real/telas.gd.

const Save = preload("res://game/save.gd")
const Audio = preload("res://game/audio.gd")
const Duel = preload("res://real/duel.gd")
const Hud = preload("res://ui/hud.gd")
const Touch = preload("res://ui/touch.gd")
const Kit = preload("res://ui/kit.gd")
const Visual = preload("res://real/visual.gd")
const KATANA = Visual.KATANA
const Telas = preload("res://real/telas.gd")
const Fino = preload("res://ui/fino.gd")
const Bot = preload("res://sim/bot.gd")
const Clock = preload("res://real/clock.gd")
const Atualiza = preload("res://real/atualiza.gd")
const CFG := "user://real.json"
const Quality = preload("res://real/quality.gd")
const Clima = preload("res://real/clima.gd")
const Lugares = preload("res://real/lugares.gd")
const Modos = preload("res://real/modos.gd")
const Extras = preload("res://real/extras.gd")
const Abertura = preload("res://real/abertura.gd")

var audio: Node
const Janela = preload("res://real/janela.gd")
var win := Janela.new() ## o 3D mora aqui dentro
var layer := CanvasLayer.new()
var ui := Control.new()
var duel: Node3D
var fade := ColorRect.new()
var fps := Label.new()
var pausebox: Control
var cfg := {"level": 2, "auto": true, "res": 1.0, "cap": 1.0, "place": "campo", "bot": 1, "fps": true, "mode": "tres"}
var me := {} ## a aparencia do jogador
var foe := {}
var telas: Telas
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
var streak := 0 ## modo Continuo: lutas vencidas em seguida
var spin := 0.0
var force := {} ## so' para fotos de trabalho: vale por cima do que esta' guardado


func _ready() -> void:
	randomize()
	Save.load_all()
	Extras.mount() # antes de tudo: os lugares do segundo pacote
	if FileAccess.file_exists(CFG):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG))
		if v is Dictionary:
			cfg.merge(v, true)
	if int(cfg.get("v", 0)) < 5: # cada lugar tem o seu peso: a nitidez passa a ser medida e guardada por lugar
		cfg.merge({"level": 3, "auto": true, "v": 5, "calm": false, "by": {}}, true)
	if int(cfg.v) < 6: # agora sao tres niveis: Baixo, Medio e Alto
		var by := {}
		for k: String in cfg.by:
			if k.ends_with("0") or k.ends_with("3"):
				by[k.left(-1) + ("0" if k.ends_with("0") else "2")] = cfg.by[k]
		cfg.merge({"level": [0, 1, 1, 2][clampi(int(cfg.level), 0, 3)], "by": by, "v": 6}, true)
	if int(cfg.v) < 7: # bordas e texturas novas pesam diferente: a medida de cada lugar recomeca
		cfg.merge({"by": {}, "v": 7}, true)
	if int(cfg.v) < 8: # janela e bordas ficaram mais leves: mede de novo, senao a nitidez baixa da 0.13 ficaria guardada
		cfg.merge({"by": {}, "v": 8}, true)
	if int(cfg.v) < 9: # a roupa da 0.17 pesava o dobro e derrubou a nitidez guardada: mede de novo
		cfg.merge({"level": 2, "by": {}, "v": 9}, true) # e o regulador pode ter descido o nivel sozinho
	cfg.merge(force, true)
	cfg.level = clampi(int(cfg.level), 0, Quality.LEVELS.size() - 1)
	cfg.bot = clampi(int(cfg.bot), 0, Bot.LEVELS.size() - 1)
	Clima.hold = int(force.get("hour", -1)) # so' as fotos de trabalho param a hora; no jogo ela e' sorteada
	if not cfg.place in Lugares.ORDER and not force.has("place"):
		cfg.place = "campo"
	cfg.mode = Modos.of(str(cfg.mode)).id
	var v0: Variant = Save.data.get("visual")
	me = Visual.fix(v0) if v0 is Dictionary else Visual.base("tadao" if int(cfg.get("side", 0)) == 1 else "kenji")
	me.merge(force.get("visual", {}), true)
	foe = Visual.base("aiko")
	_tune()
	add_child(clock)
	add_child(fresh)
	audio = Audio.new()
	add_child(audio)
	var back := CanvasLayer.new()
	back.layer = -5
	add_child(back)
	back.add_child(win)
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
	fps.visible = false
	_beat()
	RenderingServer.viewport_set_measure_render_time(win.box.get_viewport_rid(), true)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	apply()
	get_tree().root.size_changed.connect(apply) # celular que dobra, tela dividida, janela no computador
	if force.is_empty():
		_opening(top)
	else:
		menu()
	var f := FileAccess.open("user://update_ok", FileAccess.WRITE) # a abertura deu certo
	if f:
		f.store_string("ok")


## O nome do jogo, o corte da espada e o menu por tras (real/abertura.gd).
func _opening(top: CanvasLayer) -> void:
	var a := Abertura.new()
	a.audio = audio
	top.add_child(a)
	await a.shown
	menu()
	while telas == null or telas.warm > 0 or fade.color.a > 0.01: # o 3D do menu se prepara escondido
		await get_tree().process_frame
	a.go = true


## Nitidez deste lugar neste nivel; lugar novo comeca num ponto seguro.
func _tune() -> void:
	var a: Array = cfg.by.get("%s%d" % [cfg.place, cfg.level], [0.70 if cfg.level > 0 else 1.0, 1.0])
	if not force.has("res"):
		cfg.res = float(a[0])
		cfg.cap = float(a[1])


func apply() -> void:
	Quality.res = clampf(cfg.res, 0.55, 1.0)
	Quality.apply(get_tree(), cfg.level, win)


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


func _world(a: Dictionary, b: Dictionary, where: String, training := false) -> void:
	_clear()
	duel = Duel.new()
	if not training:
		duel.mode = Modos.of(cfg.mode)
	duel.audio = null
	win.box.render_target_update_mode = SubViewport.UPDATE_ALWAYS # o menu desliga quando o quadro cobre tudo
	win.box.add_child(duel)
	duel.start(a, b, where, cfg.bot, training, randi())


## A cena do menu: o campo na bruma.
func menu(page := "") -> void:
	fps.visible = false
	_cut(func() -> void:
		home = true
		Clima.scene = Clima.BRUMA
		_world(Visual.build(me), Visual.build(foe), "inicio", true)
		duel.set_process(false)
		for r in duel.rigs:
			r.calm = true
		audio.set_music("")
		audio.place(Lugares.sound()[0], Lugares.sound()[1])
		audio.room(Lugares.sound()[2])
		telas = Telas.new()
		telas.main = self
		ui.add_child(telas)
		telas.open(page))


func keep() -> void:
	Save.data.visual = me
	Save.store()


## on: o modo Continuo emendando na proxima luta.
func fight(on := false) -> void:
	if not on:
		streak = 0
	if not Extras.ready(cfg.place):
		cfg.place = "campo"
		_tune()
	fps.position = Vector2(34, 112)
	fps.visible = cfg.fps
	_cut(func() -> void:
		home = false
		Clima.draw()
		var lv := int(cfg.bot)
		foe = force.get("rival", Visual.rival(lv, randi()))
		var mode := Modos.of(cfg.mode)
		var mix: bool = mode.get("mix", false)
		_world(Visual.build(Visual.any_sword(me) if mix else me), Visual.build(Visual.any_sword(foe) if mix else foe), cfg.place)
		if mode.get("chain", false):
			duel.entry = ["Luta %d" % (streak + 1), str(Visual.who(foe).name)]
		elif mode.get("lethal", false):
			duel.entry = ["Um golpe", "qualquer acerto é fatal"]
		duel.audio = audio
		var hud := Hud.new()
		hud.names = ["Você", Visual.who(foe).name]
		hud.sim = duel.sim
		hud.tag = ("Contínuo   %d" % streak) if mode.get("chain", false) else ("" if mode.id == "tres" else str(mode.name))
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
		audio.place(Lugares.sound()[0], Lugares.sound()[1])
		audio.room(Lugares.sound()[2]))


func _box(title: String) -> VBoxContainer:
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.028, 0.038, 0.050, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.add_child(dim)
	dim.add_child(c)
	pausebox = dim
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	c.add_child(v)
	var l := Fino.label(title.to_upper(), 58, Color("e3e4e5"), false, 5)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	return v


func _opt(txt: String, cb: Callable) -> Button:
	var b := Fino.word(txt.to_upper(), func() -> void:
		audio.play("m_toque", 0.7)
		cb.call(), 40, 84)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	return b


func _pause() -> void:
	if pausebox or home:
		return
	get_tree().paused = true
	var v := _box("Pausa")
	v.add_child(_opt("Continuar", func() -> void:
		get_tree().paused = false
		pausebox.queue_free()
		pausebox = null))
	v.add_child(_opt("Menu", menu))


func _result(w: int) -> void:
	duel.touch.visible = false
	var chain: bool = Modos.of(cfg.mode).get("chain", false)
	if chain and w == 0:
		streak += 1
		fight(true)
		return
	var v := _box("Você venceu" if w == 0 else "Você caiu")
	if chain:
		var k := str(int(cfg.bot))
		var best := int(Save.data.best.get(k, 0))
		if streak > best:
			Save.data.best[k] = streak
			Save.store()
		for t: String in ["%d %s em seguida" % [streak, "vitória" if streak == 1 else "vitórias"], "Novo recorde" if streak > best else "Recorde no %s: %d" % [Bot.LEVELS[cfg.bot].name, best]]:
			var l := Fino.label(t, 30, Fino.TEXT if t.ends_with("seguida") else Fino.DIM)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(l)
	v.add_child(_opt("De novo", fight))
	v.add_child(_opt("Menu", menu))


func _notification(w: int) -> void:
	if w in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_GO_BACK_REQUEST]:
		if home and w == NOTIFICATION_WM_GO_BACK_REQUEST:
			if telas == null or not is_instance_valid(telas) or not telas.back():
				get_tree().quit()
		elif not home and (w == NOTIFICATION_WM_GO_BACK_REQUEST or OS.has_feature("mobile")):
			_pause()


func _process(d: float) -> void:
	if home and duel and is_instance_valid(telas):
		telas.scene(d)
	elif duel and is_instance_valid(duel) and duel.arena:
		audio.gust = duel.arena.gust
		audio.pour = duel.arena.pour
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
	var id := win.box.get_viewport_rid()
	var top := get_viewport().get_viewport_rid() # a interface e a ampliacao tambem contam
	gpu += RenderingServer.viewport_get_measured_render_time_gpu(id) + RenderingServer.viewport_get_measured_render_time_gpu(top)
	cpu += RenderingServer.viewport_get_measured_render_time_cpu(id) + RenderingServer.viewport_get_measured_render_time_cpu(top) + RenderingServer.get_frame_setup_time_cpu()
	t += d
	n += 1
	if t < 1.0:
		return
	var f := n / t
	var g := gpu / n
	cpu += clock.sum
	clock.sum = 0.0
	fps.text = "%d fps  %s %d%%\nvídeo %.1f ms  jogo %.1f ms  tela %d Hz" % [roundi(f), Quality.LEVELS[cfg.level].name, roundi(Quality.scale * 100.0), g, cpu / n, maxi(0, roundi(DisplayServer.screen_get_refresh_rate()))]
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

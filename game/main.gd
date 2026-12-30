extends Node
## Telas do jogo e passagem entre elas.

const Save = preload("res://game/save.gd")
const Audio = preload("res://game/audio.gd")
const Rivals = preload("res://game/rivals.gd")
const Arsenal = preload("res://sim/arsenal.gd")
const Sim = preload("res://sim/duel_sim.gd")
const Bot = preload("res://sim/bot.gd")
const Kit = preload("res://ui/kit.gd")
const Bars = preload("res://ui/bars.gd")
const Touch = preload("res://ui/touch.gd")
const Hud = preload("res://ui/hud.gd")
const Arena = preload("res://view/arena.gd")
const Pace = preload("res://game/pace.gd")
const Diary = preload("res://game/diary.gd")
const Rig = preload("res://view/fighter_rig.gd")
const SwordMesh = preload("res://view/sword_mesh.gd")
const DuelView = preload("res://view/duel_view.gd")

const STAGE := "lirios" ## lugar do menu
const NAMES := ["Iara", "Caio", "Noa", "Rui", "Lia", "Davi", "Zuri", "Téo", "Maia", "Otto", "Inês", "Kenzo"]

var audio: Node
var layer := CanvasLayer.new()
var ui: Control
var world: Node3D
var stage: Dictionary = {} ## peças 3D do menu
var duel: DuelView
var last_setup := {}
var screen := ""
var inset := 0.0
var paused := false
var cam_to := {"pos": Vector3(0, 1.3, 5.2), "look": Vector3(0, 1.0, 0)}
var cam_look := Vector3(0, 1.0, 0)
var fade: ColorRect
var pace: Pace
var diary := Diary.new()


func _ready() -> void:
	randomize()
	Save.load_all()
	pace = Pace.new()
	add_child(pace)
	add_child(diary)
	diary.start(version_name())
	audio = Audio.new()
	add_child(audio)
	add_child(layer)
	var fl := CanvasLayer.new()
	fl.layer = 10
	add_child(fl)
	fade = ColorRect.new()
	fade.color = Color(0.045, 0.043, 0.048)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fl.add_child(fade)
	get_tree().root.size_changed.connect(_safe)
	_safe()
	menu()
	_open()
	# avisa o atualizador que esta versão abriu direito
	await get_tree().create_timer(0.4).timeout
	var f := FileAccess.open("user://update_ok", FileAccess.WRITE)
	if f:
		f.store_string("ok")
		print("jogo aberto, versao ", version_name())


func _safe() -> void:
	inset = 0.0
	if OS.has_feature("mobile"):
		var win := DisplayServer.window_get_size()
		var r := DisplayServer.get_display_safe_area()
		if win.x > 0:
			var k := get_viewport().get_visible_rect().size.x / win.x
			inset = clampf(maxf(r.position.x, win.x - r.end.x) * k, 0.0, 90.0)


func _open() -> void:
	var t := create_tween()
	t.tween_property(fade, "color:a", 0.0, 0.35)
	t.tween_callback(fade.hide)


func _cut(cb: Callable) -> void:
	fade.show()
	var t := create_tween()
	t.tween_property(fade, "color:a", 1.0, 0.22)
	await t.finished
	pace.settle()
	cb.call()
	# espera o lugar novo assentar atrás do escuro: carregar e preparar materiais não vira tranco na luta
	for i in 8:
		await get_tree().process_frame
	_open()


func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()
	elif w == NOTIFICATION_APPLICATION_PAUSED or w == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if duel and OS.has_feature("mobile"):
			_pause(true)


func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and not e.is_echo() and e is InputEventKey and e.physical_keycode == KEY_ESCAPE:
		_back()


func _back() -> void:
	if duel:
		_pause(not paused)
	elif screen == "menu":
		get_tree().quit()
	else:
		Save.store()
		menu()


# ---------------------------------------------------------------- base das telas

func _clear_ui(name: String) -> void:
	screen = name
	diary.mark(name)
	if ui:
		ui.queue_free()
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.theme = Kit.theme()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	if name != "duel":
		var g := GradientTexture2D.new()
		g.gradient = Gradient.new()
		g.gradient.colors = PackedColorArray([Color(0.03, 0.03, 0.04, 0.80), Color(0.03, 0.03, 0.04, 0.0)])
		g.width = 256
		g.height = 4
		var veil := TextureRect.new()
		veil.texture = g
		veil.anchor_right = 0.72
		veil.anchor_bottom = 1.0
		veil.stretch_mode = TextureRect.STRETCH_SCALE
		veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.add_child(veil)


func _clear_world() -> void:
	if world:
		world.queue_free()
	world = null
	stage = {}
	duel = null


func _tap() -> void:
	audio.play("ui_tap", 0.6)


func _btn(txt: String, cb: Callable, big := false, w := 0) -> Button:
	return Kit.button(txt, func() -> void:
		_tap()
		cb.call(), big, w)


func _stage() -> void:
	if stage.is_empty():
		_clear_world()
		world = Node3D.new()
		add_child(world)
		var ar := Arena.new()
		world.add_child(ar)
		ar.build(STAGE)
		var cam := Camera3D.new()
		cam.fov = 34
		cam.position = cam_to.pos
		world.add_child(cam)
		cam.current = true
		var rig := Rig.new()
		world.add_child(rig)
		rig.calm = true
		var turn := Node3D.new()
		world.add_child(turn)
		turn.position = Vector3(0, 1.4, 2)
		turn.visible = false
		stage = {"rig": rig, "cam": cam, "turn": turn, "o": Sim.Fighter.new(), "yaw": 0.25, "auto": true, "arena": ar}
		_refresh_rig()
	audio.set_music("music_menu")
	audio.set_ambience("amb_" + STAGE)
	audio.refresh()


func _refresh_rig() -> void:
	var b := Save.build()
	stage.o.stats = Arsenal.stats(b.sword, b.style)
	stage.rig.setup(b)


func _refresh_sword() -> void:
	for c in stage.turn.get_children():
		c.queue_free()
	var s := SwordMesh.build(Save.data.sword)
	var tip: float = s.get_meta("tip")
	s.position = Vector3(0, -(tip - 0.16) * 0.5, 0)
	var piv := Node3D.new()
	piv.rotation = Vector3(0, 0, -1.12)
	piv.add_child(s)
	stage.turn.add_child(piv)


func _process(d: float) -> void:
	if stage.is_empty():
		return
	var cam: Camera3D = stage.cam
	var k := 1.0 - exp(-4.5 * d)
	cam.position = cam.position.lerp(cam_to.pos, k)
	cam_look = cam_look.lerp(cam_to.look, k)
	var t := Time.get_ticks_msec() * 0.001
	cam.look_at(cam_look + Vector3(sin(t * 0.4) * 0.02, cos(t * 0.33) * 0.015, 0))
	stage.o.t += 1
	stage.rig.rotation.y = lerp_angle(stage.rig.rotation.y, stage.yaw, k)
	stage.rig.animate(stage.o, 1.0, d)
	stage.arena.contact([stage.rig])
	stage.turn.rotation.y = sin(t * 0.7) * 0.7


func _show(pos: Vector3, look: Vector3, yaw: float, x := 1.25, calm := true) -> void:
	cam_to = {"pos": pos, "look": look}
	stage.yaw = yaw
	stage.rig.position.x = x
	stage.rig.feet_ready = false
	stage.rig.calm = calm
	stage.o.state = Sim.St.IDLE
	stage.turn.visible = false


func _header(title: String, sub := "") -> void:
	var v := VBoxContainer.new()
	v.position = Vector2(40 + inset, 22)
	v.add_theme_constant_override("separation", -4)
	v.add_child(Kit.label(title, 44, Kit.CREAM, true))
	if sub != "":
		var l := Kit.label(sub, 19, Kit.CREAM)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
		v.add_child(l)
	ui.add_child(v)
	var b := _btn("Voltar", func() -> void:
		Save.store()
		menu(), false, 120)
	b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	b.position += Vector2(-150 - inset, 24)
	ui.add_child(b)


func _panel(rect: Rect2) -> VBoxContainer:
	var p := PanelContainer.new()
	p.position = rect.position + Vector2(inset, 0)
	p.custom_minimum_size = rect.size
	ui.add_child(p)
	var v := VBoxContainer.new()
	p.add_child(v)
	return v


# ---------------------------------------------------------------- menu

func menu() -> void:
	if duel:
		_clear_world()
	_clear_ui("menu")
	_stage()
	_show(Vector3(0.1, 1.28, 4.3), Vector3(0.0, 1.05, 0), -0.35, 0.85)
	var v := VBoxContainer.new()
	v.position = Vector2(56 + inset, 40)
	v.add_theme_constant_override("separation", 9)
	ui.add_child(v)
	var t := Kit.label("Um Golpe", 88, Kit.CREAM, true)
	v.add_child(t)
	var s := Kit.label("Sem barra de vida. Quem acerta primeiro decide.", 21)
	s.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	v.add_child(s)
	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	v.add_child(gap)
	v.add_child(Kit.primary(_btn("Duelo rápido", quick, true, 330)))
	v.add_child(_btn("Jornada", journey, true, 330))
	v.add_child(_btn("Treino", training, true, 330))
	var h := HBoxContainer.new()
	for x in [["Espada", forge], ["Estilo", style_screen], ["Aparência", look_screen]]:
		h.add_child(_btn(x[0], x[1], false, 138))
	var g2 := Control.new()
	g2.custom_minimum_size.y = 6
	v.add_child(g2)
	v.add_child(h)
	var h2 := HBoxContainer.new()
	h2.add_child(_btn("Como lutar", help, false, 170))
	h2.add_child(_btn("Opções", options, false, 138))
	v.add_child(h2)
	var ver := Kit.label("v" + version_name(), 16, Color(Kit.CREAM, 0.7))
	ver.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.position += Vector2(-70 - inset, -34)
	ui.add_child(ver)
	if not Save.data.seen_help:
		Save.data.seen_help = true
		Save.store()
		help()


static func version_name() -> String:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://version.json"))
	return d.name if d is Dictionary else "?"


func help() -> void:
	_clear_ui("help")
	_stage()
	_header("Como lutar")
	var v := _panel(Rect2(40, 108, 1130, 0))
	for r in [
		["Andar", "O direcional é livre: ande para qualquer lado, devagar ou depressa. Dá para rodear o rival e sair da linha da estocada e do corte alto."],
		["Direção + atacar", "Para cima: corte alto, forte e lento. Para a frente: estocada, longa. Para baixo: corte nas pernas. Parado ou para trás: corte lateral."],
		["Bloquear", "Segure para defender em cima. Com a direção para baixo, defende as pernas. Custa fôlego."],
		["Aparar", "Aperte bloquear no instante do golpe. O rival fica aberto por um momento."],
		["Esquivar", "Para trás: recuo. Para a frente: avanço. Para o lado: escapa do corte alto e da estocada, mas não do corte lateral."],
		["Fintar", "Aperte bloquear logo depois de atacar para desistir do golpe."],
		["Fôlego", "Cansado, você anda e golpeia mais devagar. Abaixo da marca na barra, só dá para fazer uma ação por vez."],
		["Ferimento", "Golpe forte ou bem colocado mata na hora. O fraco corta: braço cortado bate mais devagar e mais fraco; perna cortada manca. Quem sangra perde fôlego aos poucos. O segundo golpe sempre decide."],
	]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 18)
		var a := Kit.label(r[0], 22, Kit.BLOOD, true)
		a.custom_minimum_size.x = 215
		a.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		var b := Kit.label(r[1], 20)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.x = 860
		h.add_child(a)
		h.add_child(b)
		v.add_child(h)


func options() -> void:
	_clear_ui("options")
	_stage()
	_header("Opções")
	var v := _panel(Rect2(40, 120, 520, 300))
	var pct := func(k: String) -> Callable: return func() -> String: return "%d%%" % roundi(Save.data[k] * 100)
	var chg := func(k: String) -> Callable:
		return func(d: int) -> void:
			Save.data[k] = clampf(snappedf(Save.data[k] + d * 0.1, 0.1), 0, 1)
			audio.refresh()
			_tap()
	v.add_child(Kit.stepper("Música", pct.call("music"), chg.call("music")))
	v.add_child(Kit.stepper("Sons", pct.call("sfx"), chg.call("sfx")))
	v.add_child(Kit.stepper("Vibração", func() -> String: return "Ligada" if Save.data.vibrate else "Desligada", func(_d: int) -> void:
		Save.data.vibrate = not Save.data.vibrate
		_tap()))
	v.add_child(Kit.stepper("Imagem", func() -> String: return "Automática" if Save.data.light else "Leve", func(_d: int) -> void:
		Save.data.light = 1 - Save.data.light
		Save.data.sharp = 1.0
		Save.data.calm_fps = false
		pace.auto = 1.0
		pace.apply()
		_tap()))
	v.add_child(_btn("Relatório de falhas", crash_report, false, 260))
	v.add_child(Kit.label("Vitórias %d   Derrotas %d" % [Save.data.wins, Save.data.losses], 20, Kit.DIM))
	var c := Kit.label("Versão %s. Arte, sons e código feitos com apoio de IA. Corpos: MakeHuman (CC0). Sons gravados: OpenGameArt, Kenney e Freesound (CC0); tambor de whatsanickname4u (CC BY 3.0). Letras: Shippori Mincho e Alegreya Sans (OFL)." % version_name(), 18, Kit.DIM)
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.custom_minimum_size.x = 470
	v.add_child(c)


## O que o diário anotou, para a pessoa ler e, se quiser, copiar.
func crash_report() -> void:
	var t := diary.report()
	_clear_ui("report")
	_stage()
	_header("Relatório de falhas", "Fica só no seu aparelho. Copie e mande para quem faz o jogo.")
	var v := _panel(Rect2(40, 128, 900, 420))
	var l := Kit.label(t, 17)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 850
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(870, 400)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(l)
	v.add_child(sc)
	var b: Button
	b = _btn("Copiar", func() -> void:
		DisplayServer.clipboard_set(t)
		b.text = "Copiado", false, 200)
	v.add_child(b)


# ---------------------------------------------------------------- montagem

func _cycle(dict: Dictionary, k: String, n: int) -> Callable:
	return func(d: int) -> void:
		dict[k] = posmod(dict[k] + d, n)


func forge() -> void:
	_clear_ui("forge")
	_stage()
	_header("Espada", "Leve corre mais. Pesada mata mais fácil.")
	_refresh_sword()
	_show(Vector3(-0.28, 1.45, 4.35), Vector3(-0.28, 1.30, 2), 0.0, 9.0)
	stage.turn.visible = true
	var s: Dictionary = Save.data.sword
	var bars := Bars.new()
	var desc := Kit.label("", 19)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(330, 78)
	var kg := Kit.label("", 19, Kit.DIM)
	var upd := func() -> void:
		var st := Arsenal.stats(s, Save.data.style)
		bars.set_rows(Arsenal.bars(st))
		desc.text = Arsenal.BLADES[s.blade].desc
		kg.text = "%s kg, lâmina de %d cm" % [("%.2f" % st.mass).replace(".", ","), roundi(st.blade_len * 100)]
		_refresh_sword()
	var act := func(cb: Callable) -> Callable:
		return func(d: int) -> void:
			_tap()
			cb.call(d)
			upd.call()
	var v := _panel(Rect2(40, 122, 460, 540))
	v.add_theme_constant_override("separation", 7)
	v.add_child(Kit.stepper("Lâmina", func() -> String: return Arsenal.BLADES[s.blade].name, act.call(func(d: int) -> void:
		s.blade = Arsenal.BLADE_ORDER[posmod(Arsenal.BLADE_ORDER.find(s.blade) + d, Arsenal.BLADE_ORDER.size())])))
	v.add_child(Kit.stepper("Peso", func() -> String: return Arsenal.WEIGHTS[s.weight].name, act.call(func(d: int) -> void: s.weight = clampi(s.weight + d, 0, 4))))
	v.add_child(Kit.stepper("Tamanho", func() -> String: return Arsenal.LENGTHS[s.length].name, act.call(func(d: int) -> void: s.length = clampi(s.length + d, 0, 4))))
	v.add_child(Kit.stepper("Guarda", func() -> String: return Arsenal.GUARDS[s.guard].name, act.call(_cycle(s, "guard", Arsenal.GUARDS.size()))))
	v.add_child(Kit.stepper("Cabo", func() -> String: return Arsenal.HILTS[s.hilt].name, act.call(_cycle(s, "hilt", Arsenal.HILTS.size()))))
	v.add_child(Kit.stepper("Pomo", func() -> String: return Arsenal.POMMELS[s.pommel].name, act.call(_cycle(s, "pommel", Arsenal.POMMELS.size()))))
	for c in [["Metal", "metal", Arsenal.METALS], ["Ferragem", "fitting", Arsenal.FITTINGS], ["Punho", "wrap", Arsenal.WRAPS]]:
		v.add_child(Kit.swatches(c[0], c[2], s[c[1]], func(i: int) -> void:
			_tap()
			s[c[1]] = i
			_refresh_sword()))
	var p := PanelContainer.new()
	p.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_right = -40 - inset
	p.offset_bottom = -30
	ui.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 26)
	p.add_child(h)
	h.add_child(bars)
	var v2 := VBoxContainer.new()
	v2.add_child(desc)
	v2.add_child(kg)
	h.add_child(v2)
	upd.call()
	ui.tree_exiting.connect(func() -> void:
		if not stage.is_empty():
			_refresh_rig())


func style_screen() -> void:
	_clear_ui("style")
	_stage()
	_header("Estilo", "Muda a postura e o jeito de lutar. Nenhum dá poder especial.")
	_show(Vector3(0.0, 1.05, 5.0), Vector3(0.05, 0.80, 0), PI / 2 - 0.35, 0.85, false)
	var v := _panel(Rect2(40, 128, 560, 500))
	var btns := []
	var bars := Bars.new()
	var paint := func() -> void:
		for i in 4:
			var on: bool = Arsenal.STYLE_ORDER[i] == Save.data.style
			btns[i].add_theme_stylebox_override("normal", Kit.box(Kit.ACCENT if on else Color(0.10, 0.095, 0.105, 0.85), 0.0, 12, 8))
			btns[i].add_theme_stylebox_override("hover", Kit.box(Kit.ACCENT if on else Color(0.16, 0.15, 0.16, 0.9), 0.0, 12, 8))
			for l in btns[i].get_child(0).get_children():
				l.add_theme_color_override("font_color", Kit.CREAM)
		bars.set_rows(Arsenal.bars(Arsenal.stats(Save.data.sword, Save.data.style)))
	for id in Arsenal.STYLE_ORDER:
		var st: Dictionary = Arsenal.STYLES[id]
		var b := _btn("", func() -> void:
			Save.data.style = id
			_refresh_rig()
			stage.rig.pose = {}
			paint.call(), false, 520)
		b.custom_minimum_size.y = 114
		var c := VBoxContainer.new()
		c.add_theme_constant_override("separation", -2)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(c)
		c.add_child(Kit.label(st.name, 25, Kit.CREAM, true))
		var d := Kit.label(st.desc, 17)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c.add_child(d)
		btns.append(b)
		v.add_child(b)
	var p := PanelContainer.new()
	p.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_right = -30 - inset
	p.offset_bottom = -20
	p.modulate.a = 0.94
	p.add_child(bars)
	ui.add_child(p)
	paint.call()


var look_tab := 0


func look_screen() -> void:
	_clear_ui("look")
	_stage()
	_header("Aparência")
	_show(Vector3(0.05, 1.15, 3.7), Vector3(0.05, 0.98, 0), -0.25, 0.85)
	var l: Dictionary = Save.data.look
	var v := _panel(Rect2(40, 108, 560, 0))
	var tabs := HBoxContainer.new()
	v.add_child(tabs)
	for i in 3:
		var tb := _btn(["Corpo", "Roupa", "Proteção"][i], func() -> void:
			look_tab = i
			look_screen(), false, 150)
		if i == look_tab:
			Kit.primary(tb)
		tabs.add_child(tb)
	var pick := func(k: String, list: Array) -> Control:
		return Kit.stepper({"sex": "Corpo", "hair": "Cabelo", "top": "Cima", "bottom": "Baixo", "shoes": "Calçado", "extra": "Pescoço", "head": "Cabeça", "cape": "Capa", "arms": "Braços", "beard": "Barba"}[k], func() -> String:
			for o in list:
				if o[0] == l[k]:
					return o[1]
			return "", func(d: int) -> void:
			_tap()
			var i := 0
			for j in list.size():
				if list[j][0] == l[k]:
					i = j
			l[k] = list[posmod(i + d, list.size())][0]
			_refresh_rig())
	var col := func(n: String, k: String, list: Array) -> Control:
		return Kit.swatches(n, list, l[k], func(i: int) -> void:
			_tap()
			l[k] = i
			_refresh_rig())
	if look_tab == 0:
		v.add_child(pick.call("sex", [["male", "Masculino"], ["female", "Feminino"]]))
		v.add_child(col.call("Pele", "skin", Arsenal.SKIN_TONES))
		v.add_child(pick.call("hair", Arsenal.HAIRS))
		v.add_child(col.call("Cor", "hair_color", Arsenal.HAIR_COLORS))
		if l.sex == "male":
			v.add_child(pick.call("beard", Arsenal.BEARDS))
	elif look_tab == 2:
		v.add_child(pick.call("head", Arsenal.HEADS))
		v.add_child(pick.call("arms", Arsenal.ARMS))
		v.add_child(pick.call("cape", Arsenal.CAPES))
		v.add_child(col.call("Cor", "cape_color", Arsenal.CLOTH_COLORS))
		v.add_child(pick.call("extra", Arsenal.EXTRAS))
		v.add_child(col.call("Cor", "extra_color", Arsenal.CLOTH_COLORS))
	else:
		v.add_child(pick.call("top", Arsenal.TOPS))
		v.add_child(col.call("Cor", "top_color", Arsenal.CLOTH_COLORS))
		v.add_child(col.call("Por dentro", "inner_color", Arsenal.CLOTH_COLORS))
		v.add_child(pick.call("bottom", Arsenal.BOTTOMS))
		v.add_child(col.call("Cor", "bottom_color", Arsenal.CLOTH_COLORS))
		v.add_child(pick.call("shoes", Arsenal.SHOES))
		v.add_child(col.call("Cor", "shoes_color", Arsenal.CLOTH_COLORS))
	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	h.position += Vector2(-420 - inset, -84)
	h.add_child(_btn("Girar", func() -> void: stage.yaw += PI / 3, false, 120))
	h.add_child(_btn("Sortear", func() -> void:
		l.merge(_random_look(), true)
		_refresh_rig()
		look_screen(), false, 140))
	ui.add_child(h)


# ---------------------------------------------------------------- duelos

static func _random_look() -> Dictionary:
	var l := Arsenal.default_look()
	l.sex = ["male", "female"].pick_random()
	for p in [["hair", Arsenal.HAIRS], ["beard", Arsenal.BEARDS], ["top", Arsenal.TOPS], ["bottom", Arsenal.BOTTOMS], ["shoes", Arsenal.SHOES], ["head", Arsenal.HEADS], ["cape", Arsenal.CAPES], ["arms", Arsenal.ARMS], ["extra", Arsenal.EXTRAS]]:
		l[p[0]] = p[1].pick_random()[0]
	# conjuntos que não combinam com a época da peça
	if l.top == "kosode":
		l.bottom = ["hakama", "pants"].pick_random()
		l.arms = ["none", "bracers"].pick_random()
		l.head = ["none", "headband"].pick_random()
		if randf() < 0.35:
			l.head = "kasa"
	elif l.bottom == "hakama":
		l.bottom = "slim"
	if l.top == "plate" and l.bottom == "wraps":
		l.bottom = "slim"
	l.skin = randi() % Arsenal.SKIN_TONES.size()
	l.hair_color = randi() % Arsenal.HAIR_COLORS.size()
	for k in ["top_color", "inner_color", "bottom_color", "shoes_color", "extra_color", "cape_color"]:
		l[k] = randi() % Arsenal.CLOTH_COLORS.size()
	return l


static func random_build() -> Dictionary:
	var l := _random_look()
	return {"look": l, "style": Arsenal.STYLE_ORDER.pick_random(), "sword": {"blade": Arsenal.BLADE_ORDER.pick_random(), "length": randi_range(1, 3), "weight": randi_range(0, 4),
		"guard": randi() % Arsenal.GUARDS.size(), "hilt": randi() % 3, "pommel": randi() % Arsenal.POMMELS.size(), "metal": randi() % 6, "fitting": randi() % 6, "wrap": randi() % 7}}


func quick() -> void:
	_clear_ui("quick")
	_stage()
	_header("Duelo rápido", "O rival vem com espada e estilo sorteados.")
	_show(Vector3(0.1, 1.28, 4.3), Vector3(0.0, 1.05, 0), -0.35, 0.95)
	var v := _panel(Rect2(40, 136, 520, 260))
	v.add_theme_constant_override("separation", 14)
	v.add_child(Kit.stepper("Rival", func() -> String: return Bot.LEVELS[Save.data.level].name, func(d: int) -> void:
		_tap()
		Save.data.level = clampi(Save.data.level + d, 0, 3)))
	v.add_child(Kit.stepper("Lugar", func() -> String: return Arena.THEMES[Arena.ORDER[Save.data.arena]].name, func(d: int) -> void:
		_tap()
		Save.data.arena = posmod(Save.data.arena + d, Arena.ORDER.size())))
	v.add_child(Kit.primary(_btn("Lutar", func() -> void:
		Save.store()
		fight({"mode": "quick", "rival": random_build(), "name": NAMES.pick_random(), "level": Save.data.level, "arena": Arena.ORDER[Save.data.arena]}), true, 480)))


func training() -> void:
	fight({"mode": "training", "rival": random_build(), "name": "Parceiro", "level": 1, "arena": "colina"})


func journey() -> void:
	_clear_ui("journey")
	_stage()
	_header("Jornada", "Cinco duelos, cinco lugares. Vença para abrir o próximo.")
	_show(Vector3(0.1, 1.28, 4.6), Vector3(0.0, 1.05, 0), -0.35, 1.75)
	var v := _panel(Rect2(40, 128, 860, 520))
	v.add_theme_constant_override("separation", 9)
	for i in Rivals.LIST.size():
		var r: Dictionary = Rivals.LIST[i]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 16)
		h.custom_minimum_size.y = 90
		var open: bool = i <= Save.data.journey
		var t := VBoxContainer.new()
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		t.add_theme_constant_override("separation", -3)
		t.add_child(Kit.label(r.name if open else "?", 32, Kit.CREAM if open else Kit.DIM, true))
		t.add_child(Kit.label("%s, %s com %s" % [Arena.THEMES[r.arena].name, Bot.LEVELS[r.level].name.to_lower(), Arsenal.BLADES[r.sword.blade].name.to_lower()] if open else "Vença o duelo anterior", 18, Kit.DIM))
		if open:
			t.add_child(Kit.label(r.goal, 18))
		h.add_child(t)
		var b := _btn("Vencido" if i < Save.data.journey else "Lutar", func() -> void: _rival_intro(i), false, 140)
		b.disabled = not open
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if i == Save.data.journey:
			Kit.primary(b)
		h.add_child(b)
		v.add_child(h)


func _rival_intro(i: int) -> void:
	var r: Dictionary = Rivals.LIST[i]
	fight({"mode": "journey", "index": i, "rival": r, "name": r.name, "level": r.level, "arena": r.arena})


func fight(s: Dictionary) -> void:
	last_setup = s
	_cut(func() -> void: _fight_now(s))


func _fight_now(s: Dictionary) -> void:
	_clear_world()
	_clear_ui("duel")
	paused = false
	world = Node3D.new()
	add_child(world)
	duel = DuelView.new()
	duel.audio = audio
	var hud := Hud.new()
	hud.inset = inset
	hud.names = ["Você", s.name]
	hud.sim = duel.sim
	var touch := Touch.new()
	touch.inset = inset
	ui.add_child(touch)
	ui.add_child(hud)
	duel.hud = hud
	duel.touch = touch
	duel.player_input = touch.read
	duel.finished.connect(_result)
	world.add_child(duel)
	diary.mark("luta em %s" % s.arena)
	duel.start(Save.build(), s.rival, s.arena, s.level, s.mode == "training", randi())
	audio.set_music("") # na luta só se ouve a luta
	audio.set_ambience("amb_" + s.arena, 0.55)
	audio.refresh()
	var b := _btn("II", func() -> void: _pause(true), false, 64)
	b.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	b.position += Vector2(-32, 8)
	b.custom_minimum_size.y = 44
	ui.add_child(b)
	if s.mode == "training":
		var modes := ["Parado", "Guarda alta", "Guarda baixa", "Ataca devagar", "Luta de verdade"]
		var st := Kit.stepper("Parceiro", func() -> String: return modes[duel.training_mode], func(d: int) -> void:
			_tap()
			duel.training_mode = posmod(duel.training_mode + d, modes.size()))
		var p := PanelContainer.new()
		p.add_child(st)
		ui.add_child(p)
		p.custom_minimum_size.x = 460
		p.anchor_left = 0.5
		p.anchor_right = 0.5
		p.offset_left = -230
		p.offset_right = 230
		p.offset_top = 60
		hud.title.offset_top = 150
	elif s.mode == "journey":
		var l := Kit.label("“%s”" % s.rival.line, 25)
		l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		l.offset_left = -500
		l.offset_right = 500
		l.offset_top = -96
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_outline_color", Color(0.03, 0.03, 0.04, 0.85))
		l.add_theme_constant_override("outline_size", 9)
		ui.add_child(l)
		var tw := l.create_tween()
		tw.tween_interval(2.4)
		tw.tween_property(l, "modulate:a", 0.0, 0.4)


var pause_box: Control

func _pause(on: bool) -> void:
	if not duel or on == paused or not is_instance_valid(ui):
		return
	paused = on
	duel.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	duel.touch.reset()
	duel.touch.visible = not on
	if on:
		pause_box = _overlay("Pausa")
		var v: VBoxContainer = pause_box.get_meta("v")
		v.add_child(Kit.primary(_btn("Continuar", func() -> void: _pause(false), true, 320)))
		v.add_child(_btn("Recomeçar", func() -> void: fight(last_setup), true, 320))
		v.add_child(_btn("Sair", func() -> void: _cut(menu), true, 320))
	elif is_instance_valid(pause_box):
		pause_box.queue_free()


func _overlay(title: String, sub := "") -> Control:
	var c := ColorRect.new()
	c.color = Color(0.02, 0.02, 0.03, 0.62)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(c)
	var m := CenterContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	m.add_child(v)
	var l := Kit.label(title, 66, Kit.CREAM, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	if sub != "":
		var s := Kit.label(sub, 23)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s.custom_minimum_size.x = 640
		v.add_child(s)
	c.set_meta("v", v)
	return c


func _result(winner: int) -> void:
	if not duel:
		return
	var won := winner == 0
	var s := last_setup
	if won:
		Save.data.wins += 1
	else:
		Save.data.losses += 1
	var sub := "Rival: %s, estilo %s" % [Arsenal.BLADES[s.rival.sword.blade].name.to_lower(), Arsenal.STYLES[s.rival.style].name]
	var next := -1
	if s.mode == "journey":
		sub = "“%s”" % s.rival.after if won else "%s: %s" % [s.name, s.rival.goal]
		if won:
			Save.data.journey = maxi(Save.data.journey, s.index + 1)
			if s.index + 1 < Rivals.LIST.size():
				next = s.index + 1
	Save.store()
	duel.touch.visible = false
	var title := "Você venceu" if won else "Você caiu"
	if won and s.mode == "journey" and next < 0:
		title = "Fim da jornada"
	var o := _overlay(title, sub)
	var v: VBoxContainer = o.get_meta("v")
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	if next >= 0:
		h.add_child(Kit.primary(_btn("Próximo duelo", func() -> void: _rival_intro(next), true, 270)))
		h.add_child(_btn("De novo", func() -> void: fight(s), true, 200))
	else:
		h.add_child(Kit.primary(_btn("De novo", func() -> void: fight(s), true, 230)))
		if s.mode == "quick":
			h.add_child(_btn("Outro rival", func() -> void:
				s.rival = random_build()
				s.name = NAMES.pick_random()
				fight(s), true, 230))
	h.add_child(_btn("Espada", func() -> void: _cut(func() -> void:
		menu()
		forge()), true, 180))
	h.add_child(_btn("Menu", func() -> void: _cut(menu), true, 160))

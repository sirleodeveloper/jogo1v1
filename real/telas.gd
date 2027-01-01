extends Control
## As telas do menu, por cima da mesma cena viva.
## Inicio > Jogar > (Online, Solo > Treino > mapa, personalizacao, nivel, modo, jogar, Campanha) e Inicio > Configuracoes > (Grafico, Volume).

const F = preload("res://ui/fino.gd")
const Save = preload("res://game/save.gd")
const Visual = preload("res://real/visual.gd")
const Pecas = preload("res://real/pecas.gd")
const Arsenal = preload("res://sim/arsenal.gd")
const Lugares = preload("res://real/lugares.gd")
const Quality = preload("res://real/quality.gd")
const Bot = preload("res://sim/bot.gd")
const Foto = preload("res://real/foto.gd")
const Modos = preload("res://real/modos.gd")
const Extras = preload("res://real/extras.gd")
const LEFT := 78.0
const SWORD := ["model", "length", "weight", "tsuba", "metal", "wrap", "finish"]
const SOON := "em desenvolvimento"
## de onde cada tela saiu: e' para la' que o VOLTAR leva
const UP := {"jogar": "", "config": "", "online": "jogar", "solo": "jogar", "campanha": "jogar", "treino": "solo",
	"mapa": "treino", "visual": "treino", "nivel": "treino", "modo": "treino", "grafico": "config", "volume": "config"}
## camera: posicao, para onde olha, abertura
const WIDE := [Vector3(0.6, 1.40, 8.0), Vector3(0.6, 1.60, 0.0), 32.0]
var main: Node
var page := ""
var tab := "corpo"
var body := Control.new()
var shade: ColorRect
var now := [] ## camera de agora, deslizando para a pedida
var t := 0.0
var turn := 0.35 ## giro do lutador na vitrine
var drag := false
var show_blade: Node3D
var panel: VBoxContainer
var bars: VBoxContainer
var stale := false ## o corpo mudou: remontar


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	shade = F.shade(1.0)
	add_child(shade)
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)


func _tap(cb: Callable, snd := "m_toque") -> Callable:
	return func() -> void:
		main.audio.play(snd, 0.7)
		cb.call()


func open(p := "") -> void:
	page = p
	for c in body.get_children():
		c.queue_free()
	panel = null
	bars = null
	_blade_off()
	body.modulate.a = 0.0
	create_tween().tween_property(body, "modulate:a", 1.0, 0.25)
	(shade.material as ShaderMaterial).set_shader_parameter("k", 1.0 if p in ["", "jogar", "solo", "visual"] else 1.35)
	(shade.material as ShaderMaterial).set_shader_parameter("wide", {"": 0.62, "jogar": 0.66, "solo": 0.62, "visual": 0.66, "treino": 1.5, "mapa": 1.7}.get(p, 0.9))
	match p:
		"": _home()
		"jogar": _list("JOGAR", [["online", "ONLINE", SOON], ["solo", "SOLO", ""], ["campanha", "CAMPANHA", SOON]], 1)
		"solo": _list("SOLO", [["treino", "TREINO", ""]])
		"treino": _train()
		"mapa": _maps()
		"nivel": _levels()
		"modo": _modes()
		"visual": _look()
		"config": _list("CONFIGURAÇÕES", [["grafico", "GRÁFICO", ""], ["volume", "VOLUME", ""]])
		"grafico": _graphics()
		"volume": _volume()
		"online": _soon("ONLINE", "Duelos contra outros jogadores.")
		"campanha": _soon("CAMPANHA", "O modo história está sendo escrito.")


## Botao voltar do celular. Falso = ja' esta' no inicio.
func back() -> bool:
	if page == "":
		return false
	main.audio.play("m_volta", 0.7)
	open(UP[page])
	return true


func _home() -> void:
	var logo := TextureRect.new()
	logo.texture = load("res://assets/ui/logo.png")
	logo.modulate = Color("08090b")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	logo.position = Vector2(LEFT - 8, 66)
	logo.size = Vector2(372, 238)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(logo)
	var v := VBoxContainer.new()
	v.position = Vector2(LEFT, 332)
	v.add_theme_constant_override("separation", 0)
	body.add_child(v)
	_words(v, [["jogar", "JOGAR", ""], ["config", "CONFIGURAÇÕES", ""]])
	var ver := F.label(main.fresh.title(), 15, Color(F.DIM, 0.8))
	ver.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	ver.offset_left = -40
	ver.offset_right = -40
	ver.offset_top = -44
	main.fresh.label = ver
	body.add_child(ver)


## Palavras uma embaixo da outra, cada uma leva a uma tela. A riscada e' a mais provavel; a nota diz o que ainda nao abre.
func _words(v: VBoxContainer, list: Array, first := 0) -> void:
	var main_one: Button
	for i in list.size():
		var b := F.word(list[i][1], _tap(open.bind(list[i][0]), "m_abre"), 30, 61, F.DIM if list[i][2] != "" else F.TEXT)
		v.add_child(b)
		if list[i][2] != "":
			var l := F.label(list[i][2], 16, Color(F.DIM, 0.85))
			l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
			l.grow_horizontal = Control.GROW_DIRECTION_END
			l.offset_left = 18
			l.offset_top = -9
			b.add_child(l)
		if i == first:
			main_one = b
			F.mark(b, true, true)
			b.add_theme_color_override("font_color", Color.WHITE)
		else: # o traco passa para quem o dedo toca
			b.button_down.connect(func() -> void: F.mark(main_one, false) if is_instance_valid(main_one) else null)


func _list(title: String, list: Array, first := 0) -> void:
	var v := _head(title)
	v.position.y = 168
	v.add_theme_constant_override("separation", 2)
	_words(v, list, first)


func _head(title: String) -> VBoxContainer:
	var b := F.word("‹  VOLTAR", _tap(func() -> void: open(UP[page]), "m_volta"), 20, 54, F.TEXT)
	b.position = Vector2(LEFT, 22)
	body.add_child(b)
	var l := F.label(title, 34, Color("e3e4e5"), true, 3)
	l.position = Vector2(LEFT, 74)
	body.add_child(l)
	var r := TextureRect.new()
	r.texture = load("res://assets/ui/risco.png")
	r.modulate = F.RED
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.position = Vector2(LEFT - 8, 118)
	r.size = Vector2(230, 11)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(r)
	var v := VBoxContainer.new()
	v.position = Vector2(LEFT, 146)
	v.add_theme_constant_override("separation", 6)
	body.add_child(v)
	return v


func _soon(title: String, txt: String) -> void:
	var v := _head(title)
	v.add_child(F.label("EM DESENVOLVIMENTO", 26, Color("e3e4e5"), false, 4))
	v.add_child(F.label(txt, 20, F.DIM))


## Linha larga: o que se escolhe a' esquerda, o que esta' escolhido a' direita.
func _row(name: String, value: String, to: String) -> Button:
	var b := F.word(name, _tap(open.bind(to), "m_abre"), 23, 58)
	b.custom_minimum_size.x = 500
	var l := F.label(value + "   ›", 19, F.DIM)
	l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	l.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	l.offset_top = -12
	l.offset_right = -6
	l.offset_left = -6
	b.add_child(l)
	var line := ColorRect.new()
	line.color = Color(1, 1, 1, 0.10)
	line.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	line.offset_top = -1
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(line)
	return b


## O treino: quatro escolhas, o lugar escolhido em foto grande e JOGAR.
func _train() -> void:
	var v := _head("TREINO")
	v.add_theme_constant_override("separation", 2)
	var c: Dictionary = main.cfg
	var mode := Modos.of(c.mode)
	v.add_child(_row("Mapa", Lugares.ALL[c.place].name, "mapa"))
	v.add_child(_row("Personalização", Visual.who(main.me).name, "visual"))
	v.add_child(_row("Nível", Bot.LEVELS[c.bot].name, "nivel"))
	v.add_child(_row("Modo", mode.name, "modo"))
	var txt := F.label(mode.desc + _record(mode), 17, F.DIM)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.custom_minimum_size = Vector2(500, 60)
	v.add_child(txt)
	var im := _photo(c.place, Vector2(560, 296))
	im.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	im.offset_left = -644
	im.offset_right = -84
	im.offset_top = 146
	im.offset_bottom = 442
	body.add_child(im)
	var go := F.word("JOGAR", _tap(func() -> void:
		main._tune()
		main.pending = true
		main.fight(), "m_luta"), 36, 70, Color.WHITE)
	go.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	go.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	go.grow_vertical = Control.GROW_DIRECTION_BEGIN
	go.offset_right = -84
	go.offset_left = -84
	go.offset_bottom = -44
	go.offset_top = -44
	body.add_child(go)
	F.mark(go, true, true)


func _record(mode: Dictionary) -> String:
	var k := int(Save.data.best.get(str(int(main.cfg.bot)), 0))
	return "\nSeu recorde neste nível: %d" % k if mode.get("chain", false) and k > 0 else ""


func _photo(k: String, s: Vector2) -> TextureRect:
	var im := TextureRect.new()
	im.texture = Foto.tex("res://assets/real/lugar/mapa_%s.bin" % k)
	im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	im.size = s
	im.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return im


## Escolheu: guarda e volta para o treino.
func _done(k: String, x: Variant) -> void:
	main.cfg[k] = x
	main._tune()
	main._store()
	open("treino")


func _maps() -> void:
	var v := _head("MAPA")
	var g := GridContainer.new()
	g.columns = 6 if size.x < 1480.0 else 7 # cabem todos sem rolar
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for k: String in Lugares.ORDER:
		var on: bool = k == main.cfg.place
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(182, 132)
		for s in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		var im := _photo(k, Vector2(182, 96))
		b.add_child(im)
		var l := F.label(Lugares.ALL[k].name, 16, F.DIM)
		l.position = Vector2(2, 100)
		b.add_child(l)
		b.set_meta("lugar", k)
		F.mark(l, on)
		l.add_theme_color_override("font_color", Color.WHITE if on else F.DIM)
		var w := F.label("", 15, F.TEXT)
		w.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		w.offset_top = 36
		b.add_child(w)
		b.pressed.connect(func() -> void:
			if not Extras.ready(k): # ainda baixando
				main.audio.play("m_volta", 0.5)
				return
			main.audio.play("m_toque", 0.7)
			_done("place", k))
		var show := func() -> void: # enquanto o pacote nao chega a foto fica apagada, com o quanto falta
			var txt := Extras.wait(k)
			w.text = txt
			im.modulate = Color.WHITE if on else (Color(0.72, 0.74, 0.77) if txt == "" else Color(0.26, 0.27, 0.29))
		show.call()
		if not Extras.ready(k):
			var tm := Timer.new()
			tm.wait_time = 0.5
			tm.autostart = true
			tm.timeout.connect(show)
			b.add_child(tm)
		g.add_child(b)


func _choose(title: String, list: Array, cur: Variant, key: String) -> void:
	var v := _head(title)
	v.position.y = 160
	v.add_theme_constant_override("separation", 0)
	for x: Array in list:
		var b := F.word(x[1], _tap(_done.bind(key, x[0])), 27, 54, Color.WHITE if x[0] == cur else F.DIM)
		v.add_child(b)
		F.mark(b, x[0] == cur, true)
		var l := F.label(x[2], 18, F.DIM)
		l.custom_minimum_size.y = 42
		v.add_child(l)


func _levels() -> void:
	var txt := ["Ataca pouco e avisa antes. Bom para aprender.", "Defende e responde. Já pune quem se abre.", "Lê o seu golpe, finta e emenda.", "Quase não erra. Uma abertura basta."]
	var l := []
	for i in Bot.LEVELS.size():
		l.append([i, Bot.LEVELS[i].name, txt[mini(i, 3)]])
	_choose("NÍVEL", l, int(main.cfg.bot), "bot")


func _modes() -> void:
	_choose("MODO", Modos.ALL.map(func(m: Dictionary) -> Array: return [m.id, m.name, m.desc]), main.cfg.mode, "mode")


# ---------------------------------------------------------------- personalizacao
func _set_(k: String, x: Variant, whole := false) -> void:
	main.audio.play("m_aco" if k in SWORD else ("m_pano" if tab in ["traje", "cores"] else "m_toque"), 0.7) # a escolha soa como o que se pega na mao
	main.me[k] = x
	if k == "quem": # chega com a figura dela; a espada continua a sua
		var n := Visual.base(x)
		for w in SWORD:
			n[w] = main.me[w]
		main.me = n
	main.keep()
	if whole:
		stale = true
	else:
		_dress()


func _dress() -> void:
	main.duel.rigs[0].dress(main.me)
	if page == "visual" and tab == "espada":
		_blade_on()
		_stats()


func _pick(name: String, k: String, list: Array, whole := false) -> void:
	panel.add_child(F.step(name, list, func() -> Variant: return main.me[k], func(x: Variant) -> void: _set_(k, x, whole)))


func _dye(name: String, k: String, cols: Array) -> void:
	panel.add_child(F.dyes(name, cols, func() -> int: return main.me[k], func(i: int) -> void: _set_(k, i)))


func _num(l: Array) -> Array:
	var o := []
	for i in l.size():
		o.append([i, l[i]])
	return o


func _look() -> void:
	var v := _head("PERSONALIZAÇÃO")
	v.add_child(F.words([["corpo", "PESSOA"], ["traje", "TRAJE"], ["cores", "CORES"], ["espada", "ESPADA"]], func() -> String: return tab, func(k: String) -> void:
		main.audio.play("m_toque", 0.7)
		tab = k
		_fill()
		_dress(), 20, 30, 50))
	(v.get_child(0) as Control).custom_minimum_size.x = 480
	panel = VBoxContainer.new()
	panel.add_theme_constant_override("separation", 4)
	v.add_child(panel)
	var r := F.word("SORTEAR", _tap(func() -> void:
		var old: String = main.me.outfit + main.me.corpo + main.me.altura
		var n: Dictionary = Visual.rival(1, randi(), main.me.quem)
		var keep := {"corpo": ["corpo", "altura", "skin_c", "hair", "hair_c", "beard"], "traje": ["outfit", "head", "face"], "cores": ["c_top", "c_bottom", "c_belt", "c_armor", "c_det", "p_top", "p_bottom"], "espada": SWORD}
		if tab == "corpo": # todos os cabelos, nao so' os de costume
			n.corpo = Visual.Corpo.TIPOS.pick_random()[0]
			n.altura = Visual.Corpo.ALTURAS.pick_random()[0]
			n.hair = Visual.hairs().pick_random()[0]
			n.skin_c = randi() % Visual.SKIN.size()
			n.hair_c = randi() % Visual.HAIR_C.size()
			n.beard = Visual.beards().pick_random()[0] if Visual.sex(main.me) == "m" else ""
		elif tab == "traje":
			n.outfit = Visual.OUTFIT.pick_random()[0]
			n.head = Visual.HEAD.pick_random()[0]
		for k: String in keep[tab]:
			main.me[k] = n[k]
		main.keep()
		stale = old != main.me.outfit + main.me.corpo + main.me.altura
		_fill()
		if not stale:
			_dress()), 18, 52, F.DIM)
	r.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	r.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	r.grow_vertical = Control.GROW_DIRECTION_BEGIN
	r.offset_left = -60
	r.offset_right = -60
	r.offset_top = -34
	r.offset_bottom = -34
	body.add_child(r)
	_fill()


func _fill() -> void:
	for c in panel.get_children():
		panel.remove_child(c)
		c.queue_free()
	bars = null
	_blade_off()
	var m: Dictionary = main.me
	match tab:
		"corpo":
			_pick("Pessoa", "quem", Visual.GENTE.map(func(g: Dictionary) -> Array: return [g.id, g.name]), true)
			panel.add_child(F.label(Visual.who(m).de, 17, F.DIM))
			_pick("Corpo", "corpo", Visual.Corpo.TIPOS, true)
			_pick("Altura", "altura", Visual.Corpo.ALTURAS, true)
			var tons := Visual.SKIN.duplicate()
			tons[0] = str(Visual.pessoas().pele[m.quem])
			_dye("Pele", "skin_c", tons)
			_pick("Cabelo", "hair", Visual.hairs())
			if Visual.sex(m) == "m":
				_pick("Barba", "beard", Visual.beards())
			_dye("Cor do cabelo", "hair_c", Visual.HAIR_C)
			if m.head in ["nasal", "turbante", "capuz"]:
				panel.add_child(F.label("O que está na cabeça cobre o cabelo. Troque em Traje.", 16, F.DIM))
			elif m.beard != "" and m.face == "pano":
				panel.add_child(F.label("O lenço cobre a barba. Troque em Traje.", 16, F.DIM))
		"traje":
			_pick("Traje", "outfit", Visual.OUTFIT, true)
			_pick("Cabeça", "head", Visual.HEAD)
			_pick("Rosto", "face", Visual.FACE)
		"cores":
			_dye({"kimono": "Quimono", "gibao": "Camisa", "cota": "Forro"}.get(m.outfit, "Túnica"), "c_top", Visual.CLOTH)
			_pick("Estampa", "p_top", _num(Visual.PAT))
			_dye("Hakama" if m.outfit == "kimono" else "Calça", "c_bottom", Visual.CLOTH)
			_pick("Estampa", "p_bottom", _num(Visual.PAT))
			_dye("Cinto" if m.outfit in ["cota", "gibao"] else "Faixa", "c_belt", Visual.CLOTH)
			if m.outfit == "gibao":
				_dye("Couro", "c_armor", Visual.ARMOR)
			if m.outfit in ["tunica", "manto"] or m.head == "turbante":
				_dye("Lenço" if m.outfit == "manto" or m.head == "turbante" else "Bordado", "c_det", Visual.CLOTH)
		"espada":
			var sw := []
			for i in Visual.SWORDS.size():
				sw.append([i, Visual.SWORDS[i].name])
			_pick("Lâmina", "model", sw)
			_pick("Tamanho", "length", _num(Arsenal.LENGTHS.map(func(x: Dictionary) -> String: return x.name)))
			_pick("Peso", "weight", _num(Arsenal.WEIGHTS.map(func(x: Dictionary) -> String: return x.name)))
			_pick("Aço", "finish", _num(Visual.FINISH))
			if Visual.SWORDS[m.model].mesh == "katana":
				_pick("Guarda", "tsuba", Visual.TSUBA)
				if m.tsuba != "":
					_pick("Metal", "metal", _num(Visual.METAL.map(func(x: Array) -> String: return x[0])))
			_dye("Cabo", "wrap", Visual.WRAP)
			_blade_on()
			bars = VBoxContainer.new()
			bars.add_theme_constant_override("separation", 0)
			bars.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
			bars.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			bars.grow_vertical = Control.GROW_DIRECTION_BEGIN
			bars.offset_right = -60
			bars.offset_left = -60
			bars.offset_bottom = -96
			bars.offset_top = -96
			for o in body.get_children():
				if o.has_meta("barras"):
					o.queue_free()
			bars.set_meta("barras", true)
			body.add_child(bars)
			_stats()
	if tab != "espada":
		for o in body.get_children():
			if o.has_meta("barras"):
				o.queue_free()


func _stats() -> void:
	if bars == null:
		return
	for c in bars.get_children():
		c.queue_free()
	var m: Dictionary = main.me
	var bg := ColorRect.new()
	bg.color = Color(0.028, 0.038, 0.050, 0.60)
	bg.show_behind_parent = true
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := F.label(Visual.SWORDS[m.model].desc, 20, F.TEXT)
	l.add_child(bg)
	bg.position = Vector2(-18, -10)
	bars.add_child(l)
	if not bars.has_meta("fundo"): # uma ligacao so', que acha o fundo de agora
		var w := bars
		bars.sort_children.connect(func() -> void:
			var f: Variant = w.get_meta("fundo")
			if is_instance_valid(f):
				f.size = w.size + Vector2(36, 20), CONNECT_DEFERRED)
	bars.set_meta("fundo", bg)
	for b: Array in Arsenal.bars(Arsenal.stats(Visual.sword(m), "livre")):
		bars.add_child(F.gauge(b[0], b[1], 500))


func _blade_off() -> void:
	if is_instance_valid(show_blade):
		show_blade.queue_free()
	show_blade = null


## A espada inteira, deitada na frente da camera.
func _blade_on() -> void:
	_blade_off()
	var r: Node3D = main.duel.rigs[0]
	var hold: ShaderMaterial = r.steel
	show_blade = r._blade(main.me)
	r.steel = hold
	main.duel.add_child(show_blade)
	_place_blade()


func _place_blade() -> void:
	var m: Dictionary = main.me
	var len: float = float(show_blade.get_meta("tip"))
	var a := 0.10 * sin(t * 0.5)
	var y := Vector3(0.985, 0.17, 0.0)
	var b := Basis(y.cross(Vector3.BACK).normalized(), y.normalized(), Vector3.BACK)
	show_blade.basis = Basis(y.normalized(), 0.25 + a * 1.6) * b
	show_blade.position = Vector3(1.10, 1.27, 1.25) - y.normalized() * (len - 0.29) * 0.5


# ---------------------------------------------------------------- configuracoes
func _graphics() -> void:
	var v := _head("GRÁFICO")
	v.add_theme_constant_override("separation", 10)
	var c: Dictionary = main.cfg
	v.add_child(F.label("Qualidade", 19, F.DIM))
	var q := F.words(_num(Quality.LEVELS.map(func(x: Dictionary) -> String: return x.name)), func() -> int: return c.level, func(k: int) -> void:
		if k == c.level:
			return
		main.audio.play("m_toque", 0.7)
		c.level = k
		c.auto = false
		c.calm = false
		main._tune()
		main._beat()
		main._store()
		main.pending = true # troca com a tela escura
		main.menu("grafico"), 25, 40, 54)
	q.custom_minimum_size.x = 480
	v.add_child(q)
	v.add_child(F.step("Mostrar FPS", [[true, "Ligado"], [false, "Desligado"]], func() -> bool: return c.fps, func(x: bool) -> void:
		c.fps = x
		main._store()))
	v.add_child(F.label("Versão %s" % main.fresh.title(), 16, F.DIM))
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		v.add_child(F.label("Este celular não tem Vulkan: a imagem sai simplificada.", 16, F.DIM))


func _volume() -> void:
	var v := _head("VOLUME")
	v.add_theme_constant_override("separation", 10)
	for x: Array in [["Geral", "sfx"], ["Luta", "luta"], ["Ambiente", "amb"]]:
		var k: String = x[1]
		var s := F.slide(x[0], Save.data[k], func(n: float) -> void:
			Save.data[k] = n
			Save.store()
			main.audio.refresh())
		v.add_child(s)
		if k != "amb": # ao soltar, ouve-se como ficou
			(s.get_child(1) as HSlider).drag_ended.connect(func(_c: bool) -> void: main.audio.play("clang" if k == "luta" else "m_toque", 0.7))
	v.add_child(F.step("Vibração", [[true, "Ligado"], [false, "Desligado"]], func() -> bool: return Save.data.vibrate, func(x: bool) -> void:
		Save.data.vibrate = x
		Save.store()))


# ---------------------------------------------------------------- a cena atras
func _want() -> Array:
	var p := Vector3(1.10, 0, 0)
	if page == "visual":
		match tab:
			"corpo": return [p + Vector3(0.0, 1.52, 2.25), p + Vector3(0, 1.45, 0), 20.0]
			"espada":
				var far := maxf(1.0, float(show_blade.get_meta("tip")) / 0.86) if is_instance_valid(show_blade) else 1.0
				return [p + Vector3(0.0, 1.22, 1.25 + 2.35 * far), p + Vector3(0, 1.09 - 0.10 * (far - 1.0), 0), 26.0]
		return [p + Vector3(0.0, 1.10, 3.9), p + Vector3(0, 0.90, 0), 30.0]
	return WIDE


func _gui_input(e: InputEvent) -> void:
	if page != "visual":
		return
	if e is InputEventScreenDrag or (e is InputEventMouseMotion and e.button_mask & 1):
		turn += e.relative.x * 0.009


func scene(d: float) -> void:
	t += d
	var duel: Node3D = main.duel
	if stale:
		stale = false
		duel.recast(Visual.build(main.me), Visual.build(main.foe))
		for r in duel.rigs:
			r.calm = true
		_fill()
	var near := page == "visual"
	var at := [Vector3(1.10 if near else 0.55, 0, 0), Vector3(3.05, 0, -0.1)]
	var yaw := [turn if near else PI * 0.40, -PI * 0.40]
	for i in 2: # so' a personalizacao mostra alguem; nas outras telas o campo fica vazio
		if not near:
			duel.rigs[i].visible = false
			continue
		duel.sim.f[i].x = at[i].x
		duel.rigs[i].position = at[i]
		duel.rigs[i].rotation.y = yaw[i]
		duel.rigs[i].animate(duel.sim.f[i], 1.0, d, 0.0)
	duel.rigs[1].visible = false
	if near and tab == "espada":
		duel.rigs[0].visible = false
		if is_instance_valid(show_blade):
			_place_blade()
	else:
		duel.rigs[0].visible = near
	var w := _want()
	if now.is_empty():
		now = w.duplicate()
	var k := 1.0 - exp(-d * 5.0)
	for i in 3:
		now[i] = lerp(now[i], w[i], k)
	var c: Camera3D = duel.cam
	c.fov = now[2]
	var sway := Vector3(sin(t * 0.13) * 0.10, sin(t * 0.17) * 0.03, 0) * (1.0 if not near else 0.15)
	c.position = now[0] + sway
	c.look_at(now[1] + sway * 0.6)
	# quem se personaliza fica no meio do espaco livre a' direita do painel
	var asp := size.x / maxf(1.0, size.y)
	var free := (LEFT + 490.0) / maxf(1.0, size.x)
	c.h_offset = -(free * 0.5) * 2.0 * asp * tan(deg_to_rad(c.fov) * 0.5) * now[0].distance_to(now[1]) * 1.0 if near else lerpf(c.h_offset, 0.0, k)
	if near:
		duel.arena.contact(duel.rigs)

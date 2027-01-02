extends Control
## As telas do menu. Inicio > (Jogar > (Campanha, Treino, Online), Personalizacao, Configuracoes > (Grafico, Volume)), tudo em cartoes.
## Atras delas esta' o quadro do salgueiro (real/fundo.gd); so' a personalizacao mostra a cena 3D.

const F = preload("res://ui/fino.gd")
const Rolo = preload("res://ui/rolo.gd")
const Fundo = preload("res://real/fundo.gd")
const Save = preload("res://game/save.gd")
const Visual = preload("res://real/visual.gd")
const Pecas = preload("res://real/pecas.gd")
const Arsenal = preload("res://sim/arsenal.gd")
const Lugares = preload("res://real/lugares.gd")
const Quality = preload("res://real/quality.gd")
const Bot = preload("res://sim/bot.gd")
const Modos = preload("res://real/modos.gd")
const Extras = preload("res://real/extras.gd")
const LEFT := 78.0
const SWORD := ["model", "length", "weight", "tsuba", "metal", "wrap", "finish"]
const SOON := "Em desenvolvimento"
const CARD := "res://assets/real/cartao/%s.bin"
const TABS := [["corpo", "APARÊNCIA"], ["traje", "TRAJE"], ["espada", "ESPADA"]]
const HINTS := ["Ataca pouco e avisa antes.", "Defende, responde e pune quem se abre.", "Lê o seu golpe, finta e emenda.", "Quase não erra. Uma abertura basta."]
## de onde cada tela saiu: e' para la' que o VOLTAR leva
const UP := {"jogar": "", "visual": "", "config": "", "treino": "jogar", "online": "jogar", "campanha": "jogar", "grafico": "config", "volume": "config"}
var main: Node
var page := ""
var tab := "corpo"
var part := {"corpo": "quem", "traje": "outfit", "espada": "model"} ## o que o carrossel mostra em cada aba
var body := Control.new()
var back_: Fundo
var shade: ColorRect
var now := [] ## camera de agora, deslizando para a pedida
var t := 0.0
var turn := 0.35 ## giro do lutador na vitrine
var show_blade: Node3D
var rolo: Rolo ## carrossel da personalizacao
var chips: HFlowContainer
var hint: Label
var bars: PanelContainer
var level_txt: Label
var stale := false ## o corpo mudou: remontar
var warm := 20 ## quadros em que o 3D ainda desenha escondido, para o video se preparar


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	shade = F.shade(1.0, 0.72)
	add_child(shade)
	back_ = Fundo.new()
	add_child(back_)
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)


func _tap(cb: Callable, snd := "m_toque") -> Callable:
	return func() -> void:
		main.audio.play(snd, 0.7)
		cb.call()


func open(p := "") -> void:
	settle()
	page = p
	for c in body.get_children():
		c.queue_free()
	rolo = null
	chips = null
	bars = null
	hint = null
	_blade_off()
	body.modulate.a = 0.0
	create_tween().tween_property(body, "modulate:a", 1.0, 0.25)
	back_.soft_to = {"": 0.0, "jogar": 0.35, "config": 0.35}.get(p, 1.0)
	back_.side = 0.85 if p == "" else 0.5
	match p:
		"": _home()
		"jogar": _cards("JOGAR", [["campanha", "CAMPANHA", SOON, CARD % "mapa_castelo"], ["treino", "TREINO", "Duelo contra o computador", CARD % "modo_tres"], ["online", "ONLINE", SOON, CARD % "modo_seguido"]])
		"treino": _train()
		"visual": _look()
		"config": _cards("CONFIGURAÇÕES", [["grafico", "GRÁFICO", "Qualidade e FPS", CARD % "mapa_sakura"], ["volume", "VOLUME", "Sons e vibração", CARD % "mapa_agua"]])
		"grafico": _graphics()
		"volume": _volume()
		"online": _soon("ONLINE", "Duelos contra outros jogadores.")
		"campanha": _soon("CAMPANHA", "O modo história está sendo escrito.")


## Carrossel ainda andando quando a tela troca: vale o cartao para onde ele ia.
func settle() -> void:
	for r: Node in body.find_children("*", "Control", true, false):
		if r is Rolo and not r.is_queued_for_deletion():
			r.settle()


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
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	logo.position = Vector2(LEFT - 4, 40)
	logo.size = Vector2(379, 240)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(logo)
	var wide := clampf((size.x * 0.64 - 40.0) / 3.0, 250.0, 300.0)
	_row([["jogar", "JOGAR", "", CARD % "modo_um"], ["visual", "PERSONALIZAÇÃO", "", CARD % ("quem_" + main.me.quem)], ["config", "CONFIGURAÇÕES", "", CARD % "tsuba_mokko"]], 306.0, Vector2(wide, 356), 30 if wide > 285.0 else 25)
	var ver := F.label(main.fresh.title(), 20, Color(F.TEXT, 0.7))
	ver.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	ver.offset_left = -40
	ver.offset_right = -40
	ver.offset_top = -50
	main.fresh.label = ver
	body.add_child(ver)


## Cartoes lado a lado, sem rolar: [tela, nome, linha, foto]
func _row(list: Array, y: float, s: Vector2, txt: int) -> void:
	var h := HBoxContainer.new()
	h.position = Vector2(LEFT, y)
	h.add_theme_constant_override("separation", 20)
	body.add_child(h)
	for x: Array in list:
		h.add_child(F.card(x[1], x[2], x[3], _tap(open.bind(x[0]), "m_abre"), s, txt, x[2] == SOON))


func _cards(title: String, list: Array) -> void:
	_head(title)
	_row(list, 140.0, Vector2(330, 478), 36)


func _head(title: String) -> void:
	var b := F.word("‹  VOLTAR", _tap(func() -> void: open(UP[page]), "m_volta"), 30, 72, F.TEXT)
	b.position = Vector2(LEFT, 18)
	b.custom_minimum_size.x = 190
	body.add_child(b)
	var l := F.label(title, 42, Color("eceae5"), false, 3)
	l.position = Vector2(LEFT + 232, 25)
	body.add_child(l)


func _soon(title: String, txt: String) -> void:
	_head(title)
	var v := VBoxContainer.new()
	v.position = Vector2(LEFT, 170)
	body.add_child(v)
	v.add_child(F.label("EM DESENVOLVIMENTO", 44, Color("e3e4e5"), false, 4))
	v.add_child(F.label(txt, 30, F.TEXT))


## A area util de uma tela, debaixo do titulo.
func _area(right := 78.0) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = LEFT
	v.offset_right = -right
	v.offset_top = 98
	v.offset_bottom = -30
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 12)
	body.add_child(v)
	return v


## Uma coluna com titulo e carrossel.
func _wheel(name: String, list: Array, cur: Variant, cb: Callable) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	var l := F.label(name, 28, F.TEXT, false, 3)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var r := Rolo.new()
	r.fill(list, cur)
	r.picked.connect(cb)
	r.ticked.connect(func() -> void: main.audio.play("m_toque", 0.35))
	v.add_child(r)
	return v


## O treino: modo e mapa em carrossel, os niveis em linha e JOGAR.
func _train() -> void:
	_head("TREINO")
	var c: Dictionary = main.cfg
	var v := _area()
	var two := HBoxContainer.new()
	two.size_flags_vertical = Control.SIZE_EXPAND_FILL
	two.add_theme_constant_override("separation", 60)
	v.add_child(two)
	two.add_child(_wheel("MODO", Modos.ALL.map(func(m: Dictionary) -> Dictionary: return {"id": m.id, "name": m.name, "de": m.desc + _record(m), "foto": CARD % ("modo_" + m.id)}), c.mode, _keep_cfg.bind("mode")))
	two.add_child(_wheel("MAPA", Lugares.ORDER.map(func(k: String) -> Dictionary: return {"id": k, "name": Lugares.ALL[k].name, "foto": CARD % ("mapa_" + k), "nota": Extras.wait.bind(k)}), c.place, _keep_cfg.bind("place")))
	var low := HBoxContainer.new()
	low.add_theme_constant_override("separation", 34)
	v.add_child(low)
	var lv := VBoxContainer.new()
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 6)
	low.add_child(lv)
	level_txt = F.label("", 26, F.TEXT)
	lv.add_child(level_txt)
	_level_say()
	lv.add_child(F.pick_row(_num(Bot.LEVELS.map(func(b: Dictionary) -> String: return b.name)), func() -> int: return int(c.bot), func(i: int) -> void:
		main.audio.play("m_toque", 0.7)
		_keep_cfg(i, "bot")
		_level_say()
		for r: Node in body.find_children("*", "Control", true, false): # o recorde e' por nivel
			if r is Rolo and r.items[0].id == Modos.ALL[0].id:
				r.settle()
				r.fill(Modos.ALL.map(func(m: Dictionary) -> Dictionary: return {"id": m.id, "name": m.name, "de": m.desc + _record(m), "foto": CARD % ("modo_" + m.id)}), c.mode), 30, 78))
	var go := F.btn("JOGAR", _tap(func() -> void:
		settle()
		main._tune()
		main.pending = true
		main.fight(), "m_luta"), 42, 78, true)
	go.custom_minimum_size.x = 300
	go.size_flags_vertical = Control.SIZE_SHRINK_END
	low.add_child(go)


func _level_say() -> void:
	level_txt.text = "NÍVEL    " + HINTS[mini(int(main.cfg.bot), 3)]


func _record(mode: Dictionary) -> String:
	var k := int(Save.data.best.get(str(int(main.cfg.bot)), 0))
	return " Recorde: %d." % k if mode.get("chain", false) and k > 0 else ""


func _keep_cfg(x: Variant, k: String) -> void:
	main.cfg[k] = x
	main._tune()
	main._store()


# ---------------------------------------------------------------- personalizacao
func _set_(k: String, x: Variant, whole := false) -> void:
	main.audio.play("m_aco" if k in SWORD else ("m_pano" if tab == "traje" else "m_toque"), 0.7) # a escolha soa como o que se pega na mao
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


func _num(l: Array) -> Array:
	var o := []
	for i in l.size():
		o.append([i, l[i]])
	return o


## Opcoes com foto: cada uma [id, nome]; foto = nome do arquivo com %s no lugar do id
func _photos(l: Array, foto: String, de := []) -> Array:
	return l.map(func(x: Array) -> Dictionary: return {"id": x[0], "name": x[1], "foto": CARD % (foto % str(x[0])), "de": "" if de.is_empty() else de[x[0]]})


func _dyes(names: Array, cols: Array, orig := "") -> Array:
	var o := []
	for i in cols.size():
		var c: String = cols[i] if cols[i] != "" else orig
		o.append({"id": i, "name": names[i], "cor": c if c != "" else "3a3d41"})
	return o


## O que se pode mudar em cada aba: [chave, nome, cartoes, remonta o corpo?]
func _parts() -> Array:
	var m: Dictionary = main.me
	var sx := "_" + Visual.sex(m)
	var o := []
	match tab:
		"corpo":
			o = [["quem", "Pessoa", Visual.GENTE.map(func(g: Dictionary) -> Dictionary: return {"id": g.id, "name": g.name, "de": g.de, "foto": CARD % ("quem_" + g.id)}), true],
				["corpo", "Corpo", _photos(Visual.Corpo.TIPOS, "corpo_%s" + sx), true],
				["altura", "Altura", _photos(Visual.Corpo.ALTURAS, "altura_%s" + sx), true],
				["skin_c", "Pele", _dyes(Visual.SKIN_N, Visual.SKIN, str(Visual.pessoas().pele[m.quem]))],
				["hair", "Cabelo", _photos(Visual.hairs(), "hair_%s" + sx)],
				["hair_c", "Cor do cabelo", _dyes(Visual.HAIR_N, Visual.HAIR_C)]]
			if Visual.sex(m) == "m":
				o.append(["beard", "Barba", _photos(Visual.beards(), "beard_%s")])
		"traje":
			o = [["outfit", "Roupa", _photos(Visual.OUTFIT, "outfit_%s" + sx), true],
				["c_top", "Cor: " + {"kimono": "quimono", "gibao": "camisa", "cota": "forro"}.get(m.outfit, "túnica"), _dyes(Visual.CLOTH_N, Visual.CLOTH)],
				["p_top", "Estampa de cima", _photos(_num(Visual.PAT), "pat_%s")],
				["c_bottom", "Cor: " + ("hakama" if m.outfit == "kimono" else "calça"), _dyes(Visual.CLOTH_N, Visual.CLOTH)],
				["p_bottom", "Estampa de baixo", _photos(_num(Visual.PAT), "pat_%s")],
				["c_belt", "Cor: " + ("cinto" if m.outfit in ["cota", "gibao"] else "faixa"), _dyes(Visual.CLOTH_N, Visual.CLOTH)]]
			if m.outfit == "gibao":
				o.append(["c_armor", "Cor: couro", _dyes(Visual.ARMOR_N, Visual.ARMOR)])
			if m.outfit in ["tunica", "manto"] or m.head == "turbante":
				o.append(["c_det", "Cor: " + ("lenço" if m.outfit == "manto" or m.head == "turbante" else "bordado"), _dyes(Visual.CLOTH_N, Visual.CLOTH)])
			o.append(["head", "Cabeça", _photos(Visual.HEAD, "head_%s" + sx)])
			o.append(["face", "Rosto", _photos(Visual.FACE, "face_%s" + sx)])
		"espada":
			var sw := []
			for i in Visual.SWORDS.size():
				sw.append({"id": i, "name": Visual.SWORDS[i].name, "foto": CARD % ("model_%d" % i)})
			var nm := func(x: Dictionary) -> String: return x.name
			o = [["model", "Modelo", sw], ["length", "Tamanho", _photos(_num(Arsenal.LENGTHS.map(nm)), "length_%s", ["Mão mais rápida, alcance curto", "Rápida, alcança menos", "Equilibrada", "Alcança mais, demora mais", "O maior alcance, a mais lenta"])], ["weight", "Peso", _photos(_num(Arsenal.WEIGHTS.map(nm)), "weight_%s", ["Muito rápida, bate fraco", "Rápida, bate menos", "Equilibrada", "Bate forte, cansa mais", "Bate muito forte, lenta"])], ["finish", "Aço", _photos(_num(Visual.FINISH), "finish_%s")]]
			if Visual.SWORDS[m.model].mesh == "katana":
				o.append(["tsuba", "Guarda", _photos(Visual.TSUBA, "tsuba_%s")])
				if m.tsuba != "":
					o.append(["metal", "Metal da guarda", _photos(_num(Visual.METAL.map(func(x: Array) -> String: return x[0])), "metal_%s")])
			o.append(["wrap", "Cor do cabo", _dyes(Visual.WRAP_N, Visual.WRAP)])
	return o


func _wide() -> float: ## largura do painel
	return clampf(size.x * 0.56, 660.0, 920.0)


func _look() -> void:
	_head("PERSONALIZAÇÃO")
	var v := _area()
	v.anchor_right = 0.0
	v.offset_right = LEFT + _wide()
	v.add_child(F.pick_row(TABS, func() -> String: return tab, func(k: String) -> void:
		main.audio.play("m_toque", 0.7)
		rolo.settle()
		tab = k
		_fill()
		_dress(), 30, 66))
	chips = HFlowContainer.new()
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(chips)
	hint = F.label("", 24, F.TEXT)
	v.add_child(hint)
	rolo = Rolo.new()
	rolo.ticked.connect(func() -> void: main.audio.play("m_toque", 0.35))
	rolo.picked.connect(func(x: Variant) -> void:
		for p: Array in _parts():
			if p[0] == part[tab]:
				_set_(p[0], x, p.size() > 3)
				break
		_chips())
	v.add_child(rolo)
	var r := F.btn("SORTEAR", _tap(_shuffle), 28, 66)
	r.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	r.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	r.offset_left = -60
	r.offset_right = -60
	r.offset_top = 22
	body.add_child(r)
	_fill()


func _shuffle() -> void:
	rolo.settle()
	var old: String = main.me.outfit + main.me.corpo + main.me.altura
	var n: Dictionary = Visual.rival(1, randi(), main.me.quem)
	var keep := {"corpo": ["corpo", "altura", "skin_c", "hair", "hair_c", "beard"], "traje": ["outfit", "head", "face", "c_top", "c_bottom", "c_belt", "c_armor", "c_det", "p_top", "p_bottom"], "espada": SWORD}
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
		_dress()


## As palavras que dizem o que o carrossel mostra; mudam com a roupa, com a espada e com a pessoa.
func _chips() -> void:
	for c in chips.get_children():
		chips.remove_child(c)
		c.queue_free()
	F.pick_row(_parts().map(func(p: Array) -> Array: return [p[0], p[1]]), func() -> String: return part[tab], func(k: String) -> void:
		main.audio.play("m_toque", 0.7)
		rolo.settle()
		part[tab] = k
		_wheel_on(), 25, 52, chips)
	var m: Dictionary = main.me
	hint.text = ""
	if tab == "corpo" and part.corpo in ["hair", "hair_c"] and m.head in ["nasal", "turbante", "capuz"]:
		hint.text = "O que está na cabeça cobre o cabelo. Troque em Traje."
	elif part.corpo == "beard" and tab == "corpo" and m.beard != "" and m.face == "pano":
		hint.text = "O lenço cobre a barba. Troque em Traje."
	hint.visible = hint.text != ""


func _wheel_on() -> void:
	for p: Array in _parts():
		if p[0] == part[tab]:
			rolo.ratio = 0.46 if p[2][0].has("cor") else 0.69
			rolo.fill(p[2], main.me[p[0]])
			return


func _fill() -> void:
	if not _parts().any(func(p: Array) -> bool: return p[0] == part[tab]): # a opcao sumiu com a troca
		part[tab] = _parts()[0][0]
	_chips()
	_wheel_on()
	_blade_off()
	if is_instance_valid(bars):
		bars.queue_free()
	bars = null
	if tab == "espada":
		_blade_on()
		_stats()


## O que a espada escolhida faz na luta.
func _stats() -> void:
	if is_instance_valid(bars):
		bars.queue_free()
	var m: Dictionary = main.me
	bars = PanelContainer.new()
	bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.028, 0.038, 0.050, 0.66)
	bg.set_content_margin_all(18)
	bars.add_theme_stylebox_override("panel", bg)
	bars.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	bars.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	bars.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bars.offset_left = -40
	bars.offset_right = -40
	bars.offset_top = -30
	bars.offset_bottom = -30
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	bars.add_child(v)
	var w := clampf(size.x - LEFT - _wide() - 110.0, 300.0, 500.0)
	var l := F.label(Visual.SWORDS[m.model].desc, 24, F.TEXT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = w
	v.add_child(l)
	for b: Array in Arsenal.bars(Arsenal.stats(Visual.sword(m), "livre")):
		v.add_child(F.gauge(b[0], b[1], w))
	body.add_child(bars)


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
func _plain() -> VBoxContainer: ## tela simples, de linhas
	var v := _area()
	v.offset_top = 128
	v.anchor_right = 0.0
	v.offset_right = LEFT + 820.0
	v.add_theme_constant_override("separation", 18)
	return v


func _onoff(name: String, cur: Callable, pick: Callable) -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := F.label(name, 28, F.TEXT)
	l.custom_minimum_size.x = 820.0 * 0.42
	h.add_child(l)
	var r := F.pick_row([[true, "Ligado"], [false, "Desligado"]], cur, func(x: bool) -> void:
		main.audio.play("m_toque", 0.7)
		pick.call(x), 28, 72)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(r)
	return h


func _graphics() -> void:
	_head("GRÁFICO")
	var v := _plain()
	var c: Dictionary = main.cfg
	v.add_child(F.label("Qualidade", 28, F.TEXT))
	v.add_child(F.pick_row(_num(Quality.LEVELS.map(func(x: Dictionary) -> String: return x.name)), func() -> int: return c.level, func(k: int) -> void:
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
		main.menu("grafico"), 34, 88))
	v.add_child(_onoff("Mostrar FPS", func() -> bool: return c.fps, func(x: bool) -> void:
		c.fps = x
		main._store()))
	v.add_child(F.label("Versão %s" % main.fresh.title(), 24, F.DIM))
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		v.add_child(F.label("Este celular não tem Vulkan: a imagem sai simplificada.", 24, F.DIM))


func _volume() -> void:
	_head("VOLUME")
	var v := _plain()
	for x: Array in [["Geral", "sfx"], ["Luta", "luta"], ["Ambiente", "amb"]]:
		var k: String = x[1]
		var s := F.slide(x[0], Save.data[k], func(n: float) -> void:
			Save.data[k] = n
			Save.store()
			main.audio.refresh(), 820)
		v.add_child(s)
		if k != "amb": # ao soltar, ouve-se como ficou
			(s.get_child(1) as HSlider).drag_ended.connect(func(_c: bool) -> void: main.audio.play("clang" if k == "luta" else "m_toque", 0.7))
	v.add_child(_onoff("Vibração", func() -> bool: return Save.data.vibrate, func(x: bool) -> void:
		Save.data.vibrate = x
		Save.store()))


# ---------------------------------------------------------------- a cena atras
## Para onde a camera olha: perto do que se esta' mudando.
func _want() -> Array:
	var p := Vector3(1.10, 0, 0)
	var r: Node3D = main.duel.rigs[0]
	if tab != "espada" and r.pos.has("Head"): # a cabeca fica um pouco a' frente do corpo: e' ela que se centra
		p.x = (r.global_transform * (r.pos.Head as Vector3)).x
	if tab == "espada":
		var far := maxf(1.0, float(show_blade.get_meta("tip")) / 0.86) if is_instance_valid(show_blade) else 1.0
		return [p + Vector3(0.0, 1.08, 1.25 + 3.5 * far), p + Vector3(0, 1.00 - 0.16 * (far - 1.0), 1.25), 26.0]
	if part[tab] in ["quem", "skin_c", "hair", "hair_c", "beard", "head", "face"]:
		return [p + Vector3(0.0, 1.52, 2.25), p + Vector3(0, 1.45, 0), 20.0]
	return [p + Vector3(0.0, 1.10, 3.9), p + Vector3(0, 0.90, 0), 30.0]


func _gui_input(e: InputEvent) -> void:
	if page == "visual" and e is InputEventMouseMotion and e.button_mask & 1:
		turn += e.relative.x * 0.009


func scene(d: float) -> void:
	t += d
	var duel: Node3D = main.duel
	if stale:
		stale = false
		duel.recast(Visual.build(main.me), Visual.build(main.foe))
		for r in duel.rigs:
			r.calm = true
		if tab == "espada" and page == "visual":
			_blade_on()
	var near := page == "visual"
	# o quadro cobre o 3D inteiro: fora da personalizacao o video nao desenha a cena
	back_.modulate.a = move_toward(back_.modulate.a, 0.0 if near else 1.0, d * 4.0)
	back_.visible = back_.modulate.a > 0.0
	shade.visible = back_.modulate.a < 1.0
	warm = maxi(0, warm - 1)
	main.win.box.render_target_update_mode = SubViewport.UPDATE_ALWAYS if near or back_.modulate.a < 1.0 or warm > 0 else SubViewport.UPDATE_DISABLED
	duel.rigs[1].visible = false
	if not near:
		duel.rigs[0].visible = false
		return
	duel.sim.f[0].x = 1.10
	duel.rigs[0].position = Vector3(1.10, 0, 0)
	duel.rigs[0].rotation.y = turn
	duel.rigs[0].animate(duel.sim.f[0], 1.0, d, 0.0)
	duel.rigs[0].visible = tab != "espada"
	if not duel.rigs[1].pos.has("Hips"): # o rival nao aparece, mas a sombra de contato pergunta onde ele esta': longe
		duel.rigs[1].position = Vector3(9, 0, 0)
		duel.rigs[1].animate(duel.sim.f[1], 1.0, d, 0.0)
		duel.rigs[1].visible = false
	if is_instance_valid(show_blade):
		_place_blade()
	var w := _want()
	if now.is_empty() or back_.modulate.a >= 0.9: # chega ja' no lugar
		now = w.duplicate()
	var k := 1.0 - exp(-d * 5.0)
	for i in 3:
		now[i] = lerp(now[i], w[i], k)
	var c: Camera3D = duel.cam
	c.fov = now[2]
	var sway := Vector3(sin(t * 0.13) * 0.10, sin(t * 0.17) * 0.03, 0) * 0.15
	c.position = now[0] + sway
	c.look_at(now[1] + sway * 0.6)
	# quem se personaliza fica no meio do espaco livre a' direita do painel
	var asp := size.x / maxf(1.0, size.y)
	var free := (LEFT + _wide()) / maxf(1.0, size.x)
	c.h_offset = -free * asp * tan(deg_to_rad(c.fov) * 0.5) * now[0].distance_to(now[1])
	duel.arena.contact(duel.rigs)

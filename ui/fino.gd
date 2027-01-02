extends RefCounted
## Interface do ONE HIT FINISH: letra fina sobre a paisagem, sem caixas. O escolhido ganha um traco de pincel vermelho.

const Foto = preload("res://real/foto.gd")
const TEXT := Color("c9ccd0")
const DIM := Color("8b9098")
const RED := Color("c2261f")
static var _f := {}


static func font(fine := false, space := 1) -> Font:
	var k := "%s%d" % [fine, space]
	if not _f.has(k):
		var v := FontVariation.new()
		v.base_font = load("res://assets/fonts/%s.woff2" % ("menu_fina" if fine else "menu"))
		v.spacing_glyph = space
		_f[k] = v
	return _f[k]


static func label(t: String, size := 20, c := TEXT, fine := false, space := 1) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font(fine, space))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.04, 0.55))
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func _halo() -> GradientTexture2D:
	if not _f.has("halo"):
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.75, 0.10, 0.07, 0.46), Color(0.62, 0.07, 0.05, 0.16), Color(0.5, 0.05, 0.04, 0.0)])
		g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 128
		t.height = 64
		_f.halo = t
	return _f.halo


## Traco de pincel embaixo do que esta' escolhido; mark(b, true) mostra.
static func mark(b: Control, on: bool, quick := false) -> void:
	var m: Control = b.get_meta("marca") if b.has_meta("marca") else null
	if m == null:
		if not on:
			return
		m = Control.new()
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		m.show_behind_parent = true
		b.add_child(m)
		b.set_meta("marca", m)
		var h := TextureRect.new()
		h.texture = _halo()
		h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		h.offset_left = -26
		h.offset_right = 26
		h.offset_top = -8
		h.offset_bottom = 10
		m.add_child(h)
		var r := TextureRect.new()
		r.texture = load("res://assets/ui/risco.png")
		r.modulate = RED
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		r.offset_left = -8
		r.offset_right = 18
		r.offset_top = -11
		r.offset_bottom = -1
		m.add_child(r)
		m.modulate.a = 0.0
	if quick:
		m.modulate.a = 1.0 if on else 0.0
		return
	var tw := m.create_tween()
	tw.tween_property(m, "modulate:a", 1.0 if on else 0.0, 0.18)


static func _bare(b: Button, size: int, c: Color, fine := false, space := 1) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font(fine, space))
	b.add_theme_font_size_override("font_size", size)
	for k in ["font_color", "font_hover_color"]:
		b.add_theme_color_override(k, c)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.04, 0.5))
	b.add_theme_constant_override("shadow_offset_y", 1)
	for s in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(s, StyleBoxEmpty.new())


## So' a palavra. Largura do texto, altura boa para o dedo.
static func word(t: String, cb: Callable, size := 31, h := 62, c := TEXT) -> Button:
	var b := Button.new()
	b.text = t
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size.y = h
	_bare(b, size, c)
	b.button_down.connect(func() -> void: mark(b, true))
	b.pressed.connect(cb)
	return b


static func _pad(c: Color, edge: Color, w := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = edge
	s.set_border_width_all(w)
	s.set_corner_radius_all(3)
	s.content_margin_left = 24
	s.content_margin_right = 24
	return s


## Botao com moldura. tint() marca o escolhido; main = a acao da tela (JOGAR).
static func btn(t: String, cb: Callable, size := 30, h := 72, main := false) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size.y = h
	_bare(b, size, Color.WHITE if main else TEXT)
	b.set_meta("main", main)
	tint(b, main)
	b.pressed.connect(cb)
	return b


static func tint(b: Button, on: bool) -> void:
	var c := (Color(0.60, 0.13, 0.10, 0.96) if b.get_meta("main", false) else Color(0.30, 0.075, 0.065, 0.90)) if on else Color(0.040, 0.048, 0.058, 0.72)
	var e := Color(0.89, 0.85, 0.78, 0.75) if on else Color(1, 1, 1, 0.16)
	for s in ["normal", "hover"]:
		b.add_theme_stylebox_override(s, _pad(c, e, 2 if on else 1))
	b.add_theme_stylebox_override("pressed", _pad(c.lightened(0.10), Color(1, 1, 1, 0.8), 2))
	for k in ["font_color", "font_hover_color"]:
		b.add_theme_color_override(k, Color.WHITE if on else TEXT)


## Uma fila de botoes, um so' escolhido.
static func pick_row(list: Array, cur: Callable, pick: Callable, size := 30, h := 72, box: Container = null) -> Container:
	var f: Container = box if box else HBoxContainer.new()
	for k in ["separation", "h_separation", "v_separation"]:
		f.add_theme_constant_override(k, 10)
	var bs := []
	for o: Array in list:
		var b := btn(o[1], func() -> void:
			pick.call(o[0])
			for i in bs.size():
				if is_instance_valid(bs[i]):
					tint(bs[i], list[i][0] == cur.call()), size, h)
		if box == null:
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tint(b, o[0] == cur.call())
		b.set_meta("id", o[0])
		bs.append(b)
		f.add_child(b)
	return f


static func _fall() -> GradientTexture2D: ## escurece a base do cartao, para ler o nome
	if not _f.has("fall"):
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(0.02, 0.025, 0.03, 0.0), Color(0.02, 0.025, 0.03, 0.62), Color(0.02, 0.025, 0.03, 0.94)])
		g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill_from = Vector2(0, 0)
		t.fill_to = Vector2(0, 1)
		t.width = 8
		t.height = 128
		_f.fall = t
	return _f.fall


## Moldura de ferro velho (on = dourada, a do escolhido): cantos de 48 pontos inteiros, o resto estica.
static func frame(on := false) -> Control:
	var tx: Texture2D = load("res://assets/ui/moldura%s.png" % ("_on" if on else ""))
	var e := Control.new()
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	e.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	e.draw.connect(func() -> void:
		var xs := [[0.0, 96.0, 0.0, 48.0], [96.0, 64.0, 48.0, e.size.x - 96.0], [160.0, 96.0, e.size.x - 48.0, 48.0]]
		var ys := [[0.0, 96.0, 0.0, 48.0], [96.0, 64.0, 48.0, e.size.y - 96.0], [160.0, 96.0, e.size.y - 48.0, 48.0]]
		for a: Array in xs:
			for b: Array in ys:
				if a[0] != 96.0 or b[0] != 96.0:
					e.draw_texture_rect_region(tx, Rect2(a[2], b[2], a[3], b[3]), Rect2(a[0], b[0], a[1], b[1])))
	return e


## Cartao em pe': foto (ou cor) inteira, nome embaixo e, se houver, uma linha que explica. So' o desenho: quem recebe o toque e' o dono.
## sign: a foto e' um simbolo, no meio do espaco acima do nome
## meta "marca_" = moldura de escolhido; meta "foto" = a imagem
static func plate(t: String, de := "", foto := "", size := 27, cor := "", sign := false) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.clip_contents = true
	var bg := ColorRect.new()
	bg.color = Color(cor) if cor != "" else Color(0.055, 0.064, 0.075, 0.94)
	c.add_child(bg)
	var im := TextureRect.new()
	if foto != "":
		im.texture = Foto.tex(foto)
	im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	im.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	c.add_child(im)
	c.set_meta("foto", im)
	if sign:
		im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var fall := TextureRect.new()
	fall.texture = _fall()
	fall.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c.add_child(fall)
	for x: Control in [bg, im, fall]:
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
		x.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if sign:
		im.offset_left = 44
		im.offset_right = -44
		im.offset_top = 34
		im.anchor_bottom = 0.64
		im.offset_bottom = 0
		fall.visible = false
		var ln := ColorRect.new() # fio de ouro entre o simbolo e o nome
		ln.color = Color(0.60, 0.50, 0.35, 0.55)
		ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ln.anchor_left = 0.34
		ln.anchor_right = 0.66
		ln.anchor_top = 0.70
		ln.anchor_bottom = 0.70
		ln.offset_bottom = 1.5
		c.add_child(ln)
		bg.color = Color(0.040, 0.047, 0.056, 0.90)
	fall.anchor_top = 0.42 if de != "" else (0.72 if cor != "" else 0.60)
	fall.offset_top = 0
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	v.grow_vertical = Control.GROW_DIRECTION_BEGIN
	v.offset_left = 16
	v.offset_right = -16
	v.offset_bottom = -26
	v.offset_top = -26
	if sign: # o nome logo abaixo do fio
		v.grow_vertical = Control.GROW_DIRECTION_END
		v.offset_left = 8 if de == "" else 18
		v.offset_right = -v.offset_left
		v.anchor_top = 0.735
		v.offset_top = 0
		v.offset_bottom = -14
	v.add_theme_constant_override("separation", 4)
	c.add_child(v)
	for p: Array in [[t, size, Color("eceae5")], [de, maxi(22, size - (10 if sign else 5)), Color("b4b8bd")]]:
		if p[0] == "":
			continue
		var l := label(p[0], p[1], p[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_constant_override("line_spacing", -2)
		v.add_child(l)
	c.add_child(frame())
	var on := frame(true)
	on.modulate.a = 0.0
	c.add_child(on)
	c.set_meta("marca_", on)
	return c


## O mesmo cartao, mas um botao: as telas que so' tem duas ou tres saidas.
static func card(t: String, de: String, foto: String, cb: Callable, s: Vector2, size := 27, off := false, sign := false) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = s
	b.set_meta("nome", t)
	for k in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	var c := plate(t, de, foto, size, "", sign)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(c)
	if off:
		(c.get_meta("foto") as Control).modulate = Color(0.45, 0.47, 0.50)
	var m: Control = c.get_meta("marca_")
	b.button_down.connect(func() -> void: m.modulate.a = 1.0)
	b.button_up.connect(func() -> void: m.create_tween().tween_property(m, "modulate:a", 0.0, 0.25))
	b.pressed.connect(cb)
	return b


static func slide(name: String, v: float, cb: Callable, w := 720) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.custom_minimum_size = Vector2(w, 74)
	var n := label(name, 28, TEXT)
	n.custom_minimum_size.x = w * 0.42
	h.add_child(n)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = v
	s.focus_mode = Control.FOCUS_NONE
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_FILL
	var a := StyleBoxFlat.new()
	a.bg_color = Color(1, 1, 1, 0.18)
	a.content_margin_top = 4
	a.content_margin_bottom = 4
	var b: StyleBoxFlat = a.duplicate()
	b.bg_color = RED
	s.add_theme_stylebox_override("slider", a)
	s.add_theme_stylebox_override("grabber_area", b)
	s.add_theme_stylebox_override("grabber_area_highlight", b)
	s.value_changed.connect(cb)
	h.add_child(s)
	return h


## Barra fina de atributo (0..1).
static func gauge(name: String, v: float, w := 470) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.custom_minimum_size = Vector2(w, 35)
	var n := label(name, 24, TEXT)
	n.custom_minimum_size.x = 190
	h.add_child(n)
	var back := ColorRect.new()
	back.color = Color(1, 1, 1, 0.14)
	back.custom_minimum_size = Vector2(w - 200.0, 5)
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var f := ColorRect.new()
	f.color = Color("c9ccd0")
	f.size = Vector2((w - 200.0) * v, 5)
	back.add_child(f)
	h.add_child(back)
	return h


## Sombra que entra pela esquerda (k = forca) e por baixo.
static func shade(k: float, wide := 0.62) -> ColorRect:
	var r := ColorRect.new()
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := Shader.new()
	s.code = "shader_type canvas_item;\nuniform float k; uniform float wide;\nvoid fragment(){ float x = smoothstep(wide, 0.0, UV.x); float a = x * mix(0.45, 1.0, smoothstep(0.0, 0.62, UV.y)) * k; a = max(a, smoothstep(0.62, 1.05, UV.y) * 0.5 * min(k, 1.0)); a += (fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5) - 0.5) * 0.008; COLOR = vec4(0.028, 0.038, 0.050, a); }"
	var m := ShaderMaterial.new()
	m.shader = s
	m.set_shader_parameter("k", k)
	m.set_shader_parameter("wide", wide)
	r.material = m
	return r

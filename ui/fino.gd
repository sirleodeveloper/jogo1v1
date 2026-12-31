extends RefCounted
## Interface do ONE HIT FINISH: letra fina sobre a paisagem, sem caixas. O escolhido ganha um traco de pincel vermelho.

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


## Varias palavras; a escolhida fica clara e riscada.
static func words(list: Array, cur: Callable, pick: Callable, size := 21, gap := 26, h := 52) -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", gap)
	f.add_theme_constant_override("v_separation", 0)
	var bs := []
	var paint := func(quick: bool) -> void:
		for i in list.size():
			var on: bool = list[i][0] == cur.call()
			mark(bs[i], on, quick)
			for k in ["font_color", "font_hover_color"]:
				bs[i].add_theme_color_override(k, Color.WHITE if on else DIM)
	for o: Array in list:
		var b := Button.new()
		b.text = o[1]
		b.custom_minimum_size.y = h
		_bare(b, size, DIM)
		b.pressed.connect(func() -> void:
			pick.call(o[0])
			paint.call(false))
		bs.append(b)
		f.add_child(b)
	paint.call(true)
	return f


## nome      ‹  valor  ›
static func step(name: String, list: Array, cur: Callable, pick: Callable, w := 470) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.custom_minimum_size.x = w
	h.add_theme_constant_override("separation", 0)
	var n := label(name, 18, DIM)
	n.custom_minimum_size.x = 158
	h.add_child(n)
	var v := label("", 19, Color("e3e4e5"))
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.clip_text = true
	var at := func() -> int:
		for i in list.size():
			if list[i][0] == cur.call():
				return i
		return 0
	var show := func() -> void: v.text = list[at.call()][1]
	var go := func(d: int) -> void:
		pick.call(list[posmod(at.call() + d, list.size())][0])
		show.call()
	for d in [-1, 1]:
		var b := Button.new()
		b.text = "‹" if d < 0 else "›"
		_bare(b, 34, TEXT, true)
		b.custom_minimum_size = Vector2(62, 50)
		b.pressed.connect(go.bind(d))
		h.add_child(b)
		if d < 0:
			h.add_child(v)
	show.call()
	return h


## Pastilhas de cor. A cor "" e' a de origem: um anel com um risco.
static func dyes(name: String, cols: Array, cur: Callable, pick: Callable, w := 470) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.custom_minimum_size.x = w
	h.add_theme_constant_override("separation", 0)
	var n := label(name, 18, DIM)
	n.custom_minimum_size.x = 158
	h.add_child(n)
	var g := GridContainer.new()
	g.columns = {15: 8, 10: 5}.get(cols.size(), 7 if cols.size() > 8 else 8)
	g.add_theme_constant_override("h_separation", 5)
	g.add_theme_constant_override("v_separation", 5)
	h.add_child(g)
	var bs := []
	var paint := func() -> void:
		for i in cols.size():
			var s := StyleBoxFlat.new()
			s.bg_color = Color(cols[i]) if cols[i] != "" else Color(0.5, 0.5, 0.5, 0.10)
			s.set_corner_radius_all(3)
			s.set_border_width_all(2 if i == cur.call() else 1)
			s.border_color = Color("f0ece4") if i == cur.call() else Color(1, 1, 1, 0.20)
			for k in ["normal", "hover", "pressed"]:
				bs[i].add_theme_stylebox_override(k, s)
	for i in cols.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2((w - 132.0) / g.columns - 5.0, 42)
		_bare(b, 15, DIM)
		if cols[i] == "":
			b.text = "orig."
		b.pressed.connect(func() -> void:
			pick.call(i)
			paint.call())
		bs.append(b)
		g.add_child(b)
	paint.call()
	return h


static func slide(name: String, v: float, cb: Callable, w := 470) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.custom_minimum_size = Vector2(w, 54)
	var n := label(name, 19, DIM)
	n.custom_minimum_size.x = 180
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
	a.content_margin_top = 2
	a.content_margin_bottom = 2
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
	h.custom_minimum_size = Vector2(w, 26)
	var n := label(name, 18, TEXT)
	n.custom_minimum_size.x = 158
	h.add_child(n)
	var back := ColorRect.new()
	back.color = Color(1, 1, 1, 0.14)
	back.custom_minimum_size = Vector2(w - 170.0, 3)
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var f := ColorRect.new()
	f.color = Color("c9ccd0")
	f.size = Vector2((w - 170.0) * v, 3)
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

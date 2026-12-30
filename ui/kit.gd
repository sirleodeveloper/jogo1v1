extends RefCounted
## Peças de interface: tinta preta, osso e vermelho de sangue seco. Nada brilha.

const CREAM := Color("ddd6c8")
const DIM := Color("9b9488")
const ACCENT := Color("7d1c18")
const BLOOD := Color("b8493c") ## o vermelho que se lê como letra
const INK := Color("100f11")
const DARK := Color(0.055, 0.053, 0.060, 0.84)

static var _theme: Theme


static func box(c: Color, skew := 0.0, pad := 14, radius := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.skew = Vector2(skew, 0)
	s.set_corner_radius_all(radius)
	if pad == 14: # botão: só um fio embaixo
		s.border_width_bottom = 2
		s.border_color = Color(CREAM, 0.22)
	s.content_margin_left = pad + 4
	s.content_margin_right = pad + 4
	s.content_margin_top = pad * 0.6
	s.content_margin_bottom = pad * 0.6
	return s


static func theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font = load("res://assets/fonts/body.woff2")
	t.default_font_size = 23
	t.set_color("font_color", "Label", CREAM)
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", CREAM)
	t.set_color("font_focus_color", "Button", CREAM)
	t.set_color("font_disabled_color", "Button", Color(CREAM, 0.35))
	t.set_stylebox("normal", "Button", box(Color(0.075, 0.072, 0.080, 0.80)))
	t.set_stylebox("hover", "Button", box(Color(0.14, 0.13, 0.14, 0.90)))
	t.set_stylebox("pressed", "Button", box(ACCENT))
	t.set_stylebox("disabled", "Button", box(Color(0.075, 0.072, 0.080, 0.45)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("panel", "PanelContainer", box(DARK, 0.0, 18, 2))
	t.set_constant("separation", "VBoxContainer", 10)
	t.set_constant("separation", "HBoxContainer", 10)
	_theme = t
	return t


static func label(txt: String, size := 21, color := CREAM, title := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if title:
		l.add_theme_font_override("font", load("res://assets/fonts/title.woff2"))
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
		l.add_theme_constant_override("shadow_offset_y", 2)
	return l


static func button(txt: String, cb: Callable, big := false, min_w := 0) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(min_w, 66 if big else 54)
	if big:
		b.add_theme_font_override("font", load("res://assets/fonts/title.woff2"))
		b.add_theme_font_size_override("font_size", 29)
	b.pressed.connect(cb)
	return b


static func primary(b: Button) -> Button:
	b.add_theme_stylebox_override("normal", box(ACCENT))
	b.add_theme_stylebox_override("hover", box(ACCENT.lightened(0.1)))
	b.add_theme_stylebox_override("pressed", box(Color("5a1210")))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, Color("f0e6d8"))
	return b


## Linha "nome  <  valor  >"
static func stepper(name: String, get_text: Callable, change: Callable) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var n := label(name, 19, DIM)
	n.custom_minimum_size.x = 98
	h.add_child(n)
	var v := label(get_text.call(), 21)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.custom_minimum_size.x = 150
	var go := func(d: int) -> void:
		change.call(d)
		v.text = get_text.call()
	var a := button("‹", go.bind(-1), false, 58)
	var b := button("›", go.bind(1), false, 58)
	for x in [a, b]:
		x.custom_minimum_size.y = 50
		x.add_theme_font_size_override("font_size", 30)
	h.add_child(a)
	h.add_child(v)
	h.add_child(b)
	return h


static func swatches(name: String, colors: Array, cur: int, pick: Callable) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	var n := label(name, 19, DIM)
	n.custom_minimum_size.x = 98
	h.add_child(n)
	var btns := []
	var paint := func(sel: int) -> void:
		for i in btns.size():
			var c := Color(colors[i])
			var s := box(c, 0.0, 0, 2)
			if i == sel:
				s.set_border_width_all(3)
				s.border_color = CREAM
			for st in ["normal", "hover", "pressed"]:
				btns[i].add_theme_stylebox_override(st, s)
	for i in colors.size():
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(34 if colors.size() > 8 else 42, 46)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void:
			pick.call(i)
			paint.call(i))
		btns.append(b)
		h.add_child(b)
	paint.call(cur)
	return h

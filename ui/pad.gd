extends Control
## Folha da gravura: o dedo risca a lâmina aberta. A guarda fica à esquerda e a ponta à direita.

const Kit = preload("res://ui/kit.gd")
const Engrave = preload("res://view/engrave.gd")
signal changed(text: String)
const MOST := 420 ## pontos guardados

var strokes := []
var drawing := false
var metal := Color("a3a9b0")
var ink := Color("16161a")


func _init() -> void:
	custom_minimum_size = Vector2(880, 110)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _sheet(p: Vector2) -> Vector2:
	return (p / size * Vector2(256, 32)).clamp(Vector2(1, 1), Vector2(255, 31))


func _count() -> int:
	var n := 0
	for s in strokes:
		n += s.size()
	return n


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed and _count() < MOST:
			drawing = true
			strokes.append([_sheet(e.position)])
		elif drawing:
			drawing = false
			_done()
		accept_event()
		queue_redraw()
	elif e is InputEventMouseMotion and drawing:
		var p := _sheet(e.position)
		var last: Vector2 = strokes[-1][-1]
		if (p - last).length() > 1.6 and _count() < MOST:
			strokes[-1].append(p)
			queue_redraw()
		accept_event()


func undo() -> void:
	if strokes:
		strokes.pop_back()
		_done()


func clear() -> void:
	strokes.clear()
	_done()


func _done() -> void:
	queue_redraw()
	changed.emit(Engrave.encode(strokes))


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, metal.darkened(0.42))
	draw_rect(Rect2(0, size.y * 0.80, size.x, size.y * 0.20), metal.darkened(0.12)) # fio
	for i in 9:
		draw_line(Vector2(size.x * i / 8.0, 0), Vector2(size.x * i / 8.0, size.y), Color(0, 0, 0, 0.10), 1.0)
	draw_line(Vector2(0, size.y * 0.5), Vector2(size.x, size.y * 0.5), Color(0, 0, 0, 0.14), 1.0)
	var k := size / Vector2(256, 32)
	for s in strokes:
		if s.size() == 1:
			draw_circle(s[0] * k, 3.4, ink)
		else:
			var l := PackedVector2Array()
			for p in s:
				l.append(p * k)
			draw_polyline(l, ink, 6.5, true)
	if strokes.is_empty():
		draw_string(load("res://assets/fonts/body.woff2"), Vector2(24, size.y * 0.5 + 8), "Risque aqui com o dedo. A guarda fica deste lado.", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0, 0, 0, 0.55))

extends Control
## Barras de atributos com marca do valor anterior.
const Kit = preload("res://ui/kit.gd")
var rows := []
var shown := {}

func _init() -> void:
	custom_minimum_size = Vector2(330, 204)

func set_rows(r: Array) -> void:
	rows = r
	for x in rows:
		if not shown.has(x[0]):
			shown[x[0]] = x[1]
	queue_redraw()

func _process(d: float) -> void:
	var moved := false
	for x in rows:
		var v: float = lerpf(shown[x[0]], x[1], 1.0 - exp(-10.0 * d))
		if absf(v - shown[x[0]]) > 0.0005:
			shown[x[0]] = v
			moved = true
	if moved:
		queue_redraw()

func _draw() -> void:
	var f: Font = load("res://assets/fonts/body.woff2")
	var y := 0.0
	for x in rows:
		draw_string(f, Vector2(0, y + 21), x[0], HORIZONTAL_ALIGNMENT_LEFT, 136, 17, Kit.DIM)
		var w := size.x - 142.0
		var v: float = shown[x[0]]
		draw_colored_polygon(_stroke(Vector2(140, y + 8), w), Color(0, 0, 0, 0.35))
		if v > 0.01:
			draw_colored_polygon(_stroke(Vector2(140, y + 8), w * v), Kit.ACCENT.lerp(Color("f3cf7a"), v))
		y += 34.0

func _stroke(p: Vector2, w: float) -> PackedVector2Array:
	return PackedVector2Array([p + Vector2(0, 3), p + Vector2(w * 0.3, 0), p + Vector2(w, 2), p + Vector2(w - 4, 14), p + Vector2(w * 0.5, 16), p + Vector2(3, 14)])

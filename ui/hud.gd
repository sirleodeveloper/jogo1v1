extends Control
## Nome, assaltos ganhos, fôlego e ferimentos. Sem barra de vida.
const Sim = preload("res://sim/duel_sim.gd")
const Kit = preload("res://ui/kit.gd")

var sim: Sim
var names := ["Você", "Rival"]
var shown := [1.0, 1.0]
var ghost := [1.0, 1.0]
var inset := 0.0
var title: Label
var note: Label
var side_note := [null, null]
var tw: Tween
var title_font: Font
var body_font: Font


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	title_font = load("res://assets/fonts/title.woff2")
	body_font = load("res://assets/fonts/body.woff2")
	title = Kit.label("", 92, Kit.CREAM, true)
	title.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	title.offset_left = -500
	title.offset_right = 500
	title.offset_top = 118
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.pivot_offset = Vector2(500, 60)
	title.modulate.a = 0
	add_child(title)
	note = Kit.label("", 26, Kit.CREAM)
	note.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	note.offset_left = -500
	note.offset_right = 500
	note.offset_top = 232
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_outline_color", Color(0.12, 0.08, 0.1, 0.8))
	note.add_theme_constant_override("outline_size", 8)
	note.modulate.a = 0
	add_child(note)


func say(t: String, sub := "", hold := 0.9) -> void:
	if tw:
		tw.kill()
	title.text = t
	note.text = sub
	title.scale = Vector2.ONE * 1.25
	title.modulate.a = 0
	note.modulate.a = 0
	tw = create_tween()
	tw.tween_property(title, "scale", Vector2.ONE, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(title, "modulate:a", 1.0, 0.10)
	tw.parallel().tween_property(note, "modulate:a", 1.0, 0.2)
	tw.tween_interval(hold)
	tw.tween_property(title, "modulate:a", 0.0, 0.3)
	tw.parallel().tween_property(note, "modulate:a", 0.0, 0.3)


func _process(d: float) -> void:
	if sim == null:
		return
	for i in 2:
		var v: float = sim.f[i].stamina / 100.0
		shown[i] = lerpf(shown[i], v, 1.0 - exp(-18.0 * d))
		ghost[i] = maxf(shown[i], move_toward(ghost[i], shown[i], d * 0.35))
	queue_redraw()


func _draw() -> void:
	if sim == null:
		return
	var w := minf(430.0, size.x * 0.34)
	for i in 2:
		var o := sim.f[i]
		var s := 1.0 if i == 0 else -1.0
		var x0 := 34.0 + inset if i == 0 else size.x - 34.0 - inset
		var y := 62.0
		var tx := x0 if i == 0 else x0 - 400
		draw_string_outline(title_font, Vector2(tx, 46), names[i], HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT, 400, 32, 8, Color(0.1, 0.07, 0.09, 0.55))
		draw_string(title_font, Vector2(tx, 46), names[i], HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT, 400, 32, Kit.CREAM)
		_bar(x0, y, w, s, 1.0, Color(0.1, 0.07, 0.09, 0.55))
		_bar(x0, y, w, s, ghost[i], Color(Kit.CREAM, 0.45))
		var c := Color("8fc0b4")
		if o.exhausted:
			c = Color("d9584a") if int(Time.get_ticks_msec() / 130) % 2 else Color("8c3a36")
		elif not o.can_combine():
			c = Color("e0a04c")
		_bar(x0, y, w, s, shown[i], c)
		# marca: abaixo dela, uma ação de cada vez
		var mx := x0 + s * w * Sim.COMBO_STAMINA / Sim.MAX_STAMINA
		draw_line(Vector2(mx, y - 2), Vector2(mx, y + 17), Color(Kit.CREAM, 0.85), 3.0)
		# assaltos
		for k in Sim.WINS_NEEDED:
			var p := Vector2(x0 + s * (w - 14 - k * 34), 34)
			if k < o.wins:
				draw_line(p + Vector2(-9, 9), p + Vector2(9, -9), Kit.ACCENT, 6, true)
				draw_line(p + Vector2(-9, 1), p + Vector2(-1, 9), Kit.ACCENT, 5, true)
			else:
				draw_line(p + Vector2(-9, 9), p + Vector2(9, -9), Color(0.1, 0.07, 0.09, 0.5), 6, true)
		var st := []
		if o.arm_wound:
			st.append("braço ferido")
		if o.leg_wound:
			st.append("perna ferida")
		if o.exhausted:
			st.append("sem fôlego")
		elif not o.can_combine():
			st.append("ofegante")
		if not st.is_empty():
			var t := ", ".join(st)
			draw_string_outline(body_font, Vector2(tx, 104), t, HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT, 400, 20, 7, Color(0.1, 0.07, 0.09, 0.75))
			draw_string(body_font, Vector2(tx, 104), t, HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT, 400, 20, Color("ffb199"))
	if not sim.training:
		var left := maxi(0, ceili((Sim.ROUND_LIMIT - sim.clock) / 60.0))
		var txt := "morte súbita" if sim.sudden else str(left)
		var fs := 24 if sim.sudden else 38
		draw_string_outline(title_font, Vector2(size.x * 0.5 - 100, 96), txt, HORIZONTAL_ALIGNMENT_CENTER, 200, fs, 8, Color(0.1, 0.07, 0.09, 0.6))
		draw_string(title_font, Vector2(size.x * 0.5 - 100, 96), txt, HORIZONTAL_ALIGNMENT_CENTER, 200, fs, Color("ffb199") if sim.sudden else Kit.CREAM)


func _bar(x: float, y: float, w: float, s: float, v: float, c: Color) -> void:
	if v < 0.015:
		return
	var l := w * v
	draw_colored_polygon(PackedVector2Array([Vector2(x, y + 2), Vector2(x + s * l * 0.4, y), Vector2(x + s * l, y + 2), Vector2(x + s * (l - 7), y + 13), Vector2(x + s * l * 0.5, y + 15), Vector2(x + s * 4, y + 13)]), c)

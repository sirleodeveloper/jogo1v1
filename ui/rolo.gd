extends Control
## Carrossel de cartoes em pe'. O dedo arrasta para o lado (ou toca num cartao do lado) e o do meio e' o escolhido.
## items: [{id, name, de?, foto? (caminho), cor? (hex), nota? (Callable -> String: por que ainda nao da')}]

signal picked(id: Variant)
signal ticked ## passou por um cartao
const F = preload("res://ui/fino.gd")
const Foto = preload("res://real/foto.gd")
const SLACK := 14.0 ## o dedo pode tremer isto e ainda e' um toque
var items := []
var ratio := 0.69 ## largura / altura do cartao
var gap := 18.0
var text := 27
var pos := 0.0 ## onde o rolo esta' (em cartoes)
var goal := 0
var cards := {}
var chosen: Variant
var held := false
var moved := 0.0
var speed := 0.0
var last := 0
var stamp := 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	resized.connect(_place)


func fill(list: Array, cur: Variant) -> void:
	for c: Control in cards.values():
		c.queue_free()
	cards.clear()
	items = list
	chosen = cur
	goal = 0
	for i in items.size():
		if items[i].id == cur:
			goal = i
	pos = goal
	last = goal
	held = false
	_place()


func _round() -> bool: ## da' a volta: depois do ultimo vem o primeiro
	return items.size() > 4


func at() -> int:
	return posmod(roundi(pos), items.size())


func _card_size() -> Vector2:
	return Vector2(size.y * ratio, size.y)


func _gui_input(e: InputEvent) -> void:
	if items.is_empty():
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			held = true
			moved = 0.0
			speed = 0.0
			stamp = Time.get_ticks_msec()
		elif held:
			held = false
			if moved < SLACK:
				_touch(e.position.x)
			else:
				if Time.get_ticks_msec() - stamp > 90: # parou antes de soltar
					speed = 0.0
				to(roundi(pos + clampf(speed * 0.16, -3.0, 3.0)))
		accept_event()
	elif e is InputEventMouseMotion and held:
		var step: float = e.relative.x / (_card_size().x + gap)
		moved += absf(e.relative.x)
		if moved >= SLACK:
			pos -= step
			if not _round():
				pos = clampf(pos, -0.35, items.size() - 0.65)
		var now := Time.get_ticks_msec()
		speed = lerpf(speed, -step / maxf(0.004, (now - stamp) / 1000.0), 0.5)
		stamp = now
		accept_event()
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		to(goal + (-1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1))
		accept_event()


func _touch(x: float) -> void:
	var k := roundi((x - size.x * 0.5) / (_card_size().x + gap))
	to(roundi(pos) + k)


func to(i: int) -> void:
	goal = i if _round() else clampi(i, 0, items.size() - 1)


## Chega ja': quem aperta JOGAR com o rolo andando leva o cartao para onde ele ia.
func settle() -> void:
	if items.is_empty():
		return
	held = false
	pos = goal
	_pick()


func _pick() -> void:
	goal = posmod(goal, items.size())
	pos = goal
	var it: Dictionary = items[goal]
	if it.id == chosen or (it.has("nota") and it.nota.call() != ""):
		return
	chosen = it.id
	picked.emit(it.id)


func _process(d: float) -> void:
	if items.is_empty() or not is_visible_in_tree():
		return
	if not held:
		pos = lerpf(pos, goal, 1.0 - exp(-d * 11.0))
		if absf(pos - goal) < 0.012:
			_pick()
	if at() != last:
		last = at()
		ticked.emit()
	_place()


func _place() -> void:
	var n := items.size()
	var s := _card_size()
	if n == 0 or s.y < 10.0:
		return
	var see := size.x * 0.5 / (s.x + gap) + 0.6
	for i in n:
		var o := float(i) - pos
		if _round():
			o = fposmod(o + n * 0.5, n) - n * 0.5
		if absf(o) > see:
			if cards.has(i):
				cards[i].visible = false
			continue
		if not cards.has(i):
			cards[i] = _card(items[i], s)
			add_child(cards[i])
		var c: Control = cards[i]
		if c.size != s:
			c.size = s
			c.pivot_offset = s * 0.5
		var far := clampf(absf(o), 0.0, 1.0)
		c.visible = true
		c.scale = Vector2.ONE * lerpf(0.985, 0.86, far)
		c.position = Vector2(size.x * 0.5 + o * (s.x + gap) - s.x * 0.5 - signf(o) * far * s.x * 0.05, 0)
		c.modulate = Color.WHITE.lerp(Color(0.95, 0.95, 0.95, clampf(see - absf(o), 0.0, 0.95)) if items[i].has("cor") else Color(0.68, 0.70, 0.73, clampf(see - absf(o), 0.0, 0.92)), far) # cor nao escurece: e' por ela que se escolhe
		c.z_index = 1 if far < 0.5 else 0
		(c.get_meta("marca_") as Control).modulate.a = 1.0 - clampf(far * 2.2, 0.0, 1.0)
		if c.has_meta("nota"):
			var txt: String = items[i].nota.call()
			(c.get_meta("nota") as Label).text = txt
			(c.get_meta("foto") as Control).modulate = Color.WHITE if txt == "" else Color(0.32, 0.33, 0.35)


func _card(it: Dictionary, s: Vector2) -> Control:
	var c := F.plate(it.name, it.get("de", ""), it.get("foto", ""), text, it.get("cor", ""))
	c.size = s
	c.pivot_offset = s * 0.5
	c.set_meta("id", it.id)
	if it.has("nota"):
		var l := F.label("", 24, F.TEXT)
		l.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		l.set_anchors_and_offsets_preset(Control.PRESET_HCENTER_WIDE)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.offset_top = -30
		c.add_child(l)
		c.set_meta("nota", l)
	return c

extends Control
## Controles na tela: direcional livre à esquerda (qualquer ângulo, devagar ou rápido), três botões à direita.
const Sim = preload("res://sim/duel_sim.gd")
const Kit = preload("res://ui/kit.gd")

const RADIUS := 92.0
const DEAD := 0.14 ## folga no centro
var bits := 0
var stick_id := -1
var stick_home := Vector2.ZERO
var stick_c := Vector2.ZERO
var stick_v := Vector2.ZERO
var buttons := [] ## {bit, pos, r, id, name}
var inset := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	resized.connect(layout)
	layout()


func layout() -> void:
	var s := size
	stick_home = Vector2(168 + inset, s.y - 158)
	if stick_id < 0:
		stick_c = stick_home
	buttons = [
		{"bit": Sim.ATTACK, "pos": Vector2(s.x - 142 - inset, s.y - 132), "r": 78.0, "id": -1, "name": "atacar"},
		{"bit": Sim.BLOCK, "pos": Vector2(s.x - 306 - inset, s.y - 92), "r": 60.0, "id": -1, "name": "bloquear"},
		{"bit": Sim.DODGE, "pos": Vector2(s.x - 92 - inset, s.y - 290), "r": 58.0, "id": -1, "name": "esquivar"},
	]
	queue_redraw()


func reset() -> void:
	bits = 0
	stick_id = -1
	stick_v = Vector2.ZERO
	stick_c = stick_home
	for b in buttons:
		b.id = -1
	queue_redraw()


func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventScreenTouch:
		var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
		if e.pressed:
			if p.y < 110.0:
				return
			var best := -1
			var bd := 1e9
			for i in buttons.size():
				var d: float = p.distance_to(buttons[i].pos) - buttons[i].r
				if d < 34.0 and d < bd:
					bd = d
					best = i
			if best >= 0:
				buttons[best].id = e.index
			elif p.x < size.x * 0.46 and stick_id < 0:
				stick_id = e.index
				stick_c = p if p.distance_to(stick_home) > RADIUS * 0.8 else stick_home
				stick_v = p - stick_c
		else:
			if e.index == stick_id:
				stick_id = -1
				stick_v = Vector2.ZERO
				stick_c = stick_home
			for b in buttons:
				if b.id == e.index:
					b.id = -1
		_update()
	elif e is InputEventScreenDrag and e.index == stick_id:
		stick_v = get_global_transform_with_canvas().affine_inverse() * e.position - stick_c
		if stick_v.length() > RADIUS * 1.35:
			stick_c += stick_v - stick_v.limit_length(RADIUS * 1.35)
			stick_v = stick_v.limit_length(RADIUS * 1.35)
		_update()


## Rumo pedido, de 0 a 1: perto do centro anda devagar, na borda anda tudo.
func stick() -> Vector2:
	var l := stick_v.length() / (RADIUS * 0.86)
	return stick_v.normalized() * clampf((l - DEAD) / (1.0 - DEAD), 0.0, 1.0) if l > DEAD else Vector2.ZERO


func _update() -> void:
	bits = 0
	if stick_v.length() > 24.0:
		if absf(stick_v.x) > absf(stick_v.y):
			bits |= Sim.RIGHT if stick_v.x > 0 else Sim.LEFT
		else:
			bits |= Sim.DOWN if stick_v.y > 0 else Sim.UP
	for b in buttons:
		if b.id >= 0:
			bits |= b.bit
	queue_redraw()


func read() -> int:
	var k := 0
	for p in [[KEY_LEFT, KEY_A, Sim.LEFT, JOY_BUTTON_DPAD_LEFT], [KEY_RIGHT, KEY_D, Sim.RIGHT, JOY_BUTTON_DPAD_RIGHT], [KEY_UP, KEY_W, Sim.UP, JOY_BUTTON_DPAD_UP], [KEY_DOWN, KEY_S, Sim.DOWN, JOY_BUTTON_DPAD_DOWN],
			[KEY_J, KEY_Z, Sim.ATTACK, JOY_BUTTON_X], [KEY_K, KEY_X, Sim.BLOCK, JOY_BUTTON_RIGHT_SHOULDER], [KEY_L, KEY_C, Sim.DODGE, JOY_BUTTON_A]]:
		if Input.is_physical_key_pressed(p[0]) or Input.is_physical_key_pressed(p[1]) or Input.is_joy_button_pressed(0, p[3]):
			k |= p[2]
	var v := stick()
	var pad := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if v == Vector2.ZERO and pad.length() > 0.2:
		v = pad.limit_length(1.0)
		if v.length() > 0.45: # o lado que manda escolhe o golpe, como na tela
			k |= (Sim.RIGHT if v.x > 0 else Sim.LEFT) if absf(v.x) > absf(v.y) else (Sim.DOWN if v.y > 0 else Sim.UP)
	if v == Vector2.ZERO:
		return bits | k
	return Sim.pack(bits | k, v)


func _draw() -> void:
	var ink := Color(Kit.CREAM, 0.72)
	var c := stick_c
	draw_circle(c, RADIUS, Color(0.05, 0.05, 0.06, 0.26))
	draw_arc(c, RADIUS, 0.2, TAU + 0.05, 48, Color(ink, 0.35), 2.0, true)
	# marcas em volta e um arco que acende no rumo do dedo
	for i in 8:
		var v := Vector2.from_angle(i * PI / 4)
		draw_line(c + v * RADIUS * 0.80, c + v * RADIUS * (0.92 if i % 2 == 0 else 0.86), Color(ink, 0.55), 3.0, true)
	var way := stick()
	if way != Vector2.ZERO:
		draw_arc(c, RADIUS, way.angle() - 0.42, way.angle() + 0.42, 14, Color(Kit.CREAM, 0.35 + 0.55 * way.length()), 5.0, true)
	draw_circle(c + stick_v.limit_length(RADIUS * 0.72), 34.0, Color(Kit.CREAM, 0.50 if stick_id >= 0 else 0.22))
	for b in buttons:
		var on2: bool = b.id >= 0
		draw_circle(b.pos, b.r, Color(Kit.ACCENT, 0.75) if on2 else Color(0.05, 0.05, 0.06, 0.34))
		draw_arc(b.pos, b.r, 0.5, TAU + 0.35, 48, Color(ink, 0.45), 2.0, true)
		var p: Vector2 = b.pos
		var r: float = b.r
		match b.bit:
			Sim.ATTACK:
				_sword(p + Vector2(0, -4), r * 0.62, ink)
			Sim.BLOCK:
				var s := r * 0.48
				draw_polyline(PackedVector2Array([p + Vector2(-s, -s), p + Vector2(0, -s * 1.25), p + Vector2(s, -s), p + Vector2(s * 0.9, s * 0.25), p + Vector2(0, s * 1.2), p + Vector2(-s * 0.9, s * 0.25), p + Vector2(-s, -s)]), ink, 4.0, true)
			Sim.DODGE:
				for k in 2:
					var o2 := p + Vector2(-10 + k * 18, 0)
					draw_polyline(PackedVector2Array([o2 + Vector2(-8, -17), o2 + Vector2(9, 0), o2 + Vector2(-8, 17)]), ink, 4.5, true)


func _sword(p: Vector2, s: float, ink: Color) -> void:
	var d := Vector2(0.707, -0.707)
	var n := d.orthogonal()
	draw_colored_polygon(PackedVector2Array([p + d * s, p + d * s * 0.8 + n * 6, p - d * s * 0.35 + n * 6, p - d * s * 0.35 - n * 6, p + d * s * 0.8 - n * 6]), ink)
	draw_line(p - d * s * 0.38 + n * 19, p - d * s * 0.38 - n * 19, ink, 6.0, true)
	draw_line(p - d * s * 0.4, p - d * s * 0.85, ink, 8.0, true)

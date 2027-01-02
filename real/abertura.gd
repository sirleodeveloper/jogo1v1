extends Control
## A abertura: o nome sobre o preto, uma katana corta a tela e o nome, e as duas metades abrem como cortina sobre o menu.
## So' na entrada do jogo. Um toque adianta. Enquanto o nome esta' na tela, o menu e' montado por baixo.

signal shown ## o nome ja' esta' inteiro na tela: pode montar o menu (o celular para um instante e ninguem ve)
signal done
const Foto = preload("res://real/foto.gd")
const BLACK := Color(0.030, 0.028, 0.030)
const NAME_IN := 0.75
const AIM := 0.42 ## a espada entra e para
const CUT := 0.17 ## o golpe
const HOLD := 0.13 ## o risco aceso antes de abrir
const OPEN := 0.85
const SLOPE := 0.17 ## inclinacao do corte
const GRIP := 0.40 ## ponto da espada (da ponta para o cabo) que corre na reta do corte
var audio: Node
var go := false ## o menu esta' pronto
var t := 0.0 ## tempo desde que o nome comecou
var s := -1.0 ## tempo desde que a espada entrou; < 0 = ainda nao
var asked := false
var hurry := false
var rang := 0
var name_ := Foto.tex("res://assets/real/menu/nome.bin")
var blade := Foto.tex("res://assets/real/menu/lamina.bin")


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	process_mode = Node.PROCESS_MODE_ALWAYS


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		hurry = true


func _process(d: float) -> void:
	d = minf(d, 1.0 / 30.0) # o tranco de montar o menu nao come a animacao
	t += d
	if not asked and t >= NAME_IN:
		asked = true
		shown.emit()
	if s < 0.0:
		if go and (t > 2.1 or hurry):
			s = 0.0
			audio.play("draw", 0.8)
	else:
		s += d
		if rang == 0 and s >= AIM - 0.03:
			rang = 1
			audio.play("whoosh_2", 1.0)
			audio.play("corte", 0.55)
		elif rang == 1 and s >= AIM + CUT * 0.5:
			rang = 2
			audio.play("parry", 0.45, 0.9)
		if s >= AIM + CUT + HOLD:
			mouse_filter = Control.MOUSE_FILTER_IGNORE # o menu ja' aceita o dedo
		if s >= AIM + CUT + HOLD + OPEN:
			done.emit()
			queue_free()
			return
	queue_redraw()


## A reta do corte passa pelo meio da tela.
func _line(x: float) -> Vector2:
	return size * 0.5 + Vector2(x - size.x * 0.5, (x - size.x * 0.5) * SLOPE)


## Onde a espada esta' no instante u: [x sobre a reta do corte, giro]. O risco nasce exatamente nela.
func _at(u: float) -> Array:
	var k := clampf((u - AIM) / CUT, 0.0, 1.0)
	var e := k * k * (3.0 - 2.0 * k)
	var inn := 1.0 - pow(1.0 - clampf(u / (AIM * 0.8), 0.0, 1.0), 3.0)
	var back := smoothstep(AIM * 0.55, AIM, u) * (1.0 - k) # toma impulso
	return [lerpf(lerpf(-420.0, size.x * 0.115, inn) - 50.0 * back, size.x + 560.0, e), deg_to_rad(lerpf(80.0 - 12.0 * back, 150.0, e))]


func _draw() -> void:
	var w := minf(size.x * 0.70, size.y * 1.62)
	var box := Rect2(size * 0.5 - Vector2(w, w * name_.get_height() / name_.get_width()) * 0.5, Vector2(w, w * name_.get_height() / name_.get_width()))
	var a := smoothstep(0.10, NAME_IN, t)
	box = box.grow_individual(w * 0.012 * (1.0 - a), 0, w * 0.012 * (1.0 - a), 0) # as letras assentam
	var n := Vector2(-SLOPE, 1.0).normalized()
	var along := Vector2(1.0, SLOPE).normalized()
	var k := clampf((s - AIM - CUT - HOLD) / OPEN, 0.0, 1.0)
	var open := k * k * (1.6 - 0.6 * k) # sai devagar e ganha peso
	var far := size.y * 0.5 + size.x * 0.5 * SLOPE + 60.0
	if s < AIM + CUT:
		draw_rect(Rect2(Vector2.ZERO, size), BLACK)
		draw_texture_rect(name_, box, false, Color(1, 1, 1, a))
	else:
		for side: float in [-1.0, 1.0]:
			var off := n * side * (open * far + minf(1.0, (s - AIM - CUT) / HOLD) * 3.0) + along * side * (open * 90.0 + minf(1.0, (s - AIM - CUT) / HOLD) * 5.0)
			var turn := side * open * 0.055
			draw_set_transform_matrix(Transform2D(turn, size * 0.5 + off) * Transform2D(0.0, -size * 0.5))
			var l := _line(-900.0)
			var r := _line(size.x + 900.0)
			var up := Vector2(0, side * size.y * 2.4)
			var half := PackedVector2Array([l, r, r + up, l + up])
			if k > 0.0: # a sombra da cortina no menu
				var sh := n * -side * 46.0 * smoothstep(0.0, 0.25, k)
				draw_polygon(PackedVector2Array([l, r, r + sh, l + sh]), PackedColorArray([Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.55), Color(0, 0, 0, 0), Color(0, 0, 0, 0)]))
			draw_colored_polygon(half, BLACK)
			for p: PackedVector2Array in Geometry2D.intersect_polygons(half, PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)])):
				var uv := PackedVector2Array()
				for q in p:
					uv.append((q - box.position) / box.size)
				draw_colored_polygon(p, Color.WHITE, uv, name_)
			draw_line(l, r, Color(0.86, 0.87, 0.88, 0.75 * (1.0 - smoothstep(0.1, 0.9, k))), 2.0, true) # o fio da borda
		draw_set_transform_matrix(Transform2D.IDENTITY)
	if s < 0.0:
		return
	_trail(n)
	_sword()


## O risco que a lamina deixa: fino, aceso, some depressa.
func _trail(n: Vector2) -> void:
	if s < AIM:
		return
	var x := minf(float(_at(s)[0]), size.x + 160.0)
	var old := clampf((s - AIM - CUT) / (HOLD + 0.22), 0.0, 1.0)
	var a := 1.0 - old
	if a <= 0.0:
		return
	for q: Array in [[9.0, 0.16, Color(0.80, 0.84, 0.90)], [3.2, 0.95, Color(0.97, 0.97, 0.95)]]:
		var tail := _line(-80.0)
		var head := _line(x)
		var mid := tail.lerp(head, 0.55)
		var h: Vector2 = n * float(q[0]) * (0.35 + 0.65 * a)
		draw_colored_polygon(PackedVector2Array([tail, mid - h, head, mid + h]), Color(q[2], float(q[1]) * a))


func _sword() -> void:
	if s > AIM + CUT + 0.06:
		return
	var long := size.y * 1.20
	var high := long * blade.get_height() / blade.get_width()
	for i in range(28, -1, -1): # o vulto que fica atras dela, so' durante o golpe
		var u := s - i * 0.0018
		if i > 0 and u < AIM:
			continue
		var q := _at(u)
		draw_set_transform_matrix(Transform2D(q[1], _line(q[0])))
		var c := Color(1, 1, 1, clampf(u / 0.12, 0.0, 1.0)) if i == 0 else Color(0.75, 0.81, 0.90, 0.08 * (1.0 - i / 29.0))
		draw_texture_rect(blade, Rect2(-long * GRIP, -high * 0.5, long, high), false, c)
	draw_set_transform_matrix(Transform2D.IDENTITY)

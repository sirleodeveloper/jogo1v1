extends TextureRect
## O quadro do menu: o salgueiro e as duas espadas. Parado e' uma foto; o vento, a nevoa e as folhas sao daqui.
## A foto tem 20:9. Tela mais estreita perde um pedaco da esquerda; mais larga, um pouco de cima.

const Foto = preload("res://real/foto.gd")
const LEAVES := 16
var t := 0.0
var soft := 0.0
var soft_to := 0.0
var side := 0.55
var bits := []
var over := Control.new() ## as folhas voando


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	texture = Foto.tex("res://assets/real/menu/fundo.bin")
	var m := ShaderMaterial.new()
	m.shader = load("res://real/shaders/menu.gdshader")
	m.set_shader_parameter("mask", load("res://assets/real/menu/vento.png"))
	material = m
	over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.draw.connect(_leaves)
	add_child(over)
	for i in LEAVES:
		bits.append(_leaf(randf()))


## Uma folha: onde nasce (sob a copa), quanto vive, tamanho e giro.
func _leaf(age := 0.0) -> Dictionary:
	return {"x": randf_range(0.42, 1.02), "y": randf_range(0.05, 0.45), "age": age, "life": randf_range(9.0, 15.0), "s": randf_range(5.0, 10.0), "r": randf() * TAU, "w": randf_range(0.7, 1.8), "c": Color("5b6a3a").lerp(Color("7d7440"), randf()).darkened(randf_range(0.1, 0.5))}


func _process(d: float) -> void:
	if not visible:
		return
	t += d
	soft = lerpf(soft, soft_to, 1.0 - exp(-d * 6.0))
	var asp := size.x / maxf(1.0, size.y)
	var cut := Vector4(0, 0, 1, 1)
	if asp < 20.0 / 9.0:
		cut.z = asp / (20.0 / 9.0)
		cut.x = 1.0 - cut.z
	else:
		cut.w = (20.0 / 9.0) / asp
		cut.y = (1.0 - cut.w) * 0.75
	var g := 0.5 + 0.5 * sin(t * 0.31) * sin(t * 0.17 + 1.0)
	for p: Array in [["t", t], ["gust", g], ["soft", soft], ["cut", cut], ["side", side]]:
		(material as ShaderMaterial).set_shader_parameter(p[0], p[1])
	for i in bits.size():
		var b: Dictionary = bits[i]
		b.age += d / b.life
		b.x -= d * (0.018 + 0.045 * g) * (0.7 + b.w * 0.3)
		b.y += d * (0.030 + 0.012 * sin(t * b.w + b.r))
		if b.age > 1.0 or b.y > 0.93:
			bits[i] = _leaf()
	over.queue_redraw()


func _leaves() -> void:
	for b: Dictionary in bits:
		var a := smoothstep(0.0, 0.08, b.age) * smoothstep(1.0, 0.85, b.age) * (1.0 - soft * 0.8)
		var turn: float = b.r + t * b.w + sin(t * 1.9 * b.w) * 0.6
		var flat := 0.25 + 0.75 * absf(sin(t * b.w * 1.3 + b.r)) # vista de lado some quase toda
		var at := Vector2(b.x, b.y) * size
		var u: Vector2 = Vector2.from_angle(turn) * float(b.s)
		var v: Vector2 = u.orthogonal() * 0.30 * flat
		over.draw_colored_polygon(PackedVector2Array([at - u, at - u * 0.3 + v, at + u * 0.35 + v * 0.8, at + u, at + u * 0.35 - v * 0.8, at - u * 0.3 - v]), Color(b.c, a * 0.9))

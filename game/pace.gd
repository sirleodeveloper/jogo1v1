extends Node
## Cuida da velocidade: teto de 60 quadros e nitidez do 3D que baixa sozinha quando o aparelho não acompanha.
## A interface fica sempre na nitidez total.

const Save = preload("res://game/save.gd")
const MIN := 0.55

var auto := 1.0
var t := 0.0
var n := 0
var low := 0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	Engine.max_fps = 60
	auto = clampf(Save.data.get("res", 1.0), MIN, 1.0)
	get_tree().root.size_changed.connect(apply)
	apply()


func apply() -> void:
	var v := get_tree().root
	var light: bool = Save.data.light == 0
	var k := minf(1.0, 800.0 / maxf(1.0, DisplayServer.window_get_size().y))
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	v.scaling_3d_scale = k * (0.62 if light else auto)
	v.msaa_3d = Viewport.MSAA_DISABLED if light else Viewport.MSAA_2X


func _process(d: float) -> void:
	if not OS.has_feature("mobile") or Save.data.light == 0 or d > 0.5:
		return
	t += d
	n += 1
	if t < 2.0:
		return
	low = low + 1 if n / t < 52.0 else 0
	t = 0.0
	n = 0
	if low >= 2 and auto > MIN:
		low = 0
		auto = maxf(MIN, auto - 0.12)
		Save.data.res = auto
		Save.store()
		apply()

extends Node
## Cuida da velocidade: quadros no compasso da tela e nitidez do 3D que baixa quando o aparelho não acompanha.
## A nitidez só troca com a tela escura, entre um lugar e outro: refazer as imagens de vídeo no meio da luta trava e arrisca queda.
## A interface fica sempre na nitidez total.

const Save = preload("res://game/save.gd")
const MIN := 0.55

var auto := 1.0
var t := 0.0
var n := 0
var low := 0
var goal := 60.0
var pending := false


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_beat()
	auto = clampf(Save.data.get("res", 1.0), MIN, 1.0)
	get_tree().root.size_changed.connect(func() -> void: pending = true)
	apply()


## Quadros por segundo que dividem certo a taxa da tela: 60 em 60 e 120 Hz, 72 em 144, 90 em 90 enquanto o aparelho aguentar.
func _beat() -> void:
	var hz := DisplayServer.screen_get_refresh_rate()
	goal = 60.0
	if hz > 61.0:
		goal = hz / maxf(1.0, floorf(hz / 60.0))
		if goal > 75.0 and Save.data.get("calm_fps", false):
			goal = 60.0
	Engine.max_fps = roundi(goal)


## Chamado atrás do escuro, na troca de tela.
func settle() -> void:
	if pending:
		pending = false
		apply()


func apply() -> void:
	var v := get_tree().root
	var light: bool = Save.data.light == 0
	var k := minf(1.0, 1080.0 / maxf(1.0, DisplayServer.window_get_size().y))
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
	low = low + 1 if n / t < goal * 0.87 else 0
	t = 0.0
	n = 0
	if low >= 2 and goal > 75.0: # primeiro abre mão dos quadros a mais
		low = 0
		Save.data.calm_fps = true
		Save.store()
		_beat()
	elif low >= 2 and auto > MIN:
		low = 0
		auto = maxf(MIN, auto - 0.12)
		Save.data.res = auto
		Save.store()
		pending = true

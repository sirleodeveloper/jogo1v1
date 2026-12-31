extends Node
## Cronometro do codigo do jogo: abre antes de todos os _process do quadro e fecha depois (sem contar a espera da tela).
var t0 := 0
var sum := 0.0


func _init() -> void:
	process_priority = -1000
	var e := End.new()
	e.head = self
	add_child(e)


func _process(_d: float) -> void:
	t0 = Time.get_ticks_usec()


class End extends Node:
	var head: Node

	func _init() -> void:
		process_priority = 1000

	func _process(_d: float) -> void:
		head.sum += (Time.get_ticks_usec() - head.t0) / 1000.0

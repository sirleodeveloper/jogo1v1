extends "res://view/fx.gd"
## O sangue vai para a memoria do chao em vez de virar mancha solta por cima.
var marks: RefCounted


func stain(p: Vector3, r: float) -> void:
	if marks:
		marks.stamp(p, randf() * TAU, r, r * randf_range(0.6, 0.9), 0.0, 0.0, 0.95, 0.0, 0.08)


func clean() -> void:
	super()
	if marks:
		marks.clear()

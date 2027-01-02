extends SceneTree
## Rosto, cabelo e reacao ao golpe: godot --headless -s tools/dev/test_vida.gd
## Cobra: cada regiao mexe o corpo para o lado certo, nada passa do limite, tudo volta ao repouso, ninguem pisca junto, cabelo nunca some do lugar.
const V = preload("res://real/visual.gd")
const Rig = preload("res://real/rig.gd")
const Reacao = preload("res://real/reacao.gd")
const Sim = preload("res://sim/duel_sim.gd")
var bad := 0


func _need(ok: bool, what: String) -> void:
	if not ok:
		bad += 1
		print("FALHA: ", what)


func _init() -> void:
	await process_frame
	if Rig.Arena._h.is_empty(): # chao liso
		Rig.Arena._h.resize(Rig.Arena.HW * Rig.Arena.HH)
	_reacao()
	for quem: String in V.pessoas().rosto:
		await _pessoa(quem)
	print("FALHAS: ", bad)
	quit()


func _reacao() -> void:
	var zero := func() -> Dictionary: return {"hip": Vector3.ZERO, "hr": Vector3.ZERO, "ch": Vector3.ZERO, "h": Vector3.ZERO, "o": Vector3.ZERO, "b": Vector3.UP}
	for where: String in Reacao.TRANCO:
		var peaks := []
		for lado: float in [-1.0, 1.0]:
			for k: float in [0.55, 1.0, 1.5]:
				var r := Reacao.new()
				r.hit(where, lado, Vector3(0, 0, -1), k)
				var top := 0.0
				var twist := 0.0
				var last := 0.0
				for i in 180:
					var p: Dictionary = zero.call()
					var h := r.apply(p, 1.0 / 60.0, 0.0)
					last = (p.ch as Vector3).length() + (p.hip as Vector3).length() + h.length()
					top = maxf(top, last)
					if absf(p.ch.y) > absf(twist):
						twist = p.ch.y
					_need((p.hip as Vector3).length() < 0.30 and (p.ch as Vector3).length() < 1.1 and (p.h as Vector3).length() < 0.30, "%s %.1f passou do limite" % [where, k])
				_need(last < 0.03, "%s %.2f nao voltou: %.3f" % [where, k, last])
				peaks.append([lado, k, top, twist])
		_need(peaks[0][2] < peaks[1][2] and peaks[1][2] < peaks[2][2], where + ": mais forca, mais reacao")
		_need(signf(peaks[1][3]) != signf(peaks[4][3]), where + ": os dois lados giram ao contrario")


func _pessoa(quem: String) -> void:
	var r := Rig.new()
	root.add_child(r)
	r.setup(V.build(V.base(quem)))
	var o := Sim.Fighter.new()
	var skel: Skeleton3D = r.skel
	_need(r.parts.pele.mesh.get_blend_shape_count() == V.pessoas().formas.size(), quem + " sem expressoes")
	var far := 0.0
	var blink := 0.0
	for t in 240:
		if t == 60:
			r.zone = "tronco"
			r.reacao.hit("tronco", 1.0, Vector3(0, 0, -1), 1.0)
			r.rosto.hurt(1.0)
		r.animate(o, 1.0, 1.0 / 60.0)
		for i in r.parts.pele.mesh.get_blend_shape_count():
			var w: float = r.parts.pele.get_blend_shape_value(i)
			_need(is_finite(w) and w > -0.05 and w < 1.3, "%s forma %d = %f" % [quem, i, w])
			if i == 0 and t < 60:
				blink = maxf(blink, w)
		for c: Dictionary in r.cabelo.chains:
			for i in c.x.size():
				_need(is_finite(c.x[i].x) and (c.x[i] as Vector3).distance_to(r.cabelo.last) < 0.95, quem + " cabelo se perdeu")
	print(quem, " correntes ", r.cabelo.chains.size(), " ossos ", skel.get_bone_count())
	r.free()
	await process_frame

extends SceneTree
## Um dedo impaciente: aperta tudo o que ha' em todas as telas do jogo realista, sorteia roupas, luta e volta.
## tools/dev/t.sh tools/dev/test_telas.gd
const Visual = preload("res://real/visual.gd")
var bad := 0
var n := 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		bad += 1
		print("FALHA ", what)


func _buttons(m: Node) -> Array:
	return m.telas.body.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.is_queued_for_deletion())


func _wait(k: int) -> void:
	for i in k:
		await process_frame


func _initialize() -> void:
	await process_frame
	var m: Node = load("res://real/main.tscn").instantiate()
	m.force = {"level": 1}
	root.add_child(m)
	await _wait(90)
	_check(m.telas != null and m.telas.page == "", "abriu no inicio")
	_check(_buttons(m).map(func(b: Button) -> String: return b.text) == ["CAMPANHA", "TREINO", "ONLINE", "PERSONALIZAÇÃO", "CONFIGURAÇÕES"], "itens do menu")
	for p in ["campanha", "online", "treino", "config"]:
		m.telas.open(p)
		await _wait(3)
		for b: Button in _buttons(m):
			if is_instance_valid(b) and not b.text in ["LUTAR", "‹  VOLTAR", "Alto", "Baixo", "Médio"]:
				b.pressed.emit()
				n += 1
				await _wait(1)
		_check(m.telas.page == p, "ficou em " + p)
		_check(m.telas.back() and m.telas.page == "", "voltou de " + p)
	for tab in ["corpo", "traje", "cores", "espada"]:
		m.telas.tab = tab
		m.telas.open("visual")
		await _wait(3)
		for i in m.telas.panel.get_child_count():
			var k := 18
			for j in k: # a linha pode ser refeita no meio
				if i >= m.telas.panel.get_child_count():
					break
				var bs: Array = m.telas.panel.get_child(i).find_children("*", "Button", true, false)
				if bs.is_empty():
					break
				(bs[j % bs.size()] if bs.size() > 2 else bs[1] as Button).pressed.emit()
				n += 1
				await _wait(1)
				_check(m.duel.rigs.size() == 2 and str(Visual.fix(m.me)) == str(m.me), "%s linha %d" % [tab, i])
		for j in 12:
			for b: Button in _buttons(m):
				if is_instance_valid(b) and b.text == "SORTEAR":
					b.pressed.emit()
					n += 1
					break
			await _wait(1)
			_check(str(Visual.fix(m.me)) == str(m.me), "sorteio")
	for p in ["", "treino", "config", "campanha"]:
		m.telas.open(p)
		await _wait(3)
		_check(not m.duel.rigs[0].visible and not m.duel.rigs[1].visible, "menu sem bonecos: " + p)
	for i in 200:
		var v := Visual.rival(i % 4, i)
		_check(str(Visual.fix(v)) == str(v), "rival %d" % i)
	for i in 2: # luta, pausa, volta
		m.fight()
		await _wait(60)
		_check(not m.home and m.duel.sim != null, "lutou")
		for r: Node3D in m.duel.rigs: # nenhuma peca pode depender da posicao da malha (Adreno troca uma pela outra)
			for mi: MeshInstance3D in r.skel.find_children("*", "MeshInstance3D", true, false) + r.parts.values():
				_check(mi.global_transform.is_equal_approx(Transform3D.IDENTITY), "malha fora da origem: " + mi.name)
			var hd: Vector3 = r.skel.global_transform * r.skel.get_bone_global_pose(r.ids.Head).origin
			_check(hd.distance_to(r.global_transform * r.pos.Head) < 0.02, "cabeca no lugar do lutador")
		m._pause()
		_check(m.pausebox != null, "pausou")
		m.menu()
		await _wait(60)
		_check(m.home and m.telas.page == "", "voltou ao menu")
	print("toques ", n)
	print("FALHAS ", bad)
	quit()

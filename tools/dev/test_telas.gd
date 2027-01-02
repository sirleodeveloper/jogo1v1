extends SceneTree
## Um dedo impaciente: aperta tudo o que ha' em todas as telas do jogo realista, sorteia roupas, luta e volta.
## tools/dev/t.sh tools/dev/test_telas.gd
const Visual = preload("res://real/visual.gd")
const Rolo = preload("res://ui/rolo.gd")
var bad := 0
var n := 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		bad += 1
		print("FALHA ", what)


func _buttons(m: Node) -> Array:
	return m.telas.body.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.is_queued_for_deletion())


func _name(b: Button) -> String:
	return str(b.get_meta("nome", b.text))


func _names(m: Node) -> Array:
	return _buttons(m).map(_name)


func _rolls(m: Node) -> Array:
	return m.telas.body.find_children("*", "Control", true, false).filter(func(c: Control) -> bool: return c is Rolo and not c.is_queued_for_deletion())


func _wait(k: int) -> void:
	for i in k:
		await process_frame


## Um dedo de verdade: desce, arrasta e sobe (em pontos da interface).
func _drag(from: Vector2, by: Vector2, k := 8) -> void:
	var xf := root.get_final_transform()
	for i in k + 2:
		var e: InputEvent
		if i == 0 or i == k + 1:
			e = InputEventScreenTouch.new()
			e.pressed = i == 0
			e.position = xf * (from if i == 0 else from + by)
		else:
			e = InputEventScreenDrag.new()
			e.position = xf * (from + by * (float(i) / k))
			e.relative = xf.basis_xform(by / k)
		Input.parse_input_event(e)
		await process_frame


func _initialize() -> void:
	await process_frame
	root.size = Vector2i(1600, 720)
	var m: Node = load("res://real/main.tscn").instantiate()
	m.force = {"level": 1}
	root.add_child(m)
	await _wait(90)
	_check(m.telas != null and m.telas.page == "", "abriu no inicio")
	var V := "‹  VOLTAR"
	var lv: Array = m.Bot.LEVELS.map(func(x: Dictionary) -> String: return x.name)
	var tree := {"": ["JOGAR", "PERSONALIZAÇÃO", "CONFIGURAÇÕES"], "jogar": [V, "CAMPANHA", "TREINO", "ONLINE"], "treino": [V] + lv + ["JOGAR"], "config": [V, "GRÁFICO", "VOLUME"], "online": [V], "campanha": [V]}
	for p: String in tree:
		m.telas.open(p)
		await _wait(3)
		_check(_names(m) == tree[p], "botoes de %s: %s" % [p, _names(m)])
		for b: Button in _buttons(m): # dedo: nada menor que 50 de altura, nada fora da tela
			_check(b.size.y >= 50.0 and Rect2(Vector2.ZERO, m.telas.size).encloses(b.get_global_rect()), "tamanho/lugar de %s em '%s' %s" % [_name(b), p, b.get_global_rect()])
	for p: String in m.telas.UP: # o voltar traz de volta
		m.telas.open(p)
		await _wait(2)
		_check(m.telas.back() and m.telas.page == m.telas.UP[p], "voltou de " + p)
	_check(not (func() -> bool: m.telas.open(""); return m.telas.back()).call(), "no inicio o voltar sai do jogo")
	for w: Array in [["", "JOGAR", "jogar"], ["", "PERSONALIZAÇÃO", "visual"], ["jogar", "TREINO", "treino"], ["jogar", "ONLINE", "online"], ["jogar", "CAMPANHA", "campanha"], ["", "CONFIGURAÇÕES", "config"], ["config", "GRÁFICO", "grafico"], ["config", "VOLUME", "volume"]]:
		m.telas.open(w[0])
		await _wait(2)
		for b: Button in _buttons(m):
			if _name(b) == w[1]:
				b.pressed.emit()
				break
		_check(m.telas.page == w[2], "%s abre %s" % [w[1], w[2]])
	for p in ["grafico", "volume"]:
		m.telas.open(p)
		await _wait(3)
		for b: Button in _buttons(m):
			if is_instance_valid(b) and not b.text in [V, "Alto", "Baixo", "Médio"]:
				b.pressed.emit()
				n += 1
				await _wait(1)
		_check(m.telas.page == p, "ficou em " + p)
	# treino: os dois carrosseis, com o dedo
	m.telas.open("treino")
	await _wait(30)
	var rs := _rolls(m)
	_check(rs.size() == 2 and rs[0].items.size() == 4 and rs[1].items.size() == m.Lugares.ORDER.size(), "dois carrosseis")
	for q: Array in [[rs[0], "mode"], [rs[1], "place"]]:
		var r: Control = q[0]
		var mid: Vector2 = r.get_global_rect().get_center()
		var seen := {}
		for i in r.items.size():
			r.to(i)
			await _wait(50)
			seen[m.cfg[q[1]]] = true
			_check(m.cfg[q[1]] == r.items[r.at()].id, "o do meio e' o escolhido: %s" % q[1])
		r.to(0)
		await _wait(60)
		seen[m.cfg[q[1]]] = true
		_check(seen.size() == r.items.size(), "passou por todos: %s %d" % [q[1], seen.size()])
		await _drag(mid, Vector2(-r._card_size().x - 30.0, 0))
		await _wait(60)
		_check(r.at() >= 1, "arrastou " + q[1])
		r.to(0)
		await _wait(60)
		await _drag(mid + Vector2(r._card_size().x + 10.0, 0), Vector2.ZERO)
		await _wait(60)
		_check(r.at() == 1 and m.cfg[q[1]] == r.items[1].id, "tocou no do lado " + q[1])
	for i in lv.size():
		for b: Button in _buttons(m):
			if b.text == lv[i]:
				b.pressed.emit()
				break
		await _wait(2)
		_check(int(m.cfg.bot) == i and m.telas.page == "treino", "nivel %d" % i)
	_rolls(m)[1].to(5) # sai com o rolo ainda andando: vale o destino
	m.telas.open("jogar")
	_check(m.cfg.place == m.Lugares.ORDER[5], "o rolo andando chega")
	_check(not "chuva" in m.Lugares.ORDER, "sem o mapa da chuva")
	# personalizacao: todo cartao de toda opcao, com todas as pessoas e roupas que mudam a lista
	for tab in ["corpo", "traje", "espada"]:
		m.telas.tab = tab
		m.telas.open("visual")
		await _wait(3)
		for who: String in (["kenji", "aiko"] if tab != "espada" else ["kenji"]):
			m.telas._set_("quem", who, true)
			await _wait(2)
			m.telas._fill()
			for i in 14:
				var ps: Array = m.telas._parts()
				if i >= ps.size():
					break
				var k: String = ps[i][0]
				var chip: Array = m.telas.chips.get_children().filter(func(b: Button) -> bool: return b.get_meta("id") == k)
				_check(chip.size() == 1, "opcao " + k)
				chip[0].pressed.emit()
				for x: Dictionary in ps[i][2]:
					_check(not x.has("foto") or FileAccess.file_exists(x.foto), "foto " + str(x.get("foto")))
				var r: Control = m.telas.rolo
				_check(r.items.size() == ps[i][2].size() and r.items[r.goal].id == m.me[k], "carrossel de " + k)
				for j in r.items.size():
					r.to(j)
					r.settle()
					n += 1
					await _wait(1)
					_check(m.me[k] == r.items[j].id and m.duel.rigs.size() == 2 and str(Visual.fix(m.me)) == str(m.me), "%s = %s" % [k, r.items[j].id])
		for j in 12:
			m.telas._shuffle()
			n += 1
			await _wait(2)
			_check(str(Visual.fix(m.me)) == str(m.me) and m.telas.rolo.items[m.telas.rolo.goal].id == m.me[m.telas.part[tab]], "sorteio " + tab)
	for p in ["", "jogar", "treino", "config", "campanha"]:
		m.telas.open(p)
		await _wait(3)
		_check(not m.duel.rigs[0].visible and not m.duel.rigs[1].visible, "menu sem bonecos: " + p)
	for i in 200:
		var v := Visual.rival(i % 4, i)
		_check(str(Visual.fix(v)) == str(v), "rival %d" % i)
	_check(m.win.box.render_target_update_mode == SubViewport.UPDATE_DISABLED, "o 3D descansa no menu")
	m.cfg.mode = "tres"
	m.cfg.place = "campo"
	for i in 2: # luta, pausa, volta
		m.fight()
		await _wait(60)
		_check(not m.home and m.duel.sim != null, "lutou")
		_check(m.win.box.render_target_update_mode == SubViewport.UPDATE_ALWAYS, "a luta desenha")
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

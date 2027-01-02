extends SceneTree
## A abertura: toca inteira, adianta com um toque, chega ao menu e larga o dedo para ele; a volta da luta nao repete.
## tools/dev/t.sh tools/dev/test_abertura.gd
const Abertura = preload("res://real/abertura.gd")
var bad := 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		bad += 1
		print("FALHA ", what)


func _find(m: Node) -> Array:
	return m.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c.get_script() == Abertura and not c.is_queued_for_deletion())


func _tap(at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = root.get_final_transform() * at
		e.pressed = down
		Input.parse_input_event(e)
		await process_frame
		await process_frame


func _initialize() -> void:
	await process_frame
	var frames := []
	for quick in [false, true]:
		root.size = Vector2i(1600, 720) if not quick else Vector2i(1280, 720)
		var m: Node = load("res://real/main.tscn").instantiate()
		root.add_child(m)
		await process_frame
		_check(_find(m).size() == 1, "abriu com o nome")
		_check(FileAccess.file_exists("user://update_ok"), "avisou que abriu")
		if quick:
			await _tap(Vector2(300, 300))
		var k := 0
		var early := false
		while not _find(m).is_empty() and k < 900:
			k += 1
			var o: Control = _find(m)[0]
			if o.s < 0.0 and m.telas != null and m.telas.page != "": # o toque do nome nao pode cair no menu
				early = true
			if o.s > o.AIM:
				_check(m.telas != null and m.fade.color.a < 0.02, "o menu esta' pronto quando a espada corta")
			await process_frame
		_check(not early, "o toque na abertura nao aperta o menu")
		frames.append(k)
		_check(k < 900 and m.telas.page == "", "chegou ao menu %d" % k)
		for b: Button in m.telas.body.find_children("*", "Button", true, false):
			if b.get_meta("nome", "") == "JOGAR":
				await _tap(b.get_global_rect().get_center())
				break
		await process_frame
		_check(m.telas.page == "jogar", "o dedo chega ao menu")
		m.menu()
		for i in 90:
			await process_frame
		_check(_find(m).is_empty(), "so' na entrada")
		m.queue_free()
		await process_frame
		await process_frame
	_check(frames[1] < frames[0], "o toque adianta %s" % [frames])
	print("quadros ", frames, "\nFALHAS: ", bad)
	quit()

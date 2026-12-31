extends Control
## Primeira cena do APK. Procura versão nova no GitHub, baixa o pacote, confere e abre o jogo.
## Não use preload de nada do jogo aqui: o pacote novo só vale para o que ainda não foi carregado.

const REPO := "sirleodeveloper/jogo1v1"
const FEED := "https://raw.githubusercontent.com/" + REPO + "/realista/updates/version.json"
const ALLOWED := ["https://raw.githubusercontent.com/" + REPO + "/", "https://github.com/" + REPO + "/releases/download/"]
const STATE := "user://update.json"
const OK_FLAG := "user://update_ok"
const PIECE := 2097152

var label := Label.new()
var bar := ColorRect.new()
var apk := {"build": 0}
var state := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.11, 0.09, 0.10)
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)
	label.set_anchors_and_offsets_preset(PRESET_CENTER)
	label.offset_left = -400
	label.offset_right = 400
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color("f4e8d2"))
	add_child(label)
	bar.color = Color("e8894a")
	bar.set_anchors_and_offsets_preset(PRESET_CENTER)
	bar.position += Vector2(-200, 54)
	bar.size = Vector2(0, 6)
	add_child(bar)
	apk = _json("res://version.json", {"build": 0})
	state = _json(STATE, {})
	_check_last_run()
	# o jogo aberto precisa saber qual APK esta' por baixo do pacote
	var fa := FileAccess.open("user://apk.json", FileAccess.WRITE)
	if fa:
		fa.store_string(JSON.stringify({"build": int(apk.build)}))
		fa.close()
	if FileAccess.file_exists("user://download.tmp"): # sobra do APK 0.1
		DirAccess.remove_absolute("user://download.tmp")
	if "--no-update" in OS.get_cmdline_user_args():
		_play()
		return
	await _update()
	_play()


func _json(p: String, d: Dictionary) -> Dictionary:
	if FileAccess.file_exists(p):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
		if v is Dictionary:
			return v
	return d


func _write() -> void:
	var f := FileAccess.open(STATE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))


## Se a última abertura com pacote baixado não chegou ao menu, descarta o pacote.
func _check_last_run() -> void:
	var bad: Array = state.get("bad", [])
	if state.get("trying", false):
		if FileAccess.file_exists(OK_FLAG):
			state["trying"] = false
			state["fails"] = 0
		else:
			state["fails"] = int(state.get("fails", 0)) + 1
			if state.fails >= 3:
				bad.append(int(state.get("build", 0)))
				_drop()
				state = {"bad": bad}
		_write()
	# APK mais novo que o pacote: o pacote não serve mais
	if state.has("build") and int(state.build) <= int(apk.build):
		_drop()
		state = {"bad": bad}
		_write()


func _drop() -> void:
	var p := _pack_path()
	if p != "" and FileAccess.file_exists(p):
		DirAccess.remove_absolute(p)


func _pack_path() -> String:
	return "user://pack_%d.pck" % int(state.build) if state.has("build") else ""


func _fetch(url: String, timeout: float, head := "Accept: */*") -> Array:
	var req := HTTPRequest.new()
	req.timeout = timeout
	req.use_threads = true
	add_child(req)
	var r: Array = [HTTPRequest.RESULT_CANT_CONNECT, 0, [], PackedByteArray()]
	if req.request(url, ["Cache-Control: no-cache", head]) == OK:
		r = await req.request_completed
	req.queue_free()
	return [r[1] if r[0] == HTTPRequest.RESULT_SUCCESS else 0, r[3]]


func _update() -> void:
	label.text = "Procurando atualização..."
	var feed := FEED
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--feed=") and OS.is_debug_build() and not OS.has_feature("mobile"):
			feed = a.trim_prefix("--feed=")
	var r := []
	for i in 2:
		r = await _fetch("%s?t=%d" % [feed, int(Time.get_unix_time_from_system() / 60)], 8.0)
		if r[0] == 200:
			break
	if r[0] != 200:
		await _say("Sem resposta da internet. Abrindo a versão instalada.")
		return
	var v: Variant = JSON.parse_string(r[1].get_string_from_utf8())
	if not (v is Dictionary) or not v.has_all(["build", "url", "sha256", "size"]):
		return
	var build := int(v.build)
	var cur := maxi(int(apk.build), int(state.get("build", 0)))
	if build <= cur or build in state.get("bad", []).map(func(x: Variant) -> int: return int(x)):
		return
	if int(v.get("min_apk", 0)) > int(apk.build):
		label.text = "Há uma versão nova que precisa ser instalada de novo.\nBaixe o APK mais recente no GitHub do projeto."
		await get_tree().create_timer(3.5).timeout
		return
	var ok_url := feed != FEED
	for p in ALLOWED:
		ok_url = ok_url or String(v.url).begins_with(p)
	if not ok_url:
		return
	await _download(v, build)


## Baixa em pedaços. Se cair ou demorar, o jogo abre e real/atualiza.gd continua do mesmo ponto (mesmo arquivo "parte_").
func _download(v: Dictionary, build: int) -> void:
	var size := int(v.size)
	var sha := String(v.sha256).to_lower()
	var part := "user://parte_%s.tmp" % sha.left(16)
	var f := FileAccess.open(part, FileAccess.READ_WRITE if FileAccess.file_exists(part) else FileAccess.WRITE)
	if f == null:
		await _say("Sem espaço para a atualização. Abrindo a versão instalada.")
		return
	var have := mini(int(f.get_length()), size)
	var tries := 0
	var t0 := Time.get_ticks_msec()
	while have < size:
		label.text = "Baixando a versão %s: %d%%" % [String(v.get("name", build)).trim_prefix("realista "), have * 100 / size]
		bar.size.x = 400.0 * have / size
		var to := mini(have + PIECE, size)
		var r := await _fetch(String(v.url), 30.0, "Range: bytes=%d-%d" % [have, to - 1])
		if r[0] == 206 and r[1].size() == to - have:
			f.seek(have)
			f.store_buffer(r[1])
			f.flush()
			have = to
			tries = 0
		else:
			tries += 1
			await get_tree().create_timer(1.0).timeout
		if have < size and (tries >= 3 or Time.get_ticks_msec() - t0 > 120000):
			f.close()
			await _say("Internet lenta. O jogo vai abrir e o download continua no menu.")
			return
	f.close()
	if FileAccess.get_sha256(part) != sha:
		DirAccess.remove_absolute(part)
		await _say("O download veio com defeito. Abrindo a versão instalada.")
		return
	_drop()
	state = {"build": build, "sha256": sha, "bad": state.get("bad", []), "trying": false}
	if DirAccess.rename_absolute(part, _pack_path()) != OK:
		state.erase("build")
	_write()


func _say(t: String) -> void:
	label.text = t
	await get_tree().create_timer(2.0).timeout


func _play() -> void:
	var p := _pack_path()
	if p != "":
		if FileAccess.file_exists(p) and FileAccess.get_sha256(p) == state.get("sha256", "") and ProjectSettings.load_resource_pack(p, true):
			if FileAccess.file_exists(OK_FLAG):
				DirAccess.remove_absolute(OK_FLAG)
			state["trying"] = true
			_write()
		else:
			_reject()
	if get_tree().change_scene_to_file("res://real/main.tscn") != OK and state.has("build"):
		_reject()
		label.text = "A atualização veio com defeito e foi removida.\nFeche e abra o jogo de novo."


func _reject() -> void:
	var bad: Array = state.get("bad", [])
	bad.append(int(state.get("build", 0)))
	_drop()
	state = {"bad": bad}
	_write()

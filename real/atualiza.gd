extends Node
## Baixa a versao nova com o jogo aberto, em pedacos: internet lenta ou queda continua de onde parou.
## A abertura (boot.gd) tenta primeiro, mas em 2 minutos abre o jogo. Aqui nao ha pressa: ao fechar e abrir, a versao nova entra.

const Boot := "https://raw.githubusercontent.com/sirleodeveloper/jogo1v1/"
const FEED := Boot + "realista/updates/version.json"
const STATE := "user://update.json"
const PIECE := 2097152
const Extras = preload("res://real/extras.gd")
signal arrived ## chegou um pacote de lugares e ele ja' esta' aberto
var label: Label:
	set(v):
		label = v
		_say()
var note := ""
var feed := FEED
var here := {}


func title() -> String:
	return String(here.get("name", "")).trim_prefix("realista ")


func _init() -> void:
	here = _json("res://version.json")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--feed-jogo=") and OS.is_debug_build() and not OS.has_feature("mobile"):
			feed = a.trim_prefix("--feed-jogo=")
	if OS.has_feature("editor") and feed == FEED or DisplayServer.get_name() == "headless" and feed == FEED:
		return
	_sweep()
	await _run()
	await _places()


func _say() -> void:
	if is_instance_valid(label) and note != "":
		label.text = note


func _json(p: String) -> Dictionary:
	if FileAccess.file_exists(p):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
		if v is Dictionary:
			return v
	return {}


## Joga fora pacotes que nao sao o que esta' rodando nem o proximo.
func _sweep() -> void:
	var keep := ["pack_%d.pck" % int(here.get("build", 0)), "pack_%d.pck" % int(_json(STATE).get("build", 0))]
	for f in DirAccess.get_files_at("user://"):
		if f.begins_with("pack_") and f.ends_with(".pck") and not f in keep:
			DirAccess.remove_absolute("user://" + f)


func _get_piece(url: String, from: int, to: int) -> Array:
	var r := HTTPRequest.new()
	r.use_threads = true
	r.timeout = 60.0
	add_child(r)
	var h := ["Cache-Control: no-cache"]
	if to > 0:
		h.append("Range: bytes=%d-%d" % [from, to - 1])
	if r.request(url, h) != OK:
		r.queue_free()
		return [0, PackedByteArray()]
	var a: Array = await r.request_completed
	r.queue_free()
	return [a[1] if a[0] == HTTPRequest.RESULT_SUCCESS else 0, a[3]]


func _run() -> void:
	await get_tree().create_timer(2.0).timeout
	var v := {}
	for i in 5:
		var r: Array = await _get_piece("%s?t=%d" % [feed, int(Time.get_unix_time_from_system() / 60)], 0, 0)
		var j: Variant = JSON.parse_string(r[1].get_string_from_utf8()) if r[0] == 200 else null
		if j is Dictionary and j.has_all(["build", "url", "sha256", "size"]):
			v = j
			break
		await get_tree().create_timer(20.0).timeout
	if v.is_empty():
		return
	var st := _json(STATE)
	var build := int(v.build)
	var bad: Array = st.get("bad", [])
	if build <= maxi(int(here.get("build", 0)), int(st.get("build", 0))) or bad.any(func(x: Variant) -> bool: return int(x) == build):
		return
	if int(v.get("min_apk", 1)) > int(_json("user://apk.json").get("build", 1)): # precisa de app novo: quem avisa e' a abertura
		return
	if feed == FEED and not String(v.url).begins_with(Boot):
		return
	var size := int(v.size)
	var sha := String(v.sha256).to_lower()
	var part := "user://parte_%s.tmp" % sha.left(16)
	for f in DirAccess.get_files_at("user://"): # sobra de outra versao
		if f.begins_with("parte_") and "user://" + f != part:
			DirAccess.remove_absolute("user://" + f)
	var ok: int = await _fetch(v.url, size, sha, part, func(p: int) -> void:
		note = "Baixando a versão %s: %d%%" % [v.get("name", ""), p]
		_say())
	if ok == 0:
		note = "O download veio com defeito. Abra o jogo de novo para tentar."
		_say()
	if ok < 1:
		return
	# o pacote que esta' rodando continua no lugar ate' a proxima abertura
	if DirAccess.rename_absolute(part, "user://pack_%d.pck" % build) != OK:
		return
	var f := FileAccess.open(STATE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"build": build, "sha256": sha, "bad": bad, "trying": false}))
		f.close()
		note = "Versão nova pronta: feche e abra o jogo."
		_say()


## Os lugares do segundo pacote: baixam sozinhos e abrem na hora, sem reiniciar.
func _places() -> void:
	for x: Dictionary in Extras.list():
		if Extras.open(x) or feed == FEED and not String(x.url).begins_with(Boot):
			continue
		var at: String = Extras.file(x)
		var part := at.trim_suffix(".pck") + ".tmp"
		for i in 3: # conteudo com defeito: comeca de novo
			var ok: int = await _fetch(x.url, int(x.size), String(x.sha256).to_lower(), part, func(p: int) -> void: Extras.pct[x.sha256] = p)
			if ok == 1 and DirAccess.rename_absolute(part, at) == OK and Extras.open(x):
				arrived.emit()
			if ok != 0:
				break


## Baixa em pedacos e confere. 1 = chegou inteiro, 0 = veio com defeito, -1 = desistiu (o pedaco fica para a proxima vez).
func _fetch(url: String, size: int, sha: String, part: String, say: Callable) -> int:
	var fa := FileAccess.open(part, FileAccess.READ_WRITE if FileAccess.file_exists(part) else FileAccess.WRITE)
	if fa == null:
		return -1
	var have := mini(int(fa.get_length()), size)
	var tries := 0
	while have < size:
		say.call(have * 100 / size)
		var to := mini(have + PIECE, size)
		var r: Array = await _get_piece(url, have, to)
		if r[0] == 206 and r[1].size() == to - have:
			fa.seek(have)
			fa.store_buffer(r[1])
			fa.flush()
			have = to
			tries = 0
		else:
			tries += 1
			if tries > 40:
				return -1
			await get_tree().create_timer(minf(3.0 * tries, 30.0)).timeout
	fa.close()
	var got := [""]
	var job := WorkerThreadPool.add_task(func() -> void: got[0] = FileAccess.get_sha256(part))
	while not WorkerThreadPool.is_task_completed(job):
		await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(job)
	if got[0] != sha:
		DirAccess.remove_absolute(part)
		return 0
	return 1

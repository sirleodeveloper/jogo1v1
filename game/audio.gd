extends Node
## Efeitos em rodízio, música e o som do lugar em camadas.
## As peças curtas moram num arquivo só (assets/real/sons.bin, tools/real/junta_sons.py); as voltas longas, em assets/audio.

const Save = preload("res://game/save.gd")
const Foto = preload("res://real/foto.gd")
const BANK := "res://assets/real/sons.bin"
const LOOSE := ["step", "corre", "recua", "roupa", "malha", "pingo"] ## ninguem pisa duas vezes com a mesma forca
const WIDE := 0.34 ## quanto o som abre para o lado de quem o fez

var bank := {} ## tudo aberto na entrada: nada lê o disco no meio da luta
var count := {} ## quantas tomadas cada família tem
var last := {}
var pool: Array[AudioStreamPlayer] = []
var born := {}
var music := AudioStreamPlayer.new()
var cur_music := ""
var layers: Array = [] ## camadas do lugar: {p, id, v, rajada, chuva}
var gust := 0.5 ## 0 calmaria, 1 rajada
var pour := 0.5 ## 0 garoa, 1 pancada
var extras := {} ## sons soltos do lugar e a pressa deles
var _wait := 6.0
var _quiet := 1.0 ## o mundo emudece no golpe final
var _tw: Tween
var _room: AudioEffectReverb
var _echo: AudioEffectDelay


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_buses()
	_open()
	for i in 26:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
		born[p] = 0
	music.bus = &"Lugar"
	add_child(music)


## Luta (com o eco do lugar) recebe Esq/Meio/Dir; Lugar e' o ambiente; tudo passa por um limite que nao deixa estourar.
func _buses() -> void:
	if AudioServer.get_bus_index(&"Luta") < 0:
		var lim := AudioEffectHardLimiter.new()
		lim.ceiling_db = -0.8
		AudioServer.add_bus_effect(0, lim)
		for b: Array in [["Luta", "Master", 0.0], ["Lugar", "Master", 0.0], ["Esq", "Luta", -WIDE], ["Dir", "Luta", WIDE]]:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, b[0])
			AudioServer.set_bus_send(i, b[1])
			if b[2] != 0.0:
				var pan := AudioEffectPanner.new()
				pan.pan = b[2]
				AudioServer.add_bus_effect(i, pan)
		var l := AudioServer.get_bus_index(&"Luta")
		var glue := AudioEffectCompressor.new() # junta as camadas: o golpe forte segura o resto por um instante
		glue.threshold = -9.0
		glue.ratio = 2.0
		glue.attack_us = 4000.0
		glue.release_ms = 160.0
		glue.gain = 0.0
		AudioServer.add_bus_effect(l, glue)
		AudioServer.add_bus_effect(l, AudioEffectDelay.new())
		AudioServer.add_bus_effect(l, AudioEffectReverb.new())
	var at := AudioServer.get_bus_index(&"Luta")
	_echo = AudioServer.get_bus_effect(at, 1)
	_room = AudioServer.get_bus_effect(at, 2)
	_echo.tap2_active = false
	_echo.feedback_active = false
	_echo.tap1_pan = 0.0
	_room.dry = 1.0
	room([])


## Como o lugar devolve o som: [quanto, tamanho, abafado, eco em ms, eco em dB]
func room(r: Array) -> void:
	var at := AudioServer.get_bus_index(&"Luta")
	AudioServer.set_bus_effect_enabled(at, 2, r.size() > 0)
	AudioServer.set_bus_effect_enabled(at, 1, r.size() > 3)
	if r.size() > 0:
		_room.wet = r[0]
		_room.room_size = r[1]
		_room.damping = r[2]
		_room.spread = 0.8
		_room.hipass = 0.12
	if r.size() > 3:
		_echo.tap1_delay_ms = r[3]
		_echo.tap1_level_db = r[4]


func _open() -> void:
	var b := Foto.bytes(BANK)
	if b.size() < 8:
		push_error("sem sons")
		return
	var n := b.decode_u32(0)
	var at := 4 + n
	var ix: Dictionary = JSON.parse_string(b.slice(4, at).get_string_from_utf8())
	for k: String in ix:
		bank[k] = AudioStreamOggVorbis.load_from_buffer(b.slice(at + int(ix[k][0]), at + int(ix[k][0]) + int(ix[k][1])))
		var f := k.left(k.rfind("_"))
		if k.get_slice("_", k.get_slice_count("_") - 1).is_valid_int():
			count[f] = int(count.get(f, 0)) + 1


func has(id: String) -> bool:
	return bank.has(id) or count.has(id)


## side: -1 esquerda da tela, 1 direita. Nunca a mesma gravação duas vezes seguidas.
func play(id: String, vol := 1.0, pitch := 1.0, side := 0.0) -> void:
	if Save.data.sfx <= 0.0 or vol <= 0.002:
		return
	var fam := id
	if count.has(id):
		var n: int = count[id]
		var k: int = (int(last.get(id, randi() % n)) + 1 + randi() % maxi(1, n - 1)) % n
		last[id] = k
		id = "%s_%d" % [id, k]
	if not bank.has(id):
		return
	var p := _free()
	p.stream = bank[id]
	p.bus = &"Lugar" if fam.begins_with("m_") or fam.begins_with("longe") else (&"Esq" if side < -0.25 else (&"Dir" if side > 0.25 else &"Luta"))
	var loose := fam.get_slice("_", 0) in LOOSE
	if not fam.begins_with("m_"):
		vol *= Save.data.amb if fam.begins_with("d_") or fam.begins_with("longe") else Save.data.luta
		if vol <= 0.002:
			return
	p.volume_db = linear_to_db(vol * Save.data.sfx) + (randf_range(-3.0, 1.5) if loose else randf_range(-1.0, 0.5))
	p.pitch_scale = pitch * (randf_range(0.92, 1.09) if loose else randf_range(0.96, 1.04))
	p.play()


## Um tocador parado; se todos tocam, o que comecou ha' mais tempo.
func _free() -> AudioStreamPlayer:
	var old: AudioStreamPlayer = pool[0]
	for p in pool:
		if not p.playing:
			old = p
			break
		if born[p] < born[old]:
			old = p
	born[old] = Time.get_ticks_usec()
	return old


func _loop(p: AudioStreamPlayer, id: String, v: float, from := 0.0) -> void:
	if id == "" or not ResourceLoader.exists("res://assets/audio/%s.ogg" % id):
		p.stop()
		return
	var s: AudioStreamOggVorbis = load("res://assets/audio/%s.ogg" % id)
	s.loop = true
	p.stream = s
	p.volume_db = linear_to_db(maxf(0.0001, v))
	p.play(from * s.get_length())


func set_music(id: String) -> void:
	if id != cur_music:
		cur_music = id
		_loop(music, id, Save.data.music * 0.6)


func set_ambience(id: String, v := 0.30) -> void:
	place([{"id": id, "v": v}])


## O som do lugar: cada camada {id, v, rajada: quanto cresce com o vento, chuva: quanto cresce com a pancada (negativo = some nela)}.
func place(list: Array, loose := {}) -> void:
	extras = loose
	_wait = randf_range(3.0, 7.0)
	var ids := list.map(func(l: Dictionary) -> String: return l.id)
	for l: Dictionary in layers.duplicate():
		if not l.id in ids:
			l.p.queue_free()
			layers.erase(l)
	for d: Dictionary in list:
		var l: Dictionary = {}
		for q: Dictionary in layers:
			if q.id == d.id:
				l = q
		if l.is_empty():
			l = {"p": AudioStreamPlayer.new(), "id": d.id}
			l.p.bus = &"Lugar"
			add_child(l.p)
			_loop(l.p, d.id, 0.0, randf()) # cada vez comeca de um ponto
			layers.append(l)
		l.merge({"v": d.v, "rajada": d.get("rajada", 0.0), "chuva": d.get("chuva", 0.0)}, true)
	refresh()


func refresh() -> void:
	music.volume_db = linear_to_db(maxf(0.0001, Save.data.music * 0.6))
	for l: Dictionary in layers:
		var v: float = l.v * Save.data.sfx * Save.data.amb * _quiet
		v *= lerpf(1.0, lerpf(0.35, 1.25, gust), l.rajada)
		v *= lerpf(1.0, pour if l.chuva > 0.0 else 1.0 - pour, absf(l.chuva))
		l.p.volume_db = linear_to_db(maxf(0.0001, v))


func _process(d: float) -> void:
	if layers.is_empty() or Save.data.sfx <= 0.0:
		return
	refresh()
	if extras.is_empty() or get_tree().paused:
		return
	_wait -= d
	if _wait <= 0.0: # um galho, uma pedra, a agua: longe e de um lado qualquer
		var k: String = extras.keys()[randi() % extras.size()]
		_wait = randf_range(0.6, 1.5) * float(extras[k][0])
		play(k, float(extras[k][1]) * randf_range(0.5, 1.0) * _quiet, randf_range(0.85, 1.1), randf_range(-1.0, 1.0))


## Ambiente some por um instante e volta devagar.
func hush(back: float) -> void:
	if _tw:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_property(self, "_quiet", 0.25, 0.15)
	_tw.tween_interval(0.9)
	_tw.tween_property(self, "_quiet", 1.0, back)

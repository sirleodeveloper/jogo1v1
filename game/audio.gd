extends Node
## Efeitos em rodízio, música e som ambiente.

const Save = preload("res://game/save.gd")

const KINDS := {"clang": 6, "block": 4, "parry": 3, "whoosh_0": 3, "whoosh_1": 3, "whoosh_2": 3, "dodge": 3, "step": 4, "step_grama": 5, "step_lama": 5, "step_agua": 5, "step_neve": 5, "step_madeira": 5, "mato": 5, "corte": 4, "rajada": 3, "trovao": 3, "sangue": 3, "hit": 3, "fatal": 3, "carne": 4, "carnef": 4, "placa": 4, "placaf": 4, "knee": 3, "body": 3, "effort": 4, "hurt": 4, "death": 3}

var bank := {} ## tudo carregado na abertura: nada lê o disco no meio da luta
var last := {}
var pool: Array[AudioStreamPlayer] = []
var next := 0
var music := AudioStreamPlayer.new()
var amb := AudioStreamPlayer.new()
var cur_music := ""
var cur_amb := ""
var amb_v := 0.30


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for f in ResourceLoader.list_directory("res://assets/audio"):
		if f.ends_with(".ogg") and not f.begins_with("amb_") and not f.begins_with("music_"):
			bank[f.get_basename()] = load("res://assets/audio/" + f)
	for k: String in KINDS: # pecas que chegaram por atualizacao
		for i in KINDS[k]:
			var f := "%s_%d" % [k, i]
			if not bank.has(f) and ResourceLoader.exists("res://assets/audio/%s.ogg" % f):
				bank[f] = load("res://assets/audio/%s.ogg" % f)
	for i in 16:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	add_child(music)
	add_child(amb)


func play(id: String, vol := 1.0, pitch := 1.0) -> void:
	if Save.data.sfx <= 0.0:
		return
	if KINDS.has(id): # nunca a mesma gravação duas vezes seguidas
		var n: int = KINDS[id]
		var k: int = (int(last.get(id, 0)) + 1 + randi() % (n - 1)) % n
		last[id] = k
		id = "%s_%d" % [id, k]
	var p := pool[next]
	next = (next + 1) % pool.size()
	if not bank.has(id):
		return
	p.stream = bank[id]
	p.volume_db = linear_to_db(vol * Save.data.sfx)
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.play()


func _loop(p: AudioStreamPlayer, id: String, v: float) -> void:
	if id == "":
		p.stop()
		return
	var s: AudioStreamOggVorbis = load("res://assets/audio/%s.ogg" % id)
	s.loop = true
	p.stream = s
	p.volume_db = linear_to_db(maxf(0.0001, v))
	p.play()


func set_music(id: String) -> void:
	if id != cur_music:
		cur_music = id
		_loop(music, id, Save.data.music * 0.6)


func set_ambience(id: String, v := 0.30) -> void:
	amb_v = v
	if id != cur_amb:
		cur_amb = id
		_loop(amb, id, Save.data.sfx * amb_v)


func refresh() -> void:
	music.volume_db = linear_to_db(maxf(0.0001, Save.data.music * 0.6))
	amb.volume_db = linear_to_db(maxf(0.0001, Save.data.sfx * amb_v))

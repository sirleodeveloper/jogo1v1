extends Node
## Efeitos em rodízio, música e som ambiente.

const Save = preload("res://game/save.gd")

const KINDS := {"clang": 6, "block": 4, "parry": 3, "whoosh_0": 5, "whoosh_1": 5, "whoosh_2": 5, "dodge": 5, "step": 4, "step_grama": 8, "step_seca": 8, "step_folhas": 8, "step_areia": 8, "step_pedra": 8, "step_neve": 8, "step_madeira": 8, "step_lama": 8, "step_agua": 8, "mato": 5, "corte": 4, "rajada": 3, "trovao": 3, "sangue": 5, "hit": 3, "fatal": 3, "carne": 5, "rasgo": 4, "osso": 4, "puxa": 4, "arranca": 4, "carnef": 5, "placa": 4, "placaf": 4, "knee": 4, "body": 4, "effort": 4, "hurt": 4, "death": 3, "fura": 4, "roupa": 6}

var bank := {} ## tudo carregado na abertura: nada lê o disco no meio da luta
var last := {}
var pool: Array[AudioStreamPlayer] = []
var next := 0
var music := AudioStreamPlayer.new()
var amb := AudioStreamPlayer.new()
var cur_music := ""
var cur_amb := ""
var amb_v := 0.30
var wind := AudioStreamPlayer.new() ## vento por cima do ambiente: sobe e desce com a rajada que se ve no capim
var _blow := 0.0
var _quiet := 1.0 ## o mundo emudece no golpe final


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
	add_child(wind)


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
	var step := id.begins_with("step") or id.begins_with("roupa") # ninguem pisa duas vezes com a mesma forca
	p.volume_db = linear_to_db(vol * Save.data.sfx) + (randf_range(-3.5, 1.5) if step else 0.0)
	p.pitch_scale = pitch * (randf_range(0.90, 1.10) if step else randf_range(0.95, 1.05))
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


## Vento do lugar, 0..1. Chamado o tempo todo pela luta; 0 desliga.
func blow(v: float) -> void:
	_blow = clampf(v, 0.0, 1.0)
	if _blow <= 0.001 or Save.data.sfx <= 0.0:
		wind.stop()
		return
	if not wind.playing:
		_loop(wind, "amb_colina", 0.0)
	wind.volume_db = linear_to_db(maxf(0.0001, Save.data.sfx * _blow * _quiet))
	wind.pitch_scale = 0.88 + 0.26 * _blow # vento forte assobia mais agudo


func refresh() -> void:
	music.volume_db = linear_to_db(maxf(0.0001, Save.data.music * 0.6))
	amb.volume_db = linear_to_db(maxf(0.0001, Save.data.sfx * amb_v * _quiet))


## Ambiente e vento somem por um instante e voltam devagar.
func hush(back: float) -> void:
	var tw := create_tween()
	tw.tween_method(_duck, _quiet, 0.12, 0.10)
	tw.tween_interval(0.7)
	tw.tween_method(_duck, 0.12, 1.0, back)


func _duck(v: float) -> void:
	_quiet = v
	amb.volume_db = linear_to_db(maxf(0.0001, Save.data.sfx * amb_v * v))

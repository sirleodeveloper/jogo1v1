extends Node
## Efeitos em rodízio, música e som ambiente.

const Save = preload("res://game/save.gd")

var pool: Array[AudioStreamPlayer] = []
var next := 0
var music := AudioStreamPlayer.new()
var amb := AudioStreamPlayer.new()
var cur_music := ""
var cur_amb := ""


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	add_child(music)
	add_child(amb)


func play(id: String, vol := 1.0, pitch := 1.0, variants := 0) -> void:
	if Save.data.sfx <= 0.0:
		return
	if variants > 0:
		id = "%s_%d" % [id, randi() % variants]
	var p := pool[next]
	next = (next + 1) % pool.size()
	p.stream = load("res://assets/audio/%s.ogg" % id)
	p.volume_db = linear_to_db(vol * Save.data.sfx)
	p.pitch_scale = pitch * randf_range(0.96, 1.04)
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


func set_ambience(id: String) -> void:
	if id != cur_amb:
		cur_amb = id
		_loop(amb, id, Save.data.sfx * 0.30)


func duck(k: float) -> void:
	music.volume_db = linear_to_db(maxf(0.0001, Save.data.music * 0.6 * k))


func refresh() -> void:
	duck(1.0)
	amb.volume_db = linear_to_db(maxf(0.0001, Save.data.sfx * 0.30))

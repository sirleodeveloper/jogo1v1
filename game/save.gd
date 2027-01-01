extends RefCounted
## Progresso e escolhas do jogador em user://save.json

const Arsenal = preload("res://sim/arsenal.gd")
const PATH := "user://save.json"

static var data := {}


static func load_all() -> void:
	var raw: Variant = null
	if FileAccess.file_exists(PATH):
		raw = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not (raw is Dictionary):
		raw = {}
	data = {
		"sword": Arsenal.fix(raw.get("sword"), Arsenal.default_sword()),
		"look": Arsenal.fix(Arsenal.migrate_look(raw.get("look")), Arsenal.default_look()),
		"style": raw.get("style", "rio") if Arsenal.STYLES.has(raw.get("style", "")) else "rio",
		"journey": clampi(int(raw.get("journey", 0)), 0, 5),
		"level": clampi(int(raw.get("level", 0)), 0, 3),
		"place": str(raw.get("place", "colina")),
		"music": clampf(float(raw.get("music", 0.7)), 0, 1),
		"sfx": clampf(float(raw.get("sfx", 0.9)), 0, 1),
		"luta": clampf(float(raw.get("luta", 1.0)), 0, 1), "amb": clampf(float(raw.get("amb", 1.0)), 0, 1), ## dentro do volume geral
		"best": raw.get("best") if raw.get("best") is Dictionary else {}, ## modo Continuo: mais vitorias seguidas, por nivel do rival
		"sharp": clampf(float(raw.get("sharp", 1.0)), 0.55, 1.0),
		"grass": clampf(float(raw.get("grass", 1.0)), 0.45, 1.0),
		"light": clampi(int(raw.get("light", 1)), 0, 1),
		"calm_fps": bool(raw.get("calm_fps", false)) and raw.has("sharp"),
		"vibrate": bool(raw.get("vibrate", true)),
		"visual": raw.get("visual"), ## aparencia no jogo realista (real/visual.gd confere)
		"seen_help": bool(raw.get("seen_help", false)),
		"wins": int(raw.get("wins", 0)), "losses": int(raw.get("losses", 0)),
	}


static func store() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


static func build() -> Dictionary:
	return {"sword": data.sword.duplicate(), "look": data.look.duplicate(), "style": data.style}

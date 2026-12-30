extends RefCounted
## Progresso e escolhas do jogador em user://save.json

const Arsenal = preload("res://sim/arsenal.gd")
const PATH := "user://save.json"

const OLD_DEFAULTS := [{"sex": "male", "skin": 1, "hair": "medium", "hair_color": 1, "beard": "stubble", "top": "gambeson", "top_color": 0, "inner_color": 6, "bottom": "slim", "bottom_color": 7,
	"shoes": "boots", "shoes_color": 6, "head": "none", "cape": "cape", "cape_color": 2, "arms": "bracers", "extra": "none", "extra_color": 1},
	{"hair": "short", "hair_color": 1, "skin": 1, "top": "tunic", "top_color": 0, "inner_color": 8, "bottom": "pants", "bottom_color": 4, "shoes": "shoes", "shoes_color": 6, "head": "none", "cape": "cape", "cape_color": 2, "extra": "none"}]

static var data := {}


static func load_all() -> void:
	var raw: Variant = null
	if FileAccess.file_exists(PATH):
		raw = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not (raw is Dictionary):
		raw = {}
	data = {
		"sword": Arsenal.fix(raw.get("sword"), Arsenal.default_sword()),
		"look": Arsenal.fix(raw.get("look"), Arsenal.default_look()),
		"style": raw.get("style", "rio") if Arsenal.STYLES.has(raw.get("style", "")) else "rio",
		"journey": clampi(int(raw.get("journey", 0)), 0, 5),
		"level": clampi(int(raw.get("level", 0)), 0, 3),
		"arena": clampi(int(raw.get("arena", 0)), 0, 4),
		"music": clampf(float(raw.get("music", 0.7)), 0, 1),
		"sfx": clampf(float(raw.get("sfx", 0.9)), 0, 1),
		"sharp": clampf(float(raw.get("sharp", 1.0)), 0.55, 1.0),
		"light": clampi(int(raw.get("light", 1)), 0, 1),
		"calm_fps": bool(raw.get("calm_fps", false)) and raw.has("sharp"),
		"vibrate": bool(raw.get("vibrate", true)),
		"seen_help": bool(raw.get("seen_help", false)),
		"wins": int(raw.get("wins", 0)), "losses": int(raw.get("losses", 0)),
	}
	if OLD_DEFAULTS.any(func(o: Dictionary) -> bool: return _same(data.look, o)): # quem nunca mexeu na roupa ganha a nova
		data.look = Arsenal.default_look()
	_guard_look()


static func _same(a: Dictionary, b: Dictionary) -> bool:
	for k in b:
		if str(a.get(k)).trim_suffix(".0") != str(b[k]):
			return false
	return true


static func _guard_look() -> void:
	var l: Dictionary = data.look
	if not l.sex in ["male", "female"]:
		l.sex = "male"
	for p in [["hair", Arsenal.HAIRS], ["top", Arsenal.TOPS], ["bottom", Arsenal.BOTTOMS], ["shoes", Arsenal.SHOES], ["extra", Arsenal.EXTRAS], ["head", Arsenal.HEADS], ["cape", Arsenal.CAPES], ["arms", Arsenal.ARMS], ["beard", Arsenal.BEARDS]]:
		if not p[1].any(func(o): return o[0] == l[p[0]]):
			l[p[0]] = p[1][0][0]
	l.skin = clampi(l.skin, 0, Arsenal.SKIN_TONES.size() - 1)
	l.hair_color = clampi(l.hair_color, 0, Arsenal.HAIR_COLORS.size() - 1)
	for k in ["top_color", "inner_color", "bottom_color", "shoes_color", "extra_color", "cape_color"]:
		l[k] = clampi(l[k], 0, Arsenal.CLOTH_COLORS.size() - 1)
	var s: Dictionary = data.sword
	s.metal = clampi(s.metal, 0, Arsenal.METALS.size() - 1)
	s.fitting = clampi(s.fitting, 0, Arsenal.FITTINGS.size() - 1)
	s.wrap = clampi(s.wrap, 0, Arsenal.WRAPS.size() - 1)


static func store() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


static func build() -> Dictionary:
	return {"sword": data.sword.duplicate(), "look": data.look.duplicate(), "style": data.style}

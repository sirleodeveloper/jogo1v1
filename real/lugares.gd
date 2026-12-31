extends RefCounted
const Clima = preload("res://real/clima.gd")
## Os lugares do jogo: o que cada um tem de chao, planta, ar e cor. A luz do dia (clima.gd) e' a mesma; `lum` so' diz o que o lugar devolve dela.

const R := "res://assets/real/"
const L := R + "lugar/"
const ORDER := ["campo", "mata", "sakura", "neve", "agua", "ponte", "chuva"]
const ALL := {
	"campo": {"name": "Campo", "amb": "amb_capim", "dust": "7d5f42", "atlas": "planta", "leaves": 1.0,
		"plant": [Vector3(0.80, 0.86, 0.74), Vector3(1.12, 1.04, 0.92)],
		"chaff": [Color("d8cfb8"), Color("a8946c"), 0.020, 0.55],
		"fall": {"n": 90, "color_a": "b9a888", "color_b": "6e2c16", "size": 0.034, "slim": 0.7, "fall": 0.32, "gale": Vector2(1.7, 0.16), "sway": 0.6, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)}},
	"mata": {"name": "Mata alta", "amb": "amb_colina", "dust": "5c5438", "atlas": "verde", "leaves": 0.35,
		"plant": [Vector3(0.62, 0.70, 0.50), Vector3(0.98, 0.98, 0.72)], "blade": [Vector3(0.050, 0.082, 0.024), Vector3(0.150, 0.180, 0.060)],
		"land": [Vector3(0.085, 0.072, 0.042), Vector3(0.26, 0.40, 0.13)], "leaf": [Vector3(0.10, 0.075, 0.028), Vector3(0.17, 0.150, 0.045)],
		"lum": {"earth": Vector3(0.72, 0.86, 0.62), "field": Vector3(0.62, 0.92, 0.55), "mist": 1.15},
		"chaff": [Color("b8a868"), Color("6f7d3c"), 0.017, 0.55],
		"fall": {"n": 80, "color_a": "c2b27a", "color_b": "7d8442", "size": 0.024, "slim": 0.6, "fall": 0.26, "gale": Vector2(1.7, 0.16), "sway": 0.6, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)}},
	"sakura": {"name": "Cerejeiras", "amb": "amb_lirios", "dust": "8a6e58", "atlas": "flor", "leaves": 2.4, "petal": true,
		"plant": [Vector3(0.84, 0.86, 0.82), Vector3(1.06, 1.02, 0.96)], "blade": [Vector3(0.066, 0.100, 0.032), Vector3(0.175, 0.200, 0.075)],
		"land": [Vector3(0.125, 0.098, 0.070), Vector3(0.32, 0.44, 0.18)], "leaf": [Vector3(0.60, 0.38, 0.39), Vector3(0.74, 0.58, 0.57)],
		"lum": {"earth": Vector3(1.0, 0.98, 0.98), "field": Vector3(0.86, 0.94, 0.84)},
		"chaff": [Color("d9b0b1"), Color("b06a78"), 0.024, 0.25],
		"fall": {"n": 150, "color_a": "d9b0b1", "color_b": "c08f94", "size": 0.032, "slim": 0.7, "fall": 0.42, "gale": Vector2(1.35, 0.14), "sway": 0.55, "box": Vector3(18, 5, 10), "mid": Vector3(0, 0, -2.0)}},
	"neve": {"name": "Neve", "amb": "amb_colina", "dust": "cfd6de", "atlas": "planta", "leaves": 0.0, "snow": 0.13, "foley": "step_neve",
		"plant": [Vector3(0.52, 0.52, 0.54), Vector3(0.74, 0.70, 0.68)], "land": [Vector3(0.74, 0.77, 0.81), Vector3(0.74, 0.77, 0.81)],
		"lum": {"earth": Vector3(2.6, 3.0, 3.5), "field": Vector3(1.1, 1.3, 1.8), "exp": 0.80, "mist": 1.5},
		"fall": {"n": 230, "petal": 0.0, "color_a": "e6ebf0", "color_b": "cbd3dc", "size": 0.026, "slim": 1.0, "fall": 0.75, "gale": Vector2(0.55, 0.12), "sway": 0.35, "alpha": 0.8, "box": Vector3(16, 5, 12), "mid": Vector3(0, 0, -1.0)}},
	"ponte": {"name": "Ponte da garganta", "amb": "amb_ponte", "dust": "8d8576", "leaves": 0.0, "bridge": true, "foley": "step_madeira", "far": -140.0,
		"lum": {"earth": Vector3(0.80, 0.90, 1.15), "field": Vector3(0.80, 0.95, 1.25), "mist": 1.1},
		"fall": {"n": 14, "color_a": "7a6a3c", "color_b": "4d4526", "size": 0.040, "slim": 0.5, "fall": 0.25, "gale": Vector2(1.5, 0.25), "sway": 0.8, "box": Vector3(18, 6, 8), "mid": Vector3(0, -1, -2.0)}},
	"chuva": {"name": "Floresta na chuva", "amb": "amb_chuva", "dust": "4a4436", "atlas": "verde", "leaves": 0.6, "wet": 1.0, "foley": "step_lama", "chaff": [Color("5c6a34"), Color("3c3a1c"), 0.018, 0.25],
		"plant": [Vector3(0.52, 0.66, 0.52), Vector3(0.80, 0.90, 0.74)], "blade": [Vector3(0.034, 0.056, 0.024), Vector3(0.084, 0.108, 0.048)],
		"land": [Vector3(0.055, 0.048, 0.030), Vector3(0.16, 0.27, 0.085)], "leaf": [Vector3(0.085, 0.050, 0.022), Vector3(0.13, 0.095, 0.035)],
		"lum": {"earth": Vector3(0.50, 0.68, 0.58), "field": Vector3(0.50, 0.74, 0.62), "hor": Vector3(0.62, 0.76, 0.78), "air": Vector3(0.62, 0.78, 0.80), "sky": Vector3(0.74, 0.86, 0.90), "zen": Vector3(0.70, 0.84, 0.90), "exp": 0.98}},
	"agua": {"name": "Espelho d'água", "amb": "amb_torii", "dust": "a9b6bc", "leaves": 0.0, "water": 0.09, "foley": "step_agua", "far": -140.0,
		"lum": {"earth": Vector3(0.75, 1.0, 1.35), "field": Vector3(0.72, 0.95, 1.45), "mist": 1.35}},
}
## O campo na bruma do comeco da noite: a cena do menu. Usa os arquivos do campo.
const MENU := {"name": "", "amb": "amb_capim", "dust": "4d4a44", "atlas": "planta", "leaves": 0.0, "menu": true,
	"plant": [Vector3(0.50, 0.58, 0.56), Vector3(0.92, 0.88, 0.82)], "blade": [Vector3(0.036, 0.054, 0.040), Vector3(0.100, 0.124, 0.084)],
	"land": [Vector3(0.060, 0.062, 0.056), Vector3(0.19, 0.25, 0.17)],
	"fall": {"n": 34, "color_a": "b98d90", "color_b": "8f5f66", "size": 0.036, "slim": 0.6, "fall": 0.30, "gale": Vector2(1.2, 0.14), "sway": 0.6, "box": Vector3(16, 5, 9), "mid": Vector3(1, 0.6, 1.0)}}
static var id := "campo"
static var _info := {}


static func now() -> Dictionary:
	return MENU if id == "inicio" else ALL[id]


static func names() -> Array:
	return ORDER.map(func(k: String) -> String: return ALL[k].name)


## Arquivo do lugar aberto; o campo guarda os seus nas pastas de antes.
static func path(what: String) -> String:
	if id == "campo" or id == "inicio":
		return R + {"terreno.bin": "terreno.bin", "capim.bin": "capim.bin", "folhas.bin": "folhas.bin", "oculta.bin": "oculta.bin", "land.png": "tex/terreno.png", "chao_c.png": "tex/chao_c.png", "chao_n.png": "tex/chao_n.png", "chao_s.png": "tex/chao_s.png", "raios.png": "lugar/campo_raios.png", "tapete.png": "lugar/campo_tapete.png"}[what]
	return L + id + "_" + what


static func atlas(small := false) -> Texture2D:
	var a: String = now().get("atlas", "planta")
	return load((R + "tex/planta" if a == "planta" else L + a) + ("_l.png" if small else ".png"))


static func trim() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(R + "planta.json" if now().get("atlas", "planta") == "planta" else L + now().atlas + ".json"))


## Faixas do fundo e recortes de perto, medidos por tools/real/fundos.py
static func info() -> Dictionary:
	if _info.is_empty():
		_info = JSON.parse_string(FileAccess.get_file_as_string(L + "fundos.json"))
	return _info.get("campo" if id == "inicio" else id, {})


## A mesma hora do dia, vista daqui: a neve devolve luz branca, a mata devolve verde.
static func tint(s: Dictionary) -> Dictionary:
	if now().has("wet"): # chove a qualquer hora: o ceu fecha e da hora sobra so' um resto de cor
		var g: Dictionary = Clima.HOURS[2]
		for k: String in g:
			if k != "name":
				s[k] = lerp(s[k], g[k], 0.86)
		s.cover = 1.0
		s.cloud = 0.0
		s.rays = 0.0
		s.flare = 0.0
	var l: Dictionary = now().get("lum", {})
	for k: String in l:
		s[k] = s[k] * l[k]
	if now().has("snow"): # sol alto na neve ofusca: o olho fecha
		s.exp *= lerpf(1.0, 0.90, smoothstep(18.0, 54.0, s.el))
	return s

extends RefCounted
const Foto = preload("res://real/foto.gd")
const Clima = preload("res://real/clima.gd")
## Os lugares do jogo: o que cada um tem de chao, planta, ar e cor. A luz do dia (clima.gd) e' a mesma; `lum` so' diz o que o lugar devolve dela.

const R := "res://assets/real/"
const L := R + "lugar/"
const ORDER := ["campo", "milharal", "queimada", "porto", "coliseu", "deserto", "savana", "fiorde", "castelo", "mata", "sakura", "neve", "agua", "ponte"] ## os que se pode escolher; a floresta na chuva continua em ALL, guardada
const ALL := {
	"campo": {"name": "Campo", "dust": "7d5f42", "atlas": "planta", "leaves": 1.0,
		"plant": [Vector3(0.80, 0.86, 0.74), Vector3(1.12, 1.04, 0.92)],
		"chaff": [Color("d8cfb8"), Color("a8946c"), 0.020, 0.55],
		"fall": {"n": 90, "color_a": "b9a888", "color_b": "6e2c16", "size": 0.034, "slim": 0.7, "fall": 0.32, "gale": Vector2(1.7, 0.16), "sway": 0.6, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)}},
	"deserto": {"name": "Deserto", "foley": "step_areia", "dust": "c9a273", "atlas": "planta", "leaves": 0.0,
		"plant": [Vector3(0.92, 0.80, 0.62), Vector3(1.20, 1.04, 0.80)],
		"land": [Vector3(0.43, 0.295, 0.170), Vector3(1.55, 1.25, 0.92)],
		"lum": {"earth": Vector3(1.55, 1.25, 0.95), "field": Vector3(1.35, 1.10, 0.80), "exp": 0.90, "mist": 0.9},
		"chaff": [Color("c9b48a"), Color("a8875a"), 0.016, 0.45],
		"fall": {"n": 60, "petal": 0.0, "color_a": "d8b98c", "color_b": "b8925f", "size": 0.010, "slim": 1.0, "fall": 0.10, "gale": Vector2(3.4, 0.10), "sway": 0.3, "alpha": 0.7, "box": Vector3(18, 3, 8), "mid": Vector3(0, -0.6, -1.5)}},
	"savana": {"name": "Savana", "foley": "step_seca", "dust": "9a5f3a", "atlas": "verde", "leaves": 0.25,
		"plant": [Vector3(3.00, 1.42, 1.05), Vector3(4.30, 1.95, 1.50)], "blade": [Vector3(0.175, 0.112, 0.038), Vector3(0.400, 0.270, 0.105)],
		"land": [Vector3(0.200, 0.105, 0.055), Vector3(0.78, 0.55, 0.26)], "leaf": [Vector3(0.20, 0.14, 0.05), Vector3(0.30, 0.22, 0.09)],
		"lum": {"earth": Vector3(1.10, 0.92, 0.70), "field": Vector3(1.10, 0.95, 0.62)},
		"chaff": [Color("d2b878"), Color("a07c40"), 0.018, 0.5],
		"fall": {"n": 60, "color_a": "cdb27a", "color_b": "9c7a44", "size": 0.018, "slim": 0.4, "fall": 0.22, "gale": Vector2(1.9, 0.16), "sway": 0.6, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)}},
	"fiorde": {"name": "Fiorde", "dust": "6e6a5e", "atlas": "verde", "leaves": 0.0,
		"plant": [Vector3(1.00, 0.86, 0.78), Vector3(1.42, 1.16, 1.02)], "blade": [Vector3(0.060, 0.078, 0.028), Vector3(0.155, 0.170, 0.070)],
		"land": [Vector3(0.085, 0.078, 0.058), Vector3(0.36, 0.42, 0.19)], "leaf": [Vector3(0.10, 0.09, 0.04), Vector3(0.16, 0.14, 0.06)],
		"lum": {"earth": Vector3(0.72, 0.86, 0.86), "field": Vector3(0.66, 0.88, 0.80), "air": Vector3(0.84, 0.94, 1.06), "mist": 1.0},
		"chaff": [Color("a8a878"), Color("76804c"), 0.016, 0.5],
		"fall": {"n": 40, "petal": 0.0, "color_a": "c8ccc4", "color_b": "a4a898", "size": 0.012, "slim": 0.6, "fall": 0.18, "gale": Vector2(2.6, 0.20), "sway": 0.6, "alpha": 0.6, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)}},
	"castelo": {"name": "Castelo em ruínas", "foley": "step_pedra", "dust": "8a7f6a", "atlas": "verde", "leaves": 0.9,
		"plant": [Vector3(0.98, 0.84, 0.66), Vector3(1.40, 1.16, 0.86)], "blade": [Vector3(0.062, 0.078, 0.026), Vector3(0.165, 0.170, 0.064)],
		"land": [Vector3(0.105, 0.088, 0.060), Vector3(0.40, 0.42, 0.18)], "leaf": [Vector3(0.150, 0.082, 0.026), Vector3(0.24, 0.150, 0.045)],
		"lum": {"earth": Vector3(0.95, 0.94, 0.86), "field": Vector3(0.82, 0.92, 0.70)},
		"chaff": [Color("b8a868"), Color("7f8048"), 0.017, 0.5],
		"fall": {"n": 70, "color_a": "a8783c", "color_b": "7a4a22", "size": 0.030, "slim": 0.6, "fall": 0.32, "gale": Vector2(1.6, 0.16), "sway": 0.6, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)}},
	"porto": {"name": "Porto antigo", "foley": "step_pedra", "dust": "8f867a", "atlas": "verde", "leaves": 0.0, "piso": true,
		"plant": [Vector3(0.78, 0.66, 0.52), Vector3(1.10, 0.92, 0.72)],
		"lum": {"earth": Vector3(0.80, 0.86, 0.92), "field": Vector3(0.70, 0.84, 0.94), "air": Vector3(0.90, 0.96, 1.02), "mist": 1.15},
		"fall": {"n": 40, "petal": 0.0, "color_a": "c4c6c4", "color_b": "9c9c96", "size": 0.011, "slim": 0.8, "fall": 0.14, "gale": Vector2(2.2, 0.20), "sway": 0.6, "alpha": 0.55, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)}},
	"coliseu": {"name": "Coliseu grego", "foley": "step_areia", "dust": "c2a680", "atlas": "planta", "leaves": 0.0, "piso": true,
		"plant": [Vector3(0.90, 0.80, 0.60), Vector3(1.20, 1.04, 0.80)],
		"lum": {"earth": Vector3(1.40, 1.20, 0.95), "field": Vector3(1.20, 1.04, 0.84), "exp": 0.93, "mist": 0.9},
		"chaff": [Color("c9b48a"), Color("a8875a"), 0.016, 0.45],
		"fall": {"n": 50, "petal": 0.0, "color_a": "d6bd98", "color_b": "b29a74", "size": 0.010, "slim": 1.0, "fall": 0.10, "gale": Vector2(1.9, 0.10), "sway": 0.3, "alpha": 0.6, "box": Vector3(18, 3, 8), "mid": Vector3(0, -0.4, -1.5)}},
	"queimada": {"name": "Floresta queimada", "foley": "step_folhas", "dust": "4c4844", "atlas": "planta", "leaves": 0.0, "piso": true,
		"plant": [Vector3(0.070, 0.072, 0.080), Vector3(0.155, 0.150, 0.155)],
		"lum": {"earth": Vector3(0.50, 0.48, 0.48), "field": Vector3(0.52, 0.50, 0.50), "air": Vector3(1.0, 0.95, 0.90), "mist": 1.3},
		"chaff": [Color("2a2725"), Color("6a645e"), 0.016, 0.4],
		"fall": {"n": 130, "petal": 0.0, "color_a": "a8a4a0", "color_b": "3c3836", "size": 0.020, "slim": 0.7, "fall": 0.20, "gale": Vector2(0.8, 0.14), "sway": 0.7, "alpha": 0.75, "box": Vector3(18, 5, 9), "mid": Vector3(0, 0, -1.5)}},
	"milharal": {"name": "Milharal", "foley": "step_seca", "dust": "75583c", "atlas": "milho", "leaves": 0.5, "piso": true,
		"plant": [Vector3(0.95, 0.92, 0.84), Vector3(1.35, 1.26, 1.10)], "leaf": [Vector3(0.20, 0.145, 0.060), Vector3(0.32, 0.240, 0.110)],
		"lum": {"earth": Vector3(0.95, 0.84, 0.64), "field": Vector3(0.95, 0.90, 0.58)},
		"chaff": [Color("d2b878"), Color("a07c40"), 0.022, 0.5],
		"fall": {"n": 70, "color_a": "cdb27a", "color_b": "9c7a44", "size": 0.028, "slim": 0.35, "fall": 0.26, "gale": Vector2(1.7, 0.16), "sway": 0.7, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)}},
	"mata": {"name": "Mata alta", "foley": "step_folhas", "dust": "5c5438", "atlas": "verde", "leaves": 0.35,
		"plant": [Vector3(0.62, 0.70, 0.50), Vector3(0.98, 0.98, 0.72)], "blade": [Vector3(0.050, 0.082, 0.024), Vector3(0.150, 0.180, 0.060)],
		"land": [Vector3(0.085, 0.072, 0.042), Vector3(0.26, 0.40, 0.13)], "leaf": [Vector3(0.10, 0.075, 0.028), Vector3(0.17, 0.150, 0.045)],
		"lum": {"earth": Vector3(0.72, 0.86, 0.62), "field": Vector3(0.62, 0.92, 0.55), "mist": 1.15},
		"chaff": [Color("b8a868"), Color("6f7d3c"), 0.017, 0.55],
		"fall": {"n": 80, "color_a": "c2b27a", "color_b": "7d8442", "size": 0.024, "slim": 0.6, "fall": 0.26, "gale": Vector2(1.7, 0.16), "sway": 0.6, "box": Vector3(18, 5, 8), "mid": Vector3(0, 0, -2.0)}},
	"sakura": {"name": "Cerejeiras", "dust": "8a6e58", "atlas": "flor", "leaves": 2.4, "petal": true,
		"plant": [Vector3(0.84, 0.86, 0.82), Vector3(1.06, 1.02, 0.96)], "blade": [Vector3(0.066, 0.100, 0.032), Vector3(0.175, 0.200, 0.075)],
		"land": [Vector3(0.125, 0.098, 0.070), Vector3(0.32, 0.44, 0.18)], "leaf": [Vector3(0.60, 0.38, 0.39), Vector3(0.74, 0.58, 0.57)],
		"lum": {"earth": Vector3(1.0, 0.98, 0.98), "field": Vector3(0.86, 0.94, 0.84)},
		"chaff": [Color("d9b0b1"), Color("b06a78"), 0.024, 0.25],
		"fall": {"n": 150, "color_a": "d9b0b1", "color_b": "c08f94", "size": 0.032, "slim": 0.7, "fall": 0.42, "gale": Vector2(1.35, 0.14), "sway": 0.55, "box": Vector3(18, 5, 10), "mid": Vector3(0, 0, -2.0)}},
	"neve": {"name": "Neve", "foley": "step_neve", "dust": "cfd6de", "atlas": "planta", "leaves": 0.0, "snow": 0.13,
		"plant": [Vector3(0.52, 0.52, 0.54), Vector3(0.74, 0.70, 0.68)], "land": [Vector3(0.74, 0.77, 0.81), Vector3(0.74, 0.77, 0.81)],
		"lum": {"earth": Vector3(2.6, 3.0, 3.5), "field": Vector3(1.1, 1.3, 1.8), "exp": 0.80, "mist": 1.5},
		"fall": {"n": 230, "petal": 0.0, "color_a": "e6ebf0", "color_b": "cbd3dc", "size": 0.026, "slim": 1.0, "fall": 0.75, "gale": Vector2(0.55, 0.12), "sway": 0.35, "alpha": 0.8, "box": Vector3(16, 5, 12), "mid": Vector3(0, 0, -1.0)}},
	"ponte": {"name": "Ponte da garganta", "foley": "step_madeira", "dust": "8d8576", "leaves": 0.0, "bridge": true, "far": -140.0,
		"lum": {"earth": Vector3(0.80, 0.90, 1.15), "field": Vector3(0.80, 0.95, 1.25), "mist": 1.1},
		"fall": {"n": 14, "color_a": "7a6a3c", "color_b": "4d4526", "size": 0.040, "slim": 0.5, "fall": 0.25, "gale": Vector2(1.5, 0.25), "sway": 0.8, "box": Vector3(18, 6, 8), "mid": Vector3(0, -1, -2.0)}},
	"chuva": {"name": "Floresta na chuva", "foley": "step_lama", "dust": "4a4436", "atlas": "verde", "leaves": 0.6, "wet": 1.0, "chaff": [Color("5c6a34"), Color("3c3a1c"), 0.018, 0.25],
		"plant": [Vector3(0.52, 0.66, 0.52), Vector3(0.80, 0.90, 0.74)], "blade": [Vector3(0.034, 0.056, 0.024), Vector3(0.084, 0.108, 0.048)],
		"land": [Vector3(0.055, 0.048, 0.030), Vector3(0.16, 0.27, 0.085)], "leaf": [Vector3(0.085, 0.050, 0.022), Vector3(0.13, 0.095, 0.035)],
		"lum": {"earth": Vector3(0.50, 0.68, 0.58), "field": Vector3(0.50, 0.74, 0.62), "hor": Vector3(0.62, 0.76, 0.78), "air": Vector3(0.62, 0.78, 0.80), "sky": Vector3(0.74, 0.86, 0.90), "zen": Vector3(0.70, 0.84, 0.90), "exp": 0.98}},
	"agua": {"name": "Espelho d'água", "foley": "step_agua", "dust": "a9b6bc", "leaves": 0.0, "water": 0.09, "far": -140.0, "close": -13.5,
		"lum": {"earth": Vector3(0.75, 1.0, 1.35), "field": Vector3(0.72, 0.95, 1.45), "mist": 1.35}},
}
## O campo na bruma do comeco da noite: a cena do menu. Usa os arquivos do campo.
const MENU := {"name": "", "dust": "4d4a44", "atlas": "planta", "leaves": 0.0, "menu": true,
	"plant": [Vector3(0.50, 0.58, 0.56), Vector3(0.92, 0.88, 0.82)], "blade": [Vector3(0.036, 0.054, 0.040), Vector3(0.100, 0.124, 0.084)],
	"land": [Vector3(0.060, 0.062, 0.056), Vector3(0.19, 0.25, 0.17)],
	"fall": {"n": 34, "color_a": "b98d90", "color_b": "8f5f66", "size": 0.036, "slim": 0.6, "fall": 0.30, "gale": Vector2(1.2, 0.14), "sway": 0.6, "box": Vector3(16, 5, 9), "mid": Vector3(1, 0.6, 1.0)}}
const SONS := { ## camadas de cada lugar: o vento manda no campo aberto e quase some onde ha' parede ou copa. Nenhum tem passarinho.
	"campo": [[{"id": "amb_prado", "v": 0.48, "rajada": 1.0}, {"id": "amb_vasto", "v": 0.22, "rajada": 0.6}], {"d_folha": [9.0, 0.5]}, [0.03, 0.25, 0.8]],
	"deserto": [[{"id": "amb_vasto", "v": 0.70, "rajada": 1.0}], {"d_pedra": [22.0, 0.25]}, []],
	"savana": [[{"id": "amb_prado", "v": 0.46, "rajada": 1.0}, {"id": "amb_vasto", "v": 0.34, "rajada": 0.7}], {"d_folha": [8.0, 0.5], "d_galho": [26.0, 0.3]}, [0.02, 0.2, 0.9]],
	"fiorde": [[{"id": "amb_frio", "v": 0.46, "rajada": 1.0}, {"id": "amb_onda", "v": 0.52}], {"d_pedra": [24.0, 0.25]}, [0.05, 0.55, 0.6, 310.0, -24.0]],
	"castelo": [[{"id": "amb_copa", "v": 0.24, "rajada": 0.8}], {"d_pedra": [14.0, 0.45], "d_galho": [22.0, 0.3], "d_folha": [12.0, 0.35]}, [0.16, 0.55, 0.45, 95.0, -20.0]],
	"porto": [[{"id": "amb_onda", "v": 0.38}, {"id": "amb_margem", "v": 0.16}, {"id": "amb_frio", "v": 0.14, "rajada": 1.0}], {"d_corda": [6.0, 0.55], "d_agua": [9.0, 0.4]}, [0.10, 0.45, 0.5, 180.0, -22.0]],
	"coliseu": [[{"id": "amb_vasto", "v": 0.40, "rajada": 1.0}], {"d_pedra": [13.0, 0.45]}, [0.17, 0.62, 0.45, 120.0, -18.0]],
	"queimada": [[{"id": "amb_vasto", "v": 0.34, "rajada": 1.0}, {"id": "amb_frio", "v": 0.16, "rajada": 0.8}], {"d_galho": [6.0, 0.6]}, [0.08, 0.40, 0.7]],
	"milharal": [[{"id": "amb_prado", "v": 0.58, "rajada": 1.0}, {"id": "amb_copa", "v": 0.14, "rajada": 1.0}], {"d_folha": [4.0, 0.6]}, [0.04, 0.22, 0.85]],
	"mata": [[{"id": "amb_copa", "v": 0.34, "rajada": 0.8}], {"d_galho": [11.0, 0.5], "d_folha": [9.0, 0.5]}, [0.10, 0.42, 0.75]],
	"sakura": [[{"id": "amb_copa", "v": 0.30, "rajada": 0.8}, {"id": "amb_prado", "v": 0.16, "rajada": 1.0}], {"d_folha": [9.0, 0.4]}, [0.06, 0.35, 0.75]],
	"neve": [[{"id": "amb_frio", "v": 0.66, "rajada": 1.0}], {"d_neve": [13.0, 0.5]}, []],
	"agua": [[{"id": "amb_margem", "v": 0.50}, {"id": "amb_prado", "v": 0.10, "rajada": 1.0}], {"d_agua": [6.0, 0.5]}, [0.08, 0.6, 0.35]],
	"ponte": [[{"id": "amb_vale", "v": 0.58}, {"id": "amb_frio", "v": 0.30, "rajada": 1.0}], {"d_corda": [7.0, 0.55]}, [0.10, 0.75, 0.4, 420.0, -18.0]],
	"chuva": [[{"id": "chuva_mata", "v": 0.42, "chuva": -0.25}, {"id": "chuva_forte", "v": 0.78, "chuva": 1.0}, {"id": "chuva_perto", "v": 0.36, "chuva": -0.8}], {"pingo": [0.35, 0.55]}, [0.07, 0.35, 0.8]],
	"inicio": [[{"id": "amb_menu", "v": 0.55}], {}, []]}
const ABERTO := {"campo": 1.0, "deserto": 1.0, "savana": 0.9, "fiorde": 1.0, "neve": 1.0, "ponte": 0.8, "porto": 0.7, "coliseu": 0.5, "queimada": 0.7, "milharal": 0.9, "agua": 0.5, "sakura": 0.45, "castelo": 0.3, "mata": 0.25, "chuva": 0.3} ## quanto a rajada se ouve
static var id := "campo"
static var _info := {}


static func now() -> Dictionary:
	return MENU if id == "inicio" else ALL[id]


## Camadas, sons soltos e eco daqui (game/audio.gd)
static func sound() -> Array:
	return SONS[id]


static func wet() -> bool:
	return now().has("wet")


static func names() -> Array:
	return ORDER.map(func(k: String) -> String: return ALL[k].name)


## Arquivo do lugar aberto; o campo guarda os seus nas pastas de antes.
static func path(what: String) -> String:
	if id == "campo" or id == "inicio":
		return R + {"terreno.bin": "terreno.bin", "capim.bin": "capim.bin", "folhas.bin": "folhas.bin", "oculta.bin": "oculta.bin", "land.png": "tex/terreno.png", "chao_c.png": "tex/chao_c.png", "chao_n.png": "tex/chao_n.png", "chao_s.png": "tex/chao_s.png", "raios.png": "lugar/campo_raios.png", "tapete.png": "lugar/campo_tapete.png"}[what]
	return L + id + "_" + what


static func atlas(small := false) -> Texture2D:
	var a: String = now().get("atlas", "planta")
	var at: String = R + "tex/planta" if a == "planta" else L + a
	if not small and FileAccess.file_exists(at + ".astc.bin"):
		return Foto.astc(at + ".astc.bin")
	return load(at + ("_l.png" if small else ".png"))


static func trim() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(R + "planta.json" if now().get("atlas", "planta") == "planta" else L + now().atlas + ".json"))


## Faixas do fundo e recortes de perto, medidos por tools/real/fundos.py
static func info() -> Dictionary:
	if _info.is_empty():
		_info = JSON.parse_string(Foto.bytes(L + "fundos.json").get_string_from_utf8())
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

extends RefCounted
## A aparencia de um lutador: o que existe para escolher, o que esta' escolhido e quem o rival e' hoje.
## `v` e' um dicionario simples (vai para o save). Cor 0 = a cor de origem da peca.

const Arsenal = preload("res://sim/arsenal.gd")
const SEX := [["m", "Masculino"], ["f", "Feminino"]]
const OUTFIT := [["kimono", "Quimono e hakama"], ["armadura", "Armadura de lâminas"]]
const SKIN_M := ["ronin", "jovem", "samurai", "claro", "escuro"]
const SKIN_F := ["f_jovem", "f_madura", "f_clara", "f_escura"]
const HAIR_C := ["2a2320", "3d332c", "59402e", "6e3b26", "8a6a42", "77726c", "bdb8b0"]
const HEAD := [["", "Nada"], ["palha", "Chapéu de palha"], ["jingasa", "Jingasa laqueado"], ["elmo", "Elmo com chifres"], ["faixa", "Faixa na testa"]]
const FACE := [["", "Nada"], ["menpo", "Máscara de ferro"], ["pano", "Lenço no rosto"], ["tapa", "Tapa-olho"]]
const CLOTH := ["", "1d1b1a", "232a33", "2e3744", "25383a", "38402e", "4a4640", "8a8172", "b5ad9e", "6b5230", "5a3a28", "5e2a20", "3d1c17", "3a2f42"]
const ARMOR := ["", "151312", "471613", "2a2f38", "2c3527", "5b4a2c", "6b665d", "3a2440"]
const PAT := ["Liso", "Listras", "Xadrez", "Ondas", "Folha de cânhamo", "Cruzes", "Flechas", "Brasões"]
const WRAP := ["", "161416", "5b1f1a", "233549", "2f3d2c", "6b5232", "8f887a", "3f2a46"]
const TSUBA := [["", "Disco"], ["mokko", "Mokko"], ["quadrada", "Quadrada"], ["flor", "Crisântemo"], ["vazada", "Vazada"], ["curta", "Discreta"]]
const METAL := [["Ferro", "4a4846", 0.62], ["Latão", "8a6a35", 0.50], ["Cobre", "6e3f2a", 0.52], ["Prata", "9a9a98", 0.42]]
const FINISH := ["Polida", "Têmpera ondulada", "Com sulco", "Escurecida", "Antiga"]
## blade = numeros do arsenal | mesh = malha | ref = comprimento da lamina da malha | reta = sem a curva
const SWORDS := [
	{"id": "katana", "name": "Katana", "blade": "katana", "mesh": "katana", "desc": "Curva e afiada. Boa em tudo, corta muito bem."},
	{"id": "wakizashi", "name": "Wakizashi", "blade": "gladio", "mesh": "katana", "desc": "Curta. A mão mais rápida e o menor alcance."},
	{"id": "nodachi", "name": "Nodachi", "blade": "claymore", "mesh": "katana", "desc": "Enorme. Alcança longe e bate forte, mas demora."},
	{"id": "chokuto", "name": "Chokutō", "blade": "jian", "mesh": "katana", "straight": true, "desc": "Reta e leve. Vive da ponta."},
	{"id": "sabre", "name": "Sabre de campanha", "blade": "sabre", "mesh": "sabre", "desc": "Leve e curvo, para cortes em sequência."},
	{"id": "estoque", "name": "Estoque", "blade": "estoque", "mesh": "estoque", "desc": "Aço estrangeiro sem fio. Fura mais que corta."},
]
const TAKE := {"skin": 5, "hair_c": 7, "c_top": 14, "c_bottom": 14, "c_belt": 14, "c_armor": 8, "p_top": 8, "p_bottom": 8, "wrap": 8, "metal": 4, "finish": 5, "model": 6, "length": 5, "weight": 5}
const KATANA := {"blade": "katana", "length": 2, "weight": 2, "guard": 0, "hilt": 2, "pommel": 0, "metal": 1, "fitting": 0, "wrap": 0, "engrave": 0, "ink": 0, "scab": 2, "weave": 0, "drawing": ""}
static var _pelo := {}


static func pelo() -> Dictionary:
	if _pelo.is_empty():
		_pelo = JSON.parse_string(FileAccess.get_file_as_string("res://assets/real/pelo.json"))
	return _pelo


static func hairs() -> Array:
	return [["", "Careca"]] + pelo().cabelo.map(func(h: Dictionary) -> Array: return [h.id, h.nome])


static func beards() -> Array:
	return [["", "Sem barba"]] + pelo().barba.map(func(h: Dictionary) -> Array: return [h.id, h.nome])


static func skins(v: Dictionary) -> Array:
	return SKIN_F if v.sex == "f" else SKIN_M


## Os dois lutadores de sempre.
static func base(outfit := "kimono") -> Dictionary:
	var v := {"sex": "m", "outfit": outfit, "skin": 0, "hair": "coque", "hair_c": 1, "beard": "", "head": "", "face": "", "sode": true, "c_top": 0, "c_bottom": 0, "c_belt": 0, "c_armor": 0, "p_top": 0, "p_bottom": 1,
		"model": 0, "length": 2, "weight": 2, "tsuba": "", "metal": 0, "wrap": 0, "finish": 0, "style": "rio"}
	if outfit == "armadura":
		v.merge({"skin": 2, "hair": "", "head": "elmo", "face": "menpo", "p_bottom": 0, "style": "pedra"}, true)
	return v


static func fix(d: Variant) -> Dictionary:
	var v := base()
	if d is Dictionary:
		if d.get("outfit", "") == "armadura":
			v = base("armadura")
		for k: String in v:
			if not d.has(k):
				continue
			if v[k] is int and (d[k] is float or d[k] is int):
				v[k] = int(d[k])
			elif typeof(v[k]) == typeof(d[k]):
				v[k] = d[k]
	for k: String in TAKE:
		v[k] = clampi(v[k], 0, TAKE[k] - 1)
	v.skin = mini(v.skin, skins(v).size() - 1)
	for k: Array in [["sex", SEX], ["outfit", OUTFIT], ["hair", hairs()], ["beard", beards()], ["head", HEAD], ["face", FACE], ["tsuba", TSUBA]]:
		if not k[1].any(func(o: Array) -> bool: return o[0] == v[k[0]]):
			v[k[0]] = k[1][0][0]
	if not Arsenal.STYLES.has(v.style):
		v.style = "rio"
	return v


## Corpo e roupa num arquivo so'.
static func kind(b: Dictionary) -> String:
	if not b.has("visual"):
		return b.get("real", "ronin")
	return ("samurai" if b.visual.outfit == "armadura" else "ronin") + ("_f" if b.visual.sex == "f" else "")


static func of(b: Dictionary) -> Dictionary:
	return b.visual if b.has("visual") else base("armadura" if b.get("real", "ronin") == "samurai" else "kimono")


static func sword(v: Dictionary) -> Dictionary:
	var s := KATANA.duplicate()
	s.blade = SWORDS[v.model].blade
	s.length = v.length
	s.weight = v.weight
	return s


static func build(v: Dictionary) -> Dictionary:
	return {"sword": sword(v), "style": v.style, "look": {}, "visual": v}


## Rival sorteado: parte de uma figura pensada e varia por cima, para nunca sair uma fantasia.
static func rival(level: int, sd: int) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = sd
	var pick := func(a: Array) -> Variant: return a[r.randi() % a.size()]
	var v := base("armadura" if r.randf() < 0.45 else "kimono")
	v.sex = "f" if r.randf() < 0.35 else "m"
	v.skin = r.randi() % skins(v).size()
	v.hair = pick.call(["longo", "rabo", "coque", "tranca", "trancado", "alto", "chanel"] if v.sex == "f" else ["coque", "rabo", "curto", "bagunca", "repicado", "longo", "raspado", "cheio"])
	v.hair_c = pick.call([0, 0, 1, 1, 2, 5])
	v.beard = pick.call(["", "", "bigode", "curta", "cheia", "grossa", "bigfino", "longa"]) if v.sex == "m" else ""
	v.c_top = pick.call([0, 1, 2, 3, 4, 5, 6, 10, 12, 13])
	v.c_bottom = pick.call([0, 0, 1, 2, 6, 10])
	v.c_belt = pick.call([0, 1, 7, 9, 11])
	if v.outfit == "armadura":
		v.c_armor = pick.call([0, 0, 1, 3, 4, 5])
		v.head = pick.call(["elmo", "elmo", "elmo", "jingasa", "faixa"])
		v.face = pick.call(["menpo", "menpo", "", "pano"])
		v.sode = r.randf() < 0.8
	else:
		v.head = pick.call(["palha", "palha", "", "", "jingasa", "faixa"])
		v.face = pick.call(["", "", "", "pano", "tapa", "menpo"])
		v.p_top = pick.call([0, 0, 0, 1, 3, 4, 5])
		v.p_bottom = pick.call([1, 1, 0, 0])
	v.model = pick.call([0, 0, 0, 1, 2, 3, 4, 5])
	v.length = pick.call([1, 2, 2, 3])
	v.weight = pick.call([1, 2, 2, 3])
	v.tsuba = pick.call(TSUBA)[0]
	v.metal = pick.call([0, 0, 1, 2])
	v.wrap = pick.call([0, 0, 1, 2, 3, 5])
	v.finish = pick.call([0, 1, 1, 2, 3])
	v.style = pick.call(["rio", "pedra", "vento", "agulha"]) if level > 0 else pick.call(["rio", "pedra"])
	return fix(v)

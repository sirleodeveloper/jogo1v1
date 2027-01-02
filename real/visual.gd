extends RefCounted
## A aparencia de um lutador: o que existe para escolher, o que esta' escolhido e quem o rival e' hoje.
## `v` e' um dicionario simples (vai para o save). Cor 0 = a cor de origem da peca.

const Arsenal = preload("res://sim/arsenal.gd")
## As pessoas: rosto proprio (tools/real/pessoas.py) e a figura com que cada uma chega. O jogador muda o resto.
const GENTE := [
	{"id": "kenji", "sx": "m", "name": "Kenji", "de": "Ronin errante do Japão", "v": {"corpo": "atletico", "altura": "media", "hair": "coque", "hair_c": 0, "outfit": "kimono", "p_bottom": 1}},
	{"id": "aiko", "sx": "f", "name": "Aiko", "de": "Guerreira de um clã do Japão", "v": {"corpo": "medio", "altura": "media", "hair": "rabo", "hair_c": 0, "outfit": "kimono", "c_top": 12, "c_bottom": 1, "c_belt": 8, "p_bottom": 0}},
	{"id": "eirik", "sx": "m", "name": "Eirik", "de": "Veterano dos fiordes do norte", "v": {"corpo": "robusto", "altura": "alta", "hair": "nordico", "hair_c": 4, "beard": "longa", "outfit": "cota"}},
	{"id": "isolda", "sx": "f", "name": "Isolda", "de": "Escudeira das ilhas do oeste", "v": {"corpo": "atletico", "altura": "alta", "hair": "tranca", "hair_c": 3, "outfit": "cota", "c_top": 4, "c_belt": 10}},
	{"id": "kwame", "sx": "m", "name": "Kwame", "de": "Guarda das caravanas de ouro", "v": {"corpo": "forte", "altura": "alta", "hair": "rente", "hair_c": 0, "beard": "cavanhaque", "outfit": "tunica", "c_top": 7, "c_det": 9, "c_belt": 11}},
	{"id": "zahra", "sx": "f", "name": "Zahra", "de": "Guia das dunas do Saara", "v": {"corpo": "magro", "altura": "media", "hair": "tranca", "hair_c": 0, "outfit": "manto", "head": "turbante", "c_top": 3, "c_det": 2}},
	{"id": "rodrigo", "sx": "m", "name": "Rodrigo", "de": "Soldado da fronteira ibérica", "v": {"corpo": "medio", "altura": "media", "hair": "espetado", "hair_c": 1, "beard": "cheia", "outfit": "gibao"}},
	{"id": "mei", "sx": "f", "name": "Mei", "de": "Mestra de armas da China", "v": {"corpo": "magro", "altura": "baixa", "hair": "nuca", "hair_c": 5, "outfit": "tunica", "c_top": 2, "c_det": 7, "c_belt": 6}},
	{"id": "tadao", "sx": "m", "name": "Tadao", "de": "Velho samurai do Japão", "v": {"corpo": "robusto", "altura": "baixa", "hair": "coque", "hair_c": 6, "beard": "bigode", "outfit": "kimono", "c_top": 1, "c_bottom": 6, "c_belt": 8, "p_top": 7}},
	{"id": "makena", "sx": "f", "name": "Makena", "de": "Guardiã da costa leste africana", "v": {"corpo": "atletico", "altura": "alta", "hair": "trancinhas", "hair_c": 0, "outfit": "manto", "c_top": 10, "c_bottom": 1, "c_det": 9}},
	{"id": "arjun", "sx": "m", "name": "Arjun", "de": "Guerreiro dos fortes do Rajastão", "v": {"corpo": "forte", "altura": "media", "hair": "nuca", "hair_c": 0, "beard": "cheia", "outfit": "tunica", "head": "turbante", "c_top": 8, "c_det": 11, "c_belt": 11}},
	{"id": "citlali", "sx": "f", "name": "Citlali", "de": "Filha das cidades do lago, no México", "v": {"corpo": "medio", "altura": "baixa", "hair": "tranca", "hair_c": 9, "outfit": "tunica", "c_top": 11, "c_det": 9, "c_belt": 1}},
	{"id": "bayar", "sx": "m", "name": "Bayar", "de": "Cavaleiro das estepes mongóis", "v": {"corpo": "robusto", "altura": "media", "hair": "tranca", "hair_c": 0, "beard": "bigode", "outfit": "gibao", "c_armor": 5, "c_top": 3}},
	{"id": "leila", "sx": "f", "name": "Leila", "de": "Esgrimista de Granada, em Al-Andalus", "v": {"corpo": "medio", "altura": "media", "hair": "ondas", "hair_c": 1, "outfit": "tunica", "c_top": 4, "c_det": 9, "c_belt": 10}},
	{"id": "farid", "sx": "m", "name": "Farid", "de": "Mestre de espada da Pérsia", "v": {"corpo": "magro", "altura": "alta", "hair": "tras", "hair_c": 5, "beard": "cheia", "outfit": "tunica", "c_top": 13, "c_det": 7, "c_belt": 6}},
	{"id": "astrid", "sx": "f", "name": "Astrid", "de": "Veterana das terras geladas", "v": {"corpo": "forte", "altura": "alta", "hair": "coroa", "hair_c": 6, "outfit": "gibao", "c_top": 6}},
	{"id": "manu", "sx": "m", "name": "Manu", "de": "Navegador das ilhas do Pacífico", "v": {"corpo": "forte", "altura": "media", "hair": "coque", "hair_c": 9, "outfit": "manto", "c_top": 9, "c_det": 1}},
	{"id": "nandi", "sx": "f", "name": "Nandi", "de": "Guerreira do sul da África", "v": {"corpo": "robusto", "altura": "media", "hair": "rasteira", "hair_c": 9, "outfit": "manto", "c_top": 11, "c_det": 9, "c_bottom": 10}},
]
## Cor da pele: qualquer pessoa pode ter qualquer uma. 0 = a cor com que ela foi pintada.
const SKIN := ["", "dcae98", "d9a78a", "d49f80", "cf9a7a", "c9946c", "c18d5f", "b38058", "a06e4a", "8d5d3f", "795036", "66422e", "523527", "40291f", "302019"]
const Corpo = preload("res://real/corpo.gd")
const OUTFIT := [["kimono", "Quimono e hakama"], ["cota", "Cota de malha"], ["gibao", "Gibão de couro"], ["tunica", "Túnica longa"], ["manto", "Manto do deserto"]]
const HAIR_C := ["2a2320", "3d332c", "59402e", "6e3b26", "8a6a42", "77726c", "bdb8b0", "a8895a", "84452c", "151213"]
const HEAD := [["", "Nada"], ["palha", "Chapéu de palha"], ["nasal", "Elmo de ferro"], ["turbante", "Turbante"], ["capuz", "Capuz de lã"], ["faixa", "Faixa na testa"]]
const FACE := [["", "Nada"], ["pano", "Lenço no rosto"], ["tapa", "Tapa-olho"]]
const CLOTH := ["", "1d1b1a", "232a33", "2e3744", "25383a", "38402e", "4a4640", "837a6a", "a0978a", "6b5230", "5a3a28", "5e2a20", "3d1c17", "3a2f42"]
const ARMOR := ["", "151312", "471613", "2a2f38", "2c3527", "5b4a2c", "6b665d", "3a2440"]
const PAT := ["Liso", "Listras", "Xadrez", "Ondas", "Folha de cânhamo", "Cruzes", "Flechas", "Brasões"]
const WRAP := ["", "161416", "5b1f1a", "233549", "2f3d2c", "6b5232", "8f887a", "3f2a46"]
## nomes das cores, na mesma ordem
const SKIN_N := ["Original", "Tom 1", "Tom 2", "Tom 3", "Tom 4", "Tom 5", "Tom 6", "Tom 7", "Tom 8", "Tom 9", "Tom 10", "Tom 11", "Tom 12", "Tom 13", "Tom 14"]
const HAIR_N := ["Preto", "Castanho escuro", "Castanho", "Acobreado", "Loiro escuro", "Grisalho", "Branco", "Loiro", "Ruivo", "Azeviche"]
const CLOTH_N := ["Original", "Preto", "Azul noite", "Azul aço", "Petróleo", "Musgo", "Cinza", "Linho", "Areia", "Ocre", "Castanho", "Ferrugem", "Vinho", "Ameixa"]
const ARMOR_N := ["Original", "Preto", "Vinho", "Azul aço", "Musgo", "Ocre", "Cinza", "Ameixa"]
const WRAP_N := ["Original", "Preto", "Vermelho", "Azul", "Verde", "Couro", "Osso", "Ameixa"]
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
const TAKE := {"skin_c": 15, "hair_c": 10, "c_top": 14, "c_bottom": 14, "c_belt": 14, "c_armor": 8, "c_det": 14, "p_top": 8, "p_bottom": 8, "wrap": 8, "metal": 4, "finish": 5, "model": 6, "length": 5, "weight": 5}
const KATANA := {"blade": "katana", "length": 2, "weight": 2, "guard": 0, "hilt": 2, "pommel": 0, "metal": 1, "fitting": 0, "wrap": 0, "engrave": 0, "ink": 0, "scab": 2, "weave": 0, "drawing": ""}
## aparencia guardada por versoes antigas -> a de agora
const OLD_M := ["kenji", "kenji", "tadao", "rodrigo", "kwame"]
const OLD_F := ["aiko", "mei", "isolda", "makena"]
const OLD := {"curto": "espetado", "raspado": "rente", "cheio": "tras", "bagunca": "espetado", "repicado": "espetado", "jogado": "tras", "trancado": "rasteira", "alto": "coque", "bigfino": "bigode", "curta": "cheia", "grossa": "cheia"}
static var _gente := {}


static func pessoas() -> Dictionary:
	if _gente.is_empty():
		_gente = JSON.parse_string(FileAccess.get_file_as_string("res://assets/real/pessoas.json"))
	return _gente


static func who(v: Dictionary) -> Dictionary:
	for g: Dictionary in GENTE:
		if g.id == v.quem:
			return g
	return GENTE[0]


static func sex(v: Dictionary) -> String:
	return who(v).sx


## Cor da pele em uso (hex).
static func skin(v: Dictionary) -> String:
	return SKIN[v.skin_c] if v.skin_c > 0 else str(pessoas().pele[v.quem])


static func hairs() -> Array:
	return [["", "Careca"]] + pessoas().nomes.cabelo


static func beards() -> Array:
	return [["", "Sem barba"]] + pessoas().nomes.barba


## Uma pessoa do jeito que ela chega ao jogo.
static func base(id := "kenji") -> Dictionary:
	var v := {"quem": "kenji", "corpo": "medio", "altura": "media", "outfit": "kimono", "skin_c": 0, "hair": "", "hair_c": 0, "beard": "", "head": "", "face": "", "c_top": 0, "c_bottom": 0, "c_belt": 0, "c_armor": 0, "c_det": 0, "p_top": 0, "p_bottom": 0,
		"model": 0, "length": 2, "weight": 2, "tsuba": "", "metal": 0, "wrap": 0, "finish": 0}
	v.quem = id
	v.quem = who(v).id
	v.merge(who(v).v, true)
	return v


static func fix(d: Variant) -> Dictionary:
	if not d is Dictionary:
		return base()
	d = d.duplicate()
	if not d.has("quem") and d.has("sex"):
		var l := OLD_F if d.sex == "f" else OLD_M
		d.quem = l[clampi(int(d.get("skin", 0)), 0, l.size() - 1)]
		for k in ["hair", "beard"]:
			d[k] = OLD.get(d.get(k, ""), d.get(k, ""))
	var v := base(str(d.get("quem", "kenji")))
	for k: String in v:
		if not d.has(k) or k == "quem":
			continue
		if v[k] is int and (d[k] is float or d[k] is int):
			v[k] = int(d[k])
		elif typeof(v[k]) == typeof(d[k]):
			v[k] = d[k]
	if d.get("outfit", "") == "armadura": # traje que saiu do jogo
		v.merge({"outfit": "kimono", "c_belt": 0, "p_top": 0, "p_bottom": 0}, true)
	for k: String in TAKE:
		v[k] = clampi(v[k], 0, TAKE[k] - 1)
	for k: Array in [["corpo", Corpo.TIPOS], ["altura", Corpo.ALTURAS], ["outfit", OUTFIT], ["hair", hairs()], ["beard", beards()], ["head", HEAD], ["face", FACE], ["tsuba", TSUBA]]:
		if not k[1].any(func(o: Array) -> bool: return o[0] == v[k[0]]):
			v[k[0]] = k[1][0][0]
	if sex(v) == "f":
		v.beard = ""
	return v


## Qual corpo vestido abrir: a roupa e' cortada para homem e para mulher.
static func kind(b: Dictionary) -> String:
	var v := of(b)
	return v.outfit + "_" + sex(v)


static func of(b: Dictionary) -> Dictionary:
	if b.has("visual"):
		return b.visual
	return base("tadao" if b.get("real", "ronin") == "samurai" else "kenji") # cenas de teste


static func sword(v: Dictionary) -> Dictionary:
	var s := KATANA.duplicate()
	s.blade = SWORDS[v.model].blade
	s.length = v.length
	s.weight = v.weight
	return s


static func build(v: Dictionary) -> Dictionary:
	return {"sword": sword(v), "style": "livre", "look": {}, "visual": v}


## A mesma pessoa com outra espada, toda sorteada (modo Aleatorio).
static func any_sword(v: Dictionary) -> Dictionary:
	var o := v.duplicate()
	o.model = randi() % SWORDS.size()
	o.length = randi() % TAKE.length
	o.weight = randi() % TAKE.weight
	o.finish = randi() % TAKE.finish
	o.wrap = randi() % TAKE.wrap
	o.metal = randi() % TAKE.metal
	o.tsuba = TSUBA.pick_random()[0]
	return o


## "Nodachi, longa, pesada"
static func blade_name(v: Dictionary) -> String:
	var l := [SWORDS[v.model].name, ["muito curta", "curta", "", "longa", "muito longa"][v.length], ["muito leve", "leve", "", "pesada", "muito pesada"][v.weight]]
	return ", ".join(l.filter(func(t: String) -> bool: return t != ""))


## Rival sorteado: uma das pessoas com a figura dela, variando um pouco por cima para nunca sair uma fantasia.
static func rival(_level: int, sd: int, quem := "") -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = sd
	var pick := func(a: Array) -> Variant: return a[r.randi() % a.size()]
	var v := base(quem if quem != "" else pick.call(GENTE).id)
	var fem := sex(v) == "f"
	if r.randf() < 0.45:
		v.hair = pick.call({"kenji": ["coque", "nuca", "espetado", "longo"], "tadao": ["coque", "tras", "rente"], "eirik": ["nordico", "longo", "tranca", "tras"], "rodrigo": ["espetado", "tras", "longo"], "kwame": ["rente", "rasteira", "crespo"],
			"aiko": ["rabo", "nuca", "chanel", "longo"], "mei": ["nuca", "coque", "tranca"], "isolda": ["tranca", "longo", "rabo", "chanel"], "zahra": ["tranca", "longo", "crespo"], "makena": ["trancinhas", "rasteira", "crespo", "rente"],
			"arjun": ["nuca", "longo", "tras"], "citlali": ["tranca", "longo", "rasteira"], "bayar": ["tranca", "rente", "nuca"], "leila": ["ondas", "longo", "tranca"], "farid": ["tras", "ondas", "rente"], "astrid": ["coroa", "nordico", "tranca"], "manu": ["coque", "ondas", "crespo"], "nandi": ["rasteira", "rente", "crespo", "trancinhas"]}[v.quem])
	if r.randf() < 0.45:
		v.corpo = pick.call(Corpo.TIPOS)[0]
	if r.randf() < 0.35:
		v.altura = pick.call(Corpo.ALTURAS)[0]
	if r.randf() < 0.5:
		v.skin_c = r.randi() % SKIN.size()
	if not fem and r.randf() < 0.4:
		v.beard = pick.call(["", "bigode", "cavanhaque", "cheia"])
	if r.randf() < 0.6: # cores
		v.c_top = pick.call([0, 1, 2, 3, 4, 5, 6, 10, 12, 13])
		v.c_bottom = pick.call([0, 0, 1, 2, 6, 10])
		v.c_belt = pick.call([0, 1, 7, 9, 11])
		v.c_det = pick.call([0, 2, 7, 9, 10])
	v.c_armor = pick.call([0, 0, 1, 3, 4, 5])
	match v.outfit:
		"cota":
			v.head = pick.call(["nasal", "", "", "capuz"])
		"gibao":
			v.head = pick.call(["", "", "capuz"])
		"kimono":
			v.head = pick.call(["palha", "", "", "faixa"])
			v.face = pick.call(["", "", "", "tapa"])
			v.p_top = pick.call([0, 0, 0, 1, 3, 4, 5])
		_:
			v.head = pick.call(["turbante", "", ""])
			v.face = pick.call(["", "", "pano"])
	v.model = pick.call([0, 0, 0, 1, 2, 3, 4, 5])
	v.length = pick.call([1, 2, 2, 3])
	v.weight = pick.call([1, 2, 2, 3])
	v.tsuba = pick.call(TSUBA)[0]
	v.metal = pick.call([0, 0, 1, 2])
	v.wrap = pick.call([0, 0, 1, 2, 3, 5])
	v.finish = pick.call([0, 1, 1, 2, 3])
	return fix(v)

extends RefCounted
## Dados das espadas, estilos e skins, e a conta que transforma peças em atributos.

## class: como o corpo segura e move a arma (postura, passos e golpes em view/poses.gd)
## curta = uma mão, corpo fechado | curva = cortes redondos do ombro | ponta = de lado, vive da estocada | duas = duas mãos, quadril e peso
const CLASSES := {
	"curta": {"name": "Uma mão", "move": 1.03, "lunge": 0.95, "accel": 0.30},
	"curva": {"name": "Lâmina curva", "move": 1.02, "lunge": 1.0, "accel": 0.27},
	"ponta": {"name": "De ponta", "move": 1.0, "lunge": 1.10, "accel": 0.25},
	"duas": {"name": "Duas mãos", "move": 0.98, "lunge": 1.0, "accel": 0.19},
}
const BLADES := {
	"katana": {"name": "Katana", "era": "Japão, séc. XIV", "class": "duas", "len": 0.73, "mass": 1.10, "cut": 1.08, "thrust": 0.92, "curve": 0.055, "width": 0.032, "tip": "slant", "groove": 0.0, "desc": "Curva e afiada. Corta muito bem e perdoa pouco."},
	"longa": {"name": "Espada longa", "era": "Europa, séc. XIV", "class": "duas", "len": 0.88, "mass": 1.30, "cut": 1.0, "thrust": 1.0, "curve": 0.0, "width": 0.045, "tip": "taper", "groove": 0.45, "desc": "Serve para tudo. Alcance bom, sem ponto fraco claro."},
	"rapieira": {"name": "Rapieira", "era": "Espanha, séc. XVI", "class": "ponta", "len": 1.05, "mass": 0.92, "cut": 0.76, "thrust": 1.29, "curve": 0.0, "width": 0.020, "tip": "needle", "groove": 0.25, "desc": "Fina e comprida. Vive da estocada; corta mal."},
	"sabre": {"name": "Sabre", "era": "Polônia, séc. XVII", "class": "curva", "len": 0.80, "mass": 0.92, "cut": 1.08, "thrust": 0.84, "curve": 0.10, "width": 0.030, "tip": "slant", "groove": 0.7, "desc": "Leve e curvo, feito para cortes em sequência."},
	"cutelo": {"name": "Falcione", "era": "França, séc. XIII", "class": "curva", "len": 0.66, "mass": 1.28, "cut": 1.22, "thrust": 0.64, "curve": 0.03, "width": 0.062, "tip": "clip", "groove": 0.0, "desc": "Curto e pesado na ponta. Cada corte assusta."},
	"gladio": {"name": "Gládio", "era": "Roma, séc. I", "class": "curta", "len": 0.54, "mass": 0.82, "cut": 0.89, "thrust": 1.02, "curve": 0.0, "width": 0.055, "tip": "leaf", "groove": 0.0, "desc": "O menor alcance e a mão mais rápida."},
	"montante": {"name": "Montante", "era": "Portugal, séc. XVI", "class": "duas", "len": 1.16, "mass": 1.64, "cut": 1.22, "thrust": 0.97, "curve": 0.0, "width": 0.052, "tip": "taper", "groove": 0.3, "lugs": true, "desc": "Enorme. Se acertar, acabou. Se errar, também."},
	"jian": {"name": "Jian", "era": "China, séc. III", "class": "ponta", "len": 0.76, "mass": 0.80, "cut": 0.89, "thrust": 1.08, "curve": 0.0, "width": 0.032, "tip": "taper", "groove": 0.0, "desc": "Reta, leve e equilibrada. Gosta de precisão."},
	"viking": {"name": "Espada nórdica", "era": "Escandinávia, séc. IX", "class": "curta", "len": 0.77, "mass": 1.12, "cut": 1.10, "thrust": 0.84, "curve": 0.0, "width": 0.054, "tip": "round", "groove": 0.85, "desc": "Lâmina larga com sulco fundo. Corte cheio, ponta fraca."},
	"cimitarra": {"name": "Cimitarra", "era": "Pérsia, séc. XVI", "class": "curva", "len": 0.82, "mass": 0.88, "cut": 1.19, "thrust": 0.74, "curve": 0.17, "width": 0.030, "tip": "slant", "groove": 0.0, "desc": "A mais curva. Desliza no corte e quase não fura."},
	"estoque": {"name": "Estoque", "era": "Borgonha, séc. XV", "class": "ponta", "len": 0.98, "mass": 1.22, "cut": 0.70, "thrust": 1.25, "curve": 0.0, "width": 0.024, "tip": "needle", "groove": 0.0, "thick": 2.1, "desc": "Barra de aço sem fio, para vencer armadura. Só ponta."},
	"claymore": {"name": "Claymore", "era": "Escócia, séc. XVI", "class": "duas", "len": 1.04, "mass": 1.46, "cut": 1.15, "thrust": 0.92, "curve": 0.0, "width": 0.050, "tip": "taper", "groove": 0.35, "desc": "Longa e de cruz inclinada. Um pouco mais solta que o montante."},
}
const BLADE_ORDER := ["longa", "viking", "gladio", "cutelo", "montante", "claymore", "rapieira", "estoque", "sabre", "cimitarra", "katana", "jian"]

const WEIGHTS := [
	{"name": "Pluma", "k": 0.72}, {"name": "Leve", "k": 0.86}, {"name": "Médio", "k": 1.0},
	{"name": "Pesado", "k": 1.20}, {"name": "Brutal", "k": 1.45}]
const LENGTHS := [
	{"name": "Muito curta", "k": 0.84}, {"name": "Curta", "k": 0.92}, {"name": "Padrão", "k": 1.0},
	{"name": "Longa", "k": 1.08}, {"name": "Muito longa", "k": 1.16}]
const GUARDS := [
	{"name": "Disco", "id": "disc", "mass": 0.08, "block": 1.0, "desc": "Leve e discreta."},
	{"name": "Cruz", "id": "cross", "mass": 0.14, "block": 1.12, "desc": "Segura melhor o impacto."},
	{"name": "Cesto", "id": "basket", "mass": 0.26, "block": 1.28, "desc": "Protege a mão, mas pesa."},
	{"name": "Meia-lua", "id": "crescent", "mass": 0.11, "block": 1.06, "desc": "Prende a lâmina rival."},
	{"name": "Nórdica", "id": "bar", "mass": 0.12, "block": 1.05, "desc": "Barra curta e grossa, fechada na mão."},
	{"name": "Inclinada", "id": "wings", "mass": 0.16, "block": 1.14, "desc": "Braços voltados para a lâmina."},
	{"name": "Anéis", "id": "rings", "mass": 0.20, "block": 1.20, "desc": "Cruz com anéis dos lados. Cobre os dedos."}]
const HILTS := [
	{"name": "Curto", "id": "short", "len": 0.13, "speed": 0.98, "power": 0.96, "reach": 0.05, "desc": "Uma mão. Alcança mais."},
	{"name": "Mão e meia", "id": "mid", "len": 0.20, "speed": 1.0, "power": 1.0, "reach": 0.0, "desc": "Meio-termo."},
	{"name": "Longo", "id": "long", "len": 0.28, "speed": 0.96, "power": 1.07, "reach": -0.06, "desc": "Duas mãos. Mais força, menos alcance."}]
const POMMELS := [
	{"name": "Nenhum", "id": "none", "mass": 0.02, "bal": 0.0, "desc": "Peso todo na lâmina."},
	{"name": "Redondo", "id": "round", "mass": 0.14, "bal": 0.5, "desc": "Equilibra um pouco."},
	{"name": "Pesado", "id": "heavy", "mass": 0.30, "bal": 1.0, "desc": "Mão ágil, corte menos forte."},
	{"name": "Roda", "id": "wheel", "mass": 0.18, "bal": 0.6, "desc": "Disco grosso, comum em espadas de cavaleiro."},
	{"name": "Lobado", "id": "lobed", "mass": 0.16, "bal": 0.55, "desc": "Gomos nórdicos. Trava a mão."},
	{"name": "Cauda de peixe", "id": "fish", "mass": 0.20, "bal": 0.7, "desc": "Largo na ponta. Bom apoio para a segunda mão."}]

const STYLES := {
	"vento": {"name": "Vento", "desc": "Pés leves e guarda baixa. Anda e esquiva mais, mas bate mais fraco e bloqueia mal.",
		"move": 1.18, "dodge_cost": 0.68, "time": 0.94, "power": 0.95, "block_cost": 1.25, "parry": 0, "counter": 1.35, "thrust": 1.0, "cut": 1.0, "reach": 0.0, "cost": 0.95},
	"pedra": {"name": "Pedra", "desc": "Duas mãos e base firme. Bate e bloqueia forte, anda devagar.",
		"move": 0.88, "dodge_cost": 1.20, "time": 1.04, "power": 1.12, "block_cost": 0.68, "parry": 0, "counter": 1.35, "thrust": 1.0, "cut": 1.0, "reach": 0.0, "cost": 1.0},
	"rio": {"name": "Rio", "desc": "Espera e devolve. Aparar é mais fácil e o contra-ataque machuca mais.",
		"move": 1.0, "dodge_cost": 1.0, "time": 1.0, "power": 0.96, "block_cost": 0.92, "parry": 4, "counter": 1.58, "thrust": 1.0, "cut": 1.0, "reach": 0.0, "cost": 1.10},
	"agulha": {"name": "Agulha", "desc": "Corpo de lado e ponta à frente. Estocada longa e rápida; cortes mais fracos.",
		"move": 1.04, "dodge_cost": 0.95, "time": 1.0, "power": 1.0, "block_cost": 1.08, "parry": 0, "counter": 1.35, "thrust": 1.13, "cut": 0.88, "reach": 0.10, "cost": 1.0},
}
const STYLE_ORDER := ["vento", "pedra", "rio", "agulha"]

const METALS := ["c9ced2", "a3a9b0", "6b6f76", "b9b2a0", "94806c", "87949c"]
const FITTINGS := ["a07a3c", "85888e", "3a3638", "8a4f36", "5b6a62", "c0b08a"]
const WRAPS := ["2e2a30", "7a2f2a", "2f4a5c", "5b4630", "3f5a40", "c9b790", "6a4470"]

const SKIN_TONES := ["d9b69c", "c79b7c", "b0805e", "946345", "6f4631", "4c3027"]
const HAIR_COLORS := ["1c1618", "3a2419", "6a3d22", "a5632f", "d3a560", "8d8a88", "7c2f2a", "2f4f63"]
const CLOTH_COLORS := ["6e221d", "836338", "474f38", "2e4546", "2a3143", "45323f", "43352b", "201f22", "b3a78c", "68645e", "56432f", "743d26"]
const HAIRS := [["short", "Curto"], ["buzz", "Raspado"], ["medium", "Médio"], ["long", "Longo"], ["ponytail", "Rabo de cavalo"], ["topknot", "Coque"]]
const BEARDS := [["none", "Sem barba"], ["stubble", "Por fazer"], ["full", "Cheia"]]
const TOPS := [["tunic", "Túnica de lã"], ["gambeson", "Gambesão"], ["leather", "Colete de couro"], ["mail", "Cota de malha"], ["surcoat", "Tabardo sobre malha"], ["plate", "Couraça de aço"], ["doublet", "Gibão"], ["kosode", "Quimono"]]
const BOTTOMS := [["pants", "Calça de lã"], ["slim", "Calça justa"], ["wraps", "Calça com faixas"], ["hakama", "Hakama"]]
const SHOES := [["shoes", "Sapato de couro"], ["boots", "Botas"], ["greaves", "Botas com grevas"]]
const HEADS := [["none", "Nada"], ["headband", "Faixa"], ["hood", "Capuz"], ["coif", "Coifa de malha"], ["helm", "Elmo nasal"], ["kettle", "Chapéu de ferro"], ["kasa", "Chapéu de palha"]]
const CAPES := [["none", "Nada"], ["cape", "Capa longa"], ["mantle", "Manta de ombro"]]
const ARMS := [["none", "Nada"], ["gloves", "Luvas"], ["bracers", "Braçadeiras"], ["shoulders", "Ombreiras"], ["full", "Ombreiras e braçadeiras"]]
const EXTRAS := [["none", "Nada"], ["scarf", "Lenço"]]
## roupas de versões antigas viram a peça histórica mais próxima
const OLD_LOOK := {"jacket": "leather", "hoodie": "tunic", "shirt": "tunic", "vest": "leather", "coat": "surcoat", "flannel": "gambeson"}


static func default_sword() -> Dictionary:
	return {"blade": "longa", "length": 2, "weight": 2, "guard": 1, "hilt": 1, "pommel": 3, "metal": 0, "fitting": 0, "wrap": 0}


static func default_look() -> Dictionary:
	return {"sex": "male", "skin": 1, "hair": "medium", "hair_color": 1, "beard": "stubble", "top": "kosode", "top_color": 7, "inner_color": 0, "bottom": "hakama", "bottom_color": 7, "shoes": "shoes", "shoes_color": 7,
		"head": "kasa", "cape": "mantle", "cape_color": 7, "arms": "bracers", "extra": "none", "extra_color": 1}


## Completa um dicionário salvo por uma versão antiga e descarta valores inválidos.
static func fix(d: Variant, base: Dictionary) -> Dictionary:
	var out := base.duplicate()
	if d is Dictionary:
		for k in base:
			if d.has(k):
				if base[k] is int and (d[k] is float or d[k] is int):
					out[k] = int(d[k])
				elif base[k] is String and d[k] is String:
					out[k] = d[k]
	if out.has("top"):
		out.top = OLD_LOOK.get(out.top, out.top)
	if out.has("blade"):
		if not BLADES.has(out.blade):
			out.blade = "katana"
		out.length = clampi(out.length, 0, 4)
		out.weight = clampi(out.weight, 0, 4)
		out.guard = clampi(out.guard, 0, GUARDS.size() - 1)
		out.hilt = clampi(out.hilt, 0, HILTS.size() - 1)
		out.pommel = clampi(out.pommel, 0, POMMELS.size() - 1)
	return out


## Atributos finais de espada + estilo. "time" multiplica os quadros dos golpes (menor = mais rápido).
static func stats(sword: Dictionary, style_id: String) -> Dictionary:
	var b: Dictionary = BLADES[sword.blade]
	var w: float = WEIGHTS[sword.weight].k
	var l: float = LENGTHS[sword.length].k
	var g: Dictionary = GUARDS[sword.guard]
	var h: Dictionary = HILTS[sword.hilt]
	var p: Dictionary = POMMELS[sword.pommel]
	var s: Dictionary = STYLES[style_id]
	var c: Dictionary = CLASSES[b.class]
	var blen: float = b.len * l
	var bmass: float = b.mass * w * l
	var mass: float = bmass + g.mass + p.mass + 0.10 + h.len * 0.4
	# quanto custa girar a espada: massa da lâmina longe da mão, aliviada pelo pomo
	var inertia: float = bmass * pow(blen / 0.8, 0.75) * (1.0 - 0.10 * p.bal) + g.mass * 0.3
	var time: float = (0.665 + 0.275 * pow(inertia, 0.80)) * h.speed * s.time
	var hit: float = pow(bmass / 1.15, 0.42) * (1.0 - 0.05 * p.bal) * h.power * s.power
	return {
		"mass": mass, "blade_len": blen, "inertia": inertia,
		"time": clampf(time, 0.70, 1.60),
		"cut": hit * b.cut * s.cut * 0.86,
		"thrust": hit * b.thrust * s.thrust * 0.86,
		"reach": 0.80 + blen * 0.86 + h.reach,
		"thrust_reach": s.reach,
		"cost": (0.66 + 0.30 * pow(mass, 0.8)) * s.cost,
		"block": (0.70 + 0.30 * mass) * g.block / s.block_cost,
		"move": s.move * c.move * (1.10 - 0.075 * mass),
		"lunge": c.lunge,
		"accel": c.accel * lerpf(1.15, 0.80, clampf((mass - 0.9) / 1.6, 0.0, 1.0)),
		"class": b.class,
		"dodge_cost": s.dodge_cost * (0.86 + 0.11 * mass),
		"parry": 7 + s.parry + (1 if g.id == "crescent" else 0),
		"counter": s.counter,
		"two_hands": h.id != "short" and (b.class == "duas" or h.id == "long"),
	}


## Valores de 0 a 1 para as barras da forja.
static func bars(st: Dictionary) -> Array:
	return [
		["Velocidade", clampf(inverse_lerp(1.45, 0.76, st.time), 0.03, 1.0)],
		["Dano de corte", clampf(inverse_lerp(0.45, 1.25, st.cut), 0.03, 1.0)],
		["Dano de ponta", clampf(inverse_lerp(0.45, 1.25, st.thrust), 0.03, 1.0)],
		["Alcance", clampf(inverse_lerp(1.10, 2.0, st.reach + st.thrust_reach * 0.5), 0.03, 1.0)],
		["Defesa", clampf(inverse_lerp(0.65, 2.1, st.block), 0.03, 1.0)],
		["Fôlego", clampf(inverse_lerp(1.55, 0.80, st.cost), 0.03, 1.0)],
	]

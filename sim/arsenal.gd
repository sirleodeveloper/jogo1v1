extends RefCounted
## Dados das espadas, estilos e skins, e a conta que transforma peças em atributos.

const BLADES := {
	"katana": {"name": "Katana", "len": 0.73, "mass": 1.10, "cut": 1.08, "thrust": 0.92, "curve": 0.055, "width": 0.032, "tip": "slant", "desc": "Curva e afiada. Corta muito bem e perdoa pouco."},
	"longa": {"name": "Espada longa", "len": 0.88, "mass": 1.30, "cut": 1.0, "thrust": 1.0, "curve": 0.0, "width": 0.045, "tip": "taper", "desc": "Serve para tudo. Alcance bom, sem ponto fraco claro."},
	"rapieira": {"name": "Rapieira", "len": 1.05, "mass": 0.92, "cut": 0.76, "thrust": 1.34, "curve": 0.0, "width": 0.020, "tip": "needle", "desc": "Fina e comprida. Vive da estocada; corta mal."},
	"sabre": {"name": "Sabre", "len": 0.80, "mass": 0.92, "cut": 1.08, "thrust": 0.84, "curve": 0.10, "width": 0.030, "tip": "slant", "desc": "Leve e curvo, feito para cortes em sequência."},
	"cutelo": {"name": "Cutelo", "len": 0.66, "mass": 1.28, "cut": 1.22, "thrust": 0.64, "curve": 0.03, "width": 0.062, "tip": "clip", "desc": "Curto e pesado na ponta. Cada corte assusta."},
	"gladio": {"name": "Gládio", "len": 0.54, "mass": 0.82, "cut": 0.92, "thrust": 1.04, "curve": 0.0, "width": 0.055, "tip": "leaf", "desc": "O menor alcance e a mão mais rápida."},
	"montante": {"name": "Montante", "len": 1.16, "mass": 1.74, "cut": 1.14, "thrust": 0.95, "curve": 0.0, "width": 0.052, "tip": "taper", "desc": "Enorme. Se acertar, acabou. Se errar, também."},
	"jian": {"name": "Jian", "len": 0.76, "mass": 0.80, "cut": 0.92, "thrust": 1.12, "curve": 0.0, "width": 0.032, "tip": "taper", "desc": "Reta, leve e equilibrada. Gosta de precisão."},
}
const BLADE_ORDER := ["katana", "longa", "rapieira", "sabre", "cutelo", "gladio", "montante", "jian"]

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
	{"name": "Meia-lua", "id": "crescent", "mass": 0.11, "block": 1.06, "desc": "Prende a lâmina rival."}]
const HILTS := [
	{"name": "Curto", "id": "short", "len": 0.13, "speed": 0.98, "power": 0.96, "reach": 0.05, "desc": "Uma mão. Alcança mais."},
	{"name": "Mão e meia", "id": "mid", "len": 0.20, "speed": 1.0, "power": 1.0, "reach": 0.0, "desc": "Meio-termo."},
	{"name": "Longo", "id": "long", "len": 0.28, "speed": 0.96, "power": 1.07, "reach": -0.06, "desc": "Duas mãos. Mais força, menos alcance."}]
const POMMELS := [
	{"name": "Nenhum", "id": "none", "mass": 0.02, "bal": 0.0, "desc": "Peso todo na lâmina."},
	{"name": "Redondo", "id": "round", "mass": 0.14, "bal": 0.5, "desc": "Equilibra um pouco."},
	{"name": "Pesado", "id": "heavy", "mass": 0.30, "bal": 1.0, "desc": "Mão ágil, corte menos forte."}]

const STYLES := {
	"vento": {"name": "Vento", "desc": "Pés leves e guarda baixa. Anda e esquiva mais, mas bate mais fraco e bloqueia mal.",
		"move": 1.16, "dodge_cost": 0.72, "time": 0.95, "power": 0.92, "block_cost": 1.25, "parry": 0, "counter": 1.35, "thrust": 1.0, "cut": 1.0, "reach": 0.0, "cost": 0.95},
	"pedra": {"name": "Pedra", "desc": "Duas mãos e base firme. Bate e bloqueia forte, anda devagar.",
		"move": 0.88, "dodge_cost": 1.20, "time": 1.04, "power": 1.12, "block_cost": 0.68, "parry": 0, "counter": 1.35, "thrust": 1.0, "cut": 1.0, "reach": 0.0, "cost": 1.0},
	"rio": {"name": "Rio", "desc": "Espera e devolve. Aparar é mais fácil e o contra-ataque machuca mais.",
		"move": 1.0, "dodge_cost": 1.0, "time": 1.0, "power": 0.96, "block_cost": 0.92, "parry": 4, "counter": 1.58, "thrust": 1.0, "cut": 1.0, "reach": 0.0, "cost": 1.10},
	"agulha": {"name": "Agulha", "desc": "Corpo de lado e ponta à frente. Estocada longa e rápida; cortes mais fracos.",
		"move": 1.04, "dodge_cost": 0.95, "time": 1.0, "power": 1.0, "block_cost": 1.08, "parry": 0, "counter": 1.35, "thrust": 1.13, "cut": 0.88, "reach": 0.10, "cost": 1.0},
}
const STYLE_ORDER := ["vento", "pedra", "rio", "agulha"]

const METALS := ["d9dee3", "aeb6c2", "6d7480", "e6d3a8", "b9836a", "8fa9b8"]
const FITTINGS := ["b98a44", "8d8f96", "3a3638", "a8553a", "5e7f78", "d8c9a4"]
const WRAPS := ["2e2a30", "7a2f2a", "2f4a5c", "5b4630", "3f5a40", "c9b790", "6a4470"]

const SKIN_TONES := ["f1cdb0", "e2b08c", "c98d66", "a86f4a", "7d4e34", "56352a"]
const HAIR_COLORS := ["1c1618", "3a2419", "6a3d22", "a5632f", "d3a560", "8d8a88", "7c2f2a", "2f4f63"]
const CLOTH_COLORS := ["a4503c", "c78a3e", "6f7f52", "3f6470", "34405c", "6a4a68", "4a3a34", "2b2a30", "d6c8ac", "8f8a84"]
const HAIRS := [["short", "Curto"], ["buzz", "Raspado"], ["medium", "Médio"], ["long", "Longo"], ["ponytail", "Rabo de cavalo"], ["topknot", "Coque"]]
const TOPS := [["jacket", "Jaqueta"], ["hoodie", "Moletom"], ["shirt", "Camiseta"], ["vest", "Colete"], ["coat", "Sobretudo"], ["flannel", "Xadrez"]]
const BOTTOMS := [["pants", "Calça reta"], ["slim", "Calça justa"], ["hakama", "Hakama"]]
const SHOES := [["shoes", "Tênis"], ["boots", "Botas"]]
const EXTRAS := [["none", "Nada"], ["scarf", "Cachecol"], ["headband", "Faixa"], ["gloves", "Luvas"], ["belt", "Cinto"]]


static func default_sword() -> Dictionary:
	return {"blade": "katana", "length": 2, "weight": 2, "guard": 0, "hilt": 1, "pommel": 0, "metal": 0, "fitting": 0, "wrap": 0}


static func default_look() -> Dictionary:
	return {"sex": "male", "skin": 1, "hair": "short", "hair_color": 1, "top": "hoodie", "top_color": 0, "inner_color": 8, "bottom": "pants", "bottom_color": 4, "shoes": "shoes", "shoes_color": 6, "extra": "none", "extra_color": 1}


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
		"move": s.move * (1.10 - 0.075 * mass),
		"dodge_cost": s.dodge_cost * (0.86 + 0.11 * mass),
		"parry": 7 + s.parry + (1 if g.id == "crescent" else 0),
		"counter": s.counter,
		"two_hands": h.id == "long" or style_id == "pedra" or (h.id == "mid" and style_id == "rio"),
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

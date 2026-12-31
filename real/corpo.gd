extends RefCounted
## Tipos de corpo. A roupa e a pele sao uma malha so' por traje: cada osso ganha uma medida propria (largura, comprimento, fundura)
## e a malha engrossa em volta dele. A medida entra na amarracao da pele (Skin), nao na pose: nao custa nada por quadro e o filho nao herda.
## Vale para todos: cabeca menor e coxa, canela e braco mais cheios do que o molde do MakeHuman.

## [nome, medidas]: cab cabeca | pes pescoco | om ombro (largura do peito) | pt fundura do peito | ci, bg cintura e barriga | qd quadril
## cx, pa coxa e panturrilha | br, an braco e antebraco | pn, tr, bc comprimento da perna, do tronco e do braco
const BASE := {"cab": 0.95, "pes": 1.04, "om": 0.93, "pt": 1.07, "ci": 0.99, "bg": 1.05, "qd": 1.00, "cx": 1.14, "pa": 1.12, "br": 1.04, "an": 1.07, "pn": 1.03, "tr": 1.0, "bc": 1.0}
## manga larga: o pano em volta do ombro ja' vem cheio, e engrossar o braco viraria ombreira
const MANGA := {"kimono": 0.86, "manto": 0.86, "tunica": 0.84, "cota": 0.84, "gibao": 0.98}
const OMBRO := Vector3(-0.010, -0.016, 0.0) ## a junta desce e entra um pouco: ombro solto, pescoco a' mostra
const TIPOS := [
	["medio", "Médio", {}],
	["magro", "Magro", {"pes": 0.96, "om": 0.96, "pt": 0.93, "ci": 0.92, "bg": 0.90, "qd": 0.95, "cx": 0.93, "pa": 0.94, "br": 0.92, "an": 0.95, "pn": 1.01}],
	["atletico", "Atlético", {"pes": 1.05, "om": 1.04, "pt": 1.05, "ci": 0.96, "bg": 0.96, "qd": 0.99, "cx": 1.05, "pa": 1.05, "br": 1.09, "an": 1.06, "pn": 1.02}],
	["forte", "Forte", {"pes": 1.14, "om": 1.08, "pt": 1.13, "ci": 1.09, "bg": 1.10, "qd": 1.06, "cx": 1.13, "pa": 1.10, "br": 1.15, "an": 1.13}],
	["robusto", "Robusto", {"pes": 1.14, "om": 1.05, "pt": 1.15, "ci": 1.18, "bg": 1.27, "qd": 1.14, "cx": 1.17, "pa": 1.09, "br": 1.11, "an": 1.08, "pn": 0.985}],
]
const ALTURAS := [["baixa", "Baixa", 0.945], ["media", "Média", 1.0], ["alta", "Alta", 1.05]]

var lin := {} ## osso -> medida (Basis) em volta da junta
var joint := {} ## osso -> junta nova, no repouso
var old := {} ## osso -> junta do molde
var loose := {} ## osso solto -> lugar novo
var gross := {} ## osso -> quanto engrossou, para a colisao do pano


## rest: juntas do molde | parents: osso -> pai | v: visual escolhido
func _init(rest: Dictionary, parents: Dictionary, v: Dictionary) -> void:
	old = rest.duplicate()
	var m := BASE.duplicate()
	for t: Array in TIPOS:
		if t[0] == v.get("corpo", "medio"):
			for k: String in t[2]:
				m[k] *= t[2][k]
	for a: Array in ALTURAS:
		if a[0] == v.get("altura", "media"):
			m.pn *= 1.0 + (a[2] - 1.0) * 1.25
			m.tr *= 1.0 + (a[2] - 1.0) * 0.80
			m.bc *= a[2]
			for k in ["om", "qd", "cx", "pa", "pes"]: # quem e' alto e' um pouco mais largo tambem
				m[k] *= 1.0 + (a[2] - 1.0) * 0.45
	m.br *= MANGA.get(v.get("outfit", ""), 1.0)
	for n: String in rest:
		var b := n.trim_suffix("L").trim_suffix("R")
		var g := 1.0
		match b:
			"Head":
				lin[n] = Basis.from_scale(Vector3.ONE * m.cab)
			"Neck":
				lin[n] = Basis.from_scale(Vector3(m.pes, 1.0, m.pes))
			"Hips":
				lin[n] = Basis.from_scale(Vector3(m.qd, m.tr, (m.qd + m.bg) * 0.5))
				g = m.qd
			"Spine":
				lin[n] = Basis.from_scale(Vector3(m.ci, m.tr, m.bg))
				g = m.ci
			"Chest", "Clav":
				lin[n] = Basis.from_scale(Vector3(m.om, m.tr, m.pt))
				g = m.om
			"UpArm", "UpTw":
				lin[n] = _along(rest, "UpArm" + n.right(1), "LoArm" + n.right(1), m.br, m.bc)
				g = m.br
			"LoArm", "LoTw":
				lin[n] = _along(rest, "LoArm" + n.right(1), "Hand" + n.right(1), m.an, m.bc)
				g = m.an
			"UpLeg":
				lin[n] = _along(rest, n, "LoLeg" + n.right(1), m.cx, m.pn)
				g = m.cx
			"LoLeg":
				lin[n] = _along(rest, n, "Foot" + n.right(1), m.pa, m.pn)
				g = m.pa
			_:
				lin[n] = Basis.IDENTITY # mao e pe' ficam no tamanho certo para o cabo e para o chao
		gross[n] = g
	# as juntas seguem a medida do osso de cima; a perna comprida levanta o quadril, o pe' continua no chao
	joint.Hips = old.Hips
	var left := rest.keys()
	left.erase("Hips")
	while not left.is_empty():
		for n: String in left.duplicate():
			var p: String = parents.get(n, "")
			if p == "":
				joint[n] = old[n]
				left.erase(n)
			elif joint.has(p):
				joint[n] = joint[p] + (lin[p] as Basis) * (old[n] - old[p])
				if n.begins_with("UpArm"):
					joint[n] += OMBRO * Vector3(signf(old[n].x), 1, 1)
				left.erase(n)
	var up: float = old.FootL.y - joint.FootL.y
	for n: String in joint:
		joint[n].y += up


## Engrossa em volta do osso e estica no comprido dele.
static func _along(rest: Dictionary, a: String, b: String, fat: float, long: float) -> Basis:
	var d: Vector3 = (rest[b] - rest[a]).normalized()
	var o := Basis.from_scale(Vector3.ONE * fat)
	var k := long - fat
	return Basis(o.x + d * d.x * k, o.y + d * d.y * k, o.z + d * d.z * k)


## Um ponto do molde, preso a um osso, no corpo novo em repouso.
func place(p: Vector3, bone: String) -> Vector3:
	return joint[bone] + (lin[bone] as Basis) * (p - old[bone])


## extra: ossos soltos (saia, manga, cordao) seguem o osso do corpo em que penduram. Devolve o lugar novo deles.
func hang(extra: Array) -> Array:
	var own := {}
	var out := []
	for e: Array in extra:
		own[e[0]] = own.get(e[1], e[1])
	for e: Array in extra:
		var o := Vector3(e[2][0], e[2][1], e[2][2])
		if not own[e[0]] in joint: # filho veio antes do pai na lista
			own[e[0]] = own[own[e[0]]]
		old[e[0]] = o
		lin[e[0]] = lin[own[e[0]]]
		var q := place(o, own[e[0]])
		loose[e[0]] = q
		out.append([e[0], e[1], [q.x, q.y, q.z]] + e.slice(3))
	return out


## Troca o repouso do esqueleto.
func bones(skel: Skeleton3D) -> void:
	var at := joint.merged(loose)
	for n: String in at:
		var i := skel.find_bone(n)
		if i < 0:
			continue
		var p := skel.get_bone_parent(i)
		var from: Vector3 = at.get(skel.get_bone_name(p), Vector3.ZERO) if p >= 0 else Vector3.ZERO
		var t := Transform3D(Basis.IDENTITY, at[n] - from)
		skel.set_bone_rest(i, t)
		skel.set_bone_pose_position(i, t.origin)


## Amarra uma peca ao corpo novo. more: medida so' desta peca, em volta da junta da cabeca (capuz).
func fit(mi: MeshInstance3D, skel: Skeleton3D, more := Transform3D.IDENTITY) -> void:
	if mi.skin == null or mi.has_meta("vestiu"):
		return
	var s: Skin = mi.skin.duplicate()
	for i in s.get_bind_count():
		var n: String = s.get_bind_name(i)
		if n == "":
			n = skel.get_bone_name(s.get_bind_bone(i))
		if lin.has(n):
			var b := Transform3D(lin[n], Vector3.ZERO)
			if n == "Head":
				b = b * more
			s.set_bind_pose(i, b * Transform3D(Basis.IDENTITY, -(old[n] as Vector3)))
	mi.skin = s
	mi.set_meta("vestiu", true)

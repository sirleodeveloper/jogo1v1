extends RefCounted
## Os modos de luta: quantos assaltos vencem, se qualquer acerto mata, se a espada e' sorteada e se a luta emenda na outra.

const ALL := [
	{"id": "tres", "name": "Melhor de três", "need": 2, "desc": "Quem vencer dois assaltos leva a luta."},
	{"id": "um", "name": "One Hit", "need": 2, "lethal": true, "desc": "Melhor de três. Qualquer acerto é fatal, até o de raspão."},
	{"id": "sorte", "name": "Aleatório", "need": 2, "mix": true, "desc": "Melhor de três. A cada assalto os dois recebem espadas sorteadas."},
	{"id": "seguido", "name": "Contínuo", "need": 1, "chain": true, "desc": "Uma luta atrás da outra, com rivais diferentes. Acaba quando você cair."},
]


static func of(id: String) -> Dictionary:
	for m: Dictionary in ALL:
		if m.id == id:
			return m
	return ALL[0]

extends RefCounted
## Luminárias de cada cenário. É a única fonte de luz do jogo: não existe sol.
## Os mesmos dados acendem as luzes ao vivo e alimentam o cálculo da luz refletida (tools/build_light.py).
## Depois de mexer aqui ou nos objetos do cenário: python3 tools/build_light.py
##
## at: posição  to: direção do facho (sem "to" = para todos os lados)  e: força  r: alcance em metros
## fall: queda com a distância (2 = física)  ang: abertura  live: acesa ao vivo (as outras só entram no cálculo)
## shadow: 1 principal, 2 segunda sombra (só na luz completa)  fix: peça visível  faulty: mau contato discreto

const HALO := "ffe3c6" ## halógena de serviço
const TUNGS := "ffb878" ## lâmpada comum
const SODIUM := "ffa04e" ## vapor de sódio
const FLUO := "d3e6cf" ## fluorescente velha
const MERC := "bfd6d8" ## vapor de mercúrio

const SETS := {
	"clareira": [
		{"at": Vector3(-2.6, 5.0, 5.6), "to": Vector3(0.34, -0.56, -0.76), "c": HALO, "e": 5.6, "r": 14.0, "fall": 1.1, "ang": 44.0, "live": true, "shadow": 1, "fix": "flood"},
		{"at": Vector3(0.80, 2.95, -3.95), "to": Vector3(0.0, -0.80, 0.60), "c": TUNGS, "e": 7.5, "r": 10.0, "fall": 1.5, "ang": 66.0, "live": true, "shadow": 2, "fix": "pendant", "arm": Vector3(0.43, 3.05, -4.59)},
		{"at": Vector3(-4.95, 2.75, -4.05), "to": Vector3(0.12, -0.80, 0.58), "c": TUNGS, "e": 7.0, "r": 10.0, "fall": 1.5, "ang": 66.0, "live": true, "fix": "pendant", "arm": Vector3(-5.33, 2.85, -4.70), "faulty": true},
		{"at": Vector3(6.0, 2.85, -4.65), "to": Vector3(-0.15, -0.80, 0.58), "c": TUNGS, "e": 7.0, "r": 10.0, "fall": 1.5, "ang": 66.0, "live": true, "fix": "pendant", "arm": Vector3(6.36, 2.95, -5.31)},
		{"at": Vector3(4.55, 0.34, -2.35), "c": SODIUM, "e": 1.2, "r": 4.5, "fall": 1.7, "live": true, "fix": "work"},
		{"at": Vector3(-9.2, 3.0, -10.5), "c": MERC, "e": 5.0, "r": 11.0, "fall": 1.6, "fix": "bulb"},
		{"at": Vector3(-1.2, 3.3, -12.4), "c": MERC, "e": 5.0, "r": 11.0, "fall": 1.6, "fix": "bulb"},
		{"at": Vector3(9.6, 3.1, -11.0), "c": MERC, "e": 5.0, "r": 11.0, "fall": 1.6, "fix": "bulb"},
	],
	"estrada": [
		{"at": Vector3(2.7, 5.0, 5.6), "to": Vector3(-0.34, -0.56, -0.76), "c": HALO, "e": 6.2, "r": 14.0, "fall": 1.1, "ang": 44.0, "live": true, "shadow": 1, "fix": "flood"},
		{"at": Vector3(-0.8, 3.55, -4.55), "to": Vector3(0.06, -0.80, 0.60), "c": SODIUM, "e": 9.5, "r": 11.0, "fall": 1.5, "ang": 66.0, "live": true, "shadow": 2, "fix": "pendant", "arm": Vector3(-0.8, 3.75, -5.4)},
		{"at": Vector3(-8.4, 3.55, -4.55), "to": Vector3(0.18, -0.80, 0.57), "c": SODIUM, "e": 9.5, "r": 11.0, "fall": 1.5, "ang": 66.0, "live": true, "fix": "pendant", "arm": Vector3(-8.4, 3.75, -5.4)},
		{"at": Vector3(5.4, 2.50, -7.62), "c": FLUO, "e": 2.4, "r": 8.0, "fall": 1.5, "live": true, "fix": "tube", "faulty": true},
		{"at": Vector3(7.8, 2.50, -7.62), "c": FLUO, "e": 2.4, "r": 8.0, "fall": 1.5, "live": true, "fix": "tube"},
		{"at": Vector3(1.9, 4.6, -6.95), "c": SODIUM, "e": 1.8, "r": 7.0, "fall": 1.5, "fix": ""},
		{"at": Vector3(14.4, 3.55, -4.55), "c": SODIUM, "e": 6.0, "r": 11.0, "fall": 1.5, "fix": "bulb"},
		{"at": Vector3(-11.5, 1.6, -12.0), "c": MERC, "e": 3.5, "r": 9.0, "fall": 1.6, "fix": "bulb"},
	],
	"pier": [
		{"at": Vector3(-2.5, 5.0, 5.6), "to": Vector3(0.34, -0.56, -0.76), "c": "f4dcb8", "e": 6.0, "r": 14.0, "fall": 1.1, "ang": 44.0, "live": true, "shadow": 1, "fix": "flood"},
		{"at": Vector3(1.56, 3.60, -3.7), "to": Vector3(-0.05, -0.82, 0.57), "c": MERC, "e": 7.5, "r": 10.0, "fall": 1.5, "ang": 68.0, "live": true, "shadow": 2, "fix": "cone"},
		{"at": Vector3(-6.74, 3.60, -3.7), "to": Vector3(0.16, -0.82, 0.55), "c": MERC, "e": 7.5, "r": 10.0, "fall": 1.5, "ang": 68.0, "live": true, "fix": "cone"},
		{"at": Vector3(9.26, 3.60, -3.7), "to": Vector3(-0.16, -0.82, 0.55), "c": MERC, "e": 7.5, "r": 10.0, "fall": 1.5, "ang": 68.0, "live": true, "fix": "cone", "faulty": true},
		{"at": Vector3(-4.9, 1.31, -2.95), "c": TUNGS, "e": 1.1, "r": 4.5, "fall": 1.7, "live": true, "fix": "work"},
		{"at": Vector3(-6.4, 0.75, -12.35), "c": TUNGS, "e": 6.0, "r": 9.0, "fall": 1.6, "fix": "bulb"},
		{"at": Vector3(5.0, 0.95, -17.3), "c": TUNGS, "e": 6.0, "r": 9.0, "fall": 1.6, "fix": "bulb"},
	],
}

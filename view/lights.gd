extends RefCounted
## Luzes de cada cenário: céu, sol ou lua, e fogo (tochas, braseiros, lanternas, janelas).
## Os mesmos dados acendem as luzes ao vivo e alimentam o cálculo da luz refletida (tools/build_light.py).
## Depois de mexer aqui ou nos objetos do cenário: python3 tools/build_light.py
##
## at: posição  sun: luz paralela na direção "to"  e: força  r: alcance em metros  fall: queda com a distância (2 = física)
## live: acesa ao vivo (as outras só entram no cálculo)  shadow: projeta sombra  fix: peça visível  size: tamanho do fogo

const FIRE := "ff9a4a"
const CANDLE := "ffb066"

## luz que vem do céu inteiro: [alto, horizonte, força]
const SKY := {
	"vila": ["5f72a8", "b0979a", 0.42],
	"floresta": ["8fa6b4", "cfc9b4", 0.34],
	"castelo": ["273458", "3c4a6c", 0.30],
	"ruinas": ["3f5270", "7f95a8", 0.24],
	"campo": ["7f9cc0", "e0cba8", 0.36],
}

const SETS := {
	"vila": [
		{"sun": true, "to": Vector3(0.62, -0.40, -0.52), "c": "ffc79a", "e": 0.95, "live": true, "shadow": 1},
		{"at": Vector3(-4.3, 1.98, -3.3), "c": FIRE, "e": 2.3, "r": 8.0, "fall": 1.6, "live": true, "fix": "torch"},
		{"at": Vector3(2.3, 1.98, -3.5), "c": FIRE, "e": 2.3, "r": 8.0, "fall": 1.6, "live": true, "fix": "torch"},
		{"at": Vector3(6.35, 2.02, -5.9), "c": CANDLE, "e": 2.2, "r": 6.0, "fall": 1.6, "live": true, "fix": "lantern"},
		{"at": Vector3(-7.9, 1.6, -5.5), "c": CANDLE, "e": 2.2, "r": 6.0, "fall": 1.6},
		{"at": Vector3(0.4, 1.7, -8.0), "c": CANDLE, "e": 2.4, "r": 6.0, "fall": 1.6},
	],
	"floresta": [
		{"sun": true, "to": Vector3(-0.50, -0.52, 0.60), "c": "ffe3b4", "e": 1.55, "live": true, "shadow": 1},
		{"sun": true, "to": Vector3(0.45, -0.45, -0.75), "c": "a9bccb", "e": 0.42, "live": true},
		{"at": Vector3(-3.3, 0.42, -3.1), "c": FIRE, "e": 3.0, "r": 7.0, "fall": 1.6, "live": true, "fix": "camp"},
		{"at": Vector3(4.75, 1.72, -3.35), "c": CANDLE, "e": 1.8, "r": 6.0, "fall": 1.6, "live": true, "fix": "lantern"},
	],
	"castelo": [
		{"sun": true, "to": Vector3(0.42, -0.66, -0.55), "c": "a8c0ea", "e": 0.72, "live": true, "shadow": 1},
		{"at": Vector3(-3.6, 1.12, -3.7), "c": FIRE, "e": 3.1, "r": 10.0, "fall": 1.45, "live": true, "fix": "brazier"},
		{"at": Vector3(4.9, 1.12, -3.7), "c": FIRE, "e": 3.1, "r": 10.0, "fall": 1.45, "live": true, "fix": "brazier"},
		{"at": Vector3(-0.75, 2.35, -6.35), "c": FIRE, "e": 1.7, "r": 8.0, "fall": 1.5, "live": true, "fix": "wall"},
		{"at": Vector3(2.75, 2.35, -6.35), "c": FIRE, "e": 1.7, "r": 8.0, "fall": 1.5, "live": true, "fix": "wall"},
		{"at": Vector3(-10.4, 2.35, -6.35), "c": FIRE, "e": 1.7, "r": 8.0, "fall": 1.5, "fix": "wall"},
		{"at": Vector3(11.6, 2.35, -6.35), "c": FIRE, "e": 1.7, "r": 8.0, "fall": 1.5, "fix": "wall"},
	],
	"ruinas": [
		{"sun": true, "to": Vector3(-0.30, -0.50, 0.72), "c": "c3d6f2", "e": 0.95, "live": true, "shadow": 1},
		{"sun": true, "to": Vector3(0.40, -0.50, -0.72), "c": "8fa4c0", "e": 0.42, "live": true},
		{"at": Vector3(-4.2, 1.12, -2.7), "c": FIRE, "e": 2.9, "r": 9.0, "fall": 1.45, "live": true, "fix": "brazier"},
		{"at": Vector3(4.4, 1.12, -2.7), "c": FIRE, "e": 2.9, "r": 9.0, "fall": 1.45, "live": true, "fix": "brazier"},
	],
	"campo": [
		{"sun": true, "to": Vector3(0.66, -0.36, -0.44), "c": "ffd6a6", "e": 1.5, "live": true, "shadow": 1},
		{"sun": true, "to": Vector3(-0.55, -0.40, 0.70), "c": "9db4d2", "e": 0.34, "live": true},
		{"at": Vector3(6.9, 1.2, -6.7), "c": CANDLE, "e": 1.6, "r": 5.0, "fall": 1.6},
	],
}

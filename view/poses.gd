extends RefCounted
## Poses de guarda, golpe, defesa, reação e queda. Espaço do personagem: +Z = rival, +X = esquerda dele, metros.
## hip: deslocamento do quadril | hr: giro do quadril | ch: giro do peito (inclina, vira, tomba)
## fl/fr: pés | h: centro da pegada | b: direção da lâmina | e: direção do fio | o: mão livre | two: 1 = duas mãos

## Uma guarda por categoria de arma. O estilo de luta ajusta por cima (ver stance()).
const GUARD := {
	# corpo fechado, mão livre à frente do peito, lâmina curta erguida
	"curta": {"hip": Vector3(0, -0.075, 0.0), "hr": Vector3(0, 0.12, 0), "ch": Vector3(0.12, 0.10, 0), "fl": Vector3(0.14, 0, -0.20), "fr": Vector3(-0.11, 0, 0.22), "yl": 0.75, "yr": 0.0,
		"h": Vector3(-0.20, 1.08, 0.36), "b": Vector3(0.10, 0.60, 0.79), "e": Vector3(0, -0.79, 0.60), "o": Vector3(0.13, 1.20, 0.25), "two": 0.0},
	# três quartos, braço solto, lâmina atravessada, mão livre atrás da cintura
	"curva": {"hip": Vector3(0, -0.065, -0.01), "hr": Vector3(0, 0.50, 0), "ch": Vector3(0.04, 0.55, 0), "fl": Vector3(0.13, 0, -0.27), "fr": Vector3(-0.07, 0, 0.26), "yl": 1.15, "yr": 0.05,
		"h": Vector3(-0.17, 1.08, 0.47), "b": Vector3(0.20, 0.62, 0.76), "e": Vector3(-0.1, -0.76, 0.62), "o": Vector3(0.29, 0.86, -0.10), "two": 0.0},
	# de lado, braço quase estendido, ponta sempre no rival
	"ponta": {"hip": Vector3(0, -0.095, -0.03), "hr": Vector3(0, 0.80, 0), "ch": Vector3(0.0, 0.95, 0), "fl": Vector3(0.09, 0, -0.31), "fr": Vector3(-0.04, 0, 0.29), "yl": 1.35, "yr": 0.0,
		"h": Vector3(-0.11, 1.05, 0.52), "b": Vector3(0.05, 0.30, 0.95), "e": Vector3(0, -1, 0.1), "o": Vector3(0.16, 1.24, 0.10), "two": 0.0},
	# base larga, duas mãos, peso no meio
	"duas": {"hip": Vector3(0, -0.10, 0.0), "hr": Vector3(0, 0.18, 0), "ch": Vector3(0.09, 0.10, 0), "fl": Vector3(0.16, 0, -0.27), "fr": Vector3(-0.13, 0, 0.27), "yl": 0.7, "yr": -0.05,
		"h": Vector3(-0.02, 0.98, 0.45), "b": Vector3(0.02, 0.52, 0.85), "e": Vector3(0, -0.85, 0.52), "o": Vector3(0.2, 1.1, 0.2), "two": 1.0},
}
## Guarda alta de duas mãos: espada ao lado da cabeça, pé esquerdo à frente.
const HIGH_GUARD := {"hip": Vector3(0, -0.13, 0.0), "hr": Vector3(0, -0.38, 0), "ch": Vector3(0.10, -0.40, 0), "fl": Vector3(0.14, 0, 0.29), "fr": Vector3(-0.18, 0, -0.29), "yl": -0.1, "yr": -0.9,
	"h": Vector3(-0.20, 1.33, 0.18), "b": Vector3(-0.10, 0.92, -0.36), "e": Vector3(0, 0.36, 0.92)}

## Golpes: [armado, contato, final]. Cada categoria gera a força de um jeito.
const ATK := {
	"curta": {
		"over": [
			{"hip": Vector3(0, -0.05, -0.05), "hr": Vector3(0, -0.10, 0), "ch": Vector3(-0.06, -0.38, 0.04), "h": Vector3(-0.31, 1.58, 0.00), "b": Vector3(0.05, 0.72, -0.69), "e": Vector3(0, 0.69, 0.72), "o": Vector3(0.22, 1.27, 0.36)},
			{"hip": Vector3(0, -0.15, 0.11), "hr": Vector3(0, 0.35, 0), "ch": Vector3(0.30, 0.50, 0), "h": Vector3(-0.13, 1.28, 0.89), "b": Vector3(0.04, 0.32, 0.99), "e": Vector3(0, -1, 0.1), "o": Vector3(0.24, 1.14, 0.04)},
			{"hip": Vector3(0, -0.18, 0.11), "hr": Vector3(0, 0.45, 0), "ch": Vector3(0.42, 0.66, 0), "h": Vector3(0.05, 0.92, 0.57), "b": Vector3(0.38, -0.58, 0.72), "e": Vector3(0.1, -0.8, -0.6), "o": Vector3(0.28, 1.08, -0.06)}],
		"side": [
			{"hip": Vector3(0, -0.08, -0.05), "hr": Vector3(0, -0.28, 0), "ch": Vector3(0.05, -0.62, 0.03), "h": Vector3(-0.44, 1.28, 0.00), "b": Vector3(-0.36, 0.62, -0.70), "e": Vector3(-0.75, 0.2, 0.62), "o": Vector3(0.20, 1.20, 0.36)},
			{"hip": Vector3(0, -0.12, 0.10), "hr": Vector3(0, 0.30, 0), "ch": Vector3(0.16, 0.45, 0), "h": Vector3(-0.12, 1.23, 0.87), "b": Vector3(-0.05, 0.26, 1.0), "e": Vector3(1, -0.1, 0), "o": Vector3(0.24, 1.14, 0.08)},
			{"hip": Vector3(0, -0.12, 0.09), "hr": Vector3(0, 0.45, 0), "ch": Vector3(0.18, 0.78, 0), "h": Vector3(0.20, 1.12, 0.54), "b": Vector3(0.80, 0.10, 0.58), "e": Vector3(0.6, -0.1, -0.8), "o": Vector3(0.30, 1.10, -0.08)}],
		"thrust": [
			{"hip": Vector3(0, -0.12, -0.10), "hr": Vector3(0, -0.10, 0), "ch": Vector3(0.10, -0.42, 0), "h": Vector3(-0.30, 1.04, -0.08), "b": Vector3(0.12, 0.14, 0.98), "e": Vector3(0, -1, 0.1), "o": Vector3(0.16, 1.22, 0.40)},
			{"hip": Vector3(0, -0.20, 0.18), "hr": Vector3(0, 0.55, 0), "ch": Vector3(0.24, 0.85, 0), "h": Vector3(-0.08, 1.20, 1.06), "b": Vector3(0.0, 0.08, 1.0), "e": Vector3(0, -1, 0), "o": Vector3(0.24, 1.08, -0.06)},
			{"hip": Vector3(0, -0.19, 0.17), "hr": Vector3(0, 0.52, 0), "ch": Vector3(0.22, 0.80, 0), "h": Vector3(-0.10, 1.17, 0.79), "b": Vector3(0.02, 0.12, 1.0), "e": Vector3(0, -1, 0), "o": Vector3(0.24, 1.08, -0.02)}],
		"low": [
			{"hip": Vector3(0, -0.18, -0.03), "hr": Vector3(0, -0.28, 0), "ch": Vector3(0.24, -0.58, 0), "h": Vector3(-0.42, 1.04, 0.00), "b": Vector3(-0.50, 0.24, -0.83), "e": Vector3(-0.8, -0.1, 0.5), "o": Vector3(0.20, 1.14, 0.36)},
			{"hip": Vector3(0, -0.32, 0.12), "hr": Vector3(0, 0.30, 0), "ch": Vector3(0.54, 0.46, 0), "h": Vector3(-0.10, 0.75, 0.88), "b": Vector3(-0.05, -0.36, 0.93), "e": Vector3(1, 0, 0), "o": Vector3(0.26, 1.02, 0.06)},
			{"hip": Vector3(0, -0.28, 0.11), "hr": Vector3(0, 0.48, 0), "ch": Vector3(0.44, 0.80, 0), "h": Vector3(0.22, 0.82, 0.52), "b": Vector3(0.82, -0.10, 0.56), "e": Vector3(0.5, 0, -0.8), "o": Vector3(0.30, 1.02, -0.06)}]},
	"curva": {
		"over": [
			{"hip": Vector3(0, -0.03, -0.07), "hr": Vector3(0, 0.05, 0), "ch": Vector3(-0.16, -0.40, 0.10), "h": Vector3(-0.30, 1.62, 0.02), "b": Vector3(-0.42, -0.05, -0.90), "e": Vector3(-0.1, 0.95, 0.1), "o": Vector3(0.36, 1.14, 0.12)},
			{"hip": Vector3(0, -0.15, 0.12), "hr": Vector3(0, 0.45, 0), "ch": Vector3(0.30, 0.55, 0), "h": Vector3(-0.09, 1.30, 0.89), "b": Vector3(0.0, 0.40, 0.98), "e": Vector3(0.25, -0.95, 0.2), "o": Vector3(0.34, 1.00, -0.18)},
			{"hip": Vector3(0, -0.18, 0.11), "hr": Vector3(0, 0.70, 0), "ch": Vector3(0.42, 1.05, 0.06), "h": Vector3(0.32, 0.90, 0.39), "b": Vector3(0.74, -0.58, -0.34), "e": Vector3(-0.2, -0.6, -0.8), "o": Vector3(0.30, 0.98, -0.30)}],
		"side": [
			{"hip": Vector3(0, -0.07, -0.07), "hr": Vector3(0, -0.20, 0), "ch": Vector3(-0.02, -0.75, 0.08), "h": Vector3(-0.47, 1.40, -0.10), "b": Vector3(-0.40, -0.10, -0.91), "e": Vector3(-0.9, 0.2, 0.3), "o": Vector3(0.36, 1.10, 0.20)},
			{"hip": Vector3(0, -0.11, 0.10), "hr": Vector3(0, 0.45, 0), "ch": Vector3(0.14, 0.50, 0), "h": Vector3(-0.09, 1.26, 0.90), "b": Vector3(-0.08, 0.26, 1.0), "e": Vector3(1, -0.15, 0), "o": Vector3(0.36, 1.02, -0.16)},
			{"hip": Vector3(0, -0.11, 0.08), "hr": Vector3(0, 0.75, 0), "ch": Vector3(0.12, 1.20, -0.04), "h": Vector3(0.42, 1.22, 0.29), "b": Vector3(0.62, 0.16, -0.77), "e": Vector3(-0.7, -0.1, -0.7), "o": Vector3(0.30, 1.00, -0.32)}],
		"thrust": [
			{"hip": Vector3(0, -0.12, -0.11), "hr": Vector3(0, 0.15, 0), "ch": Vector3(0.0, -0.15, 0), "h": Vector3(-0.30, 1.34, 0.04), "b": Vector3(0.16, 0.0, 0.99), "e": Vector3(0.95, 0.3, 0), "o": Vector3(0.32, 1.12, 0.18)},
			{"hip": Vector3(0, -0.20, 0.18), "hr": Vector3(0, 0.70, 0), "ch": Vector3(0.18, 0.95, 0), "h": Vector3(-0.07, 1.33, 1.05), "b": Vector3(0.03, -0.02, 0.99), "e": Vector3(0.85, -0.5, 0.1), "o": Vector3(0.28, 1.04, -0.30)},
			{"hip": Vector3(0, -0.19, 0.16), "hr": Vector3(0, 0.70, 0), "ch": Vector3(0.18, 0.98, 0), "h": Vector3(-0.02, 1.28, 0.79), "b": Vector3(0.20, -0.02, 0.97), "e": Vector3(0.8, -0.6, 0), "o": Vector3(0.28, 1.04, -0.30)}],
		"low": [
			{"hip": Vector3(0, -0.17, -0.05), "hr": Vector3(0, -0.15, 0), "ch": Vector3(0.22, -0.65, 0), "h": Vector3(-0.47, 1.06, -0.12), "b": Vector3(-0.42, -0.30, -0.86), "e": Vector3(-0.8, -0.3, 0.4), "o": Vector3(0.34, 1.00, 0.22)},
			{"hip": Vector3(0, -0.31, 0.12), "hr": Vector3(0, 0.45, 0), "ch": Vector3(0.52, 0.52, 0), "h": Vector3(-0.07, 0.75, 0.90), "b": Vector3(-0.06, -0.36, 0.93), "e": Vector3(1, 0, 0), "o": Vector3(0.36, 0.92, -0.16)},
			{"hip": Vector3(0, -0.22, 0.10), "hr": Vector3(0, 0.72, 0), "ch": Vector3(0.26, 1.10, 0), "h": Vector3(0.38, 1.06, 0.39), "b": Vector3(0.66, 0.60, -0.10), "e": Vector3(-0.3, 0.4, -0.9), "o": Vector3(0.32, 0.96, -0.30)}]},
	"ponta": {
		"over": [
			{"hip": Vector3(0, -0.09, -0.07), "hr": Vector3(0, 0.65, 0), "ch": Vector3(-0.08, 0.60, 0), "h": Vector3(-0.17, 1.46, 0.28), "b": Vector3(-0.05, 0.93, -0.36), "e": Vector3(0, 0.36, 0.93), "o": Vector3(0.28, 1.34, -0.28)},
			{"hip": Vector3(0, -0.18, 0.15), "hr": Vector3(0, 0.90, 0), "ch": Vector3(0.16, 1.10, 0), "h": Vector3(-0.06, 1.29, 0.93), "b": Vector3(0.0, 0.30, 0.99), "e": Vector3(0, -1, 0.1), "o": Vector3(0.18, 1.26, -0.50)},
			{"hip": Vector3(0, -0.18, 0.14), "hr": Vector3(0, 0.90, 0), "ch": Vector3(0.20, 1.12, 0), "h": Vector3(-0.03, 1.12, 0.72), "b": Vector3(0.08, -0.26, 0.96), "e": Vector3(0, -0.95, -0.25), "o": Vector3(0.18, 1.24, -0.48)}],
		"side": [
			{"hip": Vector3(0, -0.10, -0.05), "hr": Vector3(0, 0.55, 0), "ch": Vector3(0.0, 0.40, 0), "h": Vector3(-0.32, 1.30, 0.30), "b": Vector3(-0.80, 0.48, 0.16), "e": Vector3(-0.2, 0, 1), "o": Vector3(0.28, 1.32, -0.28)},
			{"hip": Vector3(0, -0.16, 0.13), "hr": Vector3(0, 0.88, 0), "ch": Vector3(0.12, 1.05, 0), "h": Vector3(-0.08, 1.27, 0.91), "b": Vector3(-0.06, 0.27, 1.0), "e": Vector3(1, 0, 0), "o": Vector3(0.18, 1.28, -0.48)},
			{"hip": Vector3(0, -0.15, 0.12), "hr": Vector3(0, 0.90, 0), "ch": Vector3(0.12, 1.15, 0), "h": Vector3(0.06, 1.22, 0.66), "b": Vector3(0.52, 0.06, 0.85), "e": Vector3(0.85, 0, -0.5), "o": Vector3(0.18, 1.26, -0.46)}],
		"thrust": [
			{"hip": Vector3(0, -0.14, -0.13), "hr": Vector3(0, 0.75, 0), "ch": Vector3(0.0, 0.70, 0), "h": Vector3(-0.18, 1.18, 0.20), "b": Vector3(0.06, 0.05, 1.0), "e": Vector3(0, -1, 0), "o": Vector3(0.24, 1.44, -0.26)},
			{"hip": Vector3(0, -0.30, 0.28), "hr": Vector3(0, 1.00, 0), "ch": Vector3(0.24, 1.28, 0), "h": Vector3(-0.02, 1.24, 1.18), "b": Vector3(0.0, 0.03, 1.0), "e": Vector3(0, -1, 0), "o": Vector3(0.10, 1.02, -0.62)},
			{"hip": Vector3(0, -0.29, 0.26), "hr": Vector3(0, 0.98, 0), "ch": Vector3(0.23, 1.25, 0), "h": Vector3(-0.03, 1.21, 0.96), "b": Vector3(0.0, 0.03, 1.0), "e": Vector3(0, -1, 0), "o": Vector3(0.12, 1.02, -0.58)}],
		"low": [
			{"hip": Vector3(0, -0.17, -0.05), "hr": Vector3(0, 0.60, 0), "ch": Vector3(0.12, 0.50, 0), "h": Vector3(-0.26, 1.12, 0.32), "b": Vector3(-0.55, 0.70, 0.45), "e": Vector3(-0.2, -0.5, 0.85), "o": Vector3(0.28, 1.30, -0.28)},
			{"hip": Vector3(0, -0.32, 0.16), "hr": Vector3(0, 0.85, 0), "ch": Vector3(0.46, 1.00, 0), "h": Vector3(-0.07, 0.90, 0.91), "b": Vector3(-0.03, -0.30, 0.95), "e": Vector3(0.7, -0.7, -0.2), "o": Vector3(0.22, 1.14, -0.44)},
			{"hip": Vector3(0, -0.30, 0.15), "hr": Vector3(0, 0.86, 0), "ch": Vector3(0.42, 1.08, 0), "h": Vector3(0.04, 0.88, 0.68), "b": Vector3(0.40, -0.26, 0.88), "e": Vector3(0.8, -0.3, -0.5), "o": Vector3(0.22, 1.14, -0.42)}]},
	"duas": {
		"over": [
			{"hip": Vector3(0, -0.03, -0.07), "hr": Vector3(0, -0.20, 0), "ch": Vector3(-0.22, -0.22, 0.04), "h": Vector3(-0.09, 1.68, 0.00), "b": Vector3(-0.08, 0.40, -0.91), "e": Vector3(0, 0.91, 0.40)},
			{"hip": Vector3(0, -0.18, 0.13), "hr": Vector3(0, 0.25, 0), "ch": Vector3(0.40, 0.25, 0), "h": Vector3(-0.03, 1.23, 0.90), "b": Vector3(0.0, 0.30, 0.99), "e": Vector3(0, -1, 0.1)},
			{"hip": Vector3(0, -0.24, 0.13), "hr": Vector3(0, 0.36, 0), "ch": Vector3(0.58, 0.42, 0), "h": Vector3(0.06, 0.78, 0.58), "b": Vector3(0.18, -0.66, 0.73), "e": Vector3(0, -0.74, -0.67)}],
		"side": [
			{"hip": Vector3(0, -0.11, -0.08), "hr": Vector3(0, -0.60, 0), "ch": Vector3(0.0, -0.98, 0.06), "h": Vector3(-0.36, 1.36, -0.08), "b": Vector3(-0.30, 0.50, -0.81), "e": Vector3(-0.75, 0.3, 0.55)},
			{"hip": Vector3(0, -0.15, 0.12), "hr": Vector3(0, 0.28, 0), "ch": Vector3(0.18, 0.35, 0), "h": Vector3(-0.05, 1.19, 0.88), "b": Vector3(-0.08, 0.24, 1.0), "e": Vector3(1, -0.1, 0)},
			{"hip": Vector3(0, -0.17, 0.12), "hr": Vector3(0, 0.72, 0), "ch": Vector3(0.22, 1.10, -0.05), "h": Vector3(0.32, 1.02, 0.40), "b": Vector3(0.90, -0.14, -0.20), "e": Vector3(-0.2, -0.1, -1)}],
		"thrust": [
			{"hip": Vector3(0, -0.13, -0.12), "hr": Vector3(0, -0.25, 0), "ch": Vector3(-0.04, -0.52, 0), "h": Vector3(-0.24, 1.48, 0.10), "b": Vector3(0.16, -0.12, 0.98), "e": Vector3(0.95, 0.3, 0.1)},
			{"hip": Vector3(0, -0.22, 0.20), "hr": Vector3(0, 0.40, 0), "ch": Vector3(0.26, 0.52, 0), "h": Vector3(-0.05, 1.24, 1.04), "b": Vector3(0.0, 0.0, 1.0), "e": Vector3(0.8, -0.6, 0)},
			{"hip": Vector3(0, -0.22, 0.19), "hr": Vector3(0, 0.40, 0), "ch": Vector3(0.28, 0.52, 0), "h": Vector3(-0.04, 1.16, 0.75), "b": Vector3(0.0, 0.05, 1.0), "e": Vector3(0.7, -0.7, 0)}],
		"low": [
			{"hip": Vector3(0, -0.22, -0.06), "hr": Vector3(0, -0.55, 0), "ch": Vector3(0.24, -0.92, 0), "h": Vector3(-0.32, 0.92, -0.08), "b": Vector3(-0.36, -0.30, -0.88), "e": Vector3(-0.8, -0.3, 0.4)},
			{"hip": Vector3(0, -0.34, 0.13), "hr": Vector3(0, 0.25, 0), "ch": Vector3(0.56, 0.36, 0), "h": Vector3(-0.04, 0.74, 0.86), "b": Vector3(-0.06, -0.34, 0.94), "e": Vector3(1, 0, 0)},
			{"hip": Vector3(0, -0.28, 0.12), "hr": Vector3(0, 0.66, 0), "ch": Vector3(0.38, 0.98, 0), "h": Vector3(0.32, 0.94, 0.41), "b": Vector3(0.90, 0.22, 0.05), "e": Vector3(0, 0.2, -1)}]},
}

## Ritmo por categoria. start: quando a lâmina dispara (fração da preparação) | pow: quanto demora a embalar |
## step: avanço do pé | follow: quanto do final o corpo acompanha | sway/pace: balanço em guarda | settle: rapidez das transições
const RHYTHM := {
	"curta": {"start": 0.72, "pow": 1.8, "follow": 0.26, "step": {"over": 0.14, "side": 0.09, "thrust": 0.26, "low": 0.14}, "drag": 0.05, "sway": 0.011, "pace": 2.3, "settle": 1.10},
	"curva": {"start": 0.64, "pow": 1.9, "follow": 0.42, "step": {"over": 0.15, "side": 0.12, "thrust": 0.28, "low": 0.16}, "drag": 0.08, "sway": 0.015, "pace": 1.9, "settle": 1.0},
	"ponta": {"start": 0.64, "pow": 1.8, "follow": 0.20, "step": {"over": 0.18, "side": 0.16, "thrust": 0.46, "low": 0.20}, "drag": 0.03, "sway": 0.009, "pace": 2.8, "settle": 1.15},
	"duas": {"start": 0.60, "pow": 2.2, "follow": 0.38, "step": {"over": 0.22, "side": 0.17, "thrust": 0.30, "low": 0.20}, "drag": 0.16, "sway": 0.013, "pace": 1.4, "settle": 0.85},
}

## Defesas por golpe que está vindo: a lâmina vai de encontro à outra.
const PARRY := {
	"one": {
		"": {"hip": Vector3(0, -0.10, -0.04), "hr": Vector3(0, 0.20, 0), "ch": Vector3(0.02, 0.15, 0), "h": Vector3(-0.15, 1.18, 0.40), "b": Vector3(0.34, 0.90, 0.26), "e": Vector3(0, -0.2, 1), "o": Vector3(0.20, 1.20, 0.20)},
		"over": {"hip": Vector3(0, -0.13, -0.05), "hr": Vector3(0, 0.15, 0), "ch": Vector3(-0.08, 0.05, 0), "h": Vector3(-0.27, 1.48, 0.38), "b": Vector3(0.84, 0.30, 0.44), "e": Vector3(0, 0.8, 0.6), "o": Vector3(0.20, 1.22, 0.16)},
		"side": {"hip": Vector3(0, -0.11, -0.05), "hr": Vector3(0, 0.05, 0), "ch": Vector3(0.02, 0.25, -0.04), "h": Vector3(0.06, 1.08, 0.40), "b": Vector3(-0.02, 0.97, 0.22), "e": Vector3(0.7, 0, 0.7), "o": Vector3(0.26, 1.18, 0.00)},
		"thrust": {"hip": Vector3(0, -0.11, -0.08), "hr": Vector3(0, 0.30, 0), "ch": Vector3(0.0, 0.45, 0), "h": Vector3(0.02, 1.06, 0.40), "b": Vector3(0.30, 0.62, 0.72), "e": Vector3(0.9, -0.2, 0), "o": Vector3(0.26, 1.20, -0.06)}},
	"two": {
		"": {"hip": Vector3(0, -0.12, -0.04), "hr": Vector3(0, 0.10, 0), "ch": Vector3(0.02, 0.05, 0), "h": Vector3(-0.09, 1.16, 0.40), "b": Vector3(0.30, 0.90, 0.30), "e": Vector3(0, -0.3, 1)},
		"over": {"hip": Vector3(0, -0.16, -0.05), "hr": Vector3(0, 0.05, 0), "ch": Vector3(-0.08, -0.05, 0), "h": Vector3(-0.16, 1.47, 0.38), "b": Vector3(0.80, 0.34, 0.48), "e": Vector3(0, 0.8, 0.6)},
		"side": {"hip": Vector3(0, -0.13, -0.05), "hr": Vector3(0, 0.0, 0), "ch": Vector3(0.03, 0.22, -0.03), "h": Vector3(0.07, 1.10, 0.40), "b": Vector3(-0.04, 0.96, 0.26), "e": Vector3(0.7, 0, 0.7)},
		"thrust": {"hip": Vector3(0, -0.13, -0.08), "hr": Vector3(0, 0.15, 0), "ch": Vector3(0.0, 0.25, 0), "h": Vector3(0.05, 1.02, 0.40), "b": Vector3(0.22, 0.62, 0.75), "e": Vector3(0.9, -0.2, 0)}},
}
const PARRY_LOW := {"hip": Vector3(0, -0.24, -0.04), "hr": Vector3(0, 0.15, 0), "ch": Vector3(0.24, 0.10, 0), "h": Vector3(-0.12, 0.98, 0.43), "b": Vector3(0.22, -0.92, 0.30), "e": Vector3(0, 0, 1), "o": Vector3(0.30, 1.04, 0.10)}

## Arma desviada: o braço é levado pela própria lâmina.
const STAGGER := {
	"one": {"hip": Vector3(0, -0.10, -0.14), "hr": Vector3(0, -0.10, 0), "ch": Vector3(-0.26, -0.55, 0.10), "h": Vector3(-0.52, 1.36, 0.10), "b": Vector3(-0.70, 0.62, -0.34), "e": Vector3(0, 0.2, 1), "o": Vector3(0.40, 1.20, 0.26), "two": 0.0},
	"two": {"hip": Vector3(0, -0.12, -0.16), "hr": Vector3(0, -0.25, 0), "ch": Vector3(-0.24, -0.60, 0.10), "h": Vector3(-0.30, 1.42, 0.12), "b": Vector3(-0.62, 0.66, -0.42), "e": Vector3(0, 0.2, 1)}}
## Reação ao golpe, conforme de onde ele veio.
const HURT := {
	"over": {"hip": Vector3(0, -0.20, -0.10), "hr": Vector3(0.05, 0.20, 0), "ch": Vector3(0.56, 0.15, 0.12), "h": Vector3(-0.28, 0.88, 0.30), "b": Vector3(-0.10, -0.55, 0.83), "e": Vector3(0, -1, 0), "o": Vector3(-0.08, 1.20, 0.26), "two": 0.0},
	"side": {"hip": Vector3(-0.05, -0.12, -0.10), "hr": Vector3(0, -0.20, 0), "ch": Vector3(0.18, -0.65, 0.26), "h": Vector3(-0.42, 0.96, 0.14), "b": Vector3(-0.30, -0.45, 0.84), "e": Vector3(0, -1, 0), "o": Vector3(-0.10, 1.12, 0.28), "two": 0.0},
	"thrust": {"hip": Vector3(0, -0.12, -0.22), "hr": Vector3(0.10, 0.25, 0), "ch": Vector3(0.52, 0.30, 0.0), "h": Vector3(-0.26, 0.92, 0.36), "b": Vector3(-0.15, -0.40, 0.90), "e": Vector3(0, -1, 0), "o": Vector3(0.02, 1.02, 0.28), "two": 0.0},
	"low": {"hip": Vector3(0.04, -0.32, -0.08), "hr": Vector3(0.1, 0.30, 0.05), "ch": Vector3(0.58, 0.35, 0.08), "h": Vector3(-0.32, 0.84, 0.30), "b": Vector3(-0.15, -0.55, 0.80), "e": Vector3(0, -1, 0), "o": Vector3(0.12, 0.64, 0.28), "two": 0.0}}
const DODGE := {
	"back": {"hip": Vector3(0, -0.13, -0.18), "hr": Vector3(-0.05, 0.1, 0), "ch": Vector3(0.24, 0.2, 0)},
	"fwd": {"hip": Vector3(0, -0.21, 0.15), "hr": Vector3(0.1, 0.2, 0), "ch": Vector3(0.44, 0.3, 0)},
	"side": {"hip": Vector3(0, -0.21, 0.0), "hr": Vector3(0, 0.0, 0), "ch": Vector3(0.24, 0.0, 0)}}
const VICTORY := {"hip": Vector3(0, -0.01, 0), "hr": Vector3(0, 0.25, 0), "ch": Vector3(0.0, 0.25, 0), "h": Vector3(-0.40, 0.86, 0.16), "b": Vector3(-0.25, -0.76, 0.40), "e": Vector3(0, -0.4, -1), "o": Vector3(0.31, 0.79, 0.08), "two": 0.0}
const REST := {"hip": Vector3(0, -0.01, 0), "hr": Vector3(0, 0.10, 0), "ch": Vector3(0.0, 0.10, 0), "fl": Vector3(0.12, 0, -0.04), "fr": Vector3(-0.12, 0, 0.06), "yl": 0.35, "yr": -0.25, "h": Vector3(-0.36, 0.84, 0.16), "b": Vector3(-0.16, -0.70, 0.62), "e": Vector3(0, -0.6, -0.8), "o": Vector3(0.33, 0.84, 0.06), "two": 0.0}

## Quedas, uma por golpe. t: quadro em que a pose chega | fall: chega acelerando, como peso solto
## fl/fr: tornozelos (y = altura sobre o apoio) | kl/kr: para onde o joelho aponta | toe: 1 = peito do pé no chão
## b/e/plant: espada ainda na mão; plant = fincada no chão, sustenta o corpo | head: pescoço (soma ao peito) | drop: quadro em que a mão solta a espada | turn: o corpo cai em diagonal para a câmera
const DEATH := {
	# corte de cima: o golpe afunda o corpo, a pessoa ainda se ergue, leva a mao ao peito, as pernas somem; ajoelha, respira e tomba de cara
	"over": {"drop": 60, "turn": 0.55, "keys": [
		{"t": 6, "hip": Vector3(0, -0.17, -0.1), "hr": Vector3(0.08, 0.2, 0), "ch": Vector3(0.66, 0.3, 0.2), "head": Vector3(0.55, 0.25, 0.12), "fl": Vector3(0.14, 0, -0.1), "fr": Vector3(-0.13, 0, 0.14), "kl": Vector3(0.1, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.3, 0.8, 0.3), "o": Vector3(-0.02, 1.12, 0.20)},
		{"t": 17, "hip": Vector3(0, -0.09, -0.24), "hr": Vector3(0.02, 0.18, 0), "ch": Vector3(0.18, 0.26, 0.14), "head": Vector3(0.1, 0.2, 0.05), "fl": Vector3(0.15, 0.05, -0.3), "fr": Vector3(-0.13, 0, 0.06), "kl": Vector3(0.1, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.35, 0.86, 0.2), "o": Vector3(-0.05, 1.18, 0.10)},
		{"t": 30, "hip": Vector3(0.01, -0.07, -0.26), "hr": Vector3(0, 0.14, 0), "ch": Vector3(-0.1, 0.22, 0.1), "head": Vector3(-0.3, 0.12, 0.04), "fl": Vector3(0.15, 0, -0.42), "fr": Vector3(-0.13, 0, -0.06), "kl": Vector3(0.1, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.38, 0.84, 0.1), "o": Vector3(-0.05, 1.20, 0.06)},
		{"t": 46, "hip": Vector3(0.03, -0.15, -0.24), "hr": Vector3(0.06, 0.1, 0.03), "ch": Vector3(0.26, 0.14, 0.16), "head": Vector3(0.4, 0.05, 0.12), "fl": Vector3(0.15, 0, -0.42), "fr": Vector3(-0.13, 0, -0.1), "kl": Vector3(0.1, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.36, 0.8, 0.14), "o": Vector3(-0.05, 1.08, 0.12)},
		{"t": 66, "fall": 1, "hip": Vector3(0, -0.47, -0.16), "hr": Vector3(0.10, 0.10, 0.03), "ch": Vector3(0.42, 0.16, 0.14), "head": Vector3(0.60, 0.1, 0.15), "fl": Vector3(0.15, 0.0, -0.54), "fr": Vector3(-0.15, 0.0, -0.50), "kl": Vector3(0.12, -0.3, 1), "kr": Vector3(-0.12, -0.3, 1), "toe": 1.0, "h": Vector3(-0.30, 0.50, 0.02), "o": Vector3(-0.02, 0.92, 0.12)},
		{"t": 75, "hip": Vector3(0, -0.48, -0.17), "hr": Vector3(0.13, 0.1, 0.03), "ch": Vector3(0.56, 0.16, 0.16), "head": Vector3(0.75, 0.08, 0.15), "fl": Vector3(0.15, 0, -0.54), "fr": Vector3(-0.15, 0, -0.5), "kl": Vector3(0.12, -0.3, 1), "kr": Vector3(-0.12, -0.3, 1), "toe": 1.0, "h": Vector3(-0.3, 0.44, 0.04), "o": Vector3(-0.01, 0.86, 0.15)},
		{"t": 96, "hip": Vector3(0.01, -0.47, -0.15), "hr": Vector3(0.08, 0.11, 0.04), "ch": Vector3(0.3, 0.17, 0.15), "head": Vector3(-0.05, 0.12, 0.1), "fl": Vector3(0.15, 0, -0.54), "fr": Vector3(-0.15, 0, -0.5), "kl": Vector3(0.12, -0.3, 1), "kr": Vector3(-0.12, -0.3, 1), "toe": 1.0, "h": Vector3(-0.29, 0.42, 0.06), "o": Vector3(0.05, 0.8, 0.16)},
		{"t": 116, "hip": Vector3(0.01, -0.49, -0.14), "hr": Vector3(0.14, 0.12, 0.05), "ch": Vector3(0.56, 0.18, 0.18), "head": Vector3(0.62, 0.1, 0.2), "fl": Vector3(0.15, 0.0, -0.54), "fr": Vector3(-0.15, 0.0, -0.50), "kl": Vector3(0.12, -0.3, 1), "kr": Vector3(-0.12, -0.3, 1), "toe": 1.0, "h": Vector3(-0.29, 0.38, 0.08), "o": Vector3(0.12, 0.62, 0.14)},
		{"t": 138, "fall": 1, "hip": Vector3(0.02, -0.80, 0.16), "hr": Vector3(1.40, 0.14, 0.14), "ch": Vector3(1.50, 0.22, 0.20), "head": Vector3(0.05, 0.75, 0.0), "fl": Vector3(0.13, 0.02, -0.66), "fr": Vector3(-0.15, 0.02, -0.56), "kl": Vector3(0.12, -1, 0.3), "kr": Vector3(-0.45, -1, 0.3), "toe": 1.0, "h": Vector3(-0.60, 0.04, 0.50), "o": Vector3(0.40, 0.05, 1.06)},
		{"t": 156, "hip": Vector3(0.02, -0.82, 0.17), "hr": Vector3(1.46, 0.14, 0.12), "ch": Vector3(1.55, 0.22, 0.17), "head": Vector3(0.05, 0.80, 0.0), "fl": Vector3(0.12, 0.0, -0.68), "fr": Vector3(-0.17, 0.0, -0.58), "kl": Vector3(0.12, -1, 0.3), "kr": Vector3(-0.6, -1, 0.3), "toe": 1.0, "h": Vector3(-0.66, 0.03, 0.46), "o": Vector3(0.42, 0.03, 1.10)}]},
	# corte lateral: o corpo gira com o aco, a mao vai a barriga, dois passos, finca a espada no chao e se apoia nela ate' a mao ceder
	"side": {"drop": 104, "turn": 0.35, "keys": [
		{"t": 7, "hip": Vector3(0.05, -0.13, -0.15), "hr": Vector3(0.04, -0.42, 0), "ch": Vector3(0.34, -0.95, 0.38), "head": Vector3(0.25, -0.35, 0.2), "fl": Vector3(0.18, 0, -0.24), "fr": Vector3(-0.12, 0, 0.1), "kl": Vector3(0.1, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.46, 0.96, 0.06), "b": Vector3(-0.1, -0.55, 0.83), "e": Vector3(0, -1, -0.4), "o": Vector3(0, 1.02, 0.22)},
		{"t": 18, "hip": Vector3(0.07, -0.12, -0.28), "hr": Vector3(0.05, -0.28, 0), "ch": Vector3(0.48, -0.6, 0.3), "head": Vector3(0.35, -0.1, 0.15), "fl": Vector3(0.2, 0.05, -0.44), "fr": Vector3(-0.1, 0, 0.02), "kl": Vector3(0.1, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.42, 0.9, 0.16), "b": Vector3(-0.1, -0.55, 0.83), "e": Vector3(0, -1, -0.4), "o": Vector3(-0.02, 1, 0.2)},
		{"t": 31, "hip": Vector3(0.04, -0.17, -0.34), "hr": Vector3(0.05, -0.16, 0.02), "ch": Vector3(0.4, -0.36, 0.22), "head": Vector3(0.15, 0, 0.1), "fl": Vector3(0.2, 0, -0.5), "fr": Vector3(-0.12, 0.05, -0.28), "kl": Vector3(0.1, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.32, 0.92, 0.3), "b": Vector3(-0.02, -0.8, 0.55), "e": Vector3(0, -0.5, -0.8), "o": Vector3(-0.02, 0.96, 0.18)},
		{"t": 44, "hip": Vector3(0.02, -0.24, -0.34), "hr": Vector3(0.08, -0.12, 0.03), "ch": Vector3(0.52, -0.3, 0.2), "head": Vector3(0.3, 0, 0.1), "fl": Vector3(0.18, 0, -0.24), "fr": Vector3(-0.13, 0, -0.5), "kl": Vector3(0.2, 0.1, 1), "kr": Vector3(-0.1, -0.1, 1), "toe": 0.0, "h": Vector3(-0.22, 0.9, 0.34), "b": Vector3(0.03, -0.99, 0.1), "e": Vector3(0, -0.1, -1), "o": Vector3(-0.03, 0.9, 0.16), "plant": 0.7},
		{"t": 62, "fall": 1, "hip": Vector3(0.02, -0.44, -0.2), "hr": Vector3(0.12, -0.1, 0.04), "ch": Vector3(0.5, -0.24, 0.16), "head": Vector3(0.45, 0, 0.1), "fl": Vector3(0.17, 0, 0.18), "fr": Vector3(-0.14, 0, -0.58), "kl": Vector3(0.3, 0.2, 1), "kr": Vector3(-0.1, -0.3, 1), "toe": 0.6, "h": Vector3(-0.2, 0.84, 0.42), "b": Vector3(0.03, -0.99, 0.1), "e": Vector3(0, -0.1, -1), "o": Vector3(-0.04, 0.76, 0.12), "plant": 1.0},
		{"t": 82, "hip": Vector3(0.01, -0.43, -0.19), "hr": Vector3(0.08, -0.06, 0.03), "ch": Vector3(0.34, -0.12, 0.1), "head": Vector3(-0.3, 0.1, 0), "fl": Vector3(0.17, 0, 0.18), "fr": Vector3(-0.14, 0, -0.58), "kl": Vector3(0.3, 0.2, 1), "kr": Vector3(-0.1, -0.3, 1), "toe": 0.6, "h": Vector3(-0.2, 0.85, 0.42), "b": Vector3(0.03, -0.99, 0.1), "e": Vector3(0, -0.1, -1), "o": Vector3(-0.04, 0.8, 0.12), "plant": 1.0},
		{"t": 103, "hip": Vector3(0.02, -0.46, -0.2), "hr": Vector3(0.15, -0.11, 0.08), "ch": Vector3(0.72, -0.26, 0.22), "head": Vector3(0.65, 0, 0.15), "fl": Vector3(0.18, 0, 0.16), "fr": Vector3(-0.14, 0, -0.58), "kl": Vector3(0.35, 0.2, 1), "kr": Vector3(-0.1, -0.3, 1), "toe": 0.6, "h": Vector3(-0.2, 0.78, 0.44), "b": Vector3(0.03, -0.99, 0.1), "e": Vector3(0, -0.1, -1), "o": Vector3(-0.04, 0.7, 0.13), "plant": 0.9},
		{"t": 116, "hip": Vector3(0.02, -0.47, -0.20), "hr": Vector3(0.16, -0.12, 0.10), "ch": Vector3(0.84, -0.30, 0.26), "head": Vector3(0.50, 0.0, 0.1), "fl": Vector3(0.19, 0, 0.14), "fr": Vector3(-0.14, 0, -0.58), "kl": Vector3(0.4, 0.2, 1), "kr": Vector3(-0.1, -0.3, 1), "toe": 0.6, "h": Vector3(-0.30, 0.08, 0.30), "o": Vector3(-0.04, 0.68, 0.14)},
		{"t": 138, "fall": 1, "hip": Vector3(-0.06, -0.77, -0.04), "hr": Vector3(0.18, 0.85, 1.40), "ch": Vector3(0.26, 0.95, 1.52), "head": Vector3(0.25, 0.0, 0.05), "fl": Vector3(0.24, 0.10, -0.34), "fr": Vector3(0.28, 0.02, -0.50), "kl": Vector3(0.78, 0.1, 0.62), "kr": Vector3(0.78, -0.1, 0.62), "toe": 0.9, "h": Vector3(-0.26, 0.05, 0.70), "o": Vector3(0.10, 0.14, 0.58), "el": Vector3(0.6, -0.1, -0.6)},
		{"t": 158, "hip": Vector3(-0.06, -0.78, -0.04), "hr": Vector3(0.22, 0.88, 1.46), "ch": Vector3(0.38, 0.98, 1.56), "head": Vector3(0.28, 0.0, 0.46), "fl": Vector3(0.28, 0.06, -0.36), "fr": Vector3(0.32, 0.0, -0.54), "kl": Vector3(0.78, 0.0, 0.62), "kr": Vector3(0.78, -0.1, 0.62), "toe": 1.0, "h": Vector3(-0.24, 0.03, 0.74), "o": Vector3(0.10, 0.04, 0.70), "el": Vector3(0.6, -0.1, -0.6)}]},
	# estocada: dobra em cima do ferro e fica presa nele, ergue os olhos, recua sem chao, senta e se deita de costas
	"thrust": {"drop": 58, "turn": -0.45, "keys": [
		{"t": 6, "hip": Vector3(0, -0.11, -0.2), "hr": Vector3(0.14, 0.1, 0), "ch": Vector3(0.86, 0.12, 0), "head": Vector3(0.35, 0, 0), "fl": Vector3(0.13, 0, -0.14), "fr": Vector3(-0.13, 0, 0.16), "kl": Vector3(0.1, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.22, 0.9, 0.36), "o": Vector3(0.03, 0.98, 0.24)},
		{"t": 20, "hip": Vector3(0, -0.13, -0.24), "hr": Vector3(0.08, 0.1, 0), "ch": Vector3(0.52, 0.12, 0.04), "head": Vector3(-0.1, 0, 0), "fl": Vector3(0.13, 0, -0.18), "fr": Vector3(-0.13, 0, 0.14), "kl": Vector3(0.1, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.27, 0.86, 0.26), "o": Vector3(0.03, 1, 0.24)},
		{"t": 36, "hip": Vector3(0, -0.1, -0.28), "hr": Vector3(0.04, 0.08, 0), "ch": Vector3(0.26, 0.1, 0.03), "head": Vector3(-0.35, 0, 0), "fl": Vector3(0.13, 0.05, -0.34), "fr": Vector3(-0.13, 0, 0.06), "kl": Vector3(0.1, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.32, 0.84, 0.1), "o": Vector3(0.03, 1, 0.18)},
		{"t": 54, "hip": Vector3(0.02, -0.19, -0.44), "hr": Vector3(0.02, 0.06, 0), "ch": Vector3(0.4, 0.1, 0.08), "head": Vector3(0.45, 0, 0.05), "fl": Vector3(0.14, 0, -0.56), "fr": Vector3(-0.13, 0.04, -0.18), "kl": Vector3(0.2, 0, 1), "kr": Vector3(-0.2, 0, 1), "toe": 0.0, "h": Vector3(-0.32, 0.78, -0.12), "o": Vector3(0.03, 0.94, -0.12)},
		{"t": 76, "fall": 1, "hip": Vector3(0, -0.80, -0.66), "hr": Vector3(-0.35, 0.05, 0), "ch": Vector3(0.05, 0.08, 0.05), "head": Vector3(0.55, 0, 0), "fl": Vector3(0.18, 0, -0.10), "fr": Vector3(-0.17, 0, 0.04), "kl": Vector3(0.35, 1, 0.5), "kr": Vector3(-0.3, 1, 0.5), "toe": 0.0, "h": Vector3(-0.34, 0.05, -0.96), "o": Vector3(0.05, 0.34, -0.50)},
		{"t": 92, "hip": Vector3(0, -0.81, -0.66), "hr": Vector3(-0.60, 0.05, 0), "ch": Vector3(-0.45, 0.08, 0.08), "head": Vector3(0.60, 0.1, 0), "fl": Vector3(0.18, 0, -0.10), "fr": Vector3(-0.18, 0, 0.08), "kl": Vector3(0.45, 1, 0.5), "kr": Vector3(-0.4, 1, 0.5), "toe": 0.0, "h": Vector3(-0.42, 0.04, -1.04), "o": Vector3(0.04, 0.32, -0.64)},
		{"t": 112, "hip": Vector3(0, -0.81, -0.66), "hr": Vector3(-0.52, 0.05, 0), "ch": Vector3(-0.28, 0.08, 0.06), "head": Vector3(0.3, 0.05, 0), "fl": Vector3(0.18, 0, -0.1), "fr": Vector3(-0.18, 0, 0.08), "kl": Vector3(0.45, 1, 0.5), "kr": Vector3(-0.4, 1, 0.5), "toe": 0.0, "h": Vector3(-0.42, 0.04, -1.04), "o": Vector3(0.04, 0.36, -0.6)},
		{"t": 134, "fall": 1, "hip": Vector3(0, -0.82, -0.64), "hr": Vector3(-1.45, 0.05, 0), "ch": Vector3(-1.52, 0.08, 0.02), "head": Vector3(0.12, 0.5, 0), "fl": Vector3(0.22, 0, 0.02), "fr": Vector3(-0.18, 0, 0.16), "kl": Vector3(0.45, 0.9, 0.2), "kr": Vector3(-0.2, 1, 0.2), "toe": 0.1, "h": Vector3(-0.60, 0.03, -1.22), "o": Vector3(0.02, 0.27, -0.86)},
		{"t": 158, "hip": Vector3(0, -0.82, -0.64), "hr": Vector3(-1.48, 0.05, 0), "ch": Vector3(-1.55, 0.08, 0.02), "head": Vector3(0.05, 0.75, 0), "fl": Vector3(0.20, 0, 0.14), "fr": Vector3(-0.14, 0, 0.20), "kl": Vector3(0.7, 0.7, 0.1), "kr": Vector3(-0.4, 0.9, 0.1), "toe": 0.3, "h": Vector3(-0.64, 0.02, -1.24), "o": Vector3(0.58, 0.03, -0.84)}]},
	# corte nas pernas: a perna falha, tenta ficar de pe' na outra, cai sobre as maos, ergue a cabeca uma ultima vez e desaba
	"low": {"drop": 40, "turn": 0.60, "keys": [
		{"t": 7, "hip": Vector3(-0.06, -0.28, -0.04), "hr": Vector3(0.15, 0.24, -0.2), "ch": Vector3(0.66, 0.22, -0.16), "head": Vector3(-0.05, 0, 0), "fl": Vector3(0.15, 0, 0.12), "fr": Vector3(-0.17, 0, -0.3), "kl": Vector3(0.2, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.42, 0.72, 0.34), "o": Vector3(0.1, 0.76, 0.34)},
		{"t": 24, "hip": Vector3(0.05, -0.16, -0.08), "hr": Vector3(0.08, 0.16, 0.1), "ch": Vector3(0.34, 0.18, 0.16), "head": Vector3(-0.15, 0.05, -0.05), "fl": Vector3(0.15, 0, 0.12), "fr": Vector3(-0.17, 0.06, -0.34), "kl": Vector3(0.2, 0, 1), "kr": Vector3(-0.1, 0, 1), "toe": 0.0, "h": Vector3(-0.46, 0.84, 0.24), "o": Vector3(0.2, 0.98, 0.26)},
		{"t": 50, "fall": 1, "hip": Vector3(-0.03, -0.50, -0.12), "hr": Vector3(0.62, 0.12, -0.06), "ch": Vector3(1.02, 0.12, -0.10), "head": Vector3(-0.35, 0, 0), "fl": Vector3(0.16, 0.0, -0.52), "fr": Vector3(-0.17, 0.0, -0.58), "kl": Vector3(0.12, -0.3, 1), "kr": Vector3(-0.12, -0.3, 1), "toe": 1.0, "h": Vector3(-0.28, 0.03, 0.52), "o": Vector3(0.24, 0.03, 0.56)},
		{"t": 64, "hip": Vector3(-0.03, -0.5, -0.1), "hr": Vector3(0.66, 0.12, -0.05), "ch": Vector3(1.14, 0.14, -0.12), "head": Vector3(0.3, 0, 0), "fl": Vector3(0.16, 0, -0.52), "fr": Vector3(-0.17, 0, -0.58), "kl": Vector3(0.12, -0.3, 1), "kr": Vector3(-0.12, -0.3, 1), "toe": 1.0, "h": Vector3(-0.28, 0.03, 0.52), "o": Vector3(0.24, 0.03, 0.56)},
		{"t": 92, "hip": Vector3(-0.03, -0.49, -0.14), "hr": Vector3(0.58, 0.12, -0.05), "ch": Vector3(0.96, 0.12, -0.1), "head": Vector3(-0.6, 0.05, 0), "fl": Vector3(0.16, 0, -0.52), "fr": Vector3(-0.17, 0, -0.58), "kl": Vector3(0.12, -0.3, 1), "kr": Vector3(-0.12, -0.3, 1), "toe": 1.0, "h": Vector3(-0.28, 0.03, 0.5), "o": Vector3(0.24, 0.03, 0.54)},
		{"t": 112, "hip": Vector3(-0.02, -0.50, -0.08), "hr": Vector3(0.66, 0.12, -0.04), "ch": Vector3(1.10, 0.16, -0.12), "head": Vector3(0.35, 0, 0), "fl": Vector3(0.16, 0.0, -0.50), "fr": Vector3(-0.17, 0.0, -0.56), "kl": Vector3(0.12, -0.3, 1), "kr": Vector3(-0.12, -0.3, 1), "toe": 1.0, "h": Vector3(-0.28, 0.03, 0.54), "o": Vector3(0.24, 0.03, 0.56)},
		{"t": 134, "fall": 1, "hip": Vector3(0, -0.80, 0.14), "hr": Vector3(1.42, 0.05, -0.12), "ch": Vector3(1.52, 0.05, -0.16), "head": Vector3(0.05, -0.7, 0), "fl": Vector3(0.13, 0.0, -0.66), "fr": Vector3(-0.17, 0.02, -0.54), "kl": Vector3(0.12, -1, 0.3), "kr": Vector3(-0.45, -1, 0.3), "toe": 1.0, "h": Vector3(-0.42, 0.03, 1.08), "o": Vector3(0.66, 0.03, 0.50)},
		{"t": 152, "hip": Vector3(0, -0.82, 0.15), "hr": Vector3(1.47, 0.05, -0.10), "ch": Vector3(1.56, 0.05, -0.13), "head": Vector3(0.05, -0.75, 0), "fl": Vector3(0.12, 0.0, -0.68), "fr": Vector3(-0.19, 0.0, -0.56), "kl": Vector3(0.12, -1, 0.3), "kr": Vector3(-0.6, -1, 0.3), "toe": 1.0, "h": Vector3(-0.42, 0.02, 1.14), "o": Vector3(0.70, 0.02, 0.44)}]},
}


## Pose da queda no quadro t. A primeira parte sai da pose em que a pessoa estava.
static func death(kind: String, t: float) -> Dictionary:
	var ks: Array = DEATH[kind].keys
	if t >= ks[-1].t:
		return ks[-1]
	var i := 0
	while t >= ks[i].t:
		i += 1
	var b: Dictionary = ks[i]
	if i == 0:
		return b
	var a: Dictionary = ks[i - 1]
	var q: float = (t - a.t) / (b.t - a.t)
	q = pow(q, 2.1) if b.has("fall") else q * q * (3.0 - 2.0 * q)
	var o := {}
	for k in b:
		if a.has(k):
			o[k] = lerp(a[k], b[k], q)
	return o


const SHOULDER := Vector3(-0.10, 1.36, 0.02)


## Guarda da arma + jeito do estilo.
static func stance(cls: String, style: String) -> Dictionary:
	var o: Dictionary = GUARD[cls].duplicate()
	match style:
		"vento": # solto e baixo de guarda
			o.hip += Vector3(0, 0.025, 0)
			o.h += Vector3(-0.02, -0.09, -0.02)
			o.b = Basis(Vector3.RIGHT, 0.42) * o.b
			o.e = Basis(Vector3.RIGHT, 0.42) * o.e
		"pedra": # base larga e guarda alta
			if cls == "duas":
				o.merge(HIGH_GUARD, true)
			else:
				o.hip += Vector3(0, -0.045, 0)
				o.fl *= Vector3(1.2, 1, 1.15)
				o.fr *= Vector3(1.2, 1, 1.15)
				o.h += Vector3(-0.03, 0.14, -0.05)
				o.b = Basis(Vector3.RIGHT, -0.38) * o.b
				o.e = Basis(Vector3.RIGHT, -0.38) * o.e
		"agulha": # perfil fino, ponta à frente
			var k := 0.3 if cls == "ponta" else 1.0
			o.hr += Vector3(0, 0.30 * k, 0)
			o.ch += Vector3(-0.03, 0.34 * k, 0)
			o.h += Vector3(0.02, 0.03, 0.06 * k)
			o.b = (o.b as Vector3).slerp(Vector3(0.03, 0.10, 0.99).normalized(), 0.65 * k)
			if o.two < 0.5:
				o.o = (o.o as Vector3).lerp(Vector3(0.22, 1.36, -0.40), 0.7 * k)
	o.b = (o.b as Vector3).normalized()
	return o


## Mistura com arco: a mão gira em torno do ombro e a lâmina gira inteira, sem encolher no caminho.
static func mix(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	return mix_parts(a, b, t, t, t, t)


## Tempos separados para quadril, peito, mão e lâmina.
static func mix_parts(a: Dictionary, b: Dictionary, th: float, tc: float, tm: float, tl: float) -> Dictionary:
	var o := a.duplicate()
	for k in b:
		if not a.has(k):
			o[k] = b[k]
			continue
		match k:
			"hip", "hr":
				o[k] = lerp(a[k], b[k], th)
			"ch":
				o[k] = lerp(a[k], b[k], tc)
			"h":
				o[k] = _arc(a[k], b[k], tm)
			"b", "e":
				pass
			_:
				o[k] = lerp(a[k], b[k], tm)
	if b.has("b"):
		var q := blade_q(a).slerp(blade_q(b), clampf(tl, -0.2, 1.0))
		o.b = q * Vector3.UP
		o.e = q * Vector3.RIGHT
	return o


static func _arc(a: Vector3, b: Vector3, t: float) -> Vector3:
	var u := a - SHOULDER
	var v := b - SHOULDER
	var n := u.normalized()
	var m := v.normalized()
	if n.dot(m) < -0.9 or t < 0.0:
		return a.lerp(b, t)
	return SHOULDER + n.slerp(m, t) * lerpf(u.length(), v.length(), t)


## Orientação da lâmina: Y = comprimento, X = fio.
static func blade_q(p: Dictionary) -> Quaternion:
	var y: Vector3 = p.b.normalized()
	var x: Vector3 = p.e - y * p.e.dot(y)
	x = x.normalized() if x.length() > 0.02 else y.cross(Vector3(0.2, 0.1, 1)).normalized()
	return Basis(x, y, x.cross(y)).get_rotation_quaternion()


## Direção intermediária, sempre com tamanho 1.
static func dir_mix(a: Vector3, b: Vector3, t: float) -> Vector3:
	var m := a.normalized().lerp(b.normalized(), t)
	return m.normalized() if m.length() > 0.01 else b.normalized()


static func over(base: Dictionary, p: Dictionary) -> Dictionary:
	var o := base.duplicate()
	o.merge(p, true)
	return o

extends RefCounted
## A hora e o tempo do lugar: um so' estado de luz para sol, ceu, ar, chao, capim e lutadores. Tudo passa de um momento ao outro aos poucos.
## el/az = rumo da luz; disc = altura do disco no ceu; sun/hor/zen/... = luz linear; cover = ceu encoberto; soft = tamanho aparente do sol.
const Quality = preload("res://real/quality.gd")

const HOURS := [
	{"name": "Tarde", "el": 19.0, "az": -30.0, "disc": 9.5, "sun": Vector3(4.6, 3.381, 2.231), "sky": Vector3(0.46, 0.543, 0.681), "glow": Vector3(0.85, 0.68, 0.51),
		"earth": Vector3(0.24, 0.172, 0.116), "field": Vector3(0.416, 0.328, 0.20), "air": Vector3(0.347, 0.372, 0.409), "airsun": Vector3(1.15, 0.955, 0.759),
		"hor": Vector3(0.95, 0.98, 1.02), "zen": Vector3(0.24, 0.46, 0.80), "cover": 0.0, "cloud": 0.75, "mist": 1.0, "rays": 1.0, "flare": 1.0, "soft": 1.1, "exp": 1.0},
	{"name": "Entardecer", "el": 13.0, "az": -28.0, "disc": 7.8, "sun": Vector3(4.3, 2.18, 0.98), "sky": Vector3(0.36, 0.38, 0.52), "glow": Vector3(1.00, 0.56, 0.32),
		"earth": Vector3(0.21, 0.125, 0.075), "field": Vector3(0.40, 0.24, 0.125), "air": Vector3(0.315, 0.285, 0.315), "airsun": Vector3(1.30, 0.77, 0.43),
		"hor": Vector3(1.02, 0.76, 0.58), "zen": Vector3(0.20, 0.29, 0.52), "cover": 0.0, "cloud": 0.9, "mist": 1.25, "rays": 1.1, "flare": 0.9, "soft": 1.3, "exp": 1.08},
	{"name": "Nublado", "el": 42.0, "az": -40.0, "disc": 26.0, "sun": Vector3(0.62, 0.60, 0.58), "sky": Vector3(0.80, 0.86, 0.94), "glow": Vector3(0.42, 0.43, 0.44),
		"earth": Vector3(0.15, 0.13, 0.11), "field": Vector3(0.23, 0.21, 0.165), "air": Vector3(0.43, 0.46, 0.49), "airsun": Vector3(0.52, 0.54, 0.56),
		"hor": Vector3(0.86, 0.90, 0.95), "zen": Vector3(0.52, 0.58, 0.66), "cover": 1.0, "cloud": 0.0, "mist": 1.7, "rays": 0.05, "flare": 0.0, "soft": 6.0, "exp": 1.10},
	{"name": "Manhã", "el": 25.0, "az": -46.0, "disc": 14.0, "sun": Vector3(4.0, 3.36, 2.64), "sky": Vector3(0.47, 0.60, 0.80), "glow": Vector3(0.70, 0.66, 0.60),
		"earth": Vector3(0.20, 0.155, 0.115), "field": Vector3(0.34, 0.30, 0.20), "air": Vector3(0.41, 0.455, 0.505), "airsun": Vector3(1.02, 0.96, 0.86),
		"hor": Vector3(0.90, 0.99, 1.08), "zen": Vector3(0.24, 0.45, 0.80), "cover": 0.0, "cloud": 0.6, "mist": 1.8, "rays": 0.9, "flare": 0.5, "soft": 1.6, "exp": 1.0},
	{"name": "Meio-dia", "el": 54.0, "az": -52.0, "disc": 46.0, "sun": Vector3(6.2, 5.50, 4.55), "sky": Vector3(0.42, 0.52, 0.68), "glow": Vector3(0.50, 0.50, 0.48),
		"earth": Vector3(0.34, 0.265, 0.19), "field": Vector3(0.46, 0.40, 0.26), "air": Vector3(0.375, 0.415, 0.455), "airsun": Vector3(0.66, 0.70, 0.74),
		"hor": Vector3(0.88, 1.02, 1.18), "zen": Vector3(0.14, 0.32, 0.72), "cover": 0.0, "cloud": 0.8, "mist": 0.7, "rays": 0.30, "flare": 0.0, "soft": 0.7, "exp": 0.84},
]
## Luz do menu, fora do sorteio das lutas: fim de tarde cinza-azulado, nevoa baixa.
const BRUMA := {"name": "Bruma", "el": 34.0, "az": 32.0, "disc": 30.0, "sun": Vector3(0.46, 0.50, 0.56), "sky": Vector3(0.40, 0.47, 0.56), "glow": Vector3(0.26, 0.29, 0.33),
	"earth": Vector3(0.075, 0.080, 0.082), "field": Vector3(0.115, 0.130, 0.128), "air": Vector3(0.255, 0.305, 0.365), "airsun": Vector3(0.34, 0.38, 0.43),
	"hor": Vector3(0.50, 0.57, 0.66), "zen": Vector3(0.235, 0.285, 0.350), "cover": 1.0, "cloud": 0.25, "mist": 2.6, "rays": 0.0, "flare": 0.0, "soft": 6.0, "exp": 0.98}
static var scene := {} ## preenchido = luz fixa de uma cena
const STEP := 150.0 ## segundos de um momento ao seguinte
static var t := 0.0
static var hold := -1 ## -1 = o tempo passa; 0..4 = parado naquele momento
static var _ok := false
static var _from := {}
static var _glide := 1.0


static func names() -> Array:
	return ["Passando"] + HOURS.map(func(h: Dictionary) -> String: return h.name)


## As variaveis nascem aqui, e nao no projeto: o APK instalado nao as conhece.
static func born() -> void:
	if _ok:
		return
	_ok = true
	var have := RenderingServer.global_shader_parameter_get_list()
	for k in ["sun_dir", "disc", "sun", "sky", "glow", "earth", "field", "air", "airsun", "hor", "zen", "env"]:
		if not have.has(StringName("real_" + k)):
			RenderingServer.global_shader_parameter_add("real_" + k, RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4())
	put(state())


static func aim(el: float, az: float) -> Vector3:
	var a := deg_to_rad(az)
	var e := deg_to_rad(el)
	return Vector3(sin(a) * cos(e), sin(e), -cos(a) * cos(e))


static func step(d: float) -> void:
	_glide = minf(1.0, _glide + d / 2.5)
	if hold < 0:
		skip(d / STEP)


## Cada luta comeca numa hora qualquer: ninguem escolhe.
static func draw() -> void:
	scene = {}
	_glide = 1.0
	if hold < 0:
		t = randf() * HOURS.size()


static func skip(k: float) -> void:
	if hold < 0:
		t = fposmod(t + k, HOURS.size())


## Escolha do jogador: a luz desliza ate' la', sem corte.
static func go(h: int) -> void:
	_from = state()
	_glide = 0.0
	if h < 0 and hold >= 0:
		t = float(hold)
	hold = h


## Mistura dos dois momentos vizinhos.
static func state() -> Dictionary:
	if not scene.is_empty():
		return scene.duplicate()
	var u := float(hold) if hold >= 0 else t
	var a: Dictionary = HOURS[int(u) % HOURS.size()]
	var b: Dictionary = HOURS[(int(u) + 1) % HOURS.size()]
	var k := smoothstep(0.15, 0.95, fmod(u, 1.0))
	var o := {"name": a.name if k < 0.5 else b.name}
	var q := smoothstep(0.0, 1.0, _glide)
	for n: String in a:
		if n != "name":
			o[n] = lerp(a[n], b[n], k)
			if q < 1.0:
				o[n] = lerp(_from[n], o[n], q)
	return o


## veil = nuvem que passa na frente do sol agora, 0..1
static func put(s: Dictionary, veil := 0.0) -> void:
	var g := func(k: String, v: Vector3, w := 0.0) -> void:
		RenderingServer.global_shader_parameter_set("real_" + k, Vector4(v.x, v.y, v.z, w))
	var dim := 1.0 - 0.42 * veil * (1.0 - float(s.cover))
	g.call("sun_dir", aim(s.el, s.az), smoothstep(16.0, 50.0, s.el)) # w = sol alto: sombra de pedrinha e capim encurta
	g.call("disc", aim(s.disc, s.az), s.rays * dim)
	g.call("sun", s.sun * dim, dim)
	g.call("env", Vector3(s.cover, s.cloud, s.mist), s.get("wet", 0.0))
	for k in ["sky", "glow", "earth", "field", "air", "airsun", "hor", "zen"]:
		g.call(k, s[k])

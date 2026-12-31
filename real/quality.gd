extends RefCounted
## Niveis de imagem. Cada degrau liga coisas que se veem, nao so' nitidez.
## px: altura maxima desenhada | msaa: bordas suavizadas | penumbra: sombra que amacia com a distancia | lod: pixels de erro aceitos na malha
## hair: idem, para cabelo e barba | air: raios de sol | hid: coluna de oculta.bin (a conta foi feita com a mesma quantidade de capim)
## O 3D mora na imagem de janela.gd: por isso as bordas ficam suavizadas em qualquer nitidez.

const LEVELS := [
	{"name": "Baixo", "px": 640, "msaa": 1, "shadow": 1024, "soft": 1, "penumbra": false, "lod": 5.0, "hair": 0.5, "grass": 0.45, "hid": 0, "blades": 5, "lite": true, "air": false, "marks": 512, "leaves": 30},
	{"name": "Médio", "px": 900, "msaa": 1, "shadow": 2048, "soft": 2, "penumbra": false, "lod": 2.4, "hair": 1.0, "grass": 0.88, "hid": 2, "blades": 7, "lite": false, "air": true, "marks": 1024, "leaves": 75},
	{"name": "Alto", "px": 1440, "msaa": 1, "shadow": 2048, "soft": 3, "penumbra": true, "lod": 1.9, "hair": 1.5, "grass": 1.0, "hid": 3, "blades": 8, "lite": false, "air": true, "marks": 1024, "leaves": 120},
]
static var level := 2
static var res := 1.0 ## quanto da nitidez do nivel o aparelho aguenta (game regula sozinho)
static var _wind := false


## O APK instalado nao conhece esta variavel: ela nasce aqui para a atualizacao direta funcionar.
static func wind() -> void:
	if not _wind:
		_wind = true
		if not RenderingServer.global_shader_parameter_get_list().has(&"real_wind"):
			RenderingServer.global_shader_parameter_add(&"real_wind", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
		load("res://real/clima.gd").born()


static func now() -> Dictionary:
	return LEVELS[level]


static var scale := 1.0 ## quanto da tela o 3D desenha agora


## Chame antes de montar o lugar: materiais e malhas nascem ja' no nivel certo. win = janela.gd; sem ela (cenas de trabalho) vale a janela do sistema.
static func apply(tree: SceneTree, lv: int, win: Control = null) -> void:
	level = clampi(lv, 0, LEVELS.size() - 1)
	var q: Dictionary = LEVELS[level]
	var s := Vector2(tree.root.size)
	scale = clampf(float(q.px) / maxf(1.0, minf(s.x, s.y)), 0.4, 1.0) * res
	if scale > 0.97:
		scale = 1.0
	var v: Viewport = tree.root
	if win:
		v = win.box
		tree.root.msaa_3d = Viewport.MSAA_DISABLED
		tree.root.disable_3d = true
		win.fit(Vector2i((s * scale / 2.0).round()) * 2)
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	v.scaling_3d_scale = 1.0
	v.msaa_3d = q.msaa as Viewport.MSAA
	v.mesh_lod_threshold = q.lod
	RenderingServer.directional_shadow_atlas_set_size(q.shadow, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(q.soft)

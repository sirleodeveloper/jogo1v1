extends RefCounted
## Niveis de imagem. Cada degrau liga coisas que se veem, nao so' nitidez.
## px: altura maxima desenhada | penumbra: sombra que amacia com a distancia | lod: pixels de erro aceitos na malha | air: raios de sol
## REGRA: msaa so' vale com escala 1.0 (ver game/pace.gd): com escala menor o Godot 4.7.2 refaz um buffer por quadro no Android.

const LEVELS := [
	{"name": "Leve", "px": 640, "msaa": 0, "shadow": 1024, "soft": 1, "penumbra": false, "lod": 5.0, "grass": 0.45, "blades": 5, "lite": true, "air": false, "marks": 512, "leaves": 30},
	{"name": "Média", "px": 800, "msaa": 0, "shadow": 1536, "soft": 2, "penumbra": false, "lod": 3.0, "grass": 0.70, "blades": 6, "lite": false, "air": true, "marks": 1024, "leaves": 60},
	{"name": "Alta", "px": 960, "msaa": 0, "shadow": 2048, "soft": 2, "penumbra": false, "lod": 2.6, "grass": 0.88, "blades": 7, "lite": false, "air": true, "marks": 1024, "leaves": 90},
	{"name": "Máxima", "px": 1080, "msaa": 1, "shadow": 2048, "soft": 3, "penumbra": true, "lod": 2.2, "grass": 1.0, "blades": 8, "lite": false, "air": true, "marks": 1024, "leaves": 120},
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


## Chame antes de montar o lugar: materiais e malhas nascem ja' no nivel certo.
static func apply(tree: SceneTree, lv: int) -> void:
	level = clampi(lv, 0, LEVELS.size() - 1)
	var q: Dictionary = LEVELS[level]
	var v := tree.root
	var s := DisplayServer.window_get_size()
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	var k := clampf(float(q.px) / maxf(1.0, mini(s.x, s.y)), 0.4, 1.0) * res
	# desliga antes de mexer na escala, para as duas nunca valerem juntas
	v.msaa_3d = Viewport.MSAA_DISABLED
	v.scaling_3d_scale = 1.0 if k > 0.97 else k
	if k > 0.97:
		v.msaa_3d = q.msaa as Viewport.MSAA
	v.mesh_lod_threshold = q.lod
	RenderingServer.directional_shadow_atlas_set_size(q.shadow, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(q.soft)

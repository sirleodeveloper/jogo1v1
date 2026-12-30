extends RefCounted
## Niveis de imagem. Cada degrau liga coisas que se veem, nao so' nitidez.
## px: altura maxima desenhada | lod: pixels de erro aceitos na malha | trees: sombra das copas | air: raios de sol

const LEVELS := [
	{"name": "Leve", "px": 600, "msaa": 0, "shadow": 1024, "soft": 0, "lod": 7.0, "grass": 0.42, "lite": true, "trees": false, "blades": false, "air": false, "glow": false, "marks": 512, "leaves": 30},
	{"name": "Média", "px": 760, "msaa": 0, "shadow": 1536, "soft": 1, "lod": 4.0, "grass": 0.65, "lite": false, "trees": true, "blades": false, "air": true, "glow": false, "marks": 1024, "leaves": 60},
	{"name": "Alta", "px": 900, "msaa": 1, "shadow": 2048, "soft": 2, "lod": 3.0, "grass": 0.85, "lite": false, "trees": true, "blades": true, "air": true, "glow": false, "marks": 1024, "leaves": 90},
	{"name": "Máxima", "px": 1080, "msaa": 1, "shadow": 3072, "soft": 2, "lod": 1.5, "grass": 1.0, "lite": false, "trees": true, "blades": true, "air": true, "glow": true, "marks": 1024, "leaves": 120},
]
static var level := 2
static var _wind := false


## O APK instalado nao conhece esta variavel: ela nasce aqui para a atualizacao direta funcionar.
static func wind() -> void:
	if not _wind:
		_wind = true
		if not RenderingServer.global_shader_parameter_get_list().has(&"real_wind"):
			RenderingServer.global_shader_parameter_add(&"real_wind", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)


static func now() -> Dictionary:
	return LEVELS[level]


## Chame antes de montar o lugar: materiais e malhas nascem ja' no nivel certo.
static func apply(tree: SceneTree, lv: int) -> void:
	level = clampi(lv, 0, LEVELS.size() - 1)
	var q: Dictionary = LEVELS[level]
	var v := tree.root
	var s := DisplayServer.window_get_size()
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	v.scaling_3d_scale = clampf(float(q.px) / maxf(1.0, mini(s.x, s.y)), 0.4, 1.0)
	v.msaa_3d = q.msaa as Viewport.MSAA
	v.mesh_lod_threshold = q.lod
	RenderingServer.directional_shadow_atlas_set_size(q.shadow, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(q.soft)

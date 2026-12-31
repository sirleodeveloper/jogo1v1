extends TextureRect
## A janela por onde se ve o 3D. A cena mora numa imagem propria, do tamanho que o aparelho aguenta, sempre com as bordas suavizadas (MSAA);
## o shader janela.gdshader a leva para a tela. A interface fica fora, na nitidez total.
## REGRA (godot#126228): a escala 3D do motor fica em 1.0. Quem muda e' o tamanho desta imagem, e so' com a tela escura.

var box := SubViewport.new()


func _init() -> void:
	box.own_world_3d = true
	box.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	box.audio_listener_enable_3d = true
	box.gui_disable_input = true
	box.handle_input_locally = false
	box.size = Vector2i(640, 360)
	add_child(box)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var m := ShaderMaterial.new()
	m.shader = load("res://real/shaders/janela.gdshader")
	material = m


func _ready() -> void:
	box.use_debanding = get_tree().root.use_debanding
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture = box.get_texture()


func fit(want: Vector2i) -> void:
	if box.size != want:
		box.size = want

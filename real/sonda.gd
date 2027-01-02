extends RefCounted
## Luz indireta ao vivo (shaders/sonda.glsl). Le' os corpos que o pano ja' mandou para a placa e devolve uma imagem de 32 x 67 pontos,
## lida por ponto da malha nos lutadores e no chao. Sem ela (nivel Baixo, aparelho sem Vulkan) vale a conta fixa de antes.

const ROWS := 67

var tex := Texture2DRD.new()
var live := false
var _r := {}
var _rd: RenderingDevice


func setup(body: RID, copa: Texture2D) -> void:
	var src: RDShaderFile = load("res://real/shaders/sonda.glsl")
	if src and src.get_spirv() and src.get_spirv().compile_error_compute == "":
		_make(src, body, copa.get_rid())


func _make(src: RDShaderFile, body: RID, copa: RID) -> void: # ja' na thread do desenho
	_rd = RenderingServer.get_rendering_device()
	_r.shader = _rd.shader_create_from_spirv(src.get_spirv())
	var pic := RenderingServer.texture_get_rd_texture(copa)
	if not _r.shader.is_valid() or not pic.is_valid():
		return
	_r.pipe = _rd.compute_pipeline_create(_r.shader)
	_r.sun = _rd.storage_buffer_create(64 * 24 * 4)
	var s := RDSamplerState.new()
	s.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	s.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	s.mip_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	s.repeat_u = RenderingDevice.SAMPLER_REPEAT_MODE_REPEAT
	s.repeat_v = RenderingDevice.SAMPLER_REPEAT_MODE_REPEAT
	_r.samp = _rd.sampler_create(s)
	var fm := RDTextureFormat.new()
	fm.width = 32
	fm.height = ROWS
	fm.format = RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT
	fm.usage_bits = RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_CAN_UPDATE_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT
	var none := PackedByteArray()
	none.resize(32 * ROWS * 8)
	_r.out = _rd.texture_create(fm, RDTextureView.new(), [none])
	var us := []
	for i in 4:
		var u := RDUniform.new()
		u.binding = i
		u.uniform_type = [RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER, RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER, RenderingDevice.UNIFORM_TYPE_IMAGE, RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE][i]
		if i == 3:
			u.add_id(_r.samp)
		u.add_id([body, _r.sun, _r.out, pic][i])
		us.append(u)
	_r.set = _rd.uniform_set_create(us, _r.shader, 0)
	tex.texture_rd_rid = _r.out
	live = true


## Na mesma lista de contas do pano, depois dele. mid: meio da luta no chao | sun: rumo do sol
func go(l: int, mid: Vector3, sun: Vector3, men: int) -> void:
	if not live or not _rd.uniform_set_is_valid(_r.set):
		return
	_rd.compute_list_bind_compute_pipeline(l, _r.pipe)
	_rd.compute_list_bind_uniform_set(l, _r.set, 0)
	for m in 2:
		_rd.compute_list_set_push_constant(l, PackedFloat32Array([sun.x, sun.y, sun.z, m, mid.x, mid.z, mid.y, men]).to_byte_array(), 32)
		_rd.compute_list_dispatch(l, 24 if m == 0 else 33, 1, 1)
		_rd.compute_list_add_barrier(l)


func drop(rd: RenderingDevice) -> void:
	live = false
	for n in ["set", "pipe", "shader", "sun", "samp", "out"]:
		if _r.has(n) and (_r[n] as RID).is_valid():
			if n != "set" or rd.uniform_set_is_valid(_r[n]):
				rd.free_rid(_r[n])
	_r.clear()

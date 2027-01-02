extends Node
## Pano dos dois lutadores, simulado na placa de video (Vulkan). Sem ela, fica a mola dos ossos.
## Cada lutador entrega ossos e capsulas do corpo por quadro; a saida sao duas texturas lidas pelo material do pano.

const Foto = preload("res://real/foto.gd")
const W := 40
const H := 20
const BONES := 48
const CAPS := 12
const PER := W * H * 4
const BODY := (BONES * 2 * 16 + CAPS * 6 * 4 + 16 + 16) ## numeros por lutador
const MISC := BODY - 12 ## x chao, y pecas, z recomeca, w ligado
## ar, dureza da dobra, atrito da trama, corte
const LINHO := [1.0, 0.22, 1.5, 1.0]
const LA := [0.60, 0.40, 2.2, 1.15]
const MALHA := [0.14, 0.12, 3.6, 1.25]
const MANTO := [0.85, 0.28, 1.8, 0.95]
const TECIDO := {"kimono": [LA, LINHO], "cota": [MALHA, MALHA], "tunica": [LINHO, LINHO], "manto": [MANTO, LINHO]} ## saia, manga
const STEP := 1.0 / 120.0
const ITER := 6 ## par

## se o app cair duas vezes seguidas nos primeiros segundos com o pano ligado, ele fica desligado naquele aparelho
const MARK := "user://pano_prova_" ## + versao: cada versao nova tenta de novo
static var use := true
static var proof := -1 ## quadros que faltam para o aparelho estar aprovado; -1: ainda nao comecou
var ok := false
var live := false ## as imagens ja' existem na placa de video
var alone := false ## so' o primeiro lutador existe
var rd: RenderingDevice
var off_tex := Texture2DRD.new()
var rot_tex := Texture2DRD.new()
var data := PackedFloat32Array()
var bones := [PackedStringArray(), PackedStringArray()]
var fresh := [true, true]
var dts := [0.0, 0.0]
var wait := 0.0 ## camera lenta: junta tempo ate' valer um passo
var ran := true
var _r := {}
var sonda: RefCounted = null ## luz indireta ao vivo (sonda.gd)
var mid := Vector3.ZERO
var sun := Vector3.UP


## O aparelho consegue? Sem Vulkan (editor sem tela, OpenGL) nao.
static func can() -> bool:
	return use and RenderingServer.get_rendering_device() != null and _falls() < 2


static func mark() -> String:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://version.json"))
	return MARK + str(int(v.build) if v is Dictionary else 0)


static func _falls() -> int:
	if proof >= 0 or OS.has_feature("editor") or not FileAccess.file_exists(mark()):
		return 0
	return FileAccess.get_file_as_string(mark()).to_int()


## Quem sai do app ou troca de tela nao derrubou nada: so' queda de verdade conta.
static func pardon() -> void:
	if proof > 0:
		proof = 0
		DirAccess.remove_absolute(mark())


func _notification(w: int) -> void:
	if w in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST]:
		pardon()


func setup(kinds: Array, corpos := []) -> void:
	if proof < 0 and not OS.has_feature("editor"):
		var n0 := _falls() + 1
		var f0 := FileAccess.open(mark(), FileAccess.WRITE)
		if f0:
			f0.store_string(str(n0))
			f0.close()
		proof = 180
	data.resize(BODY * 2)
	var rest := PackedByteArray()
	for f in 2:
		var at := "res://assets/real/%s.pano.bin" % kinds[f]
		var te: Array = TECIDO.get(String(kinds[f]).get_slice("_", 0), [LINHO, LINHO])
		for i in 8:
			data[f * BODY + MISC + 4 + i] = te[i / 4][i % 4]
		if not Foto.has(at): # roupa justa: nada a simular
			rest.resize((f + 1) * PER * 96)
			bones[f] = PackedStringArray()
			data[f * BODY + MISC + 1] = 0.0
			continue
		var b := Foto.bytes(at)
		var n := b.decode_s32(8)
		var pts := n * W * H
		bones[f] = b.slice(16 + pts * 96).get_string_from_utf8().split(",")
		var pr := b.slice(16, 16 + pts * 96)
		if corpos.size() > f:
			pr = _tailor(pr.to_float32_array(), bones[f], corpos[f]).to_byte_array()
		rest.append_array(pr)
		rest.resize((f + 1) * PER * 96)
		data[f * BODY + MISC + 1] = n
	var src: RDShaderFile = load("res://real/shaders/pano.glsl")
	ok = src != null and src.get_spirv() != null and src.get_spirv().compile_error_compute == ""
	if ok:
		RenderingServer.call_on_render_thread(_make.bind(src, rest))


## A gaiola foi feita no molde: cada ponto vai para o lugar dele neste corpo.
static func _tailor(a: PackedFloat32Array, names: PackedStringArray, c: RefCounted) -> PackedFloat32Array:
	var at := []
	for n in names:
		at.append([c.joint.get(n, c.loose.get(n)), c.lin[n], c.old[n]])
	for i in a.size() / 24:
		var o := i * 24
		var p := Vector3(a[o], a[o + 1], a[o + 2])
		var q := Vector3.ZERO
		var s := 0.0
		for j in 4:
			var w := a[o + 8 + j]
			if w > 0.001:
				var k: Array = at[int(a[o + 4 + j])]
				q += ((k[0] as Vector3) + (k[1] as Basis) * (p - (k[2] as Vector3))) * w
				s += w
		if s > 0.0:
			q /= s
			a[o] = q.x
			a[o + 1] = q.y
			a[o + 2] = q.z
			a[o + 12] *= 1.03 # queda ate' o cos: um pouco de folga para a perna mais comprida
	return a


func _make(src: RDShaderFile, rest: PackedByteArray) -> void:
	rd = RenderingServer.get_rendering_device()
	_r.shader = rd.shader_create_from_spirv(src.get_spirv())
	if not _r.shader.is_valid():
		ok = false
		_r.clear()
		return
	_r.pipe = rd.compute_pipeline_create(_r.shader)
	_r.rest = rd.storage_buffer_create(rest.size(), rest)
	_r.body = rd.storage_buffer_create(BODY * 2 * 4)
	var zero := PackedByteArray()
	zero.resize(PER * 2 * 16)
	for n in ["pa", "pb", "vel", "aims"]:
		_r[n] = rd.storage_buffer_create(zero.size(), zero)
	var fm := RDTextureFormat.new()
	fm.width = 4 * (W + 1)
	fm.height = 2 * H
	fm.format = RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT
	fm.usage_bits = RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_CAN_UPDATE_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT
	var none := PackedByteArray()
	none.resize(fm.width * fm.height * 8)
	_r.off = rd.texture_create(fm, RDTextureView.new(), [none])
	_r.rot = rd.texture_create(fm, RDTextureView.new(), [none])
	var us := []
	for i in 8:
		var u := RDUniform.new()
		u.binding = i
		u.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER if i < 5 or i == 7 else RenderingDevice.UNIFORM_TYPE_IMAGE
		u.add_id(_r[["rest", "body", "pa", "pb", "vel", "off", "rot", "aims"][i]])
		us.append(u)
	_r.set = rd.uniform_set_create(us, _r.shader, 0)
	off_tex.texture_rd_rid = _r.off
	rot_tex.texture_rd_rid = _r.rot
	if sonda:
		sonda.setup(_r.body, load("res://assets/real/tex/copa_luz.png"))
	live = true


func _mat(at: int, m: Transform3D) -> void:
	for c in 3:
		var v: Vector3 = m.basis[c]
		data[at + c * 4] = v.x
		data[at + c * 4 + 1] = v.y
		data[at + c * 4 + 2] = v.z
	data[at + 12] = m.origin.x
	data[at + 13] = m.origin.y
	data[at + 14] = m.origin.z
	data[at + 15] = 1.0


func _vec(at: int, v: Vector3, w: float) -> void:
	data[at] = v.x
	data[at + 1] = v.y
	data[at + 2] = v.z
	data[at + 3] = w


## f: lutador | xf: ossos (mundo x inverso do repouso) | caps: [a repouso, b repouso, a, b, raio, dona]
func feed(f: int, root: Transform3D, xf: Array, caps: Array, wind: Vector3, t: float, ground: float, dt: float, restart: bool) -> void:
	var o := f * BODY
	fresh[f] = fresh[f] or restart
	for i in xf.size():
		var at := o + i * 16
		if fresh[f]:
			_mat(at, xf[i])
		if ran:
			for q in 16: # o quadro passado vira ponto de partida
				data[at + BONES * 16 + q] = data[at + q]
		_mat(at, xf[i])
	var c := o + BONES * 32
	for i in caps.size():
		var k: Array = caps[i]
		if fresh[f]:
			_vec(c + (CAPS * 2 + i) * 4, k[2], 0.0)
			_vec(c + (CAPS * 3 + i) * 4, k[3], 0.0)
		for q in 4 if ran else 0:
			data[c + (CAPS * 4 + i) * 4 + q] = data[c + (CAPS * 2 + i) * 4 + q]
			data[c + (CAPS * 5 + i) * 4 + q] = data[c + (CAPS * 3 + i) * 4 + q]
		_vec(c + i * 4, k[0], k[4])
		_vec(c + (CAPS + i) * 4, k[1], k[5])
		_vec(c + (CAPS * 2 + i) * 4, k[2], 0.0)
		_vec(c + (CAPS * 3 + i) * 4, k[3], 0.0)
	var m := c + CAPS * 24
	_mat(m, Transform3D.IDENTITY) # a malha mora na origem do mundo (rig.gd, animate)
	_vec(m + 16, wind, t)
	data[m + 20] = ground
	data[m + 22] = 1.0 if fresh[f] else 0.0
	data[m + 23] = 1.0
	dts[f] = dt
	if f == 1 or alone:
		ran = false


## Depois dos dois lutadores: uma conta so' para os dois.
func run() -> void:
	if not ok:
		return
	wait = minf(wait + maxf(dts[0], dts[1]), 0.05)
	if wait < 0.004 and not (fresh[0] or fresh[1]):
		return
	var dt := maxf(wait, 0.004)
	wait = 0.0
	ran = true
	if proof > 0:
		proof -= 1
		if proof == 0:
			DirAccess.remove_absolute(mark())
	RenderingServer.call_on_render_thread(_go.bind(data.to_byte_array(), dt, mid, sun))
	fresh = [false, false]


func _go(b: PackedByteArray, dt: float, at: Vector3, to_sun: Vector3) -> void:
	if not _r.has("set"):
		return
	rd.buffer_update(_r.body, 0, b.size(), b)
	var n := clampi(ceili(dt / STEP - 0.05), 1, 4)
	var h := maxf(dt / n, 0.0005)
	var groups := ceili(PER * 2 / 64.0)
	var l := rd.compute_list_begin()
	rd.compute_list_bind_compute_pipeline(l, _r.pipe)
	rd.compute_list_bind_uniform_set(l, _r.set, 0)
	for s in n:
		var f := float(s + 1) / n
		_pass(l, 0, h, f, groups)
		for i in ITER:
			_pass(l, 1 + i % 2 + (4 if i >= ITER - 2 else 0), h, f, groups)
		_pass(l, 4, h, f, groups)
	_pass(l, 3, h, 1.0, groups)
	if sonda:
		sonda.go(l, at, to_sun, 1 if alone else 2)
	rd.compute_list_end()


func _pass(l: int, mode: int, h: float, f: float, groups: int) -> void:
	var c := PackedByteArray()
	c.resize(16)
	c.encode_s32(0, mode)
	c.encode_float(4, h)
	c.encode_float(8, f)
	c.encode_s32(12, PER * 2)
	rd.compute_list_set_push_constant(l, c, 16)
	rd.compute_list_dispatch(l, groups, 1, 1)
	rd.compute_list_add_barrier(l)


func _exit_tree() -> void:
	live = false
	if ok:
		if sonda:
			sonda.live = false
			sonda.tex.texture_rd_rid = RID()
		off_tex.texture_rd_rid = RID()
		rot_tex.texture_rd_rid = RID()
		RenderingServer.call_on_render_thread(_free_all.bind(_r.duplicate(), RenderingServer.get_rendering_device(), sonda))
		ok = false
		_r.clear()


static func _free_all(r: Dictionary, d: RenderingDevice, luz: RefCounted) -> void:
	if luz:
		luz.drop(d)
	for n in ["set", "pipe", "shader", "rest", "body", "pa", "pb", "vel", "aims", "off", "rot"]:
		if r.has(n) and (r[n] as RID).is_valid():
			d.free_rid(r[n])

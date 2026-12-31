extends RefCounted
## Fotos grandes (fundos e pele das pessoas): moram no pacote como WebP e abrem inteiras na memoria, sem a perda e o peso do formato de video.
## Assim cabem em 4096 de largura. So' ficam na memoria enquanto alguem usa.

static var _open := {}


static func tex(at: String) -> Texture2D:
	var w: WeakRef = _open.get(at)
	if w and w.get_ref():
		return w.get_ref()
	var im := Image.new()
	if im.load_webp_from_buffer(FileAccess.get_file_as_bytes(at)) != OK:
		push_error("foto " + at)
		return null
	im.generate_mipmaps()
	var t := ImageTexture.create_from_image(im)
	_open[at] = weakref(t)
	return t


## Arquivo de numeros: na atualizacao ele vem comprimido (nome + .br: 4 bytes de tamanho e o resto em brotli) e abre identico.
static func bytes(at: String) -> PackedByteArray:
	if not FileAccess.file_exists(at + ".br"):
		return FileAccess.get_file_as_bytes(at)
	var b := FileAccess.get_file_as_bytes(at + ".br")
	return b.slice(4).decompress(b.decode_u32(0), FileAccess.COMPRESSION_BROTLI)


static func has(at: String) -> bool:
	return FileAccess.file_exists(at) or FileAccess.file_exists(at + ".br")


## Imagem de video: na atualizacao ela pode vir comprimida (tools/slim.py), com os mesmos pontos.
static func img(at: String) -> Texture2D:
	var z := at.trim_suffix(".png") + ".astc.bin"
	return astc(z) if FileAccess.file_exists(z) else load(at)


## Folhagem na atualizacao: tools/slim.py guarda o formato de video (ASTC) comprimido, e aqui ele abre como estava.
static func astc(at: String) -> Texture2D:
	var w: WeakRef = _open.get(at)
	if w and w.get_ref():
		return w.get_ref()
	var b := FileAccess.get_file_as_bytes(at)
	var im := Image.create_from_data(b.decode_u32(0), b.decode_u32(4), true, b.decode_u32(8) as Image.Format, b.slice(16).decompress(b.decode_u32(12), FileAccess.COMPRESSION_BROTLI))
	var t := ImageTexture.create_from_image(im)
	_open[at] = weakref(t)
	return t

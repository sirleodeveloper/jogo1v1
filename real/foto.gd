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

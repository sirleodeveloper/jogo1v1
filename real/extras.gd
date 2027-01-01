extends RefCounted
## Lugares que vem num segundo pacote: o arquivo principal tem limite de 100 MB, e a qualidade nao paga por isso.
## tools/slim.py separa os arquivos e escreve extras.json ({url, sha256, size, places}); real/atualiza.gd baixa; aqui ele entra no jogo.

const Foto = preload("res://real/foto.gd")
const LIST := "res://extras.json"
static var pct := {} ## quanto ja' baixou de cada pacote, por sha
static var on := {} ## pacotes ja' abertos


static func list() -> Array:
	if FileAccess.file_exists(LIST):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(LIST))
		if v is Array:
			return v
	return []


static func file(x: Dictionary) -> String:
	return "user://extra_%s.pck" % String(x.sha256).left(16)


## Abre o que ja' foi baixado (o conteudo foi conferido ao baixar; aqui basta o tamanho) e joga fora o que nao serve mais.
static func mount() -> void:
	var keep := []
	for x: Dictionary in list():
		keep.append(file(x).get_file())
		keep.append(file(x).get_file().trim_suffix(".pck") + ".tmp")
		open(x)
	if list().is_empty():
		return
	for f in DirAccess.get_files_at("user://"):
		if f.begins_with("extra_") and not f in keep:
			DirAccess.remove_absolute("user://" + f)


static func open(x: Dictionary) -> bool:
	if on.has(x.sha256):
		return true
	var f := FileAccess.open(file(x), FileAccess.READ)
	if f == null:
		return false
	var whole := int(f.get_length()) == int(x.size)
	f.close()
	if not whole:
		DirAccess.remove_absolute(file(x))
		return false
	if ProjectSettings.load_resource_pack(file(x), true):
		on[x.sha256] = true
	return on.has(x.sha256)


static func ready(place: String) -> bool:
	return place == "campo" or Foto.has("res://assets/real/lugar/%s_longe.bin" % place)


## "" se o lugar ja' esta' aqui; senao, o que dizer embaixo dele.
static func wait(place: String) -> String:
	if ready(place):
		return ""
	for x: Dictionary in list():
		if place in x.places:
			return "baixando %d%%" % int(pct[x.sha256]) if pct.has(x.sha256) else "baixa com internet"
	return "indisponível"

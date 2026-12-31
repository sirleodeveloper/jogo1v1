extends RefCounted
## Mato ceifado: um mapa baixo (10 cm) com a altura em que a lamina passou. 255 = inteiro. Cobre x de -6.4 a 6.4 e z de -2.6 a 2.6.

const W := 128
const H := 52
const TOP := 2.0 ## altura que vale 255
var data := PackedByteArray()
var tall := PackedFloat32Array() ## altura do mato em cada casa
var img: Image
var tex: ImageTexture
var dirty := false


func _init() -> void:
	data.resize(W * H)
	data.fill(255)
	tall.resize(W * H)
	img = Image.create_from_data(W, H, false, Image.FORMAT_R8, data)
	tex = ImageTexture.create_from_image(img)


func grown(x: float, z: float, h: float, r: float) -> void:
	for j in range(maxi(1, int((z - r + 2.6) * 10.0)), mini(H - 2, int((z + r + 2.6) * 10.0)) + 1):
		for i in range(maxi(1, int((x - r + 6.4) * 10.0)), mini(W - 2, int((x + r + 6.4) * 10.0)) + 1):
			tall[j * W + i] = maxf(tall[j * W + i], h)


func clear() -> void:
	data.fill(255)
	dirty = true


## Ceifa em volta de p na altura dele. Devolve quanto mato caiu (metros de folha), para soltar os pedacos.
func cut(p: Vector3) -> float:
	var ci := int((p.x + 6.4) * 10.0)
	var cj := int((p.z + 2.6) * 10.0)
	if ci < 2 or cj < 2 or ci > W - 3 or cj > H - 3:
		return 0.0
	var y := maxf(p.y, 0.12)
	var fell := 0.0
	for j in range(cj - 1, cj + 2):
		for i in range(ci - 1, ci + 2):
			var o := j * W + i
			var v := int(y / TOP * 255.0) + (o * 7919) % 5 # cada haste cai num ponto um pouco diferente
			var had := minf(tall[o], data[o] / 255.0 * TOP)
			if had > y + 0.06 and data[o] > v:
				data[o] = v
				fell += had - y
				dirty = true
	return fell


func flush() -> void:
	if dirty:
		dirty = false
		img.set_data(W, H, false, Image.FORMAT_R8, data)
		tex.update(img)

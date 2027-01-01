extends RefCounted
## Mato ceifado e pisado. R = altura do corte, G = quanto foi pisado (volta devagar ate' um resto).
## Um mapa baixo (10 cm) com a altura em que a lamina passou. 255 = inteiro. Cobre x de -6.4 a 6.4 e z de -2.6 a 2.6.

const W := 128
const H := 52
const TOP := 2.0 ## altura que vale 255
var data := PackedByteArray()
var trod := PackedByteArray()
var raw := PackedByteArray()
var _row := 0
var _rest := 0
var tall := PackedFloat32Array() ## altura do mato em cada casa
var img: Image
var tex: ImageTexture
var dirty := false


func _init() -> void:
	data.resize(W * H)
	data.fill(255)
	tall.resize(W * H)
	trod.resize(W * H)
	raw.resize(W * H * 2)
	_pack()
	img = Image.create_from_data(W, H, false, Image.FORMAT_RG8, raw)
	tex = ImageTexture.create_from_image(img)


func grown(x: float, z: float, h: float, r: float) -> void:
	for j in range(maxi(1, int((z - r + 2.6) * 10.0)), mini(H - 2, int((z + r + 2.6) * 10.0)) + 1):
		for i in range(maxi(1, int((x - r + 6.4) * 10.0)), mini(W - 2, int((x + r + 6.4) * 10.0)) + 1):
			tall[j * W + i] = maxf(tall[j * W + i], h)


func clear() -> void:
	data.fill(255)
	trod.fill(0)
	_pack()
	dirty = true


func _pack() -> void:
	for i in W * H:
		raw[i * 2] = data[i]
		raw[i * 2 + 1] = trod[i]


## Perna que passa ou corpo que cai deita o capim em volta: k = quanto, r = raio em metros. Devolve quanto deitou de novo.
func tread(p: Vector3, r: float, k: float) -> float:
	var fresh := 0.0
	for j in range(maxi(1, int((p.z - r + 2.6) * 10.0)), mini(H - 2, int((p.z + r + 2.6) * 10.0)) + 1):
		for i in range(maxi(1, int((p.x - r + 6.4) * 10.0)), mini(W - 2, int((p.x + r + 6.4) * 10.0)) + 1):
			var d := Vector2(i * 0.1 - 6.35 - p.x, j * 0.1 - 2.55 - p.z).length() / r
			if d < 1.0:
				var o := j * W + i
				var v := mini(255, int(255.0 * k * (1.0 - d * d) * (0.80 + 0.20 * float((o * 7919) % 7) / 6.0)))
				if v > trod[o]:
					fresh += float(v - trod[o]) / 255.0
					trod[o] = v
					raw[o * 2 + 1] = v
					dirty = true
	return fresh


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
				raw[o * 2] = v
				fell += had - y
				dirty = true
	return fell


func flush() -> void:
	# duas linhas por quadro: o capim pisado levanta aos poucos (uns 40 s), mas nunca volta de todo
	for n in 2:
		_row = (_row + 1) % H
		for o in range(_row * W, _row * W + W):
			if trod[o] > 70:
				trod[o] -= 1
				raw[o * 2 + 1] = trod[o]
				dirty = true
	_rest -= 1
	if dirty and _rest <= 0:
		_rest = 3
		dirty = false
		img.set_data(W, H, false, Image.FORMAT_RG8, raw)
		tex.update(img)

extends RefCounted
## Memoria do chao: pegadas, arrasto, corpo caido e sangue ficam gravados numa imagem que o chao e o capim leem.
## R = afundado, G = terra revolvida, B = sangue. Cobre x de -6.4 a 6.4 e z de -2 a 2.

const X0 := -6.4
const Z0 := -2.0
const WX := 12.8
const WZ := 4.0
var w := 1024
var h := 320
var k := 80.0 ## pontos por metro
var data := PackedByteArray()
var img: Image
var tex: ImageTexture
var dirty := false
var rest := 0
var queue := []


func _init(width := 1024) -> void:
	w = width
	h = int(width * WZ / WX)
	k = w / WX
	data.resize(w * h * 4)
	img = Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, data)
	tex = ImageTexture.create_from_image(img)


func clear() -> void:
	data.fill(0)
	queue.clear()
	dirty = true


## Um carimbo oval: meio em p, comprimento a e largura b (metros), virado para yaw. ring empurra terra para a borda.
## Entra na fila; flush() grava aos poucos para um corpo caindo nao virar engasgo.
func stamp(p: Vector3, yaw: float, a: float, b: float, press: float, churn: float, blood := 0.0, ring := 0.0, rough := 0.0) -> void:
	var cx := (p.x - X0) * k
	var cz := (p.z - Z0) * k
	var s := absf(sin(yaw))
	var c := absf(cos(yaw))
	var rx := int((a * s + b * c) * k * 1.35) + 1
	var ry := int((a * c + b * s) * k * 1.35) + 1
	var x0 := maxi(1, int(cx) - rx)
	var x1 := mini(w - 2, int(cx) + rx)
	var y0 := maxi(1, int(cz) - ry)
	var y1 := mini(h - 2, int(cz) + ry)
	if x1 >= x0 and y1 >= y0:
		queue.append([cx, cz, sin(yaw), cos(yaw), a, b, press, churn, blood, ring, rough, x0, x1, y0, y1])


func _row(j: Array) -> void:
	var y: int = j[13]
	var dz: float = (y - j[1]) / k
	var s: float = j[2]
	var c: float = j[3]
	var press: float = j[6]
	var churn: float = j[7]
	var blood: float = j[8]
	var rough: float = j[10]
	for x in range(j[11], j[12] + 1):
		var dx: float = (x - j[0]) / k
		var u: float = (dx * s + dz * c) / j[4]
		var v: float = (dx * c - dz * s) / j[5]
		var d := u * u + v * v
		if d > 1.82:
			continue
		d = sqrt(d)
		if rough > 0.0: # borda irregular, em torroes
			d += (sin(x * 0.31 + y * 0.17) + sin(x * 0.13 - y * 0.37) + sin(x * 0.71 + y * 0.53) * 0.6) * rough
		var o := (y * w + x) * 4
		var g := smoothstep(1.0, 0.72, d)
		if press > 0.0:
			var rim: float = j[9] * smoothstep(0.85, 1.05, d) * smoothstep(1.35, 1.1, d)
			data[o] = clampi(int(maxf(data[o] * (1.0 - rim), press * 255.0 * g)), 0, 255)
		if churn > 0.0:
			data[o + 1] = mini(int(data[o + 1] + churn * 255.0 * smoothstep(1.35, 0.5, d)), 230)
		if blood > 0.0:
			data[o + 2] = maxi(data[o + 2], int(blood * 255.0 * g))


func foot(p: Vector3, yaw: float, press: float) -> void:
	# sola de palha: planta larga e calcanhar menor
	var f := Vector3(sin(yaw), 0, cos(yaw))
	stamp(p + f * 0.060, yaw, 0.108, 0.057, press, press * 0.35, 0.0, 0.6)
	stamp(p - f * 0.085, yaw, 0.062, 0.044, press * 0.9, press * 0.25, 0.0, 0.6)


func drag(a: Vector3, b: Vector3, wide: float, press: float, churn := 0.55, rough := 0.10, ring := 0.7) -> void:
	var d := b - a
	d.y = 0.0
	if d.length() < 0.02:
		return
	stamp((a + b) * 0.5, atan2(d.x, d.z), d.length() * 0.5 + wide, wide, press, churn, 0.0, ring, rough)


## Uma vez por quadro: grava ate' uns 1200 pontos e guarda o resto para o proximo.
func flush() -> void:
	var left := 1200
	while left > 0 and not queue.is_empty():
		var j: Array = queue[0]
		_row(j)
		dirty = true
		left -= j[12] - j[11] + 1
		j[13] += 1
		if j[13] > j[14]:
			queue.pop_front()
	rest -= 1
	if dirty and rest <= 0: # no maximo um envio a cada 3 quadros
		rest = 3
		dirty = false
		img.set_data(w, h, false, Image.FORMAT_RGBA8, data)
		tex.update(img)

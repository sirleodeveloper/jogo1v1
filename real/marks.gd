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


func _init(width := 1024) -> void:
	w = width
	h = int(width * WZ / WX)
	k = w / WX
	data.resize(w * h * 3)
	img = Image.create_from_data(w, h, false, Image.FORMAT_RGB8, data)
	tex = ImageTexture.create_from_image(img)


func clear() -> void:
	data.fill(0)
	dirty = true


## Um carimbo oval: meio em p, comprimento a e largura b (metros), virado para yaw. ring empurra terra para a borda.
func stamp(p: Vector3, yaw: float, a: float, b: float, press: float, churn: float, blood := 0.0, ring := 0.0, rough := 0.0) -> void:
	var cx := (p.x - X0) * k
	var cz := (p.z - Z0) * k
	var r := int(maxf(a, b) * k * 1.35) + 1
	var s := sin(yaw)
	var c := cos(yaw)
	var x0 := maxi(1, int(cx) - r)
	var x1 := mini(w - 2, int(cx) + r)
	var y0 := maxi(1, int(cz) - r)
	var y1 := mini(h - 2, int(cz) + r)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var dx := (x - cx) / k
			var dz := (y - cz) / k
			var u := (dx * s + dz * c) / a
			var v := (dx * c - dz * s) / b
			var d := sqrt(u * u + v * v)
			if d > 1.35:
				continue
			if rough > 0.0:
				d += (sin(x * 1.7 + y * 0.9) + sin(x * 0.6 - y * 1.9)) * rough
			var o := (y * w + x) * 3
			var g := smoothstep(1.0, 0.72, d)
			if press > 0.0:
				var rim := ring * smoothstep(0.85, 1.05, d) * smoothstep(1.35, 1.1, d)
				data[o] = clampi(int(maxf(data[o] * (1.0 - rim), press * 255.0 * g)), 0, 255)
			if churn > 0.0:
				data[o + 1] = clampi(int(data[o + 1] + churn * 255.0 * smoothstep(1.35, 0.5, d)), 0, 230)
			if blood > 0.0:
				data[o + 2] = maxi(data[o + 2], int(blood * 255.0 * g))
	dirty = true


func foot(p: Vector3, yaw: float, press: float) -> void:
	# sola de palha: planta larga e calcanhar menor
	var f := Vector3(sin(yaw), 0, cos(yaw))
	stamp(p + f * 0.055, yaw, 0.095, 0.050, press, press * 0.35, 0.0, 0.6)
	stamp(p - f * 0.075, yaw, 0.055, 0.038, press * 0.9, press * 0.25, 0.0, 0.6)


func drag(a: Vector3, b: Vector3, wide: float, press: float) -> void:
	var d := b - a
	d.y = 0.0
	if d.length() < 0.02:
		return
	stamp((a + b) * 0.5, atan2(d.x, d.z), d.length() * 0.5 + wide, wide, press, 0.55, 0.0, 0.7, 0.10)


## Uma vez por quadro, no maximo.
func flush() -> void:
	if dirty:
		dirty = false
		img.set_data(w, h, false, Image.FORMAT_RGB8, data)
		tex.update(img)

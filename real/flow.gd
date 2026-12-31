extends RefCounted
## Empurrao na grama: uma malha de molas (25 cm). Corpo que passa, corpo que cai e espada que corta o ar jogam a grama no rumo do
## movimento; depois ela volta, passa um pouco do ponto e assenta. O capim le isto como imagem (RG = para onde inclina, em x e z).

const X0 := -7.0
const Z0 := -3.5
const CELL := 0.25
const W := 56
const H := 28
const K := 26.0 ## forca da mola: um balanco dura 1,2 s
const C := 3.0 ## amortecimento
var p := PackedVector2Array()
var v := PackedVector2Array()
var on := PackedByteArray()
var img: Image
var tex: ImageTexture
var awake := 0


func _init() -> void:
	p.resize(W * H)
	v.resize(W * H)
	on.resize(W * H)
	img = Image.create_empty(W, H, false, Image.FORMAT_RGH)
	tex = ImageTexture.create_from_image(img)


## Corpo em at andando a vel (m/s): abre a grama para os lados e arrasta no rumo do passo.
func body(at: Vector3, vel: Vector3, r: float, d: float) -> void:
	var go := Vector2(vel.x, vel.z).limit_length(4.0)
	var fast := clampf(go.length() * 0.5, 0.0, 1.0)
	var pull := minf(1.0, d * (5.0 + 9.0 * fast))
	if fast > 0.12: # o ar que o corpo arrasta alcanca bem mais longe que as pernas
		gust(at + vel * 0.08, go * d * 4.2, r * 3.0)
	for y in range(maxi(1, _iz(at.z - r)), mini(H - 2, _iz(at.z + r) + 1) + 1):
		for x in range(maxi(1, _ix(at.x - r)), mini(W - 2, _ix(at.x + r) + 1) + 1):
			var o := Vector2(X0 + (x + 0.5) * CELL - at.x, Z0 + (y + 0.5) * CELL - at.z)
			var l := o.length()
			if l >= r:
				continue
			var f := 1.0 - l / r
			f = f * f * (3.0 - 2.0 * f)
			var i := y * W + x
			var want := o / maxf(l, 0.12) * 0.50 * f + go * 0.30 * f
			p[i] = p[i].lerp(want, pull * f)
			v[i] = v[i].lerp(go * 0.9, pull * f)
			on[i] = 1


## Rajada curta (espada, queda): so' muda a velocidade, a mola faz o resto.
func gust(at: Vector3, dir: Vector2, r: float) -> void:
	for y in range(maxi(1, _iz(at.z - r)), mini(H - 2, _iz(at.z + r) + 1) + 1):
		for x in range(maxi(1, _ix(at.x - r)), mini(W - 2, _ix(at.x + r) + 1) + 1):
			var l := Vector2(X0 + (x + 0.5) * CELL - at.x, Z0 + (y + 0.5) * CELL - at.z).length()
			if l < r:
				var i := y * W + x
				var f := 1.0 - l / r
				v[i] = (v[i] + dir * f * (2.0 - f)).limit_length(5.0)
				on[i] = 1


func step(d: float) -> void:
	awake = 0
	var damp := exp(-C * d)
	for i in W * H:
		if on[i] == 0:
			continue
		var a := (v[i] - p[i] * K * d) * damp
		var b := (p[i] + a * d).limit_length(1.0)
		if a.length_squared() + b.length_squared() < 0.00006:
			a = Vector2.ZERO
			b = Vector2.ZERO
			on[i] = 0
		v[i] = a
		p[i] = b
		awake += 1
	if awake > 0:
		var raw := Image.create_from_data(W, H, false, Image.FORMAT_RGF, p.to_byte_array())
		raw.convert(Image.FORMAT_RGH)
		tex.update(raw)


func _ix(x: float) -> int:
	return int((x - X0) / CELL)


func _iz(z: float) -> int:
	return int((z - Z0) / CELL)

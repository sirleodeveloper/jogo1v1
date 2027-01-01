extends RefCounted
## A lamina dentro do corpo: entra freando, prende no osso e no pano, e quem bateu tem de fazer forca.
## Dois fins: "sai" (puxa uma vez e nao vem, firma o pe' e arranca) e "fica" (puxa, nao sai, as maos largam o cabo e ela cai com o corpo).
## Enquanto presa, a espada pertence ao corpo de quem foi cortado: as maos e o tronco de quem bateu vao atras dela.

const Poses = preload("res://view/poses.gd")
## quadros depois do contato: entra, primeiro puxao, puxao que vale, lamina livre | segura: quadro da queda em que o corpo espera e por quanto
const TEMPO := {
	"thrust": {"entra": 9.0, "puxa": 24.0, "forca": 41.0, "livre": 55.0, "em": 19.0, "espera": 36.0},
	"over": {"entra": 7.0, "puxa": 23.0, "forca": 39.0, "livre": 51.0, "em": 9.0, "espera": 40.0},
	"side": {"entra": 7.0, "puxa": 19.0, "forca": 31.0, "livre": 42.0, "em": 9.0, "espera": 30.0},
	"low": {"entra": 6.0, "puxa": 14.0, "forca": 22.0, "livre": 31.0, "em": 8.0, "espera": 20.0},
}
const LARGA := 52.0 ## quadro em que as maos desistem do cabo
var me: Node3D
var foe: Node3D
var kind := ""
var stays := false
var t := 0.0
var bone := "Chest"
var seat := Transform3D.IDENTITY ## espada no osso, com a lamina ate' o fundo
var from := Transform3D.IDENTITY ## espada no osso no instante do contato
var out := Vector3.ZERO ## por onde ela sai, no osso
var tip := 0.8
var w := Vector3.ZERO ## a ferida, no osso
var gone := -1.0 ## quadro em que a lamina se soltou (ou foi largada)
var news := [] ## avisos para a tela: "puxa", "forca", "livre", "larga"
var droop := 0.0
var hold_q := Quaternion.IDENTITY ## giro da lamina no mundo: as maos a seguram, o corpo so' a entorta um pouco
const VAI := {"thrust": 0.35, "over": 0.45, "side": 0.25, "low": 0.12}


func _init(attacker: Node3D, victim: Node3D, attack: String, stay: bool, cut: Dictionary) -> void:
	me = attacker
	foe = victim
	kind = attack
	stays = stay
	bone = cut.bone
	tip = me.sword.get_meta("tip")
	var inv: Transform3D = (foe.bone_xf(bone) as Transform3D).affine_inverse()
	from = inv * me.sword.global_transform
	from = Transform3D(from.basis.orthonormalized(), from.origin)
	w = inv * (foe.cut_at(cut) as Vector3)
	var n: Vector3 = (inv.basis * (foe.cut_out(cut) as Vector3)).normalized()
	var b := from.basis.y
	if kind == "thrust":
		# atravessa: a ponta sai pelas costas
		b = (b + Vector3(0, -b.y * 0.6, 0)).normalized()
		if b.dot(-n) < 0.80: # entra de frente, nao de raspao
			b = (b.normalized() * 0.5 - n).normalized()
		var deep := clampf((from.origin + from.basis.y * tip - w).dot(b), 0.38, 0.50)
		var x := (from.basis.x - b * from.basis.x.dot(b)).normalized()
		seat = Transform3D(Basis(x, b, x.cross(b)), w + b * (deep - tip))
		out = -b * (deep + 0.05)
	else:
		# corte que morde e para: o fio fica enterrado, a lamina cruza a ferida
		var bite: float = {"over": 0.085, "side": 0.060, "low": 0.050}[kind]
		if kind != "over": # na coxa e no flanco a lamina vem de quem bateu e morde pelo lado de fora
			var fwd: Vector3 = (inv.basis * (me.global_basis.z as Vector3)).normalized()
			b = (fwd + Vector3(0, -0.34 if kind == "low" else 0.10, 0)).normalized()
			n = Vector3(signf(n.x) if absf(n.x) > 0.05 else 1.0, 0.25 if kind == "low" else 0.0, 0.30).normalized()
		b = (b - n * b.dot(n) * 0.85).normalized()
		var x := (-n - b * (-n).dot(b)).normalized() # fio para dentro
		var u := clampf((w - from.origin).dot(from.basis.y), tip - 0.34, tip - 0.13)
		seat = Transform3D(Basis(x, b, x.cross(b)), w + x * bite - b * u - x * EDGE)
		out = -b * (0.30 if kind == "over" else 0.42) - x * (bite + 0.06)
	_keep()


# giro que as maos impoem
func _keep() -> void:
	hold_q = ((foe.bone_xf(bone) as Transform3D).basis.orthonormalized() * seat.basis).get_rotation_quaternion()


const EDGE := 0.014 ## do meio da lamina ao fio


## Quadro da queda: o corpo fica suspenso na lamina enquanto ela nao sai.
func fall(x: float) -> float:
	var k: Dictionary = TEMPO[kind]
	var a: float = k.em
	var n: float = k.espera
	if x <= a:
		return x
	return a + (x - a) * 0.06 if x < a + n else x - n * 0.94


func step(dt: float) -> void:
	var was := t
	t += dt * 60.0
	var k: Dictionary = TEMPO[kind]
	for e: String in ["entra", "puxa", "forca"]:
		if was < k[e] and t >= k[e]:
			news.append("puxa" if stays and e == "forca" else e)
	if stays:
		if was < LARGA and t >= LARGA:
			seat = (foe.bone_xf(bone) as Transform3D).affine_inverse() * world() # dali em diante ela e' do corpo
			seat.basis = seat.basis.orthonormalized()
			gone = LARGA
			news.append("larga")
	elif was < k.livre and t >= k.livre:
		gone = k.livre
		news.append("livre")


func held() -> bool:
	return gone < 0.0


static func _bump(x: float, a: float, b: float) -> float:
	return sin(PI * clampf((x - a) / (b - a), 0.0, 1.0))


## Quanto a lamina ja' saiu, de 0 a 1.
func slide() -> float:
	var k: Dictionary = TEMPO[kind]
	var s := 0.10 * pow(_bump(t, k.puxa, k.puxa + 11.0), 1.4)
	if stays:
		return s + 0.13 * pow(_bump(t, k.forca - 2.0, LARGA + 2.0), 1.3)
	var q := clampf((t - float(k.forca)) / (float(k.livre) - float(k.forca)), 0.0, 1.0)
	return s + 0.16 * smoothstep(0.0, 0.45, q) + 0.84 * pow(clampf((q - 0.30) / 0.70, 0.0, 1.0), 2.2) # cede pouco, e de repente vem


## Forca que os bracos fazem agora, 0 a 1.
func strain() -> float:
	var k: Dictionary = TEMPO[kind]
	return maxf(_bump(t, k.puxa - 3.0, k.puxa + 14.0) * 0.75, smoothstep(float(k.forca) - 4.0, float(k.forca) + 3.0, t) * (1.0 if held() else 0.0))


## Espada no mundo.
func world() -> Transform3D:
	var q := clampf(t / float(TEMPO[kind].entra), 0.0, 1.0)
	q = 1.0 - pow(1.0 - q, 3.0) # entra depressa e a carne freia
	var xf := from.interpolate_with(seat, q)
	if held():
		xf.origin += out * slide()
	elif stays:
		# sem as maos o cabo pesa e a lamina cede um pouco na ferida
		var d := droop
		var y := xf.basis.y
		var g: Vector3 = (foe.bone_xf(bone) as Transform3D).basis.inverse() * Vector3.DOWN
		var ax := (-y).cross(g)
		if ax.length() > 0.05:
			var turn := Basis(ax.normalized(), d * minf(1.0, ax.length()))
			xf = Transform3D(turn * xf.basis, w + turn * (xf.origin - w))
	var o: Transform3D = (foe.bone_xf(bone) as Transform3D) * xf
	if held():
		var at: Vector3 = (foe.bone_xf(bone) as Transform3D) * w
		var bq := o.basis.get_rotation_quaternion()
		var k := smoothstep(0.0, 1.0, q)
		var wq := bq.slerp(hold_q, (1.0 - float(VAI[kind])) * k)
		wq = Quaternion(o.basis.z.normalized(), sin(t * 1.9) * 0.012 * strain()) * wq # treme sem sair
		var turn := Basis(wq * bq.inverse())
		o = Transform3D(turn * o.basis, at + turn * (o.origin - at))
	if stays and not held():
		# no chao, a terra empurra a ponta de volta: a espada sobe em vez de sumir no piso
		var y := o.basis.y
		var low: float = (o.origin + y * tip).y - foe.ground_at(o.origin + y * tip) + 0.05
		if low < 0.0 and y.y < -0.2:
			o.origin += y * (low / -y.y) # low < 0: recua pelo proprio comprimento
		var hilt: float = (o.origin - y * 0.16).y - foe.ground_at(o.origin) - 0.02
		if hilt < 0.0:
			o.origin.y -= hilt
	return o


## Corpo de quem bateu. Maos e lamina vem de world(); aqui so' quadril, tronco e o passo.
func body(st: Dictionary) -> Dictionary:
	var k: Dictionary = TEMPO[kind]
	var bite: Dictionary = BODY[kind]
	var s := strain()
	var q := 0.0 if stays else smoothstep(float(k.forca) + 3.0, float(k.livre), t)
	var o := st.duplicate()
	for c: String in ["hip", "hr", "ch"]:
		o[c] = ((bite[c] as Vector3).lerp(PUXA[c], s)).lerp(SAI[c], q)
	o.two = st.two
	return o


const BODY := {
	"thrust": {"hip": Vector3(0, -0.22, 0.19), "hr": Vector3(0, 0.32, 0), "ch": Vector3(0.32, 0.28, 0)},
	"over": {"hip": Vector3(0, -0.24, 0.14), "hr": Vector3(0, 0.28, 0), "ch": Vector3(0.44, 0.26, 0)},
	"side": {"hip": Vector3(0, -0.19, 0.13), "hr": Vector3(0, 0.36, 0), "ch": Vector3(0.24, 0.40, 0)},
	"low": {"hip": Vector3(0, -0.32, 0.12), "hr": Vector3(0, 0.34, 0), "ch": Vector3(0.52, 0.38, 0)},
}
const PUXA := {"hip": Vector3(0, -0.29, 0.0), "hr": Vector3(-0.06, 0.34, 0), "ch": Vector3(-0.16, 0.34, 0.06)} ## senta no quadril, bracos esticados
const SAI := {"hip": Vector3(0, -0.20, -0.10), "hr": Vector3(0, 0.20, 0), "ch": Vector3(-0.12, 0.10, 0.04)}

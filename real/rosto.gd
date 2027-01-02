extends RefCounted
## O rosto: expressao, olhar e piscada. As formas vem de tools/real/rostos.py (unidades FACS medidas no rosto de cada um).
## Nada aqui decide a luta: le' o estado do lutador e mostra o que ele sente.

const Sim = preload("res://sim/duel_sim.gd")
const F := ["fecha_e", "fecha_d", "aperta", "arregala", "cenho", "aflige", "ergue", "nariz", "abre", "dentes", "cerra", "cai", "sopra", "pescoco"]
## o que cada momento pede do rosto
const CALMO := {"cenho": 0.06}
const GUARDA := {"cenho": 0.42, "aperta": 0.30, "cerra": 0.22}
const ALERTA := {"cenho": 0.66, "aperta": 0.20, "cerra": 0.45, "nariz": 0.10, "arregala": 0.16} ## golpe a caminho
const PREPARA := {"cenho": 0.85, "aperta": 0.45, "cerra": 0.62, "nariz": 0.16}
const GOLPEIA := {"cenho": 0.95, "aperta": 0.50, "nariz": 0.60, "dentes": 0.70, "abre": 0.10, "pescoco": 0.55}
const SEGURA := {"cenho": 0.80, "aperta": 0.55, "cerra": 0.75, "nariz": 0.30, "pescoco": 0.25}
const ESQUIVA := {"arregala": 0.40, "cenho": 0.30, "abre": 0.14, "ergue": 0.15}
const SUSTO := {"arregala": 0.95, "ergue": 0.75, "aflige": 0.35, "abre": 0.42}
const DOR := {"fecha_e": 0.80, "fecha_d": 0.80, "aperta": 0.75, "cenho": 0.90, "aflige": 0.60, "nariz": 0.80, "dentes": 0.95, "abre": 0.0, "pescoco": 0.85}
const MORTE := {"arregala": 0.70, "aflige": 0.85, "ergue": 0.30, "abre": 0.62, "pescoco": 0.35} ## o instante em que o corpo entende
const FIM := {"fecha_e": 0.52, "fecha_d": 0.58, "abre": 0.34, "cai": 0.10} ## sem forca nenhuma
const SOLTA := {"aflige": 0.16, "abre": 0.10, "cenho": 0.10} ## depois da luta

var mi: MeshInstance3D
var skel: Skeleton3D
var eye := [-1, -1]
var eye_at := [Vector3.ZERO, Vector3.ZERO]
var jaw := -1
var jaw_at := Vector3.ZERO
var jaw_a := 0.0
var w := PackedFloat32Array() ## quanto de cada forma ha' agora
var put := PackedFloat32Array() ## o que ja' foi entregue 'a malha
var pain := 0.0
var shock := 0.0
var squint := 0.0
var seed_ := 0.0
var rng := RandomNumberGenerator.new()
var blink_in := 1.0
var blink_t := -1.0
var again := false
var gaze := Vector2.ZERO ## para onde o olho aponta, na cabeca: x = esquerda, y = cima (radianos)
var want_g := Vector2.ZERO
var dart := 0.0
var drift := Vector2.ZERO
var look := 0 ## 0 olhos do rival, 1 maos e lamina, 2 longe
var t := 0.0
var hold := "" ## fotos: prende uma expressao


func _init(mesh: MeshInstance3D, s: Skeleton3D, who: int) -> void:
	mi = mesh
	skel = s
	rng.seed = 7919 * (who + 1) + hash(mesh.name)
	seed_ = rng.randf() * 50.0
	w.resize(F.size())
	put.resize(F.size())
	blink_in = rng.randf_range(0.4, 3.0)


## Ferido: k pela forca do golpe (raspao 0.5, corte 1, fatal 1.5).
func hurt(k: float) -> void:
	pain = maxf(pain, k)
	blink_t = -1.0


func startle(k: float) -> void:
	shock = maxf(shock, k)


func flinch(k: float) -> void:
	squint = maxf(squint, k)


func reset() -> void:
	pain = 0.0
	shock = 0.0
	squint = 0.0
	w.fill(0.0)
	blink_t = -1.0


func _mood(o: Sim.Fighter, calm: bool, incoming: bool, gap: float) -> Dictionary:
	if calm:
		return CALMO
	match o.state:
		Sim.St.ATTACK:
			return PREPARA if o.t < o.wind * 0.72 else (GOLPEIA if o.t < o.wind + o.act + 5 else GUARDA)
		Sim.St.BLOCK:
			return SEGURA if incoming else ALERTA
		Sim.St.DODGE:
			return ESQUIVA
		Sim.St.STAGGER:
			return SUSTO if o.t < 16 else ALERTA
		Sim.St.WIN:
			return GUARDA if o.t < 50 else SOLTA
		Sim.St.DEAD:
			return MORTE if o.t < 46 else FIM
	return ALERTA if incoming or gap < 1.5 else GUARDA


## head: giro da cabeca no mundo | at: lugar dela | eyes, hands: o que ha' para olhar no rival
func step(o: Sim.Fighter, calm: bool, incoming: bool, gap: float, tired: float, breath: float, head: Basis, at: Vector3, eyes: Vector3, hands: Vector3, dt: float) -> void:
	if dt <= 0.0:
		return
	t += dt
	var dead: bool = o.state == Sim.St.DEAD
	var m := _mood(o, calm, incoming, gap)
	var fast := 1.0 - exp(-22.0 * dt)
	var slow := 1.0 - exp(-(2.2 if dead else 5.5) * dt)
	var p := clampf(pain, 0.0, 1.0)
	var s := clampf(shock, 0.0, 1.0) * (1.0 - p)
	var live := 0.0 if dead and o.t > 90 else 1.0
	var worn := 0.0 if dead else tired
	for i in F.size():
		var n: String = F[i]
		var v: float = m.get(n, 0.0)
		v = lerpf(v, float(SUSTO.get(n, 0.0)), s)
		v = lerpf(v, float(DOR.get(n, 0.0)), p)
		match n: # cansaco, ferida e o tremor de quem esta' vivo
			"abre":
				v += worn * (0.20 + 0.10 * sin(breath)) * (1.0 - p) + 0.02 * sin(t * 1.3 + seed_) * live
			"sopra":
				v += worn * maxf(0.0, -sin(breath)) * 0.45 * (1.0 - p)
			"cerra":
				v *= 1.0 - 0.9 * worn
			"aflige":
				v += (0.22 * minf(2.0, o.wounds + o.grazes * 0.35) + worn * 0.25) * live * (0.0 if calm else 1.0)
			"dentes":
				v += 0.16 * minf(1.0, o.wounds) * live * (0.5 + 0.5 * sin(t * 2.1 + seed_))
			"cenho":
				v += (0.06 * sin(t * 0.9 + seed_ * 2.0) + 0.04 * sin(t * 2.7 + seed_)) * live
			"aperta":
				v += squint * 0.7 + 0.04 * sin(t * 1.7 + seed_) * live
			"fecha_e", "fecha_d":
				v += squint * 0.35
		w[i] = lerpf(w[i], clampf(v, 0.0, 1.0), fast if v > w[i] else slow)
	pain = maxf(0.0, pain - dt * (0.95 if pain > 0.35 else 0.30)) # a dor aguda passa; a careta demora
	shock = maxf(0.0, shock - dt * 1.6)
	squint = maxf(0.0, squint - dt * 4.5)
	if hold != "":
		var h: Dictionary = get_script().get_script_constant_map()[hold]
		for i in F.size():
			w[i] = h.get(F[i], 0.0)
	var b := _blink(dt, incoming, calm, dead) if hold == "" else 0.0
	_gaze(head, at, eyes, hands, calm, dead, dt)
	# a palpebra acompanha o olho: olhar para baixo fecha um pouco, para cima abre
	var lid := clampf(-gaze.y * 1.1, -0.15, 0.45)
	for i in F.size():
		var v := w[i]
		if i < 2:
			v = 1.0 - (1.0 - clampf(v + lid, 0.0, 1.0)) * (1.0 - b)
		elif i == 2: # olho fechado nao tem o que apertar: as duas bordas se cruzariam
			v *= 1.0 - 0.75 * maxf(put[0], put[1])
		elif i == 3: # quem fecha os olhos nao arregala
			v *= 1.0 - maxf(b, w[0])
		if absf(v - put[i]) > 0.003 or (v == 0.0) != (put[i] == 0.0):
			put[i] = v
			mi.set_blend_shape_value(i, v)
	for i in 2:
		if eye[i] < 0:
			continue
		var c := put[i]
		skel.set_bone_pose_rotation(eye[i], Quaternion(Vector3.UP, gaze.x) * Quaternion(Vector3.RIGHT, -gaze.y))
		skel.set_bone_pose_position(eye[i], (eye_at[i] as Vector3) - Vector3(0, 0, 0.0032 * c * (1.0 - c))) # no meio do caminho a palpebra corta reto: o olho cede
	if jaw >= 0:
		var q := Quaternion(Vector3.RIGHT, jaw_a * put[8])
		skel.set_bone_pose_rotation(jaw, q)


## Cada um pisca no seu tempo; com golpe a caminho ninguem pisca; depois da pancada, pisca.
func _blink(dt: float, incoming: bool, calm: bool, dead: bool) -> float:
	if dead:
		blink_t = -1.0
		return 0.0
	if blink_t < 0.0:
		blink_in -= dt * (0.15 if incoming else 1.0)
		if blink_in <= 0.0:
			blink_t = 0.0
			again = rng.randf() < 0.14
			blink_in = rng.randf_range(1.8, 5.2) if calm else rng.randf_range(2.6, 7.0)
		return 0.0
	blink_t += dt
	if blink_t > 0.20:
		blink_t = 0.0 if again else -1.0
		again = false
		return 0.0
	return smoothstep(0.0, 0.065, blink_t) * (1.0 - smoothstep(0.085, 0.20, blink_t)) # desce rapido, sobe devagar


## O olho salta de um ponto a outro e descansa: nunca desliza.
func _gaze(head: Basis, at: Vector3, eyes: Vector3, hands: Vector3, calm: bool, dead: bool, dt: float) -> void:
	dart -= dt
	if dart <= 0.0:
		dart = rng.randf_range(0.5, 1.7)
		var r := rng.randf()
		look = (2 if r < 0.45 else 0) if calm else (1 if r < 0.34 else 0)
		drift = Vector2(rng.randf_range(-1, 1), rng.randf_range(-0.6, 0.6)) * (0.20 if look == 2 else 0.022)
	if dead:
		want_g = want_g.lerp(Vector2(0.05, 0.16), 1.0 - exp(-1.5 * dt)) # o olhar se perde
	else:
		var to := head.transposed() * ((hands if look == 1 else eyes) - at)
		if look == 2:
			to = Vector3(0, 0, 1)
		want_g = Vector2(atan2(to.x, maxf(to.z, 0.05)), atan2(to.y, maxf(Vector2(to.x, to.z).length(), 0.05))) + drift
		want_g = Vector2(clampf(want_g.x, -0.52, 0.52), clampf(want_g.y, -0.38, 0.26))
	gaze = gaze.lerp(want_g, 1.0 - exp(-(6.0 if dead else 38.0) * dt))

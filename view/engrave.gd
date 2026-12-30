extends RefCounted
## Gravura da lâmina: desenhos prontos e o que o jogador fez com o dedo.
## O desenho é guardado como traços "x,y x,y;x,y ..." numa folha de 256 por 32.

const Arsenal = preload("res://sim/arsenal.gd")
const W := 512
const H := 64
static var _cache := {}


static func any(sw: Dictionary) -> bool:
	var e: int = sw.get("engrave", 0)
	return e > 0 and (e != Arsenal.OWN or sw.get("drawing", "") != "")


static func texture(sw: Dictionary) -> ImageTexture:
	if not any(sw):
		return null
	var e: int = sw.engrave
	var k := "%d %s" % [e, sw.drawing if e == Arsenal.OWN else ""]
	if not _cache.has(k):
		if _cache.size() > 12:
			_cache.clear()
		_cache[k] = ImageTexture.create_from_image(paint(decode(sw.drawing) if e == Arsenal.OWN else preset(e)))
	return _cache[k]


static func encode(strokes: Array) -> String:
	var out := PackedStringArray()
	for s in strokes:
		var p := PackedStringArray()
		for v: Vector2 in s:
			p.append("%d,%d" % [roundi(v.x), roundi(v.y)])
		out.append(" ".join(p))
	return ";".join(out)


static func decode(t: String) -> Array:
	var out := []
	for s in t.split(";", false):
		var l := []
		for p in s.split(" ", false):
			var xy := p.split(",")
			if xy.size() == 2 and xy[0].is_valid_int() and xy[1].is_valid_int():
				l.append(Vector2(clampi(int(xy[0]), 0, 256), clampi(int(xy[1]), 0, 32)))
		if l:
			out.append(l)
	return out


static func paint(strokes: Array) -> Image:
	var d := PackedByteArray()
	d.resize(W * H)
	var r := 1.9
	for s in strokes:
		for i in s.size():
			var a: Vector2 = s[maxi(i - 1, 0)] * 2.0
			var b: Vector2 = s[i] * 2.0
			var lo := (a.min(b) - Vector2.ONE * 3.5).max(Vector2.ZERO)
			var hi := (a.max(b) + Vector2.ONE * 3.5).min(Vector2(W - 1, H - 1))
			for y in range(int(lo.y), int(hi.y) + 1):
				for x in range(int(lo.x), int(hi.x) + 1):
					var p := Vector2(x, y)
					var v := clampf(r + 0.5 - p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)), 0.0, 1.0)
					var at := y * W + x
					d[at] = maxi(d[at], int(v * 255))
	var im := Image.create_from_data(W, H, false, Image.FORMAT_L8, d)
	im.generate_mipmaps()
	return im


static func preset(e: int) -> Array:
	var o := []
	var curve := func(f: Callable, n: int) -> void:
		var l := []
		for i in n + 1:
			l.append(f.call(i / float(n)))
		o.append(l)
	match e:
		1: # runas do futhark antigo
			var runes := [[[0, 0, 0, 10], [0, 1, 5, 3], [0, 5, 5, 7]], [[0, 0, 0, 10], [0, 0, 5, 3], [5, 3, 5, 10]], [[0, 0, 0, 10], [0, 3, 4, 5], [4, 5, 0, 7]], [[0, 0, 0, 10], [0, 0, 5, 3], [0, 4, 5, 7]],
				[[0, 0, 0, 10], [0, 0, 4, 2.5], [4, 2.5, 0, 5], [0, 5, 5, 10]], [[4, 0, 0, 5], [0, 5, 4, 10]], [[0, 0, 5, 10], [5, 0, 0, 10]], [[0, 10, 0, 0], [0, 0, 2.5, 4], [2.5, 4, 5, 0], [5, 0, 5, 10]], [[2.5, 0, 2.5, 10], [0, 3, 2.5, 0], [2.5, 0, 5, 3]]]
			for i in 17:
				for t in runes[(i * 4 + i / 9) % 9]:
					o.append([Vector2(12 + i * 14 + t[0] * 1.2, 9.5 + t[1] * 1.3), Vector2(12 + i * 14 + t[2] * 1.2, 9.5 + t[3] * 1.3)])
			o.append([Vector2(4, 5), Vector2(252, 5)])
			o.append([Vector2(4, 27), Vector2(252, 27)])
		2: # rama com folhas
			curve.call(func(t: float) -> Vector2: return Vector2(4 + t * 248, 16 + 5.5 * sin(t * TAU * 5.0) * (1.0 - t * 0.4)), 90)
			for i in 20:
				var x := 12.0 + i * 12.0
				var s := 1.0 if i % 2 else -1.0
				var y := 16 + 5.5 * sin((x - 4) / 248 * TAU * 5.0)
				curve.call(func(t: float) -> Vector2: return Vector2(x + t * 9, y + s * (7.5 * t + 3 * sin(PI * t))), 7)
				curve.call(func(t: float) -> Vector2: return Vector2(x + t * 9 + 2 * sin(PI * t), y + s * (7.5 * t - 2 * sin(PI * t))), 7)
		3: # ondas
			for r in 3:
				curve.call(func(t: float) -> Vector2: return Vector2(3 + t * 250, 8 + r * 8 + 2.6 * sin(t * TAU * 11 + r * 1.6)), 150)
			for i in 9:
				curve.call(func(t: float) -> Vector2: return Vector2(16 + i * 27 + cos(t * TAU * 1.3) * 6 * (1 - t * 0.8), 14 + sin(t * TAU * 1.3) * 6 * (1 - t * 0.8)), 16)
		4: # chamas saindo da guarda
			for i in 9:
				var x := 4.0 + i * 24.0
				var s := 1.0 if i % 2 else -1.0
				curve.call(func(t: float) -> Vector2: return Vector2(x + t * 44, 16 + s * (11 * (1 - t) * sin(PI * minf(t * 1.6, 1.0)) + 3 * sin(t * TAU))), 18)
				curve.call(func(t: float) -> Vector2: return Vector2(x + t * 30, 16 + s * 5 * sin(PI * t)), 10)
		5: # escamas
			for i in 24:
				for r in 3:
					curve.call(func(t: float) -> Vector2: return Vector2(6 + i * 10.2 + (r % 2) * 5 + 5 * sin(PI * t), 4 + r * 8 + t * 8), 6)
	return o

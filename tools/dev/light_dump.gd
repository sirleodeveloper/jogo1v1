extends SceneTree
## Entrega ao cálculo de luz os triângulos e as lâmpadas de cada cenário (usado por tools/build_light.py).
func _init():
	var dir: String = OS.get_cmdline_user_args()[0]
	for id in load("res://view/arena.gd").ORDER:
		var a = load("res://view/arena.gd").new(); a.build(id, true)
		var out := PackedFloat32Array()
		for n in a.get_children():
			if n is MeshInstance3D and n.position.z > -30.0 and n.material_override:
				var sh: String = n.material_override.shader.resource_path.get_file() if n.material_override is ShaderMaterial else ""
				if sh != "cloth.gdshader": continue
				var c: Color = n.material_override.get_shader_parameter("color_a").srgb_to_linear()
				for v in n.mesh.get_faces():
					var w: Vector3 = n.transform * v
					out.append_array([w.x, w.y, w.z, c.r, c.g, c.b, 1.0])
			elif n is MultiMeshInstance3D:
				var c: Color = n.material_override.get_shader_parameter("color_a").lerp(n.material_override.get_shader_parameter("color_b"), 0.4).srgb_to_linear()
				var f: PackedVector3Array = n.multimesh.mesh.get_faces()
				for i in n.multimesh.instance_count:
					var t: Transform3D = n.multimesh.get_instance_transform(i)
					if t.origin.y < 0.05 and t.basis.z.y > 0.9: continue
					for v in f:
						var w: Vector3 = t * v
						out.append_array([w.x, w.y, w.z, c.r, c.g, c.b, 0.35])
		var fl := FileAccess.open(dir + "/%s.tri" % id, FileAccess.WRITE); fl.store_buffer(out.to_byte_array())
		var ls := []
		for l in load("res://view/lights.gd").SETS[id]:
			var c := Color(l.c).srgb_to_linear()
			var d := {"sun": l.get("sun", false), "c": [c.r, c.g, c.b], "e": l.e, "live": l.get("live", false)}
			if d.sun: d.to = [l.to.x, l.to.y, l.to.z]
			else: d.at = [l.at.x, l.at.y, l.at.z]; d.r = l.r; d.fall = l.fall
			ls.append(d)
		var g := []
		for h in a.theme.ground: var c := Color(h).srgb_to_linear(); g.append([c.r, c.g, c.b])
		var sk := []; var sv: Array = load("res://view/lights.gd").SKY[id]
		for h in 2: var c := Color(sv[h]).srgb_to_linear(); sk.append([c.r * sv[2], c.g * sv[2], c.b * sv[2]])
		var fj := FileAccess.open(dir + "/%s.json" % id, FileAccess.WRITE); fj.store_string(JSON.stringify({"lights": ls, "ground": g, "sky": sk, "water": id == "ruinas"}))
	quit()

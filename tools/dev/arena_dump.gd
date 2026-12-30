extends SceneTree
## Lista a posição de cada objeto dos cenários: serve para conferir que uma mudança não moveu nada.
## uso: t.sh tools/dev/arena_dump.gd saida.txt
func _init():
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	for id in load("res://view/arena.gd").ORDER:
		var a = load("res://view/arena.gd").new(); a.build(id)
		for n in a.get_children():
			if n.has_meta("luz"): continue
			if n is MeshInstance3D: f.store_line("%s M %s %s %s %s" % [id, n.mesh.get_class(), n.transform, n.mesh.get_aabb(), n.scale])
			elif n is MultiMeshInstance3D:
				var h := []
				for i in n.multimesh.instance_count: h.append(n.multimesh.get_instance_transform(i))
				f.store_line("%s MM %d %d" % [id, n.multimesh.instance_count, str(h).hash()])
			elif n is CPUParticles3D: f.store_line("%s P %d %s" % [id, n.amount, n.position])
	quit()

extends SceneTree
## Ouve uma luta de verdade sem tela: grava o som e conta que pecas tocaram, com que volume.
## godot --headless -s tools/dev/ouve.gd -- saida.wav lugar semente segundos [menu | lugar]   ("lugar": cala a luta e deixa so' o ambiente)
const Bot = preload("res://sim/bot.gd")


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	seed(int(a[2]))
	var m: Node = load("res://real/main.tscn").instantiate()
	root.add_child(m)
	for i in 6:
		await process_frame
	m.cfg.place = a[1]
	m.force["place"] = a[1]
	if not a.has("menu"):
		m.fight()
		for i in 20:
			await process_frame
		print("lugar ", load("res://real/lugares.gd").id)
		m.duel.demo = Bot.new()
		m.duel.demo.setup(2, 0, int(a[2]))
	if a.has("lugar"):
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Luta"), true)
	var rec := AudioEffectRecord.new()
	AudioServer.add_bus_effect(0, rec)
	rec.set_recording_active(true)
	var names := {}
	for k: String in m.audio.bank:
		names[m.audio.bank[k]] = k.left(k.rfind("_")) if k.right(1).is_valid_int() else k
	var born := {}
	var seen := {}
	var line := []
	var t0 := Time.get_ticks_msec()
	var end := int(a[3]) * 1000
	var tap := 0
	while Time.get_ticks_msec() - t0 < end:
		await process_frame
		if a.has("menu") and (Time.get_ticks_msec() - t0) / 1500 > tap:
			tap += 1
			match tap % 6:
				1: m.telas.open("visual"); m.audio.play("m_abre", 0.7)
				2: m.telas.tab = "traje"; m.telas._set_("c_top", tap % 5)
				3: m.telas.tab = "espada"; m.telas._set_("weight", tap % 3)
				4: m.telas.back()
				5: m.audio.play("m_toque", 0.7)
		for p: AudioStreamPlayer in m.audio.pool:
			if m.audio.born[p] != born.get(p, 0):
				born[p] = m.audio.born[p]
				var n: String = names.get(p.stream, "?")
				if not seen.has(n):
					seen[n] = [0, 0.0]
				seen[n][0] += 1
				seen[n][1] += p.volume_db
				line.append("%.2f %s %s" % [(Time.get_ticks_msec() - t0) / 1000.0, n, String(p.bus)])
	rec.get_recording().save_to_wav(a[0])
	for n: String in seen:
		print("SOM %-16s %3d  %.1f dB" % [n, seen[n][0], seen[n][1] / seen[n][0]])
	FileAccess.open(a[0] + ".txt", FileAccess.WRITE).store_string("\n".join(line))
	quit()

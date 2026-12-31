extends Node
## Diário de falhas. Guarda no próprio aparelho onde o jogo estava; se ele abrir de novo sem ter saído direito,
## anota uma queda. Nada é enviado: o texto só sai quando a pessoa toca em copiar.

const PATH := "user://diario.json"
const KEEP := 12

var d := {"open": "", "falls": []}
var version := "?"
var since := 0
var away := false
var debug: Object ## android.os.Debug, para saber quanta memória o jogo ocupa de verdade
var first := 0
var beat := 0.0


func start(v: String) -> void:
	version = v
	if FileAccess.file_exists(PATH):
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if raw is Dictionary:
			d.merge(raw, true)
	if not d.falls is Array:
		d.falls = []
	# em segundo plano o sistema fecha o jogo quando quer: isso não é queda
	if str(d.open) != "" and str(d.open) != "fundo":
		d.falls.append("%s | versão %s | %s | aberto havia %s s | memória %s" % [d.get("at", "?"), d.get("version", "?"), d.open, d.get("secs", "?"), d.get("mem", "?")])
		while d.falls.size() > KEEP:
			d.falls.pop_front()
	since = Time.get_ticks_msec()
	if OS.has_feature("android"):
		debug = JavaClassWrapper.wrap("android.os.Debug")
		if debug and not debug.has_java_method("getNativeHeapAllocatedSize"):
			debug = null
	first = heap()
	mark("menu")


## De tempos em tempos atualiza a hora e a memória, para a queda mostrar se ela vinha crescendo.
func _process(dt: float) -> void:
	beat += dt
	if beat > 15.0 and not away:
		beat = 0.0
		mark(str(d.open))


## Memória nativa em uso, em MB. É onde moram o motor e o driver de vídeo; fora do Android fica 0.
func heap() -> int:
	var v: Variant = debug.getNativeHeapAllocatedSize() if debug else 0
	return int(v) / 1048576 if v is int or v is float else 0


## Anota onde o jogo está agora.
func mark(where: String) -> void:
	if where != "" and where != "fundo":
		d.last = where
	d.open = where
	d.at = Time.get_datetime_string_from_system(false, true)
	d.version = version
	d.mem = "%d MB ao abrir, %d MB no fim" % [first, heap()]
	d.secs = (Time.get_ticks_msec() - since) / 1000
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))


func _notification(w: int) -> void:
	match w:
		NOTIFICATION_APPLICATION_PAUSED:
			away = true
			mark("fundo")
		NOTIFICATION_APPLICATION_RESUMED:
			if away:
				away = false
				mark(d.get("last", "menu"))
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_EXIT_TREE:
			mark("")


func report() -> String:
	var t := "ONE HIT FINISH %s\n%s, Android/SO %s\nVídeo: %s, %s\nTela: %s a %d Hz\nMemória do jogo: %d MB agora, %d MB ao abrir (há %d s), imagens: %d MB\n3D: escala %.2f, suavização %d\n" % [version, OS.get_model_name(), OS.get_version(),
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), DisplayServer.window_get_size(), roundi(DisplayServer.screen_get_refresh_rate()),
		heap(), first, (Time.get_ticks_msec() - since) / 1000, int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576,
		get_tree().root.scaling_3d_scale, get_tree().root.msaa_3d]
	t += "\nQuedas anotadas: %d\n" % d.falls.size()
	for f in d.falls:
		t += "- %s\n" % f
	return t + _system()


## O que o Android anotou sobre os últimos fechamentos do jogo (Android 11 ou mais novo). Só roda quando a pessoa pede.
func _system() -> String:
	if not OS.has_feature("android") or not Engine.has_singleton("AndroidRuntime"):
		return ""
	var sdk: Object = JavaClassWrapper.wrap("android.os.Build$VERSION")
	if sdk == null or int(sdk.get("SDK_INT")) < 30:
		return ""
	var ctx: Object = Engine.get_singleton("AndroidRuntime").getApplicationContext()
	if ctx == null:
		return ""
	var am: Object = ctx.getSystemService("activity")
	if am == null:
		return ""
	var list: Object = am.getHistoricalProcessExitReasons(ctx.getPackageName(), 0, 5)
	return "\nAndroid: %s\n" % str(list.toString()) if list else ""

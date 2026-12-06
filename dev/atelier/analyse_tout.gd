extends SceneTree
## Atelier de test (hors du projet Godot, jamais exporté) : charge TOUS les scripts .gd du projet
## (scripts/, scripts/ui/, scripts/devices/, scripts/house/…, tests/, tools/), récursivement, et vérifie
## qu'ils compilent. Les erreurs d'analyse s'impriment d'elles-mêmes (« Parse Error », « SCRIPT ERROR ») ;
## chaque script qui ne se charge pas imprime « SCRIPT KO <chemin> ». Dernière ligne :
## « ANALYSE TOUT OK <n> scripts » ou « ANALYSE TOUT ÉCHEC <k>/<n> ».
##   godot --headless --path godot -s /chemin/dev/atelier/analyse_tout.gd

var _n := 0
var _bad := 0


func _initialize() -> void:
	_walk("res://")
	print("ANALYSE TOUT %s" % ("OK %d scripts" % _n if _bad == 0 else "ÉCHEC %d/%d" % [_bad, _n]))
	_finish.call_deferred()


func _walk(dir: String) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for sub in d.get_directories():
		if sub.begins_with("."):
			continue
		_walk(dir.path_join(sub))
	for f in d.get_files():
		if not f.ends_with(".gd"):
			continue
		_n += 1
		var p := dir.path_join(f)
		var s: Script = load(p)
		if s == null or not s.can_instantiate():
			print("SCRIPT KO ", p)
			_bad += 1


## sdb.gd lance dès son chargement une tâche de fond qui a besoin du fil principal : la laisser finir
## avant de quitter (sinon Godot se fige en quittant ; voir tests/parse_check.gd).
func _finish() -> void:
	var sdb: Script = load("res://scripts/house/rooms/sdb.gd")
	var t0 := Time.get_ticks_msec()
	while sdb and int(sdb.get("_mesh_task")) >= 0 and Time.get_ticks_msec() - t0 < 30000 \
			and not WorkerThreadPool.is_task_completed(int(sdb.get("_mesh_task"))):
		await process_frame
	if sdb and int(sdb.get("_mesh_task")) >= 0:
		sdb.call("_await_meshes")
	quit(1 if _bad > 0 else 0)

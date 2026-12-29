extends SceneTree
const Record = preload("res://src/record.gd")
var failures = 0
var path = "user://save_guard_%d.json" % Time.get_ticks_usec()

func check(ok, label):
	if not ok:
		failures += 1
		printerr("FAIL: ",label)

func write_raw(target, text):
	var file = FileAccess.open(target, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _initialize():
	var slot = Record.new(path)
	var alias = slot.data
	slot.data.bond = 2
	var old = {"version":1,"phase":"camp","nell":-1,"spent":"Kit"}
	write_raw(path, JSON.stringify(old))
	check(slot.resume() and alias.nell == -1 and alias.bond == 0 and alias.spent == "Kit", "legacy defaults and alias")
	check(slot.decode(old.merged({"done":["cook"],"logbook":["Nell takes a biscuit."]})).meal == "biscuits","legacy meal")
	var before = alias.duplicate(true)
	for invalid in [{"done":["Tom"]},{"done":["Kit","Kit"],"logbook":["a","b"]},{"done":["Tom"],"logbook":[9]},{"done":{}},{"version":2},{"coin":"9"},{"kit":1.5},{"red":0},{"phase":"title"},{"best":6}]:
		write_raw(path, JSON.stringify(old.merged(invalid,true)))
		check(not slot.resume() and alias == before, "reject without mutation " + str(invalid))
	check(slot.keep("camp"),"replace invalid primary")
	alias.done = ["Tom"]
	alias.logbook = ["Wider turns"]
	check(slot.keep("watch"),"save completed visit")
	check(slot.resume() and alias.done == ["Tom"] and alias.logbook == ["Wider turns"],"journal aligned")
	write_raw(path, '{"phase":')
	check(slot.resume() and slot.recovered and alias.phase == "camp", "recover damaged primary")
	check(slot.keep("watch"), "replace damaged primary")
	DirAccess.remove_absolute(path)
	write_raw(path+".tmp", "{")
	check(slot.resume() and slot.recovered and alias.phase == "camp", "interrupted swap preserves valid backup")
	check(slot.keep("morning"), "recover missing primary")
	DirAccess.make_dir_absolute(path+".tmp")
	check(not slot.keep("result") and alias.phase == "morning" and slot.resume() and alias.phase == "morning", "failed write leaves checkpoint")
	for suffix in ["",".tmp",".bak"]:
		DirAccess.remove_absolute(path+suffix)
	print("Save guard failures: ", failures)
	quit(1 if failures else 0)

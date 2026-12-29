extends SceneTree
# Exercise the action dispatcher, including stale button events delivered after a choice.
const Trail = preload("res://src/trail.gd")
const Record = preload("res://src/record.gd")
var g
var failures = 0

func _initialize():
	call_deferred("run")

func check(ok, label):
	if not ok:
		printerr("FAIL: ", label)
		failures += 1

func reject(key):
	var state = g.s.duplicate(true)
	var checkpoint = FileAccess.get_file_as_string(Record.PATH)
	var phase = g.phase
	g.choose(key)
	check(g.s == state and g.phase == phase, "rejected choice changed state: " + key)
	check(FileAccess.get_file_as_string(Record.PATH) == checkpoint, "rejected choice wrote story: " + key)

func run():
	if OS.get_environment("TRAIL_TEST") != "1":
		printerr("Set TRAIL_TEST=1 with a disposable user data directory.")
		quit(1)
		return
	g = Trail.new()
	root.add_child(g)
	g.set_physics_process(false)
	g.fresh()
	g.enter("camp")
	reject("apple")
	reject("give_fish")
	reject("forgive")
	g.evening.open(g, 0)
	g.choose("Kit")
	check(g.s.kit == 1 and g.s.done == ["Kit"], "first visit")
	reject("Kit")
	g.evening.open(g, 0)
	check(g.overlay == "receipt" and g.evening.report == g.s.logbook[0], "revisit receipt")
	g.choose("stew")
	reject("biscuits")
	g.choose("brush")
	g.choose("Nell")
	check(g.s.done == ["Kit","cook","mare","Nell"] and g.s.logbook.size() == 4, "four choices")
	for key in ["Kit","Tom","check","hunt","rest"]:
		reject(key)
	g.evening.open(g, 2)
	check(g.overlay == "journal", "fifth visit opens journal")
	var readback = Record.new()
	check(readback.resume() and readback.data == g.s, "fourth turn checkpoint")
	g.choose("watch_now")
	check(g.phase == "watch", "can leave a full camp")
	g.fresh()
	g.enter("camp")
	g.choose("hunt")
	g.enter("rabbit")
	g.choose("sell")
	check(g.s.coin == 1 and g.s.done == ["hunt"], "hunt payment")
	reject("share")
	reject("hunt")
	g.choose("apple")
	check(g.s.bond == 2 and g.s.coin == 0, "paid horse care")
	reject("brush")
	var story = FileAccess.get_file_as_string(Record.PATH)
	g.choose("title")
	g.choose("preview")
	g.choose("cast")
	for i in 3:
		g.choose("hook")
	g.choose("give_fish")
	reject("sell_fish")
	g.choose("free")
	g.choose("stand")
	reject("stand")
	check(g.s.done == ["fish","cards"] and g.s.rations == 3, "practice minigames")
	check(FileAccess.get_file_as_string(Record.PATH) == story, "practice kept story")
	g.music.stop()
	g.fx.stop()
	g.hoof.stop()
	await create_timer(0.45).timeout
	g.queue_free()
	await process_frame
	await process_frame
	print("Camp guard failures: ", failures)
	quit(1 if failures else 0)

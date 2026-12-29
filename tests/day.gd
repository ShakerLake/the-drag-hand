extends SceneTree
# Run with the disposable data directory created by tools/check.sh.
const Trail = preload("res://src/trail.gd")
var g
var failures = 0
var scenario = ""

func check(ok, label):
	if not ok:
		printerr("FAIL ", scenario, " ", label)
		failures += 1

func _initialize():
	call_deferred("run")

func reload_at(phase):
	var expected = g.s.duplicate(true)
	g.choose("title")
	check(g.has_save and g.s == expected, "restore " + phase)
	g.choose("continue")
	check(g.phase == phase, "continue " + phase)

func play_day(weather, choice):
	scenario = weather + "/" + choice
	g.fresh()
	g.enter("tally")
	g.choose("cuff")
	g.choose("silent")
	g.s.weather = weather
	# Keep Nell neutral and avoid volunteering Kit or Tom.
	for key in ["mare","brush","cancel","roster","check","cancel","fire","song","tune","Low","Middle","High","Low","cancel"]:
		g.choose(key)
	check(g.s.done == ["mare","roster","song"], "three turns")
	g.choose("fire" if choice == "lamp" else "cook")
	g.choose(choice)
	check(g.s.done.size() == 4 and g.s.logbook.size() == 4, "fourth receipt")
	reload_at("camp")
	check(g.s.get("weather") == weather, "forecast persisted")
	check(("lamp" in g.s.done) == (choice == "lamp"), "lantern")
	check(g.s.meal == ("" if choice == "lamp" else choice), "meal")
	check(g.s.rations == {"stew":2,"biscuits":1,"lamp":0}[choice], "rations")
	var before = g.s.duplicate(true)
	g.choose("lamp" if choice != "lamp" else "biscuits")
	check(g.s == before, "no fifth reward")
	g.choose("watch_now")
	var friend = choice == "biscuits"
	check(g.phase == "watch" and g.s.helper == ("Nell" if friend else "Tom"), "partner")
	for tick in 8000:
		if g.phase != "watch": break
		if g.herd.helped < 0 and g.herd.in_pen() < g.herd.lot.size():
			g.interact()
		g._physics_process(1.0/60.0)
	# A wet watch ends in a stampede. Clear nights go straight on.
	check((g.phase == "stampede") == (weather == "late"), "storm only on a wet night")
	if g.phase == "stampede":
		reload_at("stampede")
		g.storm.finish(g,choice != "stew")
		for tick in 200:
			if g.phase == "stampede": g._physics_process(1.0/60.0)
		check(g.s.stampede == ("ran" if choice == "stew" else "turned"), "outcome")
	check(g.phase == "incident" and g.s.watch_calls > 0, "watch complete")
	if g.phase != "incident": return
	check(g.trusted() == friend, "volunteer")
	g.choose("send" if friend else "leave")
	check(g.phase == "morning" and g.s.mare == ("rescued" if friend else "lost"), "breakfast")
	reload_at("morning")
	check(("biscuit" in g.Watch.plan(g.s).breakfast) == friend, "breakfast memory")

func run():
	if OS.get_environment("TRAIL_TEST") != "1":
		printerr("Use TRAIL_TEST=1 with disposable XDG_DATA_HOME")
		quit(1)
		return
	g = Trail.new()
	root.add_child(g)
	g.set_physics_process(false)
	for weather in ["early","late"]:
		for choice in ["stew","biscuits","lamp"]:
			play_day(weather, choice)
	for player in [g.music,g.fx,g.hoof]: player.stop()
	await create_timer(0.45).timeout
	g.queue_free()
	await process_frame
	await process_frame
	print("Day test failures: ", failures)
	quit(1 if failures else 0)

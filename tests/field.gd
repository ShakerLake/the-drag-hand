extends SceneTree
const Trail=preload("res://src/trail.gd")
var failures=0
func check(ok,label):
	if not ok:
		failures+=1
		printerr(label)
func _initialize():call_deferred("run")
func run():
	if OS.get_environment("TRAIL_TEST")!="1":
		quit(1)
		return
	var g=Trail.new()
	root.add_child(g)
	g.set_physics_process(false)
	g.choose("preview")
	for weather in ["early","late"]:
		g.s.weather=weather
		g.enter("tracks")
		g.player=g.TRACKS[0]+Vector2(44,0)
		g.interact()
		check(g.trail==(0 if weather=="early" else 1),"wet print distance")
		while g.trail<2:
			g.player=g.quarry()
			g.interact()
		g.player=g.quarry()
		g.stalk(0.1,true)
		check(g.flushed and g.rabbit_goal!=g.rabbit_pos,"running flushes rabbit")
		g.stalk(2.0,false)
		g.player=g.quarry()
		g.interact()
		check(g.phase=="rabbit","recovered trail")
	g.s.weather="late"
	g.enter("watch")
	var dark=g.sight()
	var jumpy=g.herd.bolt_range
	g.enter("camp")
	g.choose("lamp")
	g.choose("lamp")
	check(g.s.done==["lamp"],"one lantern charge")
	g.enter("watch")
	check(g.sight()>dark,"lamp range")
	g.s.weather="early"
	g.enter("watch")
	check(g.herd.bolt_range<jumpy,"clear weather calmer")
	for sound in [g.music,g.fx,g.hoof]:sound.stop()
	await create_timer(0.5).timeout
	g.queue_free()
	await process_frame
	print("Field failures: ",failures)
	quit(1 if failures else 0)

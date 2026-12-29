extends SceneTree
# Uses throwaway user data. Run via the command in README.md.
const Trail=preload("res://src/trail.gd")
const Herd=preload("res://src/herd.gd")
const Record=preload("res://src/record.gd")
var g
var failures=0
func check(ok,msg):
	if not ok:
		printerr("FAIL: ",msg)
		failures+=1
func _initialize():call_deferred("run")
func step(count):
	for i in count:g._physics_process(1.0/60.0)
func finish_with_hand():
	var start=g.phase
	if start!="watch":
		for a in g.herd.lot.filter(func(b):return not b.drop):
			for i in 3000:
				if a.seen:break
				g.stick_pos=g.player.direction_to(a.p)
				step(1)
			check(a.seen,"found stray")
			g.stick_pos=Vector2.ZERO
			for i in 5400:
				if a.home:break
				if g.herd.helped<0:g.interact()
				step(1)
			check(a.home,"helper returned stray")
	for i in 8000:
		if g.phase!=start:return
		if g.herd.helped<0 and g.herd.in_pen()<g.herd.lot.size():g.interact()
		step(1)
	check(false,"stalled "+start)
func steer():
	# Stay outside the flight zone until directly opposite the grazing herd.
	for a in g.herd.lot.filter(func(b):return not b.drop):
		for j in 4600:
			if a.home:break
			var behind=g.herd.goal(a.p).direction_to(a.p)
			var offset=g.player-a.p
			var arc=offset.angle_to(behind)
			var destination=a.p+behind*39
			if absf(arc)>0.18:
				destination=a.p+offset.normalized().rotated(clampf(arc,-0.42,0.42))*126
			g.stick_pos=((destination-g.player)*0.13).limit_length()
			step(1)
		g.stick_pos=Vector2.ZERO
	step(80)
func run():
	if OS.get_environment("TRAIL_TEST")!="1":
		printerr("Run with TRAIL_TEST=1 and a temporary data directory.")
		quit(1)
		return
	g=Trail.new()
	root.add_child(g)
	g.set_physics_process(false)
	g.fresh()
	steer()
	check(g.phase=="tally" and g.s.passed,"manual trial "+str(g.player))
	print("Manual ride: ",g.s.saved," worked, ",g.s.seconds," seconds")
	g.choose("cuff")
	g.choose("credit")
	check(g.phase=="camp","at camp")
	g.player=g.evening.SPOTS[3]
	g.interact()
	check(g.overlay=="fire","campfire")
	g.choose("hunt")
	for p in g.TRACKS:
		g.player=p
		g.interact()
	check(g.phase=="rabbit","rabbit outing")
	g.choose("share")
	g.choose("watch_now")
	check(g.s.nell==2 and g.s.helper=="Nell","credit & supper")
	var loaded=Record.new()
	check(loaded.resume() and loaded.data.phase=="watch" and loaded.data.tally=="cuff","reload")
	finish_with_hand()
	if g.phase=="stampede":
		g.storm.finish(g,true)
		step(200)
	check(g.phase=="incident" and g.trusted(),"trusted partner")
	g.choose("send")
	check(g.s.mare=="rescued","deputy")
	g.choose("result")
	g.choose("roundup")
	finish_with_hand()
	check(g.phase=="score" and g.herd.in_pen()==12,"12-head roundup")
	g.fresh()
	finish_with_hand()
	check(not g.s.passed,"delegation does not earn promotion")
	g.choose("coin")
	g.choose("boast")
	g.choose("rest")
	check(g.herd.stamina==60 and g.herd.recovery==16 and not g.trusted(),"rest and rivalry")
	finish_with_hand()
	g.choose("payoff")
	check(g.s.coin==4 and g.s.mare=="sold","two payoffs")
	g.choose("result")
	g.choose("retry")
	steer()
	check(g.phase=="result" and g.s.passed and g.s.coin==4,"earn promotion without losing decisions")
	g.enter("chase")
	step(620)
	check(g.phase=="morning" and g.s.mare=="lost","timed loss")
	g.enter("chase")
	g.stick_pos=Vector2.LEFT
	g.boost_id=1
	step(360)
	check(g.phase=="morning" and g.s.mare=="caught","timed win "+g.phase+" "+str(g.outlaw))
	for t in ["book","cuff","coin"]:
		for praise in ["credit","silent","boast"]:
			for talk in ["Kit","Nell","Tom","rest"]:
				g.fresh()
				g.enter("tally")
				g.choose(t)
				g.choose(praise)
				g.choose(talk)
				if talk!="rest":g.choose("watch_now")
				check(g.phase=="watch" and g.s.tally==t,"choice matrix")
				check(loaded.resume() and (talk in loaded.data.done or loaded.data.spent==talk),"save matrix")
	g.fresh()
	g.boost_id=1
	for i in 460:
		g.stick_pos=g.player.direction_to(g.herd.lot[0].p)
		step(1)
	# Cutting one off gives stamina back, so ride on in the open until she is spent.
	for i in 900:
		g.stick_pos=Vector2.RIGHT if i/200%2 else Vector2.LEFT
		step(1)
	check(g.herd.tired and g.herd.scares>0,"fatigue & bolts")
	g.choose("title")
	var baseline=FileAccess.get_file_as_string(Record.PATH)
	g.choose("preview")
	g.choose("stew")
	g.choose("apple")
	g.choose("deal")
	g.choose("stand")
	g.choose("tune")
	for n in ["Low","Middle","High","Low"]:g.choose(n)
	check(g.s.done.size()==4 and g.s.bond==2 and g.s.rations==2,"camp budget")
	g.choose("watch_now")
	check(g.herd.stamina==97,"bond")
	g.choose("result")
	g.choose("river")
	for step_name in ["feed","feed","feed","south","north"]:g.choose(step_name)
	check(g.s.best==5,"river")
	g.choose("north")
	check(g.evening.route==5,"extra tap after the last group")
	g.choose("river")
	for i in 9:
		if g.evening.route<4:g.choose("feed")
	check(g.evening.restock>=0,"no feed on credit")
	g.enter("roundup",false)
	var first=g.herd.lot[0].p
	g.choose("restart")
	check(g.herd.lot[0].p==first,"restart keeps the roundup layout")
	g.choose("title")
	check(FileAccess.get_file_as_string(Record.PATH)==baseline,"isolated camp visit")
	# Tom's count rewards a clean tail once.
	g.fresh()
	for a in g.herd.lot:
		a.seen=true
		a.worked=true
		g.herd.settle(a)
	g.herd.fall_out()
	g.herd.settle(g.herd.lot[-1])
	step(90)
	check(g.phase=="tally" and g.s.dropped==1 and g.s.brought==1 and g.s.tom==1 and g.s.saved==3,"clean tail")
	g.fresh()
	for a in g.herd.lot:
		a.seen=true
		g.herd.settle(a)
	g.herd.fall_out()
	step(90)
	check(g.phase=="tally" and g.s.dropped==1 and g.s.brought==0 and g.s.tom==0,"left behind")
	g.fresh()
	g.enter("camp")
	g.choose("cast")
	for i in 3:g.choose("hook")
	g.choose("give_fish")
	g.choose("check")
	check(loaded.resume() and loaded.data.rations==3 and loaded.data.done.size()==2,"camp reload")
	g.music.stop()
	g.fx.stop()
	g.hoof.stop()
	await create_timer(0.45).timeout
	g.queue_free()
	await process_frame
	await process_frame
	print("Regression test failures: ",failures)
	quit(1 if failures else 0)

extends SceneTree
# Ride the storm the way different players would.
const Trail=preload("res://src/trail.gd")
const Record=preload("res://src/record.gd")
var g
var failures=0
func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func _initialize():call_deferred("run")
func ride(how,side=1):
	var st=g.storm
	var aim=Vector2.ZERO
	for i in 60*100:
		if g.phase!="stampede":break
		var r=st.dir.orthogonal()*-1
		var spot=st.lead+st.dir*30+r*side*66
		if how=="behind":spot=st.lead-st.dir*130
		if how=="loose":
			if i%30==0:aim=st.lead+st.dir*20+r*side*80
			spot=aim
		g.stick_pos=((spot-g.player)*.03).limit_length() if how!="idle" else Vector2.ZERO
		g.boost_id=1 if g.player.distance_to(spot)>22 else -9
		g._physics_process(1.0/60)
	g.boost_id=-9
	g.stick_pos=Vector2.ZERO
	check(g.phase=="calm","%s ends"%how)
	return st.held
func run():
	if OS.get_environment("TRAIL_TEST")!="1":
		quit(1)
		return
	g=Trail.new()
	root.add_child(g)
	g.set_physics_process(false)
	check(not g.has_save,"clean slot")
	g.fresh()
	check(g.s.weather=="late","first run always meets the storm")
	g.s.coin=7
	g.enter("result")
	var saved=FileAccess.get_file_as_string(Record.PATH)
	for side in [-1,1]:
		for how in ["sharp","loose"]:
			g.choose("storm")
			check(ride(how,side),"%s riding from side %d turns them"%[how,side])
			check(g.storm.time>14 and g.storm.time<45,"a real ride, %d s"%int(g.storm.time))
	for how in ["idle","behind"]:
		g.choose("storm")
		check(not ride(how),how+" does not")
		check(g.storm.lead.x<3100,"nothing runs into the river")
	g.choose("storm")
	g.choose("restart")
	check(g.phase=="stampede" and FileAccess.get_file_as_string(Record.PATH)==saved,"bonus rides never touch the story")
	# Leaning turns them away from you and swapping sides unwinds it.
	var st=g.storm
	check(st.press(st.lead+Vector2(0,60))<0 and st.press(st.lead-Vector2(0,60))>0,"away from the rider")
	check(st.press(st.lead-Vector2(200,0))==0 and st.press(st.lead+Vector2(0,300))==0,"not from behind or afar")
	st.turned=4.0
	st.spin=1
	g.player=st.lead+Vector2(0,60)
	for i in 60:
		g.player=st.lead+st.dir*20-st.dir.orthogonal()*60
		st.tick(g,1.0/60,150)
	check(st.turned<4.0,"wrong side costs you")
	for r in st.runners:check(is_finite(r.p.x) and r.p.distance_to(st.lead)<700,"the herd stays together")
	# The story takes one result and one reward.
	for won in [true,false]:
		g.fresh()
		g.s.weather="late"
		var tom=g.s.tom
		g.storm.bonus=false
		g.enter("stampede")
		var disk=Record.new()
		check(disk.resume() and disk.data.phase=="stampede","checkpoint")
		g.storm.finish(g,won)
		for i in 200:
			if g.phase=="stampede":g._physics_process(1.0/60)
		check(g.phase=="incident" and g.s.stampede==("turned" if won else "ran") and g.s.tom==tom+(1 if won else 0),"story outcome")
	var rec=Record.new()
	var bad=Record.DEFAULTS.duplicate(true)
	bad.stampede="maybe"
	check(rec.decode(bad)==null,"unknown outcome")
	var old=Record.DEFAULTS.duplicate(true)
	old.erase("stampede")
	check(rec.decode(old)!=null,"older saves load")
	g.choose("practice_storm")
	check(g.visiting and g.trusted() and g.storm.calls==3,"trusted crew answers three times")
	g.player=g.storm.lead+Vector2(20,60)
	g.interact()
	check(g.storm.calls==2 and g.storm.hand_push>0,"call")
	g.interact()
	check(g.storm.calls==2,"one at a time")
	for a in [g.music,g.fx,g.hoof]:a.stop()
	await create_timer(0.45).timeout
	g.queue_free()
	await process_frame
	await process_frame
	print("Stampede failures: ",failures)
	quit(1 if failures else 0)

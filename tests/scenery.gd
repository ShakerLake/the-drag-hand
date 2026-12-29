extends SceneTree
const Trail=preload("res://src/trail.gd")
const Land=preload("res://src/range_land.gd")
const Herd=preload("res://src/herd.gd")
var failures=0
func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func _initialize():call_deferred("run")
func run():
	if OS.get_environment("TRAIL_TEST")!="1":
		quit(1)
		return
	var g=Trail.new()
	root.add_child(g)
	g.set_physics_process(false)
	g.visiting=true
	var begun=Time.get_ticks_msec()
	Land.prepare(g)
	print("Range painted in ",Time.get_ticks_msec()-begun," ms, ",Land.props.size()," standing props")
	check(Vector2i(Land.terrain.get_size())==Vector2i(Herd.MAP_SIZE),"ground covers the range")
	check(g.FOLK.get_height()==23*48,"every character row is present")
	check(Land.props.size()>150,"tall scenery stands on its own")
	for p in Land.props:check(not Land.water(p.p) or p.p.distance_to(Herd.SEARCH[5])<160,"dry feet "+str(p.p))
	var worn=Herd.Column.trail()
	var blocked=Land.props.filter(func(p):return worn.get_closest_point(p.p).distance_to(p.p)<60)
	check(blocked.is_empty(),"nothing stands in the herd's way "+str(blocked.map(func(p):return p.p)))
	g.enter("drive",false)
	for i in Herd.SEARCH.size():check(not Land.water(Herd.SEARCH[i]+Vector2(70,70)) or i==5,"stray on dry land")
	var tree=Land.props[Land.props.size()/2]
	g.player=tree.p-Vector2(0,30)
	check(Land.covers(g,tree),"canopy fades over the rider")
	g.player=tree.p+Vector2(0,30)
	check(not Land.covers(g,tree),"solid when you pass in front")
	g.herd.lot[0].p=tree.p-Vector2(0,30)
	check(not Land.covers(g,tree),"scenery never gives away an unseen stray")
	g.herd.lot[0].seen=true
	check(Land.covers(g,tree),"a spotted stray stays visible")
	while g.herd.column.walking():g.herd.column.tick(1)
	check(Land.river(g.herd.column.points[0].y)-g.herd.column.points[0].x<130,"herd halts at the water")
	for phase in ["watch","chase"]:
		g.enter(phase,false)
		g.light_world()
		check(g.gloom!=Color.WHITE and g.shade(g.player).r>g.shade(g.player+Vector2(900,0)).r,"lamp light "+phase)
	g.enter("camp",false)
	g.light_world()
	check(g.gloom==Color.WHITE,"day is not dimmed")
	for a in [g.music,g.fx,g.hoof]:a.stop()
	await create_timer(0.4).timeout
	g.queue_free()
	await process_frame
	print("Scenery failures: ",failures)
	quit(1 if failures else 0)

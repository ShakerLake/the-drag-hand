extends SceneTree
const Trail=preload("res://src/trail.gd")
const Land=preload("res://src/range_land.gd")
const Herd=preload("res://src/herd.gd")
var failures=0
func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
# Records who is drawn, so an animal can never appear in the middle of the screen again.
class Probe extends "res://src/trail.gd":
	var drawn=[]
	func pawn(pos,row,stride,dir,dim=false):
		drawn.append(pos)
		super.pawn(pos,row,stride,dir,dim)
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
	var tree=Land.props.filter(func(p):return p.r.size.x==112 and p.p.x>400 and p.p.x<2800)[0]
	g.player=tree.p-Vector2(0,30)
	for a in g.herd.lot:a.p=Vector2(150,150)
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
	var eye=Probe.new()
	root.add_child(eye)
	eye.set_physics_process(false)
	eye.visiting=true
	eye.enter("roundup",false)
	for a in eye.herd.lot:
		eye.player=(a.p+Vector2(310,0)) if a.p.x<1600 else (a.p-Vector2(310,0))
		eye.camera=eye.cam_goal()
		a.seen=false
		eye.drawn.clear()
		eye.queue_redraw()
		await process_frame
		await process_frame
		check(a.p in eye.drawn and not a.seen,"stray is already there at the edge of view")
	eye.herd.fall_out()
	eye.queue_redraw()
	eye.drawn.clear()
	await process_frame
	await process_frame
	check(eye.herd.lot[-1].p in eye.drawn,"a dropout never vanishes from the line")
	for a in [eye.music,eye.fx,eye.hoof]:a.stop()
	eye.queue_free()
	for a in [g.music,g.fx,g.hoof]:a.stop()
	await create_timer(0.4).timeout
	g.queue_free()
	await process_frame
	print("Scenery failures: ",failures)
	quit(1 if failures else 0)

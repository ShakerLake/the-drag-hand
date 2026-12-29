extends SceneTree
# Play day two through every outcome with real movement and reloads.
const Trail=preload("res://src/trail.gd")
const Record=preload("res://src/record.gd")
var g
var failures=0
var scenario=""
func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL ",scenario,": ",label)
func _initialize():call_deferred("run")
func ride(to,fast=false,limit=5000,near=40):
	g.boost_id=1 if fast else -9
	var from=g.phase
	for i in limit:
		if g.phase!=from or g.player.distance_to(to)<near:break
		g.stick_pos=g.player.direction_to(to)
		g._physics_process(1.0/60)
	g.stick_pos=Vector2.ZERO
	g.boost_id=-9
	for i in 25:
		if g.phase==from:g._physics_process(1.0/60)
func reload(phase):
	var expected=g.s.duplicate(true)
	g.choose("title")
	check(g.s==expected,"restore "+phase)
	g.choose("continue")
	check(g.phase==phase,"continue "+phase)
func morning(extra={}):
	g.fresh()
	g.s.merge({"tally":"cuff","nell":1,"kit":1,"coin":2,"red":true,"mare":"caught"},true)
	g.s.merge(extra,true)
	g.enter("result")
	g.choose("day_two")
	check(g.phase=="empty","dawn")
	g.choose("look")
func read(id):
	ride(g.Rustle.SIGNS[id].at,true)
	g.interact()
	check(id in g.s.signs,"read "+id)
func meet():
	ride(g.Rustle.PEN,true,5000,100)
	g.interact()
	check(g.phase=="parley","meet Julián")
func home():
	if g.s.deal=="quiet":
		ride(Vector2(2350,1720))
		ride(Vector2(1500,1500))
	for i in 8000:
		if g.phase!="string":break
		g.stick_pos=g.player.direction_to(g.rustle.dest(g)) if g.player.distance_to(g.rustle.dest(g))>30 else Vector2.ZERO
		g._physics_process(1.0/60)
	g.stick_pos=Vector2.ZERO
func run():
	if OS.get_environment("TRAIL_TEST")!="1":
		quit(1)
		return
	g=Trail.new()
	root.add_child(g)
	g.set_physics_process(false)
	for deal in ["terms","report","quiet","pike"]:
		scenario=deal
		morning()
		var trust=[g.s.kit,g.s.nell,g.s.tom,g.s.coin]
		read("camp")
		read("wire")
		reload("signs")
		check(g.s.signs==["camp","wire"],"signs kept")
		meet()
		reload("parley")
		g.choose(deal)
		check(g.phase=="string" and g.s.deal==deal,"lead")
		home()
		check(g.phase=="supper","arrive "+str(g.player)+" following "+str(g.rustle.following()))
		check(g.s.string==6,"walking keeps all six, got "+str(g.s.string))
		reload("supper")
		var L=g.Rustle.Ledger
		match deal:
			"terms":check(g.s.vela==1 and L.knows(g.s,"Inés","horses_traded"),"Inés hears")
			"report":check(g.s.vela==-1 and g.s.tom==trust[2]+1,"Tom rides, Julián resents it")
			"quiet":check(g.s.vela==0 and L.find(g.s,"horses_taken").saw==[],"no witness")
			"pike":check(g.s.coin==trust[3]+6 and g.s.suspicion==2 and L.knows(g.s,"Kit","horses_sold") and not L.knows(g.s,"Ada","horses_sold"),"money, suspicion and one witness")
		g.choose("turn_in")
		check(g.phase=="supper","the wire comes first")
		g.choose("wire_kit")
		var once=g.s.duplicate(true)
		g.choose("wire_ada")
		check(g.s==once,"say it once")
		g.choose("turn_in")
		check(g.phase=="second","day two ends")
		g.choose("result")
		g.choose("day_record")
		check(g.phase=="second","record")
		g.choose("day_two")
		check([g.s.kit,g.s.nell,g.s.tom,g.s.coin]==trust and g.s.signs==[] and g.s.deal=="","same morning again")
	scenario="nothing to show"
	morning({"tally":"coin","nell":0,"red":false,"mare":"lost"})
	meet()
	g.choose("terms")
	check(g.phase=="parley" and g.s.deal=="","needs proof")
	g.choose("more")
	check(g.phase=="signs","keep looking")
	scenario="gray"
	var with_gray=g.Rustle.lay_path({"mare":"caught"}).size()
	check(with_gray>g.Rustle.lay_path({"mare":"sold"}).size(),"saving the gray shows the first trail")
	scenario="gallop"
	morning()
	g.enter("parley")
	g.choose("report")
	var tom=0
	for k in 2:
		if k==1:
			g.enter("parley")
			g.choose("terms")
		g.boost_id=1
		g.stick_pos=Vector2.LEFT
		var lost=-1
		for i in 600:
			g._physics_process(1.0/60)
			if g.rustle.following()<6:
				lost=i
				break
		if k==0:tom=lost
		else:check(lost>0 and (tom<0 or tom>lost),"gallop makes the last horse balk, Tom steadies them %d %d"%[tom,lost])
	g.boost_id=-9
	g.stick_pos=Vector2.ZERO
	for i in 90:g._physics_process(1.0/60)
	var loose=g.rustle.horses.filter(func(h):return not h.on)[0]
	ride(loose.p,false,2000,30)
	for i in 120:g._physics_process(1.0/60)
	check(loose.on,"go back for her")
	var tail=g.rustle.dest(g)
	for i in 300:g._physics_process(1.0/60)
	check(tail.distance_to(g.rustle.dest(g))>20,"the herd keeps walking on day two")
	scenario="lookout"
	g.enter("parley")
	g.choose("quiet")
	g.player=g.rustle.watchers[0].home+Vector2(150,0)
	for i in 400:g._physics_process(1.0/60)
	check(g.rustle.spotted>0 and g.rustle.following()<6,"seen up close")
	g.player=g.rustle.dest(g)
	g.interact()
	check(g.phase=="supper" and g.Rustle.Ledger.knows(g.s,"Julián","horses_taken") and g.s.vela==-1,"seen means known")
	scenario="owed watch"
	for word in ["kept","broken"]:
		morning({"promise":"pledged","verdict":"repaired"})
		g.enter("parley")
		g.choose("terms")
		g.rustle.settle(g)
		var kit=g.s.kit
		g.choose("turn_in")
		check(g.phase=="supper","the watch is due")
		g.choose("watch_"+word)
		check(g.phase=="second" and g.s.owed==word and g.s.kit==kit+(1 if word=="kept" else -2),word)
		reload("second")
	scenario="practice"
	g.choose("title")
	var saved=FileAccess.get_file_as_string(Record.PATH)
	g.choose("preview_two")
	g.choose("look")
	g.enter("parley")
	g.choose("pike")
	g.rustle.settle(g)
	g.choose("watch_kept")
	g.choose("title")
	check(FileAccess.get_file_as_string(Record.PATH)==saved,"practice leaves the story alone")
	for a in [g.music,g.fx,g.hoof]:a.stop()
	await create_timer(0.45).timeout
	g.queue_free()
	await process_frame
	await process_frame
	print("Rustling failures: ",failures)
	quit(1 if failures else 0)

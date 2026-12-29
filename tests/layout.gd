extends SceneTree
# Draw every menu across branching saves. Text and buttons must stay inside their card and the screen.
const Record=preload("res://src/record.gd")
var failures=0
var seen={}

class Probe extends "res://src/trail.gd":
	var bounds=Rect2(0,0,640,360)
	var report=[]
	func card(title,who,lines,options,row=-1):
		var h=97+lines.size()*18+options.size()*39
		var frame=Rect2(77,floor((360-h)/2.0),486,h)
		if not Rect2(0,0,640,360).encloses(frame):report.append("card too tall: "+title)
		bounds=frame.grow_individual(-8,0,-8,0)
		super.card(title,who,lines,options,row)
		bounds=Rect2(0,0,640,360)
	func txt(x,y,s,n=13,c=TAN,mid=false,font=FONT):
		var w=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
		var left=x-w/2 if mid else x
		# Desktop borrows missing characters from the system. The web shows a broken box.
		for i in str(s).length():
			if not font.has_char(str(s).unicode_at(i)):report.append("missing character %s in: %s"%[str(s)[i],s])
		if left<bounds.position.x or left+w>bounds.end.x:report.append("%d px over: %s"%[ceili(maxf(bounds.position.x-left,left+w-bounds.end.x)),s])
		super.txt(x,y,s,n,c,mid,font)

func _initialize():call_deferred("run")

func look(g,label):
	g.report.clear()
	g.queue_redraw()
	await process_frame
	await process_frame
	for r in g.report:
		if r in seen:continue
		seen[r]=true
		failures+=1
		printerr("FAIL ",label,": ",r)

func run():
	if OS.get_environment("TRAIL_TEST")!="1":
		printerr("Use TRAIL_TEST=1 with disposable XDG_DATA_HOME")
		quit(1)
		return
	var g=Probe.new()
	root.add_child(g)
	g.set_physics_process(false)
	g.visiting=true
	await look(g,"title")
	var cases=[]
	for tally in ["book","cuff","coin"]:
		for nell in [-1,0,1]:
			for mare in ["lost","rescued","sold","caught"]:
				cases.append({"tally":tally,"nell":nell,"mare":mare,"red":nell>0,"kit":nell,"helper":"Nell","dropped":2,"brought":nell+1})
	for extra in cases:
		g.s.merge(Record.DEFAULTS.duplicate(true),true)
		g.s.merge(extra,true)
		g.s.promise="pledged"
		g.s.hunt="share"
		g.s.meal="biscuits"
		g.s.done=["Nell","Tom","lamp","cook"]
		g.s.logbook=["You take Nell’s late shift. She lets the old score go.","Tom shows you a wide turn. Watch cattle spook less.","You trim the wick and fill the lantern. See farther on watch.","Nell takes a biscuit. You pack one for the crossing."]
		for weather in ["early","late"]:
			g.s.weather=weather
			for phase in ["tally","credit","rabbit","incident","morning","reckoning","result","score"]:
				g.enter(phase,false)
				await look(g,phase)
		for verdict in ["kept","broken","repaired"]:
			g.s.verdict=verdict
			g.s.cinch="loose" if verdict=="broken" else "fixed"
			g.enter("saddle",false)
			await look(g,"saddle")
			g.enter("result",false)
			g.popup("crew_memory")
			await look(g,"memory")
	for done in [[],["Nell","Tom","lamp","cook"]]:
		g.s.done=done
		g.s.logbook=done.map(func(key):return "You trim the wick and fill the lantern. See farther on watch.")
		for promise in ["","pledged","declined"]:
			g.s.promise=promise
			g.s.verdict=""
			g.enter("camp",false)
			await look(g,"camp")
			for key in ["Kit","Nell","Tom","fire","cards","mare","fish","cook","roster","journal","song","music","river_info","dispute","crew_memory","pause","help","confirm","brief","hook","ford"]:
				g.popup(key)
				await look(g,key)
	for key in ["practice","extras"]:
		g.enter("result",false)
		g.popup(key)
		await look(g,key)
	for mare in ["lost","sold","caught"]:
		for signs in [[],["camp"],["camp","wire","strap"]]:
			for deal in ["terms","report","quiet","pike"]:
				for wire in ["","wire_ada","wire_kit","wire_hushed"]:
					for owed in ["","kept","broken"]:
						g.s.merge(Record.DEFAULTS.duplicate(true),true)
						g.s.merge({"mare":mare,"signs":signs.duplicate(),"deal":deal,"red":true,"tally":"cuff","nell":1,"kit":1,"verdict":"repaired","owed":owed,"string":4},true)
						g.rustle.Ledger.first_day(g.s)
						g.rustle.Ledger.note(g.s,{"terms":"horses_traded","report":"horses_reported","quiet":"horses_taken","pike":"horses_sold"}[deal],["Julián"])
						if wire!="":g.rustle.Ledger.note(g.s,wire,["Ada","Kit"])
						for phase in ["empty","parley","supper","second","result"]:
							g.enter(phase,false)
							await look(g,phase)
				for phase in ["signs","string"]:
					g.enter(phase,false)
					await look(g,phase)
	g.enter("roundup",false)
	g.herd.shake_loose(10,g.player)
	g.herd.shaken=1
	g.player=g.herd.lot[-1].p+Vector2(60,40)
	g.camera=g.cam_goal()
	await look(g,"shaken loose")
	g.enter("score",false)
	await look(g,"score after a hard ride")
	g.choose("practice_storm")
	await look(g,"stampede")
	for won in [true,false]:
		g.storm.held=won
		g.enter("calm",false)
		await look(g,"calm")
	for how in ["","turned","ran"]:
		for passed in [true,false]:
			g.s.stampede=how
			g.s.passed=passed
			for phase in ["incident","result"]:
				g.enter(phase,false)
				await look(g,phase+" "+how)
	for id in g.Rustle.SIGNS:
		g.enter("signs",false)
		g.say(g.Rustle.SIGNS[id].text)
		await look(g,"sign "+id)
	for phase in ["drive","watch","tracks","chase","roundup"]:
		g.enter(phase,false)
		await look(g,phase)
		if g.ranging():
			g.popup("chart")
			await look(g,"chart")
	for a in [g.music,g.fx,g.hoof]:a.stop()
	await create_timer(0.4).timeout
	g.queue_free()
	await process_frame
	print("Layout failures: ",failures)
	quit(1 if failures else 0)

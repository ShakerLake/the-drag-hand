extends SceneTree
const Herd=preload("res://src/herd.gd")
var failures=0

func check(ok,label):
	if not ok:
		push_error(label)
		failures+=1

func _initialize():
	var away = Vector2(65,555)
	var trial=Herd.new()
	trial.setup("drive")
	trial.lot[0].p=Vector2(826,219)
	trial.tick(1.0/60,trial.lot[0].p,0)
	check(trial.in_pen()==0,"longitude alone cannot return a stray")
	check(Herd.bound(Vector2(835,219),Vector2(798,219))==Vector2(835,219),"free movement around pasture")
	for start in [Vector2(780,357),Vector2(952,222),Vector2(977,530)]:
		var h=Herd.new()
		h.setup("drive")
		h.lot[0].p=start
		h.tick(1.0/60,start,0)
		for t in 240:h.tick(1.0/60,away,0)
		check(h.lot[0].home and h.in_pen()==1,"stray should settle from "+str(start))
		check(not h.lot[0].worked,"free movement should not grant credit")
	for kind in ["watch","drive","roundup"]:
		var h=Herd.new()
		h.setup(kind)
		for t in 300:h.tick(1.0/60,away,0)
		check(h.in_pen()==0,kind+" needs intervention")
		if kind=="watch":
			check(h.bound_rider(Herd.MAP_SIZE)==Herd.AREA.end,"watch bounds")
			check(h.nearest(away)>=0,"watch strays known")
		else:
			for a in h.lot:h.tick(1.0/60,a.p,0)
		for t in 5500:
			if h.in_pen()==h.total(): break
			if h.helped<0:h.call_hand(away)
			h.tick(0.1,away,0)
		check(h.in_pen()==h.total(),kind+" all returned with help")
		var used=[]
		for a in h.lot:
			if not a.home:continue
			var berth=a.slot if h.column else a.spot
			check((h.column!=null or a.spot in Herd.GRAZING) and berth not in used,"unique place in the herd")
			used.append(berth)
	# The herd walks on, carries its strays along and halts at the water.
	var march=Herd.new()
	march.setup("drive",3)
	var began=march.herd_spots().duplicate()
	march.lot[0].p=began[10]+Vector2(0,40)
	march.tick(1.0/60,march.lot[0].p,0)
	march.tick(1.0/60,away,0)
	check(march.lot[0].home,"stray falls in")
	var joined_at=march.lot[0].p
	for t in 60*20:march.tick(1.0/60,away,0)
	check(began[0].distance_to(march.herd_spots()[0])>200,"herd leaves the rider behind")
	check(joined_at.distance_to(march.lot[0].p)>180,"returned stray walks with the herd")
	check(march.closest_grazer(march.lot[0].p).distance_to(march.lot[0].p)<90,"and stays in it")
	for i in [1,2]:check(not march.lot[i].home and not march.lot[i].seen,"passing herd does not solve the search")
	for t in 60*240:march.tick(1.0/60,away,0)
	check(not march.column.walking(),"halts at the water")
	for q in march.herd_spots():check(Rect2(Vector2.ZERO,Herd.MAP_SIZE).grow(-40).has_point(q),"halts inside the range")
	check(march.in_pen()==1,"the search is still yours")
	var bedded=Herd.new()
	bedded.setup("watch")
	for t in 200:bedded.tick(1.0/60,away,0)
	check(bedded.herd_spots()==Herd.MAIN,"night herd stays put")
	# Dropouts leave the line unseen, stay put and need a push.
	for kind in ["drive","roundup"]:
		var h=Herd.new()
		h.setup(kind,9)
		var twin=Herd.new()
		twin.setup(kind,9)
		check(h.falls==twin.falls and h.falls.size()==(2 if kind=="drive" else 6),"repeatable dropouts")
		var head=h.column.cattle.size()
		for t in 60*40:h.tick(1.0/60,away,0)
		check(h.dropped()==1 and h.column.cattle.size()==head-1,"one leaves the line, none is invented")
		var d=h.lot[-1]
		check(d.drop and not d.seen and not d.home and h.nearest(away)==-1,"no marker for what nobody saw")
		check(h.total()==(3 if kind=="drive" else 12) and h.in_pen()==0,"strays counted apart")
		for t in 60*6:h.tick(1.0/60,d.p+Vector2(120,0),0)
		check(d.seen and not d.home,"it will not rejoin by itself")
		for t in 60*60:
			if d.home:break
			h.tick(1.0/60,d.p+h.goal(d.p).direction_to(d.p)*44,60)
		check(d.home and h.brought_up()==1 and h.in_pen()==0 and not h.qualified(),"pushed back into line")
	var sent=Herd.new()
	sent.setup("drive",9)
	for t in 60*40:sent.tick(1.0/60,away,0)
	sent.tick(1.0/60,sent.lot[-1].p,0)
	check(sent.call_hand(sent.lot[-1].p),"a hand can fetch one")
	for t in 60*90:sent.tick(1.0/60,away,0)
	check(sent.brought_up()==1 and not sent.lot[3].worked,"and it is not your work")
	# Herd cattle answer to riders. A walk parts them, a gallop scatters them, and they settle again.
	for kind in ["drive","watch"]:
		var results=[]
		for speed in [60,157]:
			var h=Herd.new()
			h.setup(kind,3)
			if h.column:h.column.pace=0
			h.falls.clear()
			h.tick(1.0/60,away,0)
			var rest_at=h.herd_spots().duplicate()
			var from=rest_at[8]-Vector2(150,0)
			for t in int(300.0/speed*60):h.tick(1.0/60,from+Vector2(speed*t/60.0,0),speed)
			var most=0.0
			var stirred=0
			for i in rest_at.size():
				var moved=rest_at[i].distance_to(h.herd_spots()[i])
				most=maxf(most,moved)
				if moved>8:stirred+=1
			results.append([most,stirred])
			check(h.scares==(1 if speed>115 else 0),"only a gallop spooks the herd %s %d"%[kind,h.scares])
			for t in 60*14:h.tick(1.0/60,away,0)
			for i in rest_at.size():check(rest_at[i].distance_to(h.herd_spots()[i])<14,"herd settles again")
		check(results[0][0]>12 and results[1][0]>results[0][0] and results[1][1]>results[0][1],"walk parts, gallop scatters %s %s"%[kind,results])
	var crowd=Herd.new()
	crowd.setup("drive",3)
	crowd.lot[0].p=crowd.column.points[9]+Vector2(0,50)
	crowd.lot[0].seen=true
	crowd.settle(crowd.lot[0])
	crowd.tick(1.0/60,away,0)
	var stood=crowd.lot[0].p
	for t in 20:crowd.tick(1.0/60,stood-Vector2(20,0),60)
	check(crowd.lot[0].p.distance_to(crowd.lot[0].base)>8 and crowd.lot[0].home,"returned strays react and stay in the herd")
	# Roundup: riding hard through the herd shakes one loose, and it has to come back.
	for kind in ["drive","roundup"]:
		for speed in [70,157]:
			var h=Herd.new()
			h.setup(kind,3)
			h.falls.clear()
			h.tick(1.0/60,away,0)
			var head=h.column.cattle.size()
			var from=h.column.points[12]-Vector2(170,0)
			for t in int(340.0/speed*60):h.tick(1.0/60,from+Vector2(speed*t/60.0,0),speed)
			check(h.shaken==(1 if kind=="roundup" and speed>115 else 0),"only a hard roundup gallop %s %d"%[kind,speed])
			if h.shaken==0:continue
			var r=h.lot[-1]
			check(h.column.cattle.size()==head-1 and h.total()==13 and r.seen and not r.drop,"it left the line and counts")
			for t in 60*5:h.tick(1.0/60,away,0)
			check(not r.home and r.p.distance_to(h.goal(r.p))>90,"it gets clear and stays out")
			for t in 60*40:
				if r.home:break
				h.tick(1.0/60,r.p+h.goal(r.p).direction_to(r.p)*44,60)
			check(r.home and h.in_pen()==1 and h.brought_up()==0,"pushed back in")
	var brush=Herd.new()
	brush.setup("roundup",3)
	brush.falls.clear()
	for t in 12:brush.tick(1.0/60,brush.column.points[12],157)
	for t in 60*4:brush.tick(1.0/60,away,0)
	check(brush.shaken==0,"a short burst is forgiven")
	for t in 60*90:brush.tick(1.0/60,brush.column.place(Vector2(200+sin(t/75.0)*190,0)),157)
	check(brush.shaken==Herd.SHAKE_LIMIT,"never more than four")
	# A bolter can be headed off. Standing still or trailing out of reach does not do it.
	for race in [true,false]:
		var h=Herd.new()
		h.setup("drive",4)
		h.falls.clear()
		var a=h.lot[2]
		a.seen=true
		var p=a.p+Vector2(30,10)
		h.stamina=50
		h.tick(1.0/60,p,157)
		check(a.alarm>0 and h.scares==1,"gallop bolts it")
		for t in 150:
			if h.cuts>0:break
			if race:p+=p.direction_to(a.p+a.flee*40+a.flee.orthogonal()*34)*157/60
			h.tick(1.0/60,p,157 if race else 0)
		check(h.cuts==(1 if race else 0) and (a.worked or not race),"race to its shoulder")
		if not race:continue
		check(h.stamina>50 and a.alarm==0,"second wind")
		var gap=a.p.distance_to(h.goal(a.p))
		for t in 60:h.tick(1.0/60,p,157)
		check(a.p.distance_to(h.goal(a.p))<gap-30 and h.scares==1,"it swings back for the herd")
	# One call moves a whole bunch.
	var gang=Herd.new()
	gang.setup("roundup",5)
	gang.falls.clear()
	for i in 4:
		gang.lot[i].seen=true
		gang.lot[i].p=Vector2(1500,1150)+Vector2(i%2*80,i/2*80)
	gang.lot[7].seen=true
	gang.lot[7].p=Vector2(2600,500)
	gang.call_hand(Vector2(1500,1150))
	check(gang.bunch().size()==4,"four in the bunch, not the far one")
	var set_out=[]
	for i in 4:set_out.append(gang.lot[i].p)
	for t in 60*14:gang.tick(1.0/60,away,0)
	for i in 4:check(gang.lot[i].home or gang.lot[i].p.distance_to(set_out[i])>60,"every one of them moves")
	for t in 60*60:gang.tick(1.0/60,away,0)
	for i in 4:check(gang.lot[i].home and not gang.lot[i].worked,"the whole bunch comes in")
	check(gang.helped==-1 and gang.assist_used==1 and not gang.lot[7].home,"one call, then back to the tail")
	var pick=Herd.new()
	pick.setup("roundup",5)
	pick.lot[0].seen=true
	pick.lot[8].seen=true
	var beside=pick.lot[8].p+Vector2(60,0)
	check(pick.call_hand(beside) and pick.helped==8,"call the hand to the steer beside you")
	print("Herd failures: ",failures)
	quit(1 if failures else 0)

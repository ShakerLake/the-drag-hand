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
			if h.in_pen()==h.lot.size(): break
			if h.helped<0:h.call_hand(away)
			h.tick(0.1,away,0)
		check(h.in_pen()==h.lot.size(),kind+" all returned with help")
		var used=[]
		for a in h.lot:
			if not a.home:continue
			var berth=a.slot if h.column else a.spot
			check((h.column!=null or a.spot in Herd.GRAZING) and berth not in used,"unique place in the herd")
			used.append(berth)
	# The herd walks on, carries its strays along and halts at the water.
	var march=Herd.new()
	march.setup("drive",3)
	var began=march.herd_spots()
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
	var pick=Herd.new()
	pick.setup("roundup",5)
	pick.lot[0].seen=true
	pick.lot[8].seen=true
	var beside=pick.lot[8].p+Vector2(60,0)
	check(pick.call_hand(beside) and pick.helped==8,"call the hand to the steer beside you")
	print("Herd failures: ",failures)
	quit(1 if failures else 0)

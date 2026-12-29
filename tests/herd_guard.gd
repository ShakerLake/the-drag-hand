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
			check(a.spot in Herd.GRAZING and a.spot not in used,"unique grazing area")
			used.append(a.spot)
	var pick=Herd.new()
	pick.setup("roundup",5)
	pick.lot[0].seen=true
	pick.lot[8].seen=true
	var beside=pick.lot[8].p+Vector2(60,0)
	check(pick.call_hand(beside) and pick.helped==8,"call the hand to the steer beside you")
	print("Herd failures: ",failures)
	quit(1 if failures else 0)

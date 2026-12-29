extends SceneTree
const Herd=preload("res://src/herd.gd")
var failures=0
func check(ok,label):
	if not ok:
		push_error(label)
		failures+=1
func _initialize():
	for kind in ["drive","roundup"]:
		for seed_id in range(1,25):
			var test=Herd.new()
			test.setup(kind,seed_id)
			var repeat=Herd.new()
			repeat.setup(kind,seed_id)
			var variant=Herd.new()
			variant.setup(kind,seed_id+1)
			check(test.lot==repeat.lot and test.lot!=variant.lot,"repeatable layouts")
			check(test.lot.size()==(3 if kind=="drive" else 12),"search count")
			test.tick(1.0/60,Herd.START,0)
			check(test.nearest(Herd.START)==-1 and not test.call_hand(Herd.START),"no initial assistance")
			for i in test.lot.size():
				var a=test.lot[i]
				check(not a.seen and a.p.distance_to(Herd.START)>400,"hidden at spawn")
				check((a.p-Herd.SEARCH[i]).abs().length()<=100,"inside hinted region")
				check(test.bound_rider(a.p)==a.p,"accessible")
			for a in test.lot:
				check(a.trail.size()>2,"tracks to follow")
				var turns=[]
				for mark in a.trail:
					check(mark.p.distance_to(a.p)>=Herd.TRAIL_GAP-60,"tracks stop short of the steer")
					turns.append(mark.p.direction_to(a.p).angle_to(Vector2.from_angle(mark.a)))
				check(a.trail.size()<8 or turns.any(func(v):return absf(v)>0.15),"tracks bend instead of pointing at the steer")
			var target=test.lot[0].p
			test.tick(1.0/60,target+Vector2(281,0),0)
			check(not test.lot[0].seen,"outside sight")
			test.tick(1.0/60,target+Vector2(280,0),0)
			test.tick(1.0/60,Herd.START,0)
			check(test.nearest(Herd.START)==0 and test.call_hand(Herd.START) and test.helped==0,"discovery persists")
	print("Search failures: ",failures)
	quit(1 if failures else 0)

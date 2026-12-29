extends RefCounted
## The herd on the move. A strung-out column walks a worn trail and halts to water at its end.
## Positions only. herd.gd decides who has joined, trail.gd draws.
const Nerves = preload("res://src/nerves.gd")
const POINT = Vector2(-66,8)
const FLANK = Vector2(190,124)
const HALT = Vector2(2985,1790)
const ROUTE = [Vector2(-60,120),Vector2(300,165),Vector2(700,345),Vector2(1140,440),
	Vector2(1600,640),Vector2(2020,760),Vector2(2420,860),Vector2(2560,1130),
	Vector2(2480,1400),Vector2(2590,1690),HALT,Vector2(3260,1800)]
const HEAD = 24
const ROW = 17.0
const LENGTH = HEAD*ROW
static var line: Curve2D
var front = 0.0
var last = 0.0
var pace = 0.0
var cattle = []
# Worked out once per step. Strays, chart and drawing all read it.
var points = []
var coats = []
var beasts = []

static func trail() -> Curve2D:
	if line == null:
		line = Curve2D.new()
		line.bake_interval = 8
		for i in ROUTE.size():
			var lean = (ROUTE[mini(i+1,ROUTE.size()-1)]-ROUTE[maxi(i-1,0)])/6.0
			line.add_point(ROUTE[i],-lean,lean)
	return line

func _init(speed: float = 21.0):
	pace = speed
	front = trail().get_closest_offset(Vector2(1140,440))
	last = trail().get_closest_offset(HALT)
	for i in HEAD:
		cattle.append(Vector2(i*ROW,[-34,12,38,-10][i%4]+(i*7)%9-4))
		coats.append([0,1,2,0,21,2,1,0,22,2,1,0][(i*5)%12])
		beasts.append(Nerves.calm())
	points = cattle.map(place)

func remove(i: int):
	cattle.remove_at(i)
	points.remove_at(i)
	coats.remove_at(i)
	beasts.remove_at(i)

func walking() -> bool:
	return front < last

# Walk on, then let every animal react to the riders around it. True if a gallop spooked any.
func tick(dt: float, riders: Array = []) -> bool:
	front = minf(last,front+pace*dt)
	var spooked = false
	for i in cattle.size():
		var base = place(cattle[i])
		if Nerves.feel(beasts[i],base,riders,dt,i*1.7): spooked = true
		points[i] = base+beasts[i].o
	if spooked: Nerves.spread(beasts,points)
	return spooked

func heading(along: float) -> Vector2:
	var d = maxf(front-along,1)
	return trail().sample_baked(d-1).direction_to(trail().sample_baked(d+6))

# A slot is distance back from the leader and distance to one side.
func place(slot: Vector2) -> Vector2:
	var side = heading(slot.x).orthogonal()
	return trail().sample_baked(maxf(front-slot.x,0))+side*(slot.y+sin((front-slot.x)*0.03+slot.x)*4)

func spots() -> Array:
	return points

func nearest(pos: Vector2) -> Vector2:
	var best = points[0]
	for p in points:
		if pos.distance_squared_to(p) < pos.distance_squared_to(best): best = p
	return best

# Returning strays take a free place along the edges or fall in at the tail.
func open_slot(pos: Vector2, taken: Array) -> Vector2:
	var best = Vector2(LENGTH+20,0)
	var close = INF
	for k in 21:
		for side in [-68,68]:
			var slot = Vector2(k*28,side if k*28 < LENGTH else side*0.35)
			var d = place(slot).distance_squared_to(pos)
			if slot in taken or d >= close: continue
			best = slot
			close = d
	return best

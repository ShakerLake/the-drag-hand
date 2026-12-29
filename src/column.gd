extends RefCounted
## The herd on the move. A strung-out column walks a worn trail and halts to water at its end.
## Positions only. herd.gd decides who has joined, trail.gd draws.
const ROUTE = [Vector2(-60,120),Vector2(300,165),Vector2(700,345),Vector2(1140,440),
	Vector2(1600,640),Vector2(2170,725),Vector2(2650,1000),Vector2(2960,1240),Vector2(3260,1390)]
const HEAD = 24
const ROW = 17.0
const LENGTH = HEAD*ROW
const HALT = 2960.0
static var line: Curve2D
var front = 0.0
var last = 0.0
var pace = 0.0
var cattle = []
# Worked out once per step. Strays, chart and drawing all read it.
var points = []
var coats = []

static func trail() -> Curve2D:
	if line == null:
		line = Curve2D.new()
		line.bake_interval = 8
		for i in ROUTE.size():
			var lean = (ROUTE[mini(i+1,ROUTE.size()-1)]-ROUTE[maxi(i-1,0)])/6.0
			line.add_point(ROUTE[i],-lean,lean)
	return line

func _init(speed: float = 13.0):
	pace = speed
	front = trail().get_closest_offset(Vector2(1140,440))
	last = trail().get_closest_offset(Vector2(HALT,1240))
	for i in HEAD:
		cattle.append(Vector2(i*ROW,[-34,12,38,-10][i%4]+(i*7)%9-4))
		coats.append([0,1,2,0,21,2,1,0,22,2,1,0][(i*5)%12])
	points = cattle.map(place)

func remove(i: int):
	cattle.remove_at(i)
	points.remove_at(i)
	coats.remove_at(i)

func walking() -> bool:
	return front < last

func tick(dt: float):
	if not walking(): return
	front = minf(last,front+pace*dt)
	points = cattle.map(place)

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

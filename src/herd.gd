extends RefCounted
## Deterministic, graphics-independent herd. A steer belongs to exactly one lot.
const Nerves = preload("res://src/nerves.gd")
const Column = preload("res://src/column.gd")
# Night camp keeps the herd bedded down here. By day it walks. See column.gd.
# Locations shared by the simulation, the world renderer and the trail map.
const CENTER = Vector2(960,364)
const MAIN = [
	Vector2(902,362), Vector2(942,314), Vector2(952,404),
	Vector2(962,359), Vector2(985,274), Vector2(1004,381),
	Vector2(1016,326), Vector2(1020,433), Vector2(1065,355)
]
# Each returning steer finds open grazing space at the edge of the bunch.
const GRAZING = [
	Vector2(851,359), Vector2(891,303), Vector2(899,423),
	Vector2(855,400), Vector2(842,315), Vector2(926,258),
	Vector2(960,462), Vector2(837,456), Vector2(867,262),
	Vector2(1058,286), Vector2(1064,401), Vector2(906,477)
]
const AREA = Rect2(62,212,1028,350)
const MAP_SIZE = Vector2(3200,1920)
const START = Vector2(1100,600)
const SIGHT = 280
# Initial three are also the opening drive. Keep the seeded search within
# each area so the directions given by riders stay valid.
const SEARCH = [
	Vector2(550,790), Vector2(2180,440), Vector2(1710,1460),
	Vector2(395,325), Vector2(460,1430), Vector2(1040,1660),
	Vector2(1370,1090), Vector2(1530,310), Vector2(2160,1020),
	Vector2(2700,630), Vector2(2810,1530), Vector2(2290,1640)
]
const MARGIN = Vector2(34,55)
const STOCK_MARGIN = Vector2(104,125)
var lot = []
var column = null
# The bedded night herd, animal by animal.
var beds = []
var bed_spots = []
# Who rides with you: 1 Kit, 2 Nell, 3 Tom. The other two hold their places by the herd.
var partner = 2
var ruffled = 0.0
# Roundup only. Half a second of hard riding inside the herd shakes one animal loose.
const SHAKE = 0.5
const SHAKE_LIMIT = 4
const BOLT = 2.6
const CUT_BONUS = 18
# Bolting stock you headed off at a gallop.
var cuts = 0
var drain = 14.0
var pounding = 0.0
var shaken = 0
var shake_rest = 0.0
# Times when an animal slows and falls out of the walking line.
var falls = []
var helped = -1
var helper = Vector2(657,253)
var recovery=9.0
var tired = false
var stamina = 100.0
var scares = 0
var elapsed = 0.0
var mode = "drive"
var bolt_range = 39.0
var winded = false
var assist_used = 0

func setup(kind, layout=1):
	mode = kind
	column = Column.new(21.0 if kind == "drive" else 15.0) if kind != "watch" else null
	if column: helper = column.place(Vector2(Column.LENGTH+70,46))
	lot.clear()
	helped = -1
	if column == null: helper = Vector2(657,253)
	var spots = []
	if kind == "watch":
		spots = [Vector2(619,372),Vector2(710,294)]
		helper = Vector2(427,280)
	else:
		var rng = RandomNumberGenerator.new()
		rng.seed = int(layout)
		var count = SEARCH.size() if kind == "roundup" else 3
		for i in count:
			spots.append(SEARCH[i] + Vector2(rng.randi_range(-70,70),rng.randi_range(-70,70)))
	for i in spots.size():
		lot.append({"p":spots[i],"v":Vector2.ZERO,"coat":3 if i==2 else i%3,
			"facing":1,"alarm":0.0,"urge":0.0,"home":false,"worked":false,
			"stride":0.0,"seen":kind=="watch","drop":false,"loose":false,"flee":Vector2.ZERO,"lag":0.0,"turned":0.0,"beast":Nerves.calm()})

	falls.clear()
	if kind != "watch":
		var chance = RandomNumberGenerator.new()
		chance.seed = int(layout)*17+5
		for i in (2 if kind == "drive" else 6):
			falls.append((26.0+i*46 if kind == "drive" else 30.0+i*34)+chance.randf_range(0,10))
		for i in lot.size():
			lot[i].trail = lay_trail(lot[i].p, int(layout)*31+i)

# Prints stay where the steer left them. It wandered off from the herd, so the
# trail runs from that side with bends. It leads into an area and stops short.
const TRAIL_GAP = 96
static func lay_trail(end, seed_id):
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_id
	var prints = []
	var bend = rng.randf_range(0.5,0.9)*(1 if rng.randi()%2 else -1)
	var out = end.direction_to(CENTER)
	var side = out.orthogonal()
	var last = end
	for j in 18:
		var along = TRAIL_GAP+j*34
		var p = end+out*along+side*sin(along*0.0085)*bend*130
		if p.distance_to(CENTER) < 190: break
		prints.append({"p":p.clamp(MARGIN,MAP_SIZE-MARGIN),"a":(last-p).angle()})
		last = p
	return prints

func bound_rider(pos):
	if mode == "watch": return bound(pos,pos)
	return pos.clamp(MARGIN, MAP_SIZE-MARGIN)

# Strays decide when the ride is over. Dropouts are counted on their own.
func in_pen():
	var n = 0
	for a in lot:
		if a.home and not a.drop: n += 1
	return n

func total():
	return lot.filter(func(a):return not a.drop).size()

func dropped():
	return lot.filter(func(a):return a.drop).size()

func brought_up():
	return lot.filter(func(a):return a.drop and a.home).size()

# Someone from the back of the line stops keeping up. No marker and no chart dot
# until a rider is close enough to see it.
func fall_out():
	var i = column.cattle.size()-1-(dropped()*3)%6
	var slot = column.cattle[i]
	var p = column.points[i]
	var coat = column.coats[i]
	column.remove(i)
	lot.append({"p":p,"v":Vector2.ZERO,"coat":coat,"facing":1,"alarm":0.0,"urge":0.0,"home":false,
		"worked":false,"stride":0.0,"seen":false,"drop":true,"loose":false,"flee":Vector2.ZERO,"lag":4.0,"turned":0.0,"trail":[],"slot":slot,"beast":Nerves.calm()})

# Count time spent galloping among the cattle. Brushing past the edge is forgiven.
func pound(dt,pos,speed):
	shake_rest = maxf(0,shake_rest-dt)
	if mode != "roundup" or column == null: return
	var close = -1
	var inside = 0
	for i in column.points.size():
		var d = pos.distance_to(column.points[i])
		if d < 94: inside += 1
		if close < 0 or d < pos.distance_to(column.points[close]): close = i
	if speed > Nerves.HOT and inside >= 2: pounding += dt
	else: pounding = maxf(0,pounding-dt*0.5)
	if pounding < SHAKE or shake_rest > 0 or shaken >= SHAKE_LIMIT: return
	pounding = 0.0
	shake_rest = 12.0
	shaken += 1
	shake_loose(close,pos)

# It runs clear of the herd in plain sight. The roundup is not over until it is back.
func shake_loose(i,pos):
	var p = column.points[i]
	var side = column.heading(column.cattle[i].x).orthogonal()
	var out = (side if (p-pos).dot(side) >= 0 else -side)
	var coat = column.coats[i]
	column.remove(i)
	lot.append({"p":p,"v":out*90,"coat":coat,"facing":1,"alarm":BOLT,"urge":2.6,"home":false,
		"worked":false,"stride":0.0,"seen":true,"drop":false,"loose":true,"flee":out,"lag":0.0,"turned":0.0,"trail":[],"slot":Vector2.ZERO,"beast":Nerves.calm()})

func qualified():
	var n = 0
	for a in lot:
		if a.home and a.worked and not a.drop: n += 1
	return n >= 2 and not tired

func nearest(pos):
	var best = -1
	for i in lot.size():
		if lot[i].home or not lot[i].seen: continue
		if best == -1 or pos.distance_squared_to(lot[i].p)<pos.distance_squared_to(lot[best].p):
			best = i
	return best

# Send the hand to the steer the rider is working, the same one the gold arrow marks.
func call_hand(pos):
	if helped >= 0: return false
	helped = nearest(pos)
	if helped >= 0:
		assist_used += 1
	return helped >= 0

# The hand works every loose animal in sight around the one you sent them to.
func bunch():
	if helped < 0: return []
	var out = [helped]
	for i in lot.size():
		var a = lot[i]
		if i != helped and a.seen and not a.home and a.p.distance_to(lot[helped].p) < 230: out.append(i)
	return out

# Everyone on horseback near the herd.
func riders(pos,speed):
	var out = [Nerves.rider(pos,speed),Nerves.hand(helper)]
	if column:
		if partner != 3: out.append(Nerves.hand(column.place(Column.POINT)))
		if partner != 1: out.append(Nerves.hand(column.place(Column.FLANK)))
	return out

# Herd cattle and returned strays answer to every rider.
func jostle(dt,around):
	var spooked = false
	if column: spooked = column.tick(dt,around)
	else:
		if beds.is_empty():
			for q in MAIN:
				beds.append(Nerves.calm())
				bed_spots.append(q)
		for i in MAIN.size():
			if Nerves.feel(beds[i],MAIN[i],around,dt,i*1.7): spooked = true
			bed_spots[i] = MAIN[i]+beds[i].o
		if spooked: Nerves.spread(beds,bed_spots)
	for i in lot.size():
		var a = lot[i]
		if not a.home: continue
		if column: a.spot = column.place(a.slot)
		var step = a.base.move_toward(a.spot,dt*62)
		if absf(step.x-a.base.x)>0.1:a.facing=sign(step.x-a.base.x)
		a.stride += a.base.distance_to(step)
		a.base = step
		if Nerves.feel(a.beast,a.base,around,dt,i*2.3+0.8): spooked = true
		a.p = a.base+a.beast.o
	ruffled = maxf(0,ruffled-dt)
	if spooked and ruffled == 0:
		ruffled = 5.0
		scares += 1

func gait(dt,want):
	if winded and stamina > 35: winded = false
	if want and not winded:
		stamina = maxf(0,stamina-drain*dt)
		if stamina == 0:
			tired = true
			winded = true
		return 157.0
	stamina = minf(100,stamina+recovery*dt)
	return 88.0

static func bound(p,_old):
	return p.clamp(AREA.position,AREA.end)

func herd_spots():
	if column: return column.spots()
	return bed_spots if not bed_spots.is_empty() else MAIN

# Where a stray should be pushed right now: the closest animal in the herd.
func goal(p):
	return closest_grazer(p)

func closest_grazer(p):
	if column: return column.nearest(p)
	var best = herd_spots()[0]
	for q in herd_spots():
		if p.distance_squared_to(q) < p.distance_squared_to(best):
			best = q
	return best

func settle(a):
	if column:
		var taken = []
		for other in lot:
			if other.home: taken.append(other.slot)
		a.home = true
		a.base = a.p
		a.slot = column.open_slot(a.p,taken)
		a.spot = column.place(a.slot)
		a.v = Vector2.ZERO
		return
	var spot = Vector2.ZERO
	var best = INF
	for q in GRAZING:
		var distance = a.p.distance_squared_to(q)
		if distance >= best: continue
		var free = true
		for other in lot:
			if other.home and other.spot == q:
				free = false
				break
		if free:
			spot = q
			best = distance
	a.home = true
	a.base = a.p
	a.spot = spot
	a.v = Vector2.ZERO

func tick(dt,pos,speed):
	elapsed += dt
	var around = riders(pos,speed)
	jostle(dt,around)
	pound(dt,pos,speed)
	if column and column.walking() and not falls.is_empty() and elapsed >= falls[0]:
		falls.pop_front()
		fall_out()
	var dest = column.place(Vector2(Column.LENGTH+70,46)) if column else Vector2(440,308)
	var gang = bunch()
	if helped>=0:
		# Ride behind whoever is hanging back the most, so the whole bunch moves.
		var rear = lot[helped]
		for i in gang:
			if lot[i].p.distance_to(goal(lot[i].p)) > rear.p.distance_to(goal(rear.p)): rear = lot[i]
		dest = rear.p - rear.p.direction_to(goal(rear.p))*52
	helper = helper.move_toward(dest,dt*(125 if helped>=0 else 109))
	for i in lot.size():
		var a = lot[i]
		if a.home: continue
		var away = a.p-pos
		var dist = away.length()
		if not a.seen:
			if dist > SIGHT: continue
			a.seen = true
		var power = clampf((101-dist)/58,0,1)
		var vec = away.normalized()
		var neighbor = closest_grazer(a.p)
		var aim = a.p.direction_to(neighbor)
		var aid = i in gang and helper.distance_to(a.p)<150
		if dist < 71 and speed > 1 and aim.dot(vec) > 0.2 and not (a.loose and a.alarm > 0): a.worked = true
		if power > 0.08 and speed>1 or aid: a.urge = 1.6
		else: a.urge = maxf(0,a.urge-dt)
		if dist<bolt_range and speed>115 and a.alarm<=0 and a.turned<=0:
			a.alarm = BOLT
			a.flee = (vec+Vector2(0,0.4 if i%2 else -0.4)).normalized()
			scares+=1
		# Gallop up level with a runaway's shoulder and it swings back for home.
		elif a.alarm>0.3 and a.alarm<BOLT-0.6 and speed>Nerves.HOT and dist<84 and a.flee.dot(vec)<-0.15:
			a.alarm = 0.0
			a.turned = 1.6
			a.worked = true
			cuts += 1
			stamina = minf(100,stamina+CUT_BONUS)
		a.alarm = maxf(0,a.alarm-dt)
		var steer = Vector2.ZERO
		if a.urge>0:
			steer = aim*33*a.urge/1.6
			if power>0:
				steer += (vec*0.78+aim*0.22)*power*66
			if aid: steer = aim*86
			if a.alarm>0.65 and not aid:
				# It runs one way and tires, so a fast rider can get round it.
				steer = a.flee*(108+19*a.alarm)
		if a.turned>0:
			a.turned = maxf(0,a.turned-dt)
			steer = aim*118
		# When they recognize the bunch, let the rider fall back.
		var gap = a.p.distance_to(neighbor)
		# A tired one will not rejoin by itself. Someone has to push it.
		var willing = not (a.drop or a.loose) or a.worked or aid
		if a.lag>0:
			a.lag -= dt
			if a.urge==0: steer = a.p.direction_to(neighbor)*5
		if gap<144 and a.alarm<0.65 and willing:
			var pull = clampf((160-gap)/96,0.24,0.95)
			steer = steer.lerp(a.p.direction_to(neighbor)*78,pull)
		# Loose stock gives other riders room too.
		if not aid:
			for k in range(1,around.size()):
				var berth = a.p-around[k].p
				if berth.length()<around[k].reach: steer += berth.normalized()*(1-berth.length()/around[k].reach)*70
		# Short-range separation. A moving neighbor draws strays along gently.
		for other in lot:
			if not other.seen or other.home or other==a: continue
			var diff = a.p-other.p
			var r = diff.length()
			if r<39: steer += diff.normalized()*(39-r)*2.2
			elif r<94 and other.v.length()>30 and a.urge>0:
				steer += other.v.limit_length(60)*0.13 - diff.normalized()*5
		if mode == "watch":
			if a.p.y < 258: steer.y = maxf(steer.y,(258-a.p.y)*1.4)
			if a.p.y > 518: steer.y = minf(steer.y,(518-a.p.y)*1.4)
		a.v = a.v.lerp(steer,1-exp(-dt*6.7))
		a.p += a.v*dt
		if mode == "watch":
			a.p.x = clampf(a.p.x,120,1070)
			a.p.y = clampf(a.p.y,231,538)
		else:
			# Leave room for the rider behind a stray at every edge.
			a.p = a.p.clamp(STOCK_MARGIN, MAP_SIZE-STOCK_MARGIN)
		a.stride += a.v.length()*dt
		if abs(a.v.x)>6: a.facing = sign(a.v.x)
		if a.p.distance_squared_to(neighbor) <= 60*60 and willing:
			settle(a)
			if helped==i:
				# Stay with the job until the bunch is in.
				helped = -1
				for k in gang:
					if not lot[k].home and (helped<0 or helper.distance_to(lot[k].p)<helper.distance_to(lot[helped].p)): helped = k

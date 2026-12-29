extends RefCounted
## Deterministic, graphics-independent herd. A steer belongs to exactly one lot.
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
var lot = []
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

func setup(kind):
	mode = kind
	var spots = [Vector2(268,365),Vector2(390,299),Vector2(487,437)]
	if kind == "watch":
		spots = [Vector2(619,372),Vector2(710,294)]
		helper = Vector2(427,280)
	elif kind == "roundup":
		spots.clear()
		for i in 12:
			spots.append(Vector2(225+(i/3)*98+(i%3)*17,278+(i%3)*85+sin(i)*18))
	for i in spots.size():
		lot.append({"p":spots[i],"v":Vector2.ZERO,"coat":3 if i==2 else i%3,"facing":1,"alarm":0.0,"urge":0.0,"home":false,"worked":false,"stride":0.0})

func in_pen():
	var n = 0
	for a in lot:
		if a.home: n += 1
	return n

func qualified():
	var n = 0
	for a in lot:
		if a.home and a.worked: n += 1
	return n >= 2 and not tired

func nearest(pos):
	var best = -1
	for i in lot.size():
		if lot[i].home: continue
		if best == -1 or pos.distance_squared_to(lot[i].p)<pos.distance_squared_to(lot[best].p):
			best = i
	return best

func call_hand():
	if helped >= 0: return false
	var far = 9999.0
	for i in lot.size():
		if not lot[i].home and lot[i].p.x < far:
			helped = i
			far = lot[i].p.x
	if helped >= 0:
		assist_used += 1
	return helped >= 0

func gait(dt,want):
	if winded and stamina > 35: winded = false
	if want and not winded:
		stamina = maxf(0,stamina-14*dt)
		if stamina == 0:
			tired = true
			winded = true
		return 157.0
	stamina = minf(100,stamina+recovery*dt)
	return 88.0

static func bound(p,_old):
	return p.clamp(AREA.position,AREA.end)

static func closest_grazer(p):
	var best = MAIN[0]
	for q in MAIN:
		if p.distance_squared_to(q) < p.distance_squared_to(best):
			best = q
	return best

func settle(a):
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
	a.spot = spot
	a.v = Vector2.ZERO

func tick(dt,pos,speed):
	elapsed += dt
	var dest = Vector2(774,447) if mode!="watch" else Vector2(440,308)
	if helped>=0:
		var b = lot[helped]
		dest = b.p - b.p.direction_to(CENTER)*52
	helper = helper.move_toward(dest,dt*109)
	for i in lot.size():
		var a = lot[i]
		if a.home:
			var step = a.p.move_toward(a.spot,dt*52)
			if absf(step.x-a.p.x)>0.1:a.facing=sign(step.x-a.p.x)
			a.stride += a.p.distance_to(step)
			a.p = step
			continue
		var away = a.p-pos
		var dist = away.length()
		var power = clampf((101-dist)/58,0,1)
		var vec = away.normalized()
		var aim = a.p.direction_to(CENTER)
		var aid = helped==i and helper.distance_to(a.p)<76
		if dist < 71 and speed > 1 and aim.dot(vec) > 0.2: a.worked = true
		if power > 0.08 and speed>1 or aid: a.urge = 1.6
		else: a.urge = maxf(0,a.urge-dt)
		if dist<bolt_range and speed>115 and a.alarm<=0:
			a.alarm = 1.65
			scares+=1
		a.alarm = maxf(0,a.alarm-dt)
		var steer = Vector2.ZERO
		if a.urge>0:
			steer = aim*33*a.urge/1.6
			if power>0:
				steer += (vec*0.78+aim*0.22)*power*66
			if aid: steer = aim*86
			if a.alarm>0.65 and not aid:
				steer = (vec+Vector2(0,0.55 if i%2 else -0.55)).normalized()*144
		# When they recognize the bunch, let the rider fall back.
		var neighbor = closest_grazer(a.p)
		var gap = a.p.distance_to(neighbor)
		if gap<144 and a.alarm<0.65:
			var pull = clampf((160-gap)/96,0.24,0.95)
			steer = steer.lerp(a.p.direction_to(neighbor)*78,pull)
		# Short-range separation. A moving neighbor draws strays along gently.
		for other in lot:
			if other.home or other==a: continue
			var diff = a.p-other.p
			var r = diff.length()
			if r<39: steer += diff.normalized()*(39-r)*2.2
			elif r<94 and other.v.length()>30 and a.urge>0:
				steer += other.v.limit_length(60)*0.13 - diff.normalized()*5
		if a.p.y < 258: steer.y = maxf(steer.y,(258-a.p.y)*1.4)
		if a.p.y > 518: steer.y = minf(steer.y,(518-a.p.y)*1.4)
		a.v = a.v.lerp(steer,1-exp(-dt*6.7))
		a.p += a.v*dt
		a.p.x = clampf(a.p.x,120,1070)
		a.p.y = clampf(a.p.y,231,538)
		a.stride += a.v.length()*dt
		if abs(a.v.x)>6: a.facing = sign(a.v.x)
		if a.p.distance_squared_to(neighbor) <= 60*60:
			settle(a)
			if helped==i: helped=-1

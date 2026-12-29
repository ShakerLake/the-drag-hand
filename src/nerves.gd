extends RefCounted
## How herd cattle feel riders. Each animal keeps its place but gives ground around it.
## A walking horse parts them. A gallop makes them skitter, and fear jumps to neighbors.
const HOT = 115.0
const ROOM = 120.0

static func calm() -> Dictionary:
	return {"o":Vector2.ZERO,"v":Vector2.ZERO,"fear":0.0,"step":0.0}

static func rider(pos: Vector2, speed: float) -> Dictionary:
	var hot = speed > HOT
	return {"p":pos,"reach":94.0 if hot else 60.0,"force":2700.0 if hot else 1350.0,"hot":hot}

# Working hands ride quietly, so cattle only make room for them.
static func hand(pos: Vector2) -> Dictionary:
	return {"p":pos,"reach":46.0,"force":800.0,"hot":false}

# Returns true when a gallop frightened this animal.
static func feel(b: Dictionary, base: Vector2, riders: Array, dt: float, quirk: float) -> bool:
	var push = Vector2.ZERO
	var startled = false
	for r in riders:
		var away = base+b.o-r.p
		var near = 1-away.length()/r.reach
		if near <= 0: continue
		push += (away.normalized() if away.length() > 1 else Vector2.from_angle(quirk))*near*r.force
		if r.hot:
			startled = true
			b.fear = 1.0
	b.fear = maxf(0,b.fear-dt*0.42)
	var wild = b.fear > 0.3
	# Frightened cattle dart about and take their time coming back.
	if wild: push += Vector2.from_angle(quirk*2.4+b.fear*9)*b.fear*300
	b.v = ((b.v+(push-b.o*(3.2 if wild else 9.0))*dt)*exp(-dt*(2.6 if wild else 4.6))).limit_length(185)
	b.o = (b.o+b.v*dt).limit_length(ROOM)
	b.step += b.v.length()*dt
	if push == Vector2.ZERO and b.o.length() < 0.5 and b.v.length() < 2:
		b.o = Vector2.ZERO
		b.v = Vector2.ZERO
	return startled

static func spread(beasts: Array, spots: Array):
	for i in beasts.size():
		if beasts[i].fear < 0.8: continue
		for j in beasts.size():
			if beasts[j].fear < 0.5 and spots[i].distance_squared_to(spots[j]) < 56*56: beasts[j].fear = 0.62

# Moving away from a rider beats facing down the trail.
static func face(b: Dictionary, otherwise: Vector2) -> Vector2:
	return b.v if b.v.length() > 16 else otherwise

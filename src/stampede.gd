extends RefCounted
## Lightning on a wet watch. The herd runs east behind its leader. Ride up beside him and press,
## and he bends away from you. Keep pressing and the run winds into a circle and dies.
const Herd = preload("res://src/herd.gd")
const Nerves = preload("res://src/nerves.gd")
const COUNT = 22
const FAST = 113.0
const SLOW = 50.0
# About a circle and a half.
const NEED = TAU*1.55
const REACH = 172.0
const PATIENCE = 80.0
var bonus = false
var lead = Vector2.ZERO
var dir = Vector2.RIGHT
var speed = 0.0
var curve = 0.0
var turned = 0.0
var spin = 0
var pressing = 0.0
var time = 0.0
var flash = 0.0
var strike = 9.0
var strikes = 0
var path = []
var runners = []
var over_for = -1.0
var held = false
var calls = 1
var hand = Vector2.ZERO
var hand_push = 0.0
var hand_rest = 0.0
var best = 0

func begin(g):
	lead = Vector2(560,960)
	dir = Vector2.RIGHT
	speed = 70.0
	curve = 0.0
	turned = 0.0
	spin = 0
	pressing = 0.0
	time = 0.0
	flash = 1.0
	strike = 9.0
	strikes = 1
	over_for = -1.0
	held = false
	hand_push = 0.0
	hand_rest = 0.0
	path.clear()
	runners.clear()
	for i in 90: path.append(lead-Vector2(i*6,0))
	for i in COUNT:
		var back = 0.0 if i == 0 else 26.0+(i-1)*13.0
		var side = 0.0 if i == 0 else [-26,22,-48,46,4][i%5]+(i*11)%13-6.0
		runners.append({"back":back,"side":side,"p":lead+Vector2(-back,side),"v":Vector2.RIGHT*70,"step":i*17.0,"coat":3 if i == 0 else [0,1,2,0,21,1,22][i%7]})
	g.herd = Herd.new()
	g.herd.drain = 7.0
	g.herd.stamina = 100
	g.partner = g.Watch.plan(g.s).partner
	calls = 3 if g.trusted() else 1
	g.player = lead+Vector2(-330,70)
	hand = lead+Vector2(-360,-60)
	g.facing = Vector2.RIGHT
	g.herd.bed_spots = spots()
	g.cue("thunder")
	g.say("STAMPEDE! Gallop to the front and get beside the leader!",5)

func spots():
	return runners.map(func(r):return r.p)

func progress():
	return clampf(turned/NEED,0,1)

# How hard a rider leans on the leader, and which way he bends. Behind him does nothing.
func press(pos):
	var rel = pos-lead
	var right = dir.orthogonal()*-1
	var ahead = rel.dot(dir)
	var side = rel.dot(right)
	if rel.length() > REACH or ahead < -85: return 0.0
	var way = -signf(side) if absf(side) > 6 else (float(spin) if spin != 0 else 1.0)
	return way*clampf(1-(rel.length()-50)/(REACH-50),0.55,1)

func interact(g):
	if over_for >= 0: return
	if hand_push > 0 or hand_rest > 0: g.say(g.NAMES[g.partner-1]+" is riding hard. Give it a moment.",1.6)
	elif calls <= 0: g.say("Nobody left to call. It’s you and the leader.",2)
	else:
		calls -= 1
		hand_push = 4.5
		hand_rest = 9.0
		g.cue("call")
		g.say(g.NAMES[g.partner-1]+" swings up beside you to lean on them!",2.5)

func tick(g, dt, rider_speed):
	time += dt
	flash = maxf(0,flash-dt*1.6)
	hand_push = maxf(0,hand_push-dt)
	hand_rest = maxf(0,hand_rest-dt)
	if over_for >= 0:
		over_for += dt
		speed = move_toward(speed,0,dt*40)
	else:
		strike -= dt
		if strike <= 0:
			# Later strikes set you back a little and light up the whole herd.
			strike = 11.0
			strikes += 1
			flash = 1.0
			turned *= 0.9
			speed = minf(FAST*1.1,speed+16)
			g.cue("thunder")
			g.say("Lightning! They surge again. Stay with the leader.",2.2)
		var lean = press(g.player)
		if hand_push > 0:
			var way = signf(lean) if lean != 0 else float(spin)
			lean += way*0.5
		pressing = absf(lean)
		curve = lerpf(curve,clampf(lean,-1.3,1.3)*(0.62+progress()*0.75),1-exp(-dt*2.2))
		var bend = curve
		# The river and the brush turn them too, but that is not your doing.
		var edge = Rect2(240,260,3200,1400)
		if not edge.has_point(lead+dir*90):
			var home = lead.direction_to(Vector2(lead.x+200,960) if lead.x > 300 else Vector2(1600,960))
			bend += clampf(dir.angle_to(home),-1,1)*1.1
		dir = dir.rotated(bend*dt)
		if lean != 0:
			var way = int(signf(lean))
			if spin == 0: spin = way
			if way == spin: turned += absf(curve)*dt
			else:
				turned -= absf(curve)*dt*2
				if turned <= 0:
					turned = 0
					spin = way
		else: turned = maxf(0,turned-dt*0.1)
		speed = move_toward(speed,lerpf(FAST,SLOW,progress())*(0.94 if lean != 0 else 1.0),dt*34)
		if turned >= NEED: finish(g,true)
		elif lead.x > g.Land.river(lead.y)-70 or time > PATIENCE: finish(g,false)
	lead = (lead+dir*speed*dt).clamp(Herd.STOCK_MARGIN,Herd.MAP_SIZE-Herd.STOCK_MARGIN)
	if path[0].distance_to(lead) >= 6:
		path.push_front(lead)
		if path.size() > 90: path.pop_back()
	follow(g,dt,rider_speed)
	# Your partner keeps the far side honest, or comes round to yours when called.
	var right = dir.orthogonal()*-1
	var mine = signf((g.player-lead).dot(right))
	var goal = lead+dir*46+right*mine*66 if hand_push > 0 else lead-dir*150-right*(mine if mine != 0 else 1.0)*98
	hand = hand.move_toward(goal,dt*(205 if hand_push > 0 else 150))
	g.herd.bed_spots = spots()
	if over_for > 2.4: leave(g)

func follow(g, dt, rider_speed):
	var around = [Nerves.rider(g.player,minf(rider_speed,110)),Nerves.hand(hand)]
	for i in runners.size():
		var r = runners[i]
		if i == 0:
			r.v = dir*speed
			r.p = lead
		else:
			var at = path[mini(int(r.back/6),path.size()-1)]
			var past = path[mini(int(r.back/6)+3,path.size()-1)]
			var along = past.direction_to(at) if past != at else dir
			var want = at+along.orthogonal()*-r.side
			var v = (want-r.p)*2.6
			for q in around:
				var away = r.p-q.p
				if away.length() < q.reach: v += away.normalized()*(1-away.length()/q.reach)*150
			for j in runners.size():
				if j == i: continue
				var gap = r.p-runners[j].p
				if gap.length_squared() < 29*29 and gap != Vector2.ZERO: v += gap.normalized()*(29-gap.length())*4
			r.v = r.v.lerp(v.limit_length(maxf(40,speed*1.55)),1-exp(-dt*5))
			r.p = (r.p+r.v*dt).clamp(Herd.STOCK_MARGIN*0.7,Herd.MAP_SIZE-Herd.STOCK_MARGIN)
		r.step += r.v.length()*dt

func finish(g, won):
	held = won
	over_for = 0.0
	g.cue("gate" if won else "low")
	g.say("They’re milling! You turned them." if won else "The river stops them. Half the herd is scattered along the bank.",4)

func leave(g):
	if bonus:
		if held: best = roundi(time) if best == 0 else mini(best,roundi(time))
		g.enter("calm",false)
		return
	# One commit. The scene cannot be replayed for more trust.
	if g.s.stampede == "":
		g.s.stampede = "turned" if held else "ran"
		if held: g.s.tom += 1
	g.enter("incident")

func action(g, key):
	match key:
		"storm":
			bonus = true
			g.enter("stampede",false)
		"practice_storm":
			g.visiting = true
			g.run = g.Record.new()
			g.s = g.run.data
			g.s.merge({"tally":"cuff","nell":1,"kit":1,"helper":"Nell"},true)
			bonus = true
			g.enter("stampede",false)
		_: return false
	return true

func card(g):
	var again = [["Ride it again","storm"],["Back to title","title"] if g.visiting else ["Day one record","result"]]
	if held: g.card("The herd is milling","BELL OUTFIT    /    RAIN AND THUNDER",[
		"They wind round and round until they forget why they ran.",
		"Turned in %d seconds    •    Best %d    •    Lightning %d"%[roundi(time),best,strikes],
		"“That’s the job,” says Tom, breathing hard. “All of it.”"],again,11)
	else: g.card("Scattered to the river","BELL OUTFIT    /    RAIN AND THUNDER",[
		"The river turned them, not you. It’ll be a long morning.",
		"Get level with the leader and stay on one side of him.",
		"Swapping sides unwinds the turn. Lean, and keep leaning."],again,11)

func actors(g):
	var out = []
	for r in runners: out.append([r.p,r.coat,r.step*1.1,r.v if r.v.length() > 6 else dir])
	out.append([hand,4+g.partner,time*110 if over_for < 0 else 0.0,dir])
	return out

func over(g):
	if over_for >= 0: return
	var p = g.screen(lead)
	if Rect2(20,70,600,230).has_point(p):
		g.arrow(p-Vector2(0,36+sin(g.clock*6)*2),g.GOLD)
		# Show where leaning works: level with him, on either flank.
		if g.guide and pressing == 0:
			var right = dir.orthogonal()*-1
			for side in ([-1,1] if spin == 0 else [-spin]):
				g.draw_arc(p+dir*24+right*side*62,11+sin(g.clock*5)*2,0,TAU,20,Color("fff6c9fa"),1)
	else: g.point_to(lead,g.GOLD)
	# The circle closes above the leader as the herd winds in.
	if turned > 0.05:
		var c = p-Vector2(0,58)
		g.draw_arc(c,10,0,TAU,24,Color("21162acc"),5)
		g.draw_arc(c,10,-PI/2,-PI/2+TAU*progress(),24,Color("8fe6a1") if pressing > 0 else g.GOLD,3)

func heading(_g):
	return ["STAMPEDE   /   12 AM · Storm","Hold them in the turn!" if pressing > 0 else ("Get back beside the leader" if turned > 0.3 else "Catch the leader and press his side")]

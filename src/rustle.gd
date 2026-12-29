extends RefCounted
## Milestone 4. Day two: read signs, face Julián, lead the horses home, sit down to supper.
## Trail owns movement and the camera. This module owns the day's rules, props and words.
const Herd = preload("res://src/herd.gd")
const Ledger = preload("res://src/ledger.gd")
const RIDES = ["signs","string"]
const CARDS = ["empty","parley","supper","second"]
const READ = 62.0
const TALK = 125.0
const HOME = Herd.START
const PEN = Vector2(2740,1610)
const WAGON = Vector2(2780,760)
const SIGNS = {
	"camp":{"at":Vector2(1455,1175),"place":6,"text":"Cold ashes, six rope pins, one cup. He waited here for company."},
	"wire":{"at":Vector2(2245,1130),"place":8,"text":"The wire is cut, not broken. The ends curl toward your own herd."},
	"strap":{"at":Vector2(2215,1735),"place":11,"text":"A halter on a branch, a V burned in the strap. Left to be found."}
}
const PROOF = {"book":"Ada’s book","nell":"Nell’s word","mark":"the V on the red steer","wire":"cut wire","camp":"a cold camp","strap":"a marked halter"}
const LOOKOUTS = [Vector2(2210,1290),Vector2(1640,900)]
const GAP = 37.0
var path = []
var horses = []
var calm = 1.0
var spotted = 0
var hush = 0.0
var watchers = []

# The herd is on the move, so home is wherever its tail has got to.
func dest(g):
	return WAGON if g.s.deal == "pike" else g.herd.column.place(Vector2(Herd.Column.LENGTH+60,30))

# Landmarks worth a look, in gold on the chart.
static func marked(g):
	if g.phase == "signs": return [6,8,11,10]
	if g.phase == "string" and g.s.deal == "pike": return [9]
	return []

static func has_gray(s):
	return s.mare in ["rescued","caught"]

# Broken lengths of trail between places. With the gray home, her pull shows you the first one.
static func lay_path(s):
	var stops = [SIGNS.camp.at,SIGNS.wire.at,SIGNS.strap.at,PEN]
	if has_gray(s): stops.push_front(HOME)
	var prints = []
	for i in stops.size()-1:
		var from = stops[i]
		var to = stops[i+1]
		var run = from.distance_to(to)
		var side = from.direction_to(to).orthogonal()*(1 if i%2 else -1)
		var last = from
		for j in range(3,int(run/34)-3):
			var p = from.lerp(to,j*34/run)+side*sin(PI*j*34/run)*80
			if j%11 < 7: prints.append({"p":p,"a":(p-last).angle()})
			last = p
	return prints

func begin(g, next):
	g.herd = Herd.new()
	g.herd.column = Herd.Column.new(6.0)
	g.partner = 3 if next == "string" and g.s.deal == "report" else 2
	path = []
	horses = []
	watchers = []
	spotted = 0
	hush = 0.0
	if next == "signs":
		g.player = HOME
		path = lay_path(g.s)
		g.facing = Vector2.DOWN
		g.say("Moss’s gray keeps pulling southeast. Follow her tracks." if has_gray(g.s) else "Try Deadfall first. Tap the map for landmarks.",5)
	else:
		g.player = PEN+Vector2(-70,-40)
		g.facing = Vector2.LEFT
		# They have covered ground while you were out reading signs.
		g.herd.column.front += 420
		g.herd.column.tick(0)
		calm = 0.5 if g.s.deal == "report" else 1.0
		for i in 6:
			horses.append({"p":PEN+Vector2(24+(i%3)*38,(i/3)*38-10),"v":Vector2.ZERO,"stride":0.0,"face":Vector2.LEFT,"on":true,"nerve":0.0,"coat":14 if i%2 else 12,"rest":0.0})
		if g.s.deal == "quiet":
			for p in LOOKOUTS: watchers.append({"home":p,"p":p,"cool":0.0})
		g.say({"terms":"Walk them back to the herd. A gallop makes them balk.","report":"Tom rides behind to steady them. Lead them to the herd at a walk.","quiet":"Two lookouts. Stay wide of their lanterns and walk.","pike":"North to the wagon by East Windmill. Walk them."}[g.s.deal],6)

func following():
	return horses.filter(func(h):return h.on).size()

# Who is close enough to bring in now.
func gathered(g):
	return horses.filter(func(h):return h.on and h.p.distance_to(g.player)<380).size()

func near_sign(g):
	for id in SIGNS:
		if id not in g.s.signs and g.player.distance_to(SIGNS[id].at) < READ: return id
	return ""

func label(g):
	if g.phase == "signs":
		if near_sign(g) != "": return "Read"
		return "Talk" if g.player.distance_to(PEN) < TALK else "Look"
	return "Bring in" if g.player.distance_to(dest(g)) < 170 else "Steady"

func interact(g):
	if g.phase == "signs":
		var id = near_sign(g)
		if id != "":
			g.s.signs.append(id)
			if not g.visiting: g.lasting = g.run.keep("signs")
			g.cue("gate")
			g.say(SIGNS[id].text,6)
		elif g.player.distance_to(PEN) < TALK: g.enter("parley")
		else: g.say("Nothing here. Look for tracks near a landmark.",2.5)
	elif g.player.distance_to(dest(g)) < 170: settle(g)
	else: g.say("Walk close to a loose horse and wait for her." if following() < 6 else "They are with you. Keep to a walk.",2.5)

func balk(h):
	h.on = false
	h.nerve = 0.0
	h.rest = 1.1

func tick(g, dt, speed):
	g.herd.column.tick(dt)
	if g.phase != "string": return
	var ahead = g.player
	var last = -1
	for i in horses.size():
		var h = horses[i]
		if h.on:
			var gap = h.p.distance_to(ahead)
			var want = h.p.direction_to(ahead)*clampf((gap-GAP)*4.0,0,112)
			h.v = h.v.lerp(want,1-exp(-dt*6))
			ahead = h.p
			last = i
			h.nerve = maxf(0,h.nerve-dt*0.7) if speed < 115 else h.nerve+dt*0.8*calm
			if h.p.distance_to(g.player) > 420: balk(h)
		elif h.rest > 0:
			h.rest -= dt
			h.v = h.v.lerp(h.p.direction_to(PEN)*74,1-exp(-dt*6))
		else:
			h.v = h.v.lerp(Vector2.ZERO,1-exp(-dt*6))
			if h.p.distance_to(g.player) < 66 and speed < 98:
				h.nerve -= dt
				if h.nerve < -0.5:
					h.on = true
					h.nerve = 0.0
					g.cue("gate")
					g.say("She comes along.   %d of 6 following"%following(),2)
		h.p = (h.p+h.v*dt).clamp(Herd.MARGIN,Herd.MAP_SIZE-Herd.MARGIN)
		h.stride += h.v.length()*dt
		if h.v.length() > 8: h.face = h.v.normalized()
	# The tail of the string loses its nerve first, one horse at a time.
	if last >= 0 and horses[last].nerve >= 1.0:
		balk(horses[last])
		for h in horses: h.nerve = minf(h.nerve,0.45)
		g.cue("low")
		g.say("The last horse balks! Slow down and go back for her.",3)
	for i in watchers.size():
		var w = watchers[i]
		w.cool = maxf(0,w.cool-dt)
		w.p = w.home+Vector2(cos(g.age*0.35+i*2)*150,sin(g.age*0.35+i*2)*95)
		var away = w.p.distance_to(g.player)
		if w.cool == 0 and (away < 95 or away < 230 and speed > 115):
			w.cool = 7.0
			spotted += 1
			var lost = 0
			for j in range(horses.size()-1,-1,-1):
				if horses[j].on and lost < 2:
					balk(horses[j])
					lost += 1
			g.cue("low")
			g.say("“Who’s there?” Two horses shy at the shout.",3)
	if g.player.distance_to(dest(g)) < 150 and gathered(g) == 6: settle(g)

# One commit for the whole ride. Trust, money and suspicion stay separate.
func settle(g):
	if g.phase != "string": return
	var s = g.s
	var n = gathered(g)
	s.string = n
	match s.deal:
		"terms":
			s.vela += 1
			Ledger.note(s,"horses_traded",["Julián","Inés"],s.signs)
		"report":
			s.vela -= 1
			s.tom += 1
			Ledger.note(s,"horses_reported",["Julián","Ada","Tom"],s.signs)
		"quiet":
			if spotted > 0: s.vela -= 1
			Ledger.note(s,"horses_taken",["Julián"] if spotted > 0 else [])
		"pike":
			s.coin += n
			s.suspicion += 2
			# Kit only finds out if he cared enough to ride after you.
			var saw = ["Pike"]
			if s.kit > 0:
				saw.append("Kit")
				s.kit -= 2
			Ledger.note(s,"horses_sold",saw)
	g.cue("gate")
	g.enter("supper")

func start(g):
	var s = g.s
	if s.dawn.is_empty(): s.dawn = {"kit":s.kit,"nell":s.nell,"tom":s.tom,"coin":s.coin}
	# Riding day two again starts from the same morning.
	for key in s.dawn: s[key] = s.dawn[key]
	s.deeds = []
	s.signs = []
	s.deal = ""
	s.string = 0
	s.vela = 0
	s.suspicion = 0
	s.owed = ""
	Ledger.first_day(s)
	g.enter("empty")

func action(g, key):
	var s = g.s
	match key:
		"extras","practice":
			g.popup(key)
			return true
		"day_two":
			if g.phase not in ["result","second"]: return true
			start(g)
			return true
		"day_record":
			if g.phase == "result" and s.deal != "" and spoken(s): g.enter("second")
			return true
		"preview_two":
			g.visiting = true
			g.run = g.Record.new()
			g.s = g.run.data
			g.s.merge({"tally":"cuff","nell":1,"kit":1,"coin":2,"red":true,"mare":"caught","passed":true,"promise":"pledged","verdict":"repaired","cinch":"fixed"},true)
			start(g)
			return true
	match g.phase:
		"empty":
			if key == "look": g.enter("signs")
			else: return false
		"parley":
			if key == "more":
				g.enter("signs")
				g.player = PEN+Vector2(-90,-60)
				g.camera = g.cam_goal()
			elif key in ["terms","report","quiet","pike"]:
				if key == "terms" and Ledger.evidence(s).size() < 2: return true
				s.deal = key
				g.enter("string")
			else: return false
		"supper":
			if key in ["wire_ada","wire_kit","wire_hushed"]:
				if not may_speak(s): return true
				Ledger.note(s,key,{"wire_ada":["Ada"],"wire_kit":["Kit"],"wire_hushed":[]}[key],["wire"])
				g.enter("supper")
			elif key in ["watch_kept","watch_broken"]:
				if may_speak(s) or not owes(s): return true
				s.owed = "kept" if key == "watch_kept" else "broken"
				s.kit += 1 if s.owed == "kept" else -2
				g.enter("second")
			elif key == "turn_in":
				if may_speak(s) or owes(s): return true
				g.enter("second")
			else: return false
		_: return false
	return true

static func spoken(s):
	return not may_speak(s) and not owes(s)
static func owes(s):
	return s.verdict == "repaired" and s.owed == ""
static func may_speak(s):
	if "wire" not in s.signs: return false
	for act in ["wire_ada","wire_kit","wire_hushed"]:
		if Ledger.find(s,act) != null: return false
	return true

func card(g):
	var s = g.s
	match g.phase:
		"empty":
			g.card("The empty saddles","TOM PRICE    /    DAY TWO, FIRST LIGHT",[
				"Six saddles on the grass. Nothing under them.",
				"“Thieves,” says Ada, and goes to count what’s left.",
				"Tom waits until she’s gone. “Thieves run. These walked.”",
				"Moss’s gray keeps turning her head toward Deadfall." if has_gray(s) else "“Moss’s gray would know the way,” he says. “If we had her.”"],
				[["Ride out and read the signs","look"],["Back to title","title"]],11)
		"parley":
			var seen = Ledger.evidence(s)
			var pike = Ledger.knows(s,"Pike","sold_gray")
			var options = []
			if seen.size() >= 2: options.append(["Show him what you found   •   Trade for an honest count","terms"])
			else: options.append(["Look for more to show him   •   You need two proofs","more"])
			options.append(["Fetch Ada and Tom   •   Take them back","report"])
			options.append(["Come back after dark   •   Lead them out quietly","quiet"])
			options.append(["Sell the string to the singer   •   $1 a head","pike"])
			g.card("Six of yours","JULIÁN VELA    /    THREE ROCKS",[
				"“Six horses. Forty steers. I can count. Can your boss?”",
				"He hasn’t touched his rifle. He has poured a second cup.",
				"Up by the rocks a man sings. “Three-dollar friend!” he calls." if pike else "Up by the rocks a man sings to himself, watching you.",
				"You can show: "+", ".join(seen.slice(0,3).map(func(k):return PROOF[k]))+("…" if seen.size()>3 else ".") if seen.size()>0 else "You have nothing to show him but your word."],options)
		"supper": supper(g)
		"second":
			var lines = [ {"terms":"You owe Julián an honest count. He kept his side.","report":"Ada has her horses. Julián has your name.","quiet":"Julián saw your hat by lantern light. He’ll remember it." if Ledger.knows(s,"Julián","horses_taken") else "Nobody saw you. Julián will still count six short.","pike":"Pike has the string. Somebody at Bell will ask."}[s.deal],
				"Horses brought in  %d / 6    •    Purse $%d"%[s.string,s.coin]]
			if s.owed != "": lines.append("You rode Kit’s watch. He left you the warm blanket." if s.owed == "kept" else "Kit rode his own watch. He took your name off the slate.")
			if Ledger.knows(s,"Ada","wire_ada"): lines.append("Ada knows that you know about the wire.")
			elif Ledger.knows(s,"Kit","wire_kit"): lines.append("Kit knows that you know about the wire.")
			elif "wire" in s.signs: lines.append("Only you know about the wire. For now.")
			lines.append("Fort Griffin is next. The rest of the drive is still to come.")
			g.card("Day two","THE BELL OUTFIT    /    TRAIL RECORD",lines,[["Ride day two again","day_two"],["Day one record","result"],["Back to title","title"]])

func supper(g):
	var s = g.s
	var lines = []
	match s.deal:
		"terms": lines = ["“Traded for a count?” says Ada. “Whose count?”","Across the fire, Inés Vela lifts her cup to you."]
		"report": lines = ["Ada walks the string twice. “That’s how it’s done.”","Tom eats standing up. “He’d poured you a cup,” he says."]
		"quiet": lines = ["Horses on the line and no story to go with them.","Ada looks at your boots, then lets it lie."]
		"pike": lines = ["You say the trail went cold. Ada writes that down.","Kit doesn’t look up. He followed your tracks today." if Ledger.knows(s,"Kit","horses_sold") else "Nobody asks why your pocket sits so low."]
	if s.deal != "pike": lines.append("All six are home." if s.string == 6 else "%d came home. Somebody walks tomorrow."%s.string if s.string > 0 else "None of them followed you home.")
	var options = []
	if may_speak(s):
		lines.append("The cut wire is still on your mind.")
		options = [["Tell Ada the wire was cut from our side","wire_ada"],["Ask Kit about it, away from the fire","wire_kit"],["Keep it to yourself","wire_hushed"]]
	else:
		if Ledger.find(s,"wire_ada") != null: lines.append("Ada shuts her book. “Then you’ll want to watch cattle, not fences.”")
		elif Ledger.find(s,"wire_kit") != null: lines.append("Kit studies his hands. “Fences come down,” he says.")
		if owes(s):
			lines.append("The slate has your name over Kit’s for tonight’s watch.")
			options = [["Ride Kit’s watch   •   Keep your word","watch_kept"],["Stay in your blanket   •   Let him ride it","watch_broken"]]
		else: options = [["Turn in","turn_in"]]
	g.card("What gets said","SUPPER    /    DAY TWO",lines,options)

func menu(g, key):
	match key:
		"extras": g.card("Around the outfit","BELL OUTFIT",["Extra rides and the crew’s memories of you."],[["Cross the Medina   •   Bonus","river_info"],["Crew memories","crew_memory"],["Back","cancel"]])
		"practice": g.card("Practice rides","YOUR STORY SAVE IS SAFE",["Try either scene with a sample rider. Nothing is saved."],[["Pecan Hollow   •   An evening in camp","preview"],["The Empty Saddles   •   Day two","preview_two"],["Back","cancel"]])
		_: return false
	return true

func actors(g):
	var out = []
	if g.phase == "string":
		for h in horses: out.append([h.p,h.coat,h.stride,h.face])
		if g.s.deal == "report": out.append([tail(g)+Vector2(46,14),7,g.stride,g.facing])
	else:
		for i in 6: out.append([PEN+Vector2(24+(i%3)*38,(i/3)*38-10),14 if i%2 else 12,0,Vector2.LEFT if i%2 else Vector2.RIGHT])
	return out

func tail(g):
	var p = g.player
	for h in horses:
		if h.on: p = h.p
	return p

func visible(g, at):
	return Rect2(-60,-60,760,480).has_point(g.screen(at))

# Props sit on the ground under the riders.
func ground(g):
	if g.phase == "signs":
		g.chart.hoofprints(g,path)
		for id in SIGNS:
			if visible(g,SIGNS[id].at): prop(g,id,g.screen(SIGNS[id].at))
	if visible(g,WAGON): g.draw_texture(g.WAGON,g.screen(WAGON)-Vector2(40,70))
	if visible(g,PEN) and (g.phase == "signs" or g.s.deal == "quiet"):
		g.fire(PEN+Vector2(-64,34))
		if g.phase == "signs": g.sprite(g.screen(PEN+Vector2(-96,30)),13,0,Vector2.LEFT,1,Color("b9d3a4"))

func prop(g, id, p):
	match id:
		"camp":
			for i in 7: g.draw_circle(p+Vector2(cos(TAU*i/7)*13,sin(TAU*i/7)*6),4,Color("6b5148"))
			g.box(Rect2(p.x-8,p.y-3,16,5),Color("3a2f33"))
			for i in 6: g.box(Rect2(p.x-42+i*15,p.y+17,3,9),Color("5a3527"))
			g.box(Rect2(p.x+22,p.y-6,6,6),g.TAN)
		"wire":
			for i in 5:
				var x = p.x-70+i*35
				g.box(Rect2(x,p.y-20,6,26),Color("422d31"))
				g.box(Rect2(x+1,p.y-19,3,24),Color("8d5334"))
			for y in [-14,-6]:
				g.draw_line(p+Vector2(-70,y),p+Vector2(-34,y),Color("d9d2c4"),1)
				g.draw_line(p+Vector2(36,y),p+Vector2(72,y),Color("d9d2c4"),1)
				g.draw_arc(p+Vector2(-29,y+5),5,PI,TAU,8,Color("d9d2c4"),1)
				g.draw_arc(p+Vector2(31,y+5),5,PI,TAU,8,Color("d9d2c4"),1)
		"strap":
			g.box(Rect2(p.x-3,p.y-30,6,32),Color("5a3527"))
			g.box(Rect2(p.x-3,p.y-30,24,4),Color("5a3527"))
			g.draw_arc(p+Vector2(15,-17),8,0,TAU,14,Color("b75532"),3)
			g.txt(p.x+15,p.y-13,"V",10,g.TAN,true)
	if id in g.s.signs: g.tag(p-Vector2(0,40),"Read",Color("93debe"))
	elif g.player.distance_to(SIGNS[id].at) < READ: g.arrow(p-Vector2(0,42+sin(g.clock*4)*2))

func over(g):
	if g.phase != "string": return
	if g.s.deal == "quiet":
		g.box(g.SCREEN,Color("18235092"))
		g.draw_texture_rect(g.LIGHT,Rect2(g.screen(g.player)-Vector2(120,132),Vector2.ONE*240),false,Color(1,0.8,0.59,0.45))
		for w in watchers:
			var p = g.screen(w.p)
			if not Rect2(-120,-120,880,600).has_point(p): continue
			g.draw_texture_rect(g.LIGHT,Rect2(p-Vector2.ONE*95,Vector2.ONE*190),false)
			g.sprite(p,13,int(g.age*5),Vector2.LEFT if cos(g.age*0.35)>0 else Vector2.RIGHT,1,Color("b9d3a4"))
			g.draw_arc(p,95,0,TAU,40,Color("ffbc4b66"),1)
	for h in horses:
		if h.on: continue
		var p = g.screen(h.p)
		if Rect2(20,70,600,230).has_point(p): g.tag(p-Vector2(0,36),"Loose",Color("ff9a68"))
		else: g.point_to(h.p,Color("ff9a68"))
	g.point_to(dest(g),Color("8fe6a1"))

func heading(g):
	if g.phase == "signs": return ["THE EMPTY SADDLES   /   DAY TWO","Signs read  %d   /   Find the horses"%g.s.signs.size()]
	return ["LEADING THE STRING"+("   /   NIGHT" if g.s.deal == "quiet" else ""),"%d of 6 following   /   Walk them in"%following()]

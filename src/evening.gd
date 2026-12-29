extends RefCounted
## Only completed activities consume light. All scene-specific transient state lives here.
const TrailSky=preload("res://src/sky.gd")
const BG=preload("res://art/hollow.png")
const SPOTS=[Vector2(345,312),Vector2(599,347),Vector2(425,210),Vector2(480,322),Vector2(216,321),Vector2(734,309),Vector2(629,196),Vector2(263,230),Vector2(745,206)]
const LABELS=["Kit","Nell","Tom","Fire","Cards","Juniper","Fish","Cook","Roster"]
const TASKS=["Kit","Nell","Tom","fire","cards","mare","fish","cook","roster"]
const LAMPS=[Vector2(317,247),Vector2(663,319),Vector2(681,203),Vector2(187,379),Vector2(585,403),Vector2(381,167)]
var hits=[]
var cards=[]
var dealer=[]
var deck=[]
var bet=0
var hits_fish=0
var casts=0
var line_time=0.0
var report=""
var route=0
var crossings=0
var loss=0
var restock=1
var rhythm=[]
var notes=["Low","High","Middle"]

func draw(g):
	var s=g.s
	var n=s.done.size()
	g.draw_texture(BG,-g.camera.round())
	for k in 3:
		g.pawn(SPOTS[k],9+k,0,SPOTS[k].direction_to(SPOTS[3]))
	g.pawn(SPOTS[7],13,0,Vector2.DOWN)
	g.pawn(SPOTS[5],14,0,Vector2.LEFT)
	g.pawn(Vector2(702,214),19,0,Vector2.LEFT)
	if s.bond>0:g.star(g.screen(SPOTS[5])+Vector2(23,-18),5,g.GOLD)
	g.pawn(SPOTS[5]+Vector2(46,-24),12,0,Vector2.LEFT)
	g.pawn(g.player,8,g.stride,g.facing)
	TrailSky.paint(g)
	for l in LAMPS:
		var q=g.screen(l)
		g.draw_texture_rect(g.LIGHT,Rect2(q-Vector2.ONE*61,Vector2.ONE*122),false)
		g.box(Rect2(q.x-2,q.y-3,4,6),g.TAN)
	g.fire(SPOTS[3])
	for i in 36:
		var p=g.screen(Vector2(150+17*i,229+(i*41)%201)+Vector2(sin(i+g.clock)*7,cos(i*33+g.clock)*5))
		g.box(Rect2(p,Vector2(2,2)),Color(1,0.85,0.4,0.4+0.39*sin(g.clock*3+i)))
	g.star(g.screen(g.player)-Vector2(0,42+sin(g.clock*4)*2),6,g.GOLD)
	hits.clear()
	for i in SPOTS.size():
		var p=g.screen(SPOTS[i])-Vector2(0,39)
		if i==6:p.x-=49
		var c=g.GOLD if i==g.closest() else g.TAN
		g.tag(p,LABELS[i],Color("93debe") if TASKS[i] in s.done else c)
		hits.append(Rect2(p-Vector2(29,20),Vector2(58,57)))
	g.plate(Rect2(10,9,444,44))
	g.txt(21,26,"PECAN HOLLOW    /    $"+str(s.coin),11,g.GOLD)
	g.txt(242,26,TrailSky.label(s,"camp"),12,g.WHITE,true)
	g.txt(397,26,["4 turns left","3 turns left","2 turns left","1 turn left","Watch due"][n],12,g.GOLD,true)
	g.txt(21,43,TrailSky.forecast(s),12)
	g.plate(Rect2(464,10,108,40))
	g.txt(518,35,"Journal" if g.touch else "Journal   J",14,g.GOLD,true)
	g.plate(Rect2(582,10,47,40))
	g.txt(605,35,"II",15,g.TAN,true)
	if g.overlay!="":return
	if g.touch:g.pad("Visit",false)
	else:
		g.plate(Rect2(10,318,229,32))
		g.txt(124,339,"Move   WASD       Visit   E / Space",12,g.TAN,true)
		g.plate(Rect2(455,318,174,32))
		g.txt(542,339,"Tap a name to visit",12,g.TAN,true)
	if g.timer>0:g.tag(Vector2(320,302),g.banner)
	elif n>=4:g.tag(Vector2(320,302),"Tap Fire to begin watch")
	elif g.age<8:g.tag(Vector2(320,302),"Tap a name or walk over. Start watch at the fire.")

# Alternate outcomes and all their intermediate inputs spend the same camp turn.
const ACTIVITY = {
	"Kit":"Kit", "pledge":"Kit", "decline":"Kit", "Nell":"Nell", "Tom":"Tom",
	"hunt":"hunt", "share":"hunt", "sell":"hunt", "spare":"hunt",
	"cast":"fish", "hook":"fish", "give_fish":"fish", "sell_fish":"fish",
	"stew":"cook", "biscuits":"cook", "brush":"mare", "apple":"mare",
	"check":"roster", "forgive":"roster", "report":"roster",
	"tune":"song", "Low":"song", "Middle":"song", "High":"song",
	"deal":"cards", "free":"cards", "hit":"cards", "stand":"cards",
	"rest":"rest", "lamp":"lamp"
}

func available(g, key):
	var task = ACTIVITY[key]
	if task in g.s.done or g.s.done.size() >= 4:
		return false
	if key in ["share","sell","spare"]:
		return g.phase == "rabbit"
	if g.phase != "camp":
		return false
	match key:
		"pledge","decline":return g.s.promise == ""
		"apple","deal": return g.s.coin > 0
		"hook": return g.overlay == "hook" and casts < 3
		"give_fish","sell_fish": return g.overlay == "basket" and casts == 3 and hits_fish > 0
		"forgive","report": return g.overlay == "dispute" and g.s.nell < 0
		"Low","High","Middle": return g.overlay == "music" and rhythm.size() < 4
		"hit","stand": return g.overlay == "hand" and g.s.coin >= bet and (key == "stand" or total(cards) < 21)
	return true

func finish(g,key,text):
	if key in g.s.done or g.s.done.size()>=4:return
	g.s.done.append(key)
	g.s.logbook.append(text)
	if not g.visiting:g.lasting=g.run.keep("camp")
	g.cue("gate")
	report=text
	g.popup("receipt")

func open(g,i):
	var key=TASKS[i]
	if key in g.s.done:
		report=g.s.logbook[g.s.done.find(key)]
		g.popup("receipt")
	elif g.s.done.size()>=4 and key!="fire":
		g.popup("journal")
	else:g.popup(key)

func state(value):
	return "Ally" if value>0 else ("Rival" if value<0 else "Neutral")

func promise_memory(s):
	match s.verdict:
		"kept": return "You kept your word to Kit at breakfast."
		"broken": return "You broke your word to Kit in front of Nell."
		"repaired": return "You took Kit’s next watch. Nell wrote it down."
	match s.promise:
		"pledged": return "Nell heard you promise to vouch for Kit at breakfast."
		"declined": return "You made Kit no promise. Nell heard your answer."
	return ""

func crew_page(g, hand):
	var s=g.s
	var options=[]
	var lines=[]
	var row=TASKS.find(hand)+9
	var who=["KIT BELL","NELL MERCER","TOM PRICE"][row-9]
	var can_visit=available(g,hand)
	var promise=promise_memory(s)
	var title={"Kit":"Half a ferry","Nell":"An empty seat","Tom":"The wide turn"}[hand]
	match hand:
		"Kit":
			match s.tally:
				"book":lines.append("Writing all eight in Ada’s book put Kit on his guard.")
				"coin":lines.append("You took Kit’s dollar to leave the page blank.")
				"cuff":lines.append("You kept the count between you and Kit.")
			if promise!="":lines.append(promise)
			elif "Kit" in s.done:lines.append("Kit put your name on his ferry sketch.")
			if can_visit:
				lines.append("Kit slides his ferry sketch over. “Half’s yours.”")
				lines.append("“At breakfast, will you put in a word for me?”")
				lines.append("Nell looks up from her coffee. She’s listening.")
				options.append(["Promise to vouch for Kit   •   1 turn","pledge"])
				options.append(["Draw the ferry together, no promises   •   1 turn","decline"])
		"Nell":
			if promise!="":lines.append(promise)
			if s.nell<0:lines.append("Nell heard you claim her work. Check the watch slate.")
			if s.hunt=="share":lines.append("Nell remembers who saved her a plate.")
			if s.meal=="biscuits":lines.append("She slips your second biscuit in her pocket.")
			if can_visit:
				lines.append("“This cough gets worse every mile I ride in that dust.”")
				lines.append("Nell moves her coat off the log. “I used to ride flank.”")
				options.append(["Take her late shift   •   1 turn","Nell"])
		"Tom":
			if can_visit:
				lines.append("Tom draws an arc in the dirt with his boot.")
				lines.append("“Look where you want her to go.”")
				options.append(["Practice with Tom   •   Calmer watch   •   1 turn","Tom"])
	if hand in s.done and hand!="Kit":lines.append(s.logbook[s.done.find(hand)])
	if lines.is_empty():lines.append("Time to saddle up. The night watch is due.")
	options.append(["Back to camp","cancel"])
	g.card(title,who+"    /    "+state(s[hand.to_lower()]),lines,options,row)

func action(g,key):
	# Consume stale actions here, before rewards, scene transitions or checkpoint writes.
	# Returning false would forward rejected hunts to Trail.choose.
	if key in ACTIVITY and not available(g,key):
		return true
	var s=g.s
	match key:
		"crew_memory","journal","song","cook","fire","fish","cards","mare","roster","river_info":g.popup(key)
		"preview":
			g.visiting=true
			g.run=g.Record.new()
			g.s=g.run.data
			g.s.tally="cuff"
			g.s.coin=2
			g.s.weather="late"
			g.enter("camp",false)
			g.say("Practice camp   •   Your story save is safe.",4)
		"pledge","decline":
			s.promise="pledged" if key=="pledge" else "declined"
			s.kit+=1
			finish(g,"Kit",promise_memory(s))
		"Kit","Tom","Nell":
			s[key.to_lower()]+=1
			finish(g,key,{"Kit":"Kit pencils your name on the ferry. He’ll ride for you.","Nell":"You take Nell’s late shift. She lets the old score go.","Tom":"Tom shows you a wide turn. Watch cattle spook less."}[key])
		"lamp":
			finish(g,"lamp","You trim the wick and fill the lantern. See farther on watch.")
		"rest":
			s.spent="rest"
			g.enter("watch")
		"watch_now":g.enter("watch")
		"share","sell","spare":
			s.hunt=key
			if key=="share":s.nell+=1
			if key=="sell":s.coin+=1
			g.enter("camp",false)
			finish(g,"hunt",{"share":"Nell gets the best of the stew. She remembers.","sell":"A drover pays $1 for the rabbit.","spare":"The rabbit runs free. Kit laughs and splits his beans."}[key])
		"cast":
			casts=0
			hits_fish=0
			line_time=g.clock
			g.popup("hook")
		"hook":
			if absf(sin((g.clock-line_time)*2.6))<0.37:
				hits_fish+=1
				g.cue("gate")
			casts+=1
			if casts==3:
				if hits_fish>0:g.popup("basket")
				else:finish(g,"fish","Three casts, three empty hooks. Beans for supper.")
		"give_fish":
			s.rations+=hits_fish
			finish(g,"fish","The cook packs %d extra river rations."%hits_fish)
		"sell_fish":
			s.coin+=hits_fish
			finish(g,"fish","Sold the catch for $%d."%hits_fish)
		"stew","biscuits":
			s.meal=key
			s.rations+=2 if key=="stew" else 1
			if key=="biscuits":s.nell+=1
			finish(g,"cook","Two portions of stew for the river." if key=="stew" else "Nell takes a biscuit. You pack one for the crossing.")
		"brush","apple":
			s.bond+=1 if key=="brush" else 2
			if key=="apple":s.coin-=1
			finish(g,"mare","Juniper leans into your hand. Bond +%d."%s.bond)
		"check":
			if s.nell<0:g.popup("dispute")
			else:finish(g,"roster","Ada confirms midnight. No one can switch your shift.")
		"forgive","report":
			s.nell+=1 if key=="forgive" else -1
			finish(g,"roster","Nell owns up. You settle it before the watch." if key=="forgive" else "Ada separates your duties. Nell holds a grudge.")
		"tune":
			rhythm=[]
			g.popup("music")
		"Low","High","Middle":
			g.cue("gate")
			g.fx.pitch_scale=[0.75,1.28,1.0][notes.find(key)]
			rhythm.append(key)
			if rhythm.size()==4:
				var good=rhythm==["Low","Middle","High","Low"]
				if good:s.kit+=1
				finish(g,"song","Kit sings your verse all the way back to camp." if good else "You miss the last bar. Tom says the coyotes liked it.")
		"deal","free":
			bet=1 if key=="deal" else 0
			deck=[]
			for i in 4:
				for j in range(1,14):deck.append(j)
			deck.shuffle()
			cards=[deck.pop_back(),deck.pop_back()]
			dealer=[deck.pop_back(),deck.pop_back()]
			g.popup("hand")
		"hit","stand":
			if key=="hit":cards.append(deck.pop_back())
			if key=="stand" or total(cards)>=21:
				while total(dealer)<17:dealer.append(deck.pop_back())
				var a=total(cards)
				var b=total(dealer)
				var result=-1 if a>21 else (1 if b>21 else sign(a-b))
				s.coin+=result*bet
				if result>0:s.kit+=1
				finish(g,"cards","You %d, Kit %d. %s%s"%[a,b,["Tie.","You win.","Kit wins."][int(result)],"  $%+d"%(bet*result) if bet else ""])
		"river":
			route=0
			crossings=0
			loss=0
			restock=1+s.rations
			g.popup("ford")
		"north","south","feed":
			# A second tap can arrive before the next group is drawn.
			if g.overlay!="ford" or route>4 or key=="feed" and restock<1:return true
			if key=="feed":
				restock-=1
				crossings+=1
			else:
				var good=["south","north","south","south","north"][route]
				if key==good:crossings+=1
				else:loss+=1
			route+=1
			if route==5:
				s.best=maxi(s.best,crossings)
				if not g.visiting:g.lasting=g.run.keep("result")
				g.popup("bank")
		_:return false
	return true

func total(hand):
	var n=0
	for c in hand:n+=mini(10,c)
	return n+10 if hand.has(1) and n<=11 else n
func face(c):return ["","A","2","3","4","5","6","7","8","9","10","J","Q","K"][c]

func menu(g,k):
	var s=g.s
	var back=["Back to camp","cancel"]
	var o=[]
	match k:
		"Kit","Nell","Tom":crew_page(g,k)
		"crew_memory":
			var lines=["Kit   •   "+state(s.kit)+"      Nell   •   "+state(s.nell)+"      Tom   •   "+state(s.tom)]
			if promise_memory(s)!="":lines.append(promise_memory(s))
			if s.mare=="sold":lines.append("Kit knows you took money for the horse.")
			if s.hunt=="share":lines.append("Nell remembers the supper you saved her.")
			if s.meal=="biscuits":lines.append("You baked an extra biscuit for Nell.")
			if "Nell" in s.done:lines.append("You covered Nell’s late shift.")
			if "Tom" in s.done:lines.append("Tom’s lesson helped settle the cattle on watch.")
			if s.cinch=="fixed":lines.append("You caught the loose cinch before riding out.")
			if s.cinch=="loose":lines.append("Kit left your cinch loose. Juniper tires sooner.")
			if lines.size()==1:lines.append("Talk to the hands around the fire to learn their stories.")
			g.card("What they remember","BELL OUTFIT    /    CREW",lines,[["Back to journal","journal"] if g.phase=="camp" else ["Back","cancel"]])
		"journal":
			var crew="Kit   %s     /     Nell   %s     /     Tom   %s"%[state(s.kit),state(s.nell),state(s.tom)]
			var lines=[TrailSky.forecast(s),crew,"Juniper   •   Steady mare    /    Bond %d    /    Rations %d"%[s.bond,s.rations]]
			lines.append_array(s.logbook)
			if s.done.is_empty():lines.append("Visit hands, the creek, wagon, cards or horse. Pick four.")
			var mode="VISIT MODE    /    UNSAVED" if g.visiting else "THE BELL OUTFIT"
			g.card("Camp journal",mode+"    /    "+TrailSky.label(s,"camp"),lines,[back,["Crew memories","crew_memory"],["Start night watch","watch_now"]])
		"receipt":g.card("Around the fire","EVENING RECORD",[report,"%d activities left. Green labels show completed visits."%(4-s.done.size())],[back,["Open journal","journal"],["Start night watch","watch_now"]])
		"fire":
			if s.done.size()<4:
				if not "hunt" in s.done:o.append(["Follow rabbit tracks","hunt"])
				if not "lamp" in s.done:o.append(["Trim and oil the lantern   •   See farther on watch","lamp"])
				if not "song" in s.done:o.append(["Sing with Kit","song"])
			o.append_array([["Turn in early and begin watch" if s.done.size()<4 else "Start watch","rest" if s.done.size()<4 else "watch_now"],back])
			var lines=[TrailSky.forecast(s)]
			if available(g,"hunt"):lines.append("Hunt northwest of the wagon. Read the prints up close.")
			if s.done.size()<4:lines.append("Turning in early speeds Juniper’s recovery on watch.")
			g.card("Last light","THE FIRE    /    "+TrailSky.label(s,"camp"),lines,o)
		"cards":
			if s.coin>0:o.append(["Stake $1","deal"])
			o.append_array([["Play for bragging rights","free"],back])
			g.card("Twenty-one","KIT’S TABLE    /    $%d"%s.coin,["Closest to 21 wins. Go over and you bust. Kit stops at 17.","Faces count ten. Aces count one or eleven. One hand tonight."],o)
		"hand":
			g.plate(Rect2(93,25,454,309),g.INK,g.GOLD)
			g.box(Rect2(107,38,426,218),Color("22564a"))
			g.txt(320,60,"KIT BELL     /     STAKE $%d"%bet,13,g.TAN,true)
			g.txt(320,158,"YOUR HAND     /     %d"%total(cards),13,g.TAN,true)
			for is_dealer in [true,false]:
				var hand=dealer if is_dealer else cards
				var pitch=mini(48,380/hand.size())
				for i in hand.size():
					var x=320+pitch*(i-(hand.size()-1)*0.5)
					var y=73 if is_dealer else 171
					g.plate(Rect2(x-20,y,40,58),g.RUST if is_dealer and i>0 else g.WHITE,g.GOLD)
					if is_dealer and i>0:g.star(Vector2(x,y+28),11,g.GOLD)
					else:
						g.heading(x,y+34,face(hand[i]),23,g.RUST if i%2 else g.INK)
						g.star(Vector2(x,y+44),4,g.RUST if i%2 else g.INK)
			if total(cards)<21:g.button(Rect2(112,271,192,43),"Hit","hit")
			g.button(Rect2(330,271,192,43),"Stand","stand")
		"fish":g.card("A bend in the creek","FISHING",["Three casts. Tap Reel when the float crosses the gold band.","Bring your catch to the cook or sell it for a dollar a fish."],[["Cast out","cast"],back])
		"hook":
			g.card("Keep a steady hand","CAST %d / 3     •     CAUGHT %d"%[casts+1,hits_fish],["","", "Tap when the float is in the gold band."],[["Reel","hook"]])
			g.box(Rect2(156,160,328,16),Color("397585"))
			g.box(Rect2(264,160,112,16),g.GOLD)
			g.draw_circle(Vector2(320+sin((g.clock-line_time)*2.6)*151,168),7,g.WHITE)
		"basket":g.card("Creek supper","YOUR CATCH",["%d fish in the basket. The drive leaves at dawn."%hits_fish],[["Pack river rations","give_fish"],["Sell the catch","sell_fish"]])
		"cook":g.card("The last pan","MOSS    /    CHUCKWAGON",["“There’s flour for the crew or a little stew to take along.”","A ration buys safe passage for one group at the ford."],[["Make stew   •   Two rations","stew"],["Bake for Nell   •   One ration and goodwill","biscuits"],back],13)
		"mare":
			o=[["Brush the dust out   •   Bond +1","brush"]]
			if s.coin>0:o.append(["Buy an apple for $1   •   Bond +2","apple"])
			o.append(back)
			g.card("Juniper","BORROWED MARE   /   STEADY",["She knows your step. She won’t have her left ear touched.","Each bond adds 10 starting stamina on watch, up to 100."],o)
		"dispute":g.card("An hour late","NELL MERCER",["“I heard you take the credit. Thought you could take the blame.”","She wipes the false hour from the board. The cook saw it too."],[["Keep it quiet. Give her credit in front of the crew.","forgive"],["Bring the cook to Ada and report her.","report"]],10)
		"roster":g.card("The midnight shift","ADA’S TENT",["Nell says one o’clock. The slate says midnight." if s.nell<0 else "A chalk mark puts you on the midnight shift.","Checking now protects your shift from a last-minute switch."],[["Confirm my watch with Ada","check"],back])
		"song":g.card("The ferry song","KIT BELL",["“Take the roof, I’ll take the river. Don’t you sink us both.”","Remember the tune. Low, middle, high, low."],[["Sing it back","tune"],back])
		"music":g.card("Sing it back","NOTE %d / 4"%(rhythm.size()+1),["   ".join(rhythm) if rhythm else "Kit waits for your first note."],[["Low","Low"],["Middle","Middle"],["High","High"]])
		"river_info":g.card("The Medina ford","BONUS    /    DAY TWO",["Choose a channel for each of five groups. Read the water.","Spend rations to lead a group through the shallows safely.","Your best crossing so far   %d / 5"%s.best],[["Ride to the ford","river"],["Back","cancel"]])
		"ford":
			var clue=["Foam rushes around the north bend.","A sandbar runs almost across the north channel.","Driftwood spins in a whirlpool to the north.","You can see hoofprints on the southern gravel bar.","South of the bend the bank has washed away."][route]
			o=[["North channel","north"],["South channel","south"]]
			if restock>0:o.append(["Lead with feed   •   Spend one ration","feed"])
			g.plate(Rect2(69,7,502,343),g.INK,g.GOLD)
			g.txt(320,32,"MEDINA FORD    /    GROUP %d OF 5    /    RATIONS %d"%[route+1,restock],13,g.GOLD,true)
			g.draw_texture_rect_region(g.GRASS,Rect2(88,44,464,132),Rect2(60,40,464,132))
			for i in 132:
				var x=191+roundi(sin(i*.049)*19)
				g.box(Rect2(x,44+i,246,1),Color("edc279"))
				g.box(Rect2(x+6,44+i,234,1),Color("fff3b0"))
				for band in [[9,"79cdb3"],[17,"4caaa1"],[42,"388a90"],[84,"296680"]]:g.box(Rect2(x+band[0],44+i,246-band[0]*2,1),Color(band[1]))
			for i in 44:
				g.box(Rect2(241+(i*57)%149,48+fmod(i*71+g.clock*23,121),10,2),Color("87c4b0"))
			for j in 2:
				for i in 20:
					g.box(Rect2(163+i*14,80+59*j+sin(i*0.35)*5,7,3),g.TAN)
			for i in 5:
				var spot=Vector2(121+(i%2)*39,85+(i/2)*42)
				if i<crossings:spot.x+=357
				g.sprite(spot,i%4)
			g.txt(320,200,clue,14,g.WHITE,true)
			g.txt(320,220,"%d across     /     %d turned back"%[crossings,loss],12,g.GOLD,true)
			for i in o.size():g.button(Rect2(100,230+i*37,440,33),o[i][0],o[i][1])
		"bank":g.card("The far bank","MEDINA RIVER",["%d groups made it across. %d had to turn back."%[crossings,loss],"Your best crossing   %d / 5"%s.best],[["Try again","river"],["Back to the day’s record","cancel"]])
		_:return false
	return true

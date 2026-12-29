extends "res://src/canvas.gd"
const Land=preload("res://src/range_land.gd")
const FieldMap=preload("res://src/field_map.gd")
const Loyalty=preload("res://src/loyalty.gd")
const Rustle=preload("res://src/rustle.gd")
var rustle=Rustle.new()
const Stampede=preload("res://src/stampede.gd")
var storm=Stampede.new()
# Sprite strides per pixel walked. High enough that the herd visibly steps along.
const GAIT=2.4
var chart=FieldMap.new()
var friend=0
var range_layout=0
func ranging():
	return phase in ["drive","roundup","stampede"] or phase in Rustle.RIDES

const Weather = preload("res://src/sky.gd")
const Watch = preload("res://src/watch_rules.gd")
const Herd = preload("res://src/herd.gd")
const Record = preload("res://src/record.gd")
const SOUNDS = {"gate":preload("res://sound/gate.wav"),"hoof":preload("res://sound/hoof.wav"),"call":preload("res://sound/call.wav"),"low":preload("res://sound/low.wav"),"thunder":preload("res://sound/thunder.wav")}
const NAMES = ["Kit","Nell","Tom"]
var evening=preload('res://src/evening.gd').new()
var visiting=false
const FIRE = Vector2(594,382)
const TRACKS = [Vector2(461,435),Vector2(313,348),Vector2(203,263)]
var run = Record.new()
var s = run.data
var herd = Herd.new()
var phase = "title"
var overlay = ""
var has_save = false
var player = Vector2(141,365)
var facing = Vector2.RIGHT
var velocity = Vector2.ZERO
var stride = 0.0
var timer = 0.0
var banner = ""
var foot = 0.0
var age = 0.0
var guide = true
var partner = 2
var trail = 0
var rabbit_pos = TRACKS[2]
var rabbit_goal = TRACKS[2]
var flushed = false

func sight():
	return (135 if Weather.wet(s,phase) else 215) + (150 if "lamp" in s.done else 0)

func track_range():
	return 32 if Weather.wet(s,"tracks") else 53

func quarry():
	return rabbit_pos if trail==2 else TRACKS[trail]

func stalk(dt, running):
	if trail!=2:return
	if not flushed and running and player.distance_to(rabbit_pos)<72:
		flushed=true
		rabbit_goal=Vector2(128,332)
		say("It broke for the brush! Walk southwest and try again.",3)
	rabbit_pos=rabbit_pos.move_toward(rabbit_goal,128*dt)

var round_time = 0
var outlaw=Vector2(623,368)
var caught=false

var music = AudioStreamPlayer.new()
var fx = AudioStreamPlayer.new()
var hoof = AudioStreamPlayer.new()
var muted = false
var joystick = false
var tap_to = null
var retrying = false
var lasting = true
var rest = 0.0

# Named phases own their checkpoint. Temporary menus pause the simulation.
func _ready():
	touch = DisplayServer.is_touchscreen_available()
	has_save = run.resume()
	for a in [music,fx,hoof]: add_child(a)
	music.stream = preload("res://sound/trail.ogg")
	music.volume_db = -13
	music.finished.connect(music.play)
	hoof.stream=SOUNDS.hoof
	hoof.volume_db=-15
	fx.volume_db=-10
	queue_redraw()

func cue(key):
	fx.pitch_scale=1.0
	fx.stream=SOUNDS[key]
	fx.play()
func say(text,duration=3.0):
	timer=duration
	banner=text
func world():
	return phase in ["drive","camp","watch","tracks","roundup","chase","stampede"] or phase in Rustle.RIDES
func cattle():
	return phase in ["drive","watch","roundup"]
func mounted():
	return cattle() or phase in ["chase","stampede"] or phase in Rustle.RIDES

func reset_input():
	move_id=-9
	boost_id=-9
	stick_pos=Vector2.ZERO
	tap_to=null
	velocity=Vector2.ZERO
	focus=0
	buttons.clear()

func enter(next,write=true):
	# Restarting a roundup keeps its layout. Riding again rolls a new one.
	if next=="roundup" and (phase!=next or range_layout==0):range_layout=maxi(1,randi())
	reset_input()
	overlay=""
	phase=next
	age=0
	timer=0
	rest=0
	stride=0
	dust.clear()
	if write and not visiting and next in Record.STEPS:
		has_save=run.keep(next)
		lasting=has_save
	if cattle():
		herd=Herd.new()
		herd.setup(next,s.layout if next!="roundup" else range_layout)
		partner=2
		player=Herd.START
		chart=FieldMap.new()
		friend=0
		if next=="watch":
			player=Vector2(494,369)
			var w=Watch.plan(s)
			partner=w.partner
			s.helper=NAMES[partner-1]
			herd.stamina=w.stamina
			if w.lesson:herd.bolt_range=22.0
			if w.rested:herd.recovery=16
			if Weather.wet(s,next):herd.bolt_range+=12
			say(w.message,5)

		if next=="roundup":
			friend=Loyalty.helper(s)
			partner=friend if friend else 3
			if s.cinch=="loose":
				herd.stamina=55
				herd.recovery=5
				say("Kit left the cinch loose. Juniper tires sooner.",5)
			elif friend:say(NAMES[friend-1]+" will take the first steer you turn. Search all twelve landmarks.",5)
			else:say("Look around the twelve landmarks. Tap the map for names.",5)
		facing=Vector2.RIGHT
	elif next in Rustle.RIDES:
		chart=FieldMap.new()
		rustle.begin(self,next)
	elif next=="stampede":
		chart=FieldMap.new()
		storm.begin(self)
	elif next=="camp":
		player=Vector2(480,385)
		facing=Vector2.UP
	elif next=="tracks":
		trail=0
		rabbit_pos=TRACKS[2]
		rabbit_goal=rabbit_pos
		flushed=false
		say("Rain is washing out the prints. Get close to read them." if Weather.wet(s,next) else "Look northwest for fresh tracks. Walk near the rabbit.",4)
		player=Vector2(586,457)
		facing=Vector2.LEFT
	elif next=="chase":
		herd=Herd.new()
		player=Vector2(867,373)
		facing=Vector2.LEFT
		outlaw=Vector2(637,360)
		caught=false

		say("Catch the gray! Gallop west and follow the rider’s turns.",3.0)
	if world():
		camera=cam_goal()
	queue_redraw()

func fresh():
	visiting=false
	retrying=false
	run=Record.new()
	s=run.data
	s.layout=maxi(1,randi())
	# Everyone meets the storm on a first run. After that the sky decides.
	s.weather=["early","late"].pick_random() if has_save else "late"
	enter("drive")
func cam_goal():
	if phase=="camp":
		return Vector2(clampf(player.x-320,90,230),clampf(player.y-299,64,137))
	if ranging():return (player-Vector2(320,192)).clamp(Vector2.ZERO,Herd.MAP_SIZE-Vector2(640,360))
	var bias=92 if cattle() else (-84 if phase in ["tracks","chase"] else 0)
	return (player-Vector2(320-bias,194)).clamp(Vector2.ZERO,Vector2(512,344))
func popup(key):
	reset_input()
	overlay=key
	queue_redraw()
func pause():
	if overlay=="hand":
		choose("stand")
		return
	if overlay=="help":popup("pause")
	elif overlay!="": popup("")
	elif phase!="title":popup("pause")
func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and world() and overlay=="" and is_node_ready():
		popup("pause")
func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		joystick=false
		match event.keycode:
			KEY_ESCAPE,KEY_P: pause()
			KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_SPACE: confirm()
			KEY_UP,KEY_W,KEY_LEFT,KEY_A: shift_focus(-1)
			KEY_DOWN,KEY_S,KEY_RIGHT,KEY_D: shift_focus(1)
			KEY_M: sound_switch()
			KEY_TAB:
				if ranging() and overlay in ["","chart"]:popup("" if overlay=="chart" else "chart")
			KEY_J:
				if phase=="camp" and overlay in ["","journal"]:popup("" if overlay=="journal" else "journal")
			KEY_H: guide=not guide
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5:
				var num=event.keycode-KEY_1
				if not buttons.is_empty() and num<buttons.size(): choose(buttons[num][1])
	elif event is InputEventJoypadButton and event.pressed:
		joystick=true
		touch=false
		match event.button_index:
			JOY_BUTTON_Y:
				if ranging() and overlay in ["","chart"]:popup("" if overlay=="chart" else "chart")
			JOY_BUTTON_A,JOY_BUTTON_X:confirm()
			JOY_BUTTON_B,JOY_BUTTON_START:pause()
			JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT:shift_focus(-1)
			JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT:shift_focus(1)
	elif event is InputEventScreenTouch:
		touch=true
		pointer(event.position,event.index,event.pressed)
	elif event is InputEventScreenDrag and event.index==move_id:
		stick_pos=((event.position-stick_center)/33).limit_length()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		pointer(event.position,-1,event.pressed)

func pointer(pos,id,down):
	if not down:
		if move_id==id:
			move_id=-9
			stick_pos=Vector2.ZERO
		if boost_id==id: boost_id=-9
		return
	for b in buttons:
		if b[0].has_point(pos):
			choose(b[1])
			return
	if not world() or overlay!="":return
	if ranging() and Rect2(290,5,142,55).has_point(pos):popup("chart")
	elif pos.x>579 and pos.y<65:popup("pause")
	elif phase=="camp" and pos.x>457 and pos.y<55:popup("journal")
	elif touch and pos.distance_to(Vector2(583,277))<43:boost_id=id
	elif touch and pos.distance_to(Vector2(506,302))<41:interact()
	elif phase=="camp" and evening.hits.any(func(r):return r.has_point(pos)):
		for i in evening.hits.size():
			if evening.hits[i].has_point(pos):
				evening.open(self,i)
				break
	elif touch and pos.x<300:
		move_id=id
		stick_center=pos
		stick_pos=Vector2.ZERO
		tap_to=null
	elif not touch:
		if pos.y>305 and pos.x>465: interact()
		else: tap_to=pos+camera

func shift_focus(n):
	if not buttons.is_empty(): focus=posmod(focus+n,buttons.size())
func confirm():
	if not buttons.is_empty():
		choose(buttons[mini(focus,buttons.size()-1)][1])
	elif world() and overlay=="":interact()
func sound_switch():
	muted=not muted
	AudioServer.set_bus_mute(0,muted)
func choose(key):
	if not music.playing:music.play()
	fx.pitch_scale=1.0
	if Loyalty.action(self,key):return
	if storm.action(self,key):return
	if rustle.action(self,key):return
	if evening.action(self,key):return
	match key:
		"begin":
			fresh()
			popup("brief")
		"continue":
			retrying=false
			storm.bonus=false
			enter(s.phase,false)
		"new":popup("confirm")
		"cancel","resume":popup("")
		"back":popup("pause")
		"pause","help":popup(key)
		"sound": sound_switch()
		"guide": guide=not guide
		"title":
			visiting=false
			run=Record.new()
			s=run.data
			enter("title",false)
			has_save=run.resume()
		"restart":enter(phase,phase in Record.STEPS and not retrying and not (phase=="stampede" and storm.bonus))
		"book","cuff","coin":
			s.tally=key
			s.coin=1 if key=="coin" else 0
			s.kit=-1 if key=="book" else 1
			enter("credit")
		"credit","silent","boast":
			s.nell={"credit":1,"silent":0,"boast":-1}[key]
			enter("camp")
			say({"credit":"Nell saves you a seat by the fire.","silent":"Nell takes her plate to the wagon.","boast":"Nell rolls up her bedroll and walks off."}[key])
		"hunt":enter("tracks")
		"reckoning":enter("reckoning")
		"result":enter("result")
		"retry":
			retrying=true
			enter("drive",false)
		"chase":enter("chase")
		"send":
			s.mare="rescued" if trusted() else "lost"
			enter("morning")
		"payoff":
			s.coin+=3
			s.mare="sold"
			s.kit-=1
			enter("morning")
		"leave":
			s.mare="lost"
			enter("morning")
		"roundup":enter("roundup",false)

func trusted():
	return Watch.plan(s).trusted

func closest():
	var best=-1
	var r=59.0
	for i in evening.SPOTS.size():
		var dist=evening.SPOTS[i].distance_to(player)
		if dist<r:
			r=dist
			best=i
	return best
func interact():
	if cattle():
		if herd.call_hand(player):
			cue("call")
			say(NAMES[partner-1]+((" leaves the tail for all %d. Nobody’s watching the back."%herd.bunch().size() if herd.bunch().size()>1 else " leaves the tail to fetch it. Nobody’s watching the back.") if herd.column and herd.column.walking() else " is bringing up the rear."),2.8)
		elif herd.helped>=0:say("Your partner is already riding.",1.6)
		else:say("Find a stray first. Tap the map to see landmarks.",3)
	elif phase=="stampede":storm.interact(self)
	elif phase in Rustle.RIDES:rustle.interact(self)
	elif phase=="camp":
		var idx=closest()
		if idx<0:say("Walk up to a hand or the campfire first.")
		else:evening.open(self,idx)
	elif phase=="tracks":
		if trail==2 and rabbit_pos!=rabbit_goal:say("Let it settle in the brush.")
		elif quarry().distance_to(player)>track_range():say("Move closer. Rain has blurred the trail." if Weather.wet(s,phase) else "Get closer to the trail.")
		else:
			trail+=1
			cue("gate")
			if trail==3:enter("rabbit")
			else:say(["","Fresh prints in soft earth. Head northwest.","Walk now. Running will scare the rabbit."][trail],2.5)

func motion():
	var v=stick_pos
	if Input.get_connected_joypads().size()>0:
		var analog=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
		if analog.length()>0.2:v=analog
	var keys=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	keys+=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if keys.length()>0.1:v=keys
	if v.length()>0.08:tap_to=null
	if tap_to!=null:
		if player.distance_to(tap_to)<7:tap_to=null
		else:v=player.direction_to(tap_to)
	return v.limit_length()

# Update at the Godot physics rate. A dialog never consumes in-world time.
func _physics_process(dt):
	if not world() or overlay!="":return
	age+=dt
	timer-=dt
	var v=motion()
	var sprint=v.length()>0.15 and (boost_id!=-9 or Input.is_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0,JOY_BUTTON_RIGHT_SHOULDER) or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)>0.4)
	var speed=herd.gait(dt,sprint) if mounted() else (98 if sprint else 65)
	velocity=velocity.move_toward(v*speed,dt*650)
	var old=player
	if phase=="camp":
		player=(player+velocity*dt).clamp(Vector2(149,181),Vector2(811,438))
		if Rect2(194,133,117,81).has_point(player) or Rect2(692,140,98,46).has_point(player):player=old
	elif ranging():player=herd.bound_rider(player+velocity*dt)
	else:player=Herd.bound(player+velocity*dt,player)
	var actual=old.distance_to(player)/dt
	if phase=="tracks":stalk(dt,sprint)
	if actual>2:
		facing=velocity.normalized()
		stride+=actual*dt
		foot-=dt
		if foot<=0:
			foot=0.135 if actual>105 else 0.25
			if mounted():
				if not Weather.wet(s,phase):dust_at(player)
				hoof.pitch_scale=randf_range(0.85,1.12)
				hoof.play()
	puffs(dt)
	camera=camera.lerp(cam_goal(),1-exp(-dt*7))
	if phase=="chase":
		herd.jostle(dt,[Herd.Nerves.rider(player,actual),Herd.Nerves.rider(outlaw,120)])
		var lead=maxf(0,age-1.5)
		if not caught and lead>0 and rest==0:
			outlaw.x=637-lead*86
			outlaw.y=360+sin(lead*2.2)*64
			if Engine.get_physics_frames()%6==0 and not Weather.wet(s,phase):dust_at(outlaw)
		if player.distance_to(outlaw+Vector2(45,0))<46 and not caught and rest==0:
			caught=true
			cue("gate")
			say("You have the reins! The rider disappears into the brush.")
		if caught or outlaw.x<81:
			if not caught:
				outlaw.x=80
				say("The rider vanishes into the trees.")
			rest+=dt
			if rest>1.2:
				s.mare="caught" if caught else "lost"
				enter("morning")
		return
	if phase=="stampede":
		chart.update(self)
		storm.tick(self,dt,actual)
		return
	if phase in Rustle.RIDES:
		chart.update(self)
		rustle.tick(self,dt,actual)
		return
	if not cattle():return
	var before=herd.in_pen()
	var alarms=herd.scares
	var fallen=herd.dropped()
	var raised=herd.brought_up()
	var shaken=herd.shaken
	var cuts=herd.cuts
	var walking=herd.column!=null and herd.column.walking()
	herd.partner=partner
	herd.tick(dt,player,actual)
	if herd.dropped()>fallen:
		# Your partner rides the tail and calls it out, unless you sent them off.
		var near=player.distance_to(herd.lot[-1].p)<Herd.SIGHT
		if herd.helped==-1:
			cue("low")
			say(NAMES[partner-1]+": “One’s falling out at the back!”",4)
		elif near:say("One is falling out of the line. Nobody else saw it.",4)
	if herd.brought_up()>raised:
		cue("gate")
		say("Back in line. Up front they never knew it was gone.",3)
	if walking:
		# Dust hangs over the drag end.
		if Engine.get_physics_frames()%5==0:dust_at(herd.column.place(Vector2(randf_range(120,herd.Column.LENGTH+30),randf_range(-44,44))))
		if not herd.column.walking():say("The herd has stopped to water. Bring up the last of them.",4)
	if ranging():chart.update(self)
	if phase=="drive" and not retrying and not s.red and player.distance_to(herd.lot[2].p)<78 and actual<98 and not herd.lot[2].home:
		s.red=true
		say("White ear. A V on the hide. That’s the Vela mark.",3.4)
	if herd.cuts>cuts:
		cue("gate")
		say("Cut it off! Juniper finds a second wind.",2.4)
	elif herd.shaken>shaken:
		cue("low")
		say("You shook one loose! Go and bring it back.",3.5)
	elif herd.scares>alarms:
		cue("low")
		say("Easy! Gallop through again and one will break away." if phase=="roundup" else "Easy! Ease off the gallop near the herd.",2.5)
	if herd.in_pen()>before:
		cue("gate")
		say("Back with the herd!   "+str(herd.in_pen())+" of "+str(herd.total()),1.6)
	if herd.in_pen()==herd.total():
		rest+=dt
		if rest>1.1:
			if phase=="drive":
				s.passed=herd.qualified() or (retrying and s.passed)

				s.saved=0
				for a in herd.lot:
					if a.worked and not a.drop:s.saved+=1
				if not retrying:
					s.dropped=herd.dropped()
					s.brought=herd.brought_up()
					if s.dropped>0 and s.brought==s.dropped:s.tom+=1
				s.scares=herd.scares
				s.seconds=roundi(herd.elapsed)
				if retrying:
					retrying=false
					enter("result")
				else:enter("tally")
			elif phase=="watch":
				s.watch_calls=herd.assist_used
				if Weather.wet(s,"watch") and s.stampede=="":
					storm.bonus=false
					enter("stampede")
				else:enter("incident")
			else:
				round_time=roundi(herd.elapsed)
				enter("score",false)

func _process(dt):
	clock+=dt
	queue_redraw()

func _draw():
	buttons.clear()
	if phase=="title":
		draw_texture(SKY,Vector2.ZERO)
		heading(320,149,"The Eighth Stray",19,INK)
		if has_save:
			button(Rect2(70,272,150,37),"Recover save" if run.recovered else "Continue","continue",1)
			button(Rect2(245,272,150,37),"New ride","new")
		else:
			button(Rect2(141,272,166,37),"Ride out","begin",1)
		button(Rect2(420 if has_save else 331,272,152,37),"Practice","practice")
		txt(320,334,"B E L L   O U T F I T      /      S O U T H   T E X A S      /      1 8 8 0",11,Color("ebbb81"),true)
	elif phase=="camp":
		evening.draw(self)
	elif world():
		draw_world()
		hud()
	else:
		if phase in ["credit","rabbit"]:
			camera=Vector2(272,164)
			draw_ground()
			draw_texture(WAGON,screen(Vector2(385,222)))
			box(SCREEN,Color("56202987"))
			fire(FIRE)
		else:draw_texture(SKY,Vector2.ZERO)
		box(SCREEN,Color("211627ac"))
		event_card()
	if overlay!="":
		buttons.clear()
		box(SCREEN,Color("181324aa"))
		show_overlay()

# Sort by ground contact so the rider can pass in front of or behind the herd.
func night():
	return phase in ["watch","chase","stampede"] or phase=="string" and s.deal=="quiet"

func light_world():
	lamps.clear()
	gloom=Color.WHITE
	if not night():return
	gloom=Color(0.27,0.33,0.52) if Weather.wet(s,phase) else Color(0.36,0.42,0.68)
	lamps.append([player,sight()*0.72])
	if phase in ["watch","chase"]:lamps.append([FIRE,175.0])
	elif phase=="stampede":
		# A strike shows the whole herd for a moment. It fades softly and never strobes.
		gloom=gloom.lerp(Color(0.86,0.9,1.0),storm.flash*0.75)
		lamps.append([storm.lead,105.0])
	else:
		lamps.append([Rustle.PEN+Vector2(-64,34),150.0])
		for w in rustle.watchers:lamps.append([w.p,95.0])

func draw_world():
	light_world()
	if ranging():
		Land.paint(self)
		motes()
	else:draw_ground()
	if phase in ["camp","watch","chase"]:
		draw_texture(WAGON,screen(Vector2(386,221)),shade(Vector2(450,300)))
		for k in 3:
			var p=screen(Vector2(496+k*74,492))
			var lit=shade(Vector2(516+k*74,500))
			box(Rect2(p.x,p.y,44,17),INK);box(Rect2(p.x+2,p.y+2,40,13),[Color("3c7069"),RUST,Color("ce9749")][k]*lit)
			box(Rect2(p.x+3,p.y+3,9,11),TAN*lit)
	if phase in Rustle.RIDES:rustle.ground(self)
	var actors = rustle.actors(self) if phase in Rustle.RIDES else storm.actors(self) if phase=="stampede" else []
	if herd.column:
		var line=herd.column
		for i in line.cattle.size():
			var slot=line.cattle[i]
			actors.append([line.points[i],line.coats[i],line.front*GAIT+i*23+line.beasts[i].step*1.4,Herd.Nerves.face(line.beasts[i],line.heading(slot.x) if line.walking() else (Vector2.LEFT if i%3==1 else Vector2.RIGHT))])
		# Tom rides point and Kit rides flank, unless either is your partner today.
		if partner!=3:actors.append([line.place(line.POINT),7,line.front*GAIT,line.heading(0)])
		if partner!=1:actors.append([line.place(line.FLANK),5,line.front*GAIT,line.heading(190)])
	elif phase!="stampede":
		var beds=herd.herd_spots()
		for i in beds.size():
			var b=herd.beds[i] if i<herd.beds.size() else Herd.Nerves.calm()
			actors.append([beds[i],i%3,b.step*1.4,Herd.Nerves.face(b,Vector2.LEFT if i%2==1 else Vector2.RIGHT)])

	if cattle():
		# Every animal is drawn wherever it stands, so it rides into view from the screen edge.
		# Being seen only decides markers, the chart and herding.
		for a in herd.lot:
			var walking_on=a.home and herd.column and herd.column.walking()
			actors.append([a.p,a.coat,(herd.column.front*GAIT+a.slot.x if walking_on else a.stride)+a.beast.step*1.4,Herd.Nerves.face(a.beast,herd.column.heading(a.slot.x) if walking_on else Vector2(a.facing,0)) if a.home else Vector2(a.facing,0) if a.v.length()<6 else a.v])
		var hd=Vector2.LEFT if herd.helped==-1 else herd.helper.direction_to(herd.lot[herd.helped].p)
		if herd.column and herd.helped==-1:hd=herd.column.heading(herd.Column.LENGTH)
		actors.append([herd.helper,4+partner,age*99 if herd.helped!=-1 else herd.column.front*GAIT if herd.column else 0,hd])
	if phase=="chase":
		var gray=outlaw+Vector2(45,0)
		if not caught:
			actors.append([outlaw,15,age*125,Vector2.LEFT])
			draw_line(screen(outlaw)-Vector2(0,16),screen(gray)-Vector2(0,19),TAN,1)
		actors.append([gray,12,age*130 if not caught else 0,Vector2.LEFT])
	if ranging():actors.append_array(Land.standing(self))
	actors.append([player,4 if mounted() else 8,stride,facing])
	actors.sort_custom(func(a,b):return a[0].y<b[0].y)
	for item in actors:
		if item[1]==-1:
			Land.draw_prop(self,item[2])
			continue
		pawn(item[0],item[1],item[2],item[3])
		if ranging() and Land.water(item[0]):
			# Standing in it, not on it.
			var w=screen(item[0])
			box(Rect2(w.x-19,w.y-7,38,10),Color("3c929699")*gloom)
			for k in 2:box(Rect2(w.x-21+k*4+sin(clock*3+k)*2,w.y-8+k*9,34-k*4,1),Color("c8f0e2bb")*gloom)
	# Anyone behind scenery shows through on top, so red stock never vanishes into red rock.
	if ranging():
		var tall=actors.filter(func(a):return a[1]==-1)
		var kept=Land.watched(self)
		for item in actors:
			if item[1]>=0 and item[0] in kept and tall.any(func(a):return Land.hides(a[2],item[0])):
				var tint=shade(item[0])
				tint.a=0.85
				sprite(screen(item[0]),item[1],int(item[2]/9),item[3],1,tint)
	Weather.paint(self)
	if phase=="tracks":
		fire(FIRE)
	elif phase in ["watch","chase"]:
		fire(FIRE)
		for i in (0 if Weather.wet(s,phase) else 42):
			var pos=screen(Vector2(280+i*23,225+(i*83)%298+sin(clock*2+i)*3))
			box(Rect2(pos,Vector2(2,1)),Color(1,0.9,0.4,0.6+0.4*sin(clock*3+i)))
	if ranging():chart.tracks(self)
	if phase in Rustle.RIDES:rustle.over(self)
	if phase=="stampede":storm.over(self)
	if tap_to!=null:draw_arc(screen(tap_to),7,0,TAU,16,TAN,2)
	var bob=sin(clock*4)*2
	var me=screen(player)
	star(me-Vector2(0,50+bob) if mounted() else me-Vector2(0,42+bob),7,INK)
	star(me-Vector2(0,50+bob) if mounted() else me-Vector2(0,42+bob),5,GOLD)
	if phase=="chase":
		arrow(screen(outlaw)+Vector2(45,-40+bob))
		point_to(outlaw+Vector2(45,0),GOLD)
	if cattle():
		var idx=herd.nearest(player)
		for i in herd.lot.size():
			var a=herd.lot[i]
			if a.home or not a.seen:continue
			if phase=="watch" and player.distance_to(a.p)>sight():
				if i==idx:point_to(a.p,TAN)
				continue
			var p=screen(a.p)
			if a.alarm>0.4:tag(p-Vector2(0,35),"!",Color("ff7a48"))
			elif guide or i==idx:
				arrow(p-Vector2(0,34+bob),GOLD if i==idx else WHITE)
				if i==idx and guide:
					var behind=p-a.p.direction_to(herd.goal(a.p))*56
					draw_arc(behind,10+bob,0,TAU,20,Color("291c2999"),3)
					draw_arc(behind,10+bob,0,TAU,20,Color("fff6c9fa"),1)
			if a.loose and Rect2(20,70,600,230).has_point(screen(a.p)):tag(screen(a.p)-Vector2(0,46),"Shaken loose",Color("ff9a68"))
			if a.drop and Rect2(20,70,600,230).has_point(screen(a.p)):tag(screen(a.p)-Vector2(0,46),"Fell out",Color("ff9a68"))
			if i==idx:point_to(a.p,GOLD)

		if ranging() and idx!=-1:point_to(herd.goal(player),Color("8fe6a1"))
		if herd.helped!=-1:tag(screen(herd.helper)-Vector2(0,50),NAMES[partner-1])
	elif phase=="tracks":
		var target=quarry()
		for k in 3:
			var q=screen(target)+Vector2(k*7,k*6)
			for j in [-1,1]:box(Rect2(q+Vector2(j*3,0),Vector2(3,5)),INK)
		if trail==2:
			var b=screen(target)-Vector2(12,10+abs(sin(clock*16))*7 if rabbit_pos!=rabbit_goal else 10)
			draw_circle(b,6,WHITE)
			draw_circle(b-Vector2(4,5),4,TAN)
			box(Rect2(b.x-6,b.y-15,3,10),WHITE);box(Rect2(b.x-1,b.y-13,2,9),TAN)
			box(Rect2(b.x-7,b.y-7,2,2),INK)
		if not Weather.wet(s,phase) or player.distance_to(target)<100:
			arrow(screen(target)-Vector2(0,31+bob))
		else:
			draw_arc(screen(target),14+bob,0,TAU,16,Color("f4d49288"),1)
		point_to(target,GOLD)

func hud():
	var act="" if phase=="chase" else "Call" if cattle() or phase=="stampede" else ("Read" if phase=="tracks" else rustle.label(self) if phase in Rustle.RIDES else "Talk")
	var top="THE EIGHTH STRAY"
	if phase=="drive":
		var count=0
		for a in herd.lot:
			if a.worked and not a.drop:count+=1
		top+="   4 PM   /   WORKED "+str(count)
	var goal="Search near the three landmarks"
	if phase=="watch":
		top="WATCH   /   "+Weather.label(s,phase)+("   /   LAMP" if "lamp" in s.done else "")
		goal="Bring both strays back to the herd"
	elif phase=="tracks":
		top="CREEK TRACKS   /   "+Weather.label(s,phase)
		goal="Walk up to the rabbit" if trail==2 else ("Read the fading prints up close" if Weather.wet(s,phase) else "Follow the prints northwest")
	elif phase=="chase":
		top="THE GRAY MARE   /   "+Weather.label(s,phase)
		goal="Get close before the west woods"
	elif phase=="roundup":
		top="OPEN ROUNDUP"
		goal="Return all 12 to the herd"
	elif retrying:top="FLANK TRIAL"
	if ranging():
		goal="Found %d   /   Back with herd"%chart.found
	if phase in Rustle.RIDES or phase=="stampede":
		var words=storm.heading(self) if phase=="stampede" else rustle.heading(self)
		top=words[0]
		goal=words[1]
	plate(Rect2(10,9,271,48))
	txt(23,27,top,11,GOLD)
	txt(23,45,goal,13,WHITE)
	if cattle() or phase=="tracks":
		txt(253,39,str(herd.in_pen())+"/"+str(herd.total()) if cattle() else str(trail)+"/3",15,GOLD,true)
	if phase=="stampede":txt(250,43,"%d%%"%int(storm.progress()*100),15,Color("8fe6a1") if storm.pressing>0 else GOLD,true)
	if mounted():
		plate(Rect2(443,10,133,41))
		txt(454,27,("WINDED" if herd.winded else "MARE"),11,TAN)
		txt(549,27,"DRAG" if not s.passed or phase=="drive" else "FLANK",10,GOLD,true)
		box(Rect2(454,33,110,7),Color("624538"))
		box(Rect2(454,33,round(110*herd.stamina/100),7),GOLD if herd.stamina>27 else Color("ff5636"))
	if ranging():chart.draw(self,false)
	elif cattle():
		# The green cluster marks the grazing cattle.
		plate(Rect2(293,10,136,48))
		var origin=Vector2(301,15)
		for p in Herd.MAIN:
			box(Rect2((origin+(p-Vector2(50,205))*Vector2(0.113,0.1)).round(),Vector2(3,3)),Color("7aba75"))

		for a in herd.lot:
			if phase=="watch" and not a.home and player.distance_to(a.p)>sight():continue
			var dot=origin+(a.p-Vector2(50,205))*Vector2(0.113,0.1)
			box(Rect2(dot.round(),Vector2(4,4)),Color("7aba75") if a.home else TAN)
		var center=origin+(player-Vector2(50,205))*Vector2(0.113,0.1)
		star(center.round(),5,GOLD)
	plate(Rect2(585,10,44,41))
	for i in [600,610]:box(Rect2(i,23,5,15),TAN)
	var msg=""
	if timer>0:msg=banner
	elif phase=="drive" and age<7 and herd.in_pen()==0:msg="The herd won’t wait. Start southwest at West Windmill."
	elif phase=="drive" and age<14:msg="Flank trial   •   Work 2 strays and keep stamina above zero."
	elif phase=="drive" and herd.tired:msg="Mare winded. Finish the drive to unlock a retry."
	
	elif ranging() and phase!="stampede" and herd.nearest(player)==-1 and chart.found<herd.total():
		msg="Tap map for landmarks   •   Pale ground shows your route"
	elif phase=="tracks":msg="Walk the last few yards. Read the trail beside the rabbit." if trail==2 else "Follow the prints northwest. Read them up close."
	elif phase=="watch" and age<10:msg="Rain makes cattle jumpy. Ride slowly and watch for movement." if Weather.wet(s,phase) else "Ride slowly. Give the strays room to settle."
	if msg!="" and overlay=="":
		var w=FONT.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+28
		var y=78 if (touch and phase!="camp") or screen(player).y>272 else 291
		plate(Rect2(320-w/2,y-19,w,29))
		txt(320,y,msg,13,TAN,true)
	if touch:pad(act,mounted())
	else:
		# The riding hint steps aside once you have the hang of it.
		if age<24:plate(Rect2(12,318,300,31))
		var left="WASD / Arrows    Ride       Shift    Gallop" if mounted() else "WASD / Arrows    Walk       Shift    Run"
		if joystick:left="Left stick    Move       RT    Quicken"
		if age<24:txt(162,339,left,12,TAN,true)
		if phase=="chase":return
		plate(Rect2(464,318,164,31))
		txt(546,339,("A    " if joystick else "E / Space    ")+(act+" "+NAMES[partner-1] if act=="Call" else act),12,GOLD,true)

func card(title,who,lines,options,row=-1):
	var h=97+lines.size()*18+options.size()*39
	var top=floor((360-h)/2)
	plate(Rect2(77,top,486,h),INK,GOLD)
	var x=103 if row<0 else 154
	if row>=0:
		plate(Rect2(94,top+10,52,52),Color("704137"))
		draw_texture_rect_region(FOLK,Rect2(96,top+12,48,48),Rect2(204,row*48+7,24,24))
	txt(x,top+26,who,11,GOLD)
	txt(x,top+53,title,21,WHITE,false,TITLE)
	var y=top+80
	for ln in lines:
		txt(103,y,ln,14,TAN)
		y+=18
	y+=1
	for b in options:
		button(Rect2(100,y,440,33),b[0],b[1])
		y+=39

func event_card():
	match phase:
		"reckoning","saddle":Loyalty.card(self)
		"calm":storm.card(self)
		"empty","parley","supper","second":rustle.card(self)
		"tally":
			card("A blank line","KIT BELL    /    THE HERD",[
				"“That red one makes eight through the broken fence today.",
				"Aunt Ada says we’re counting Bell cattle. Let’s leave it at that.”",
				"You saw the Vela mark. Kit offers you a silver dollar." if s.red else "A white ear sticks up from the lot. Kit holds out a dollar."],
				[["Enter all eight in Ada’s book","book"],["Pencil eight on my cuff. Keep it between us.","cuff"],["Take the dollar. Leave the page blank.","coin"]],9)
		"credit":
			card("Who did the work?","SUPPER    /    A PLACE AT THE FIRE",[
				"Kit raises his cup. “Our new hand brought in the last three!”",
				"Nell looks up. She’d been turning strays since before breakfast.",
				("Tom counted twice. Every one that fell out came back up." if s.brought==s.dropped else "Tom is %d short tonight. Nobody at the back saw them go."%(s.dropped-s.brought)) if s.dropped>0 else "The whole outfit is waiting for a speech.",Weather.forecast(s)],
				[["To Nell. She kept the herd together.","credit"],["Nod and sit down.","silent"],["Good thing I was there to do Nell’s job.","boast"]],10)
		"rabbit":
			card("Supper in the grass",Weather.label(s,"tracks")+"    /    THE LAST TRACK",[
				"A rabbit freezes at the edge of the creek. It’s enough for two.",
				"Nell missed supper and the cook has an empty pot."],
				[["Bring it back and save Nell a plate","share"],["Sell the game to a drover for $1","sell"],["Let it go and head back to the fire","spare"]])
		"incident":
			var response="Send "+s.helper+"   •   A friend will bring her home" if trusted() else "Stay with the herd   •   Lose the gray"
			card("Hooves in the dark","LAST WATCH    /    A STRANGER AT THE CREEK",[
				{"turned":"The herd is still winding down. A singing rider takes the cook’s gray.","ran":"Half the crew is chasing cattle. A singing rider takes the cook’s gray."}.get(s.stampede,"A rider slips past, singing low, with the cook’s gray in tow."),
				"“Three dollars says you were asleep,” he whispers.",
				Watch.plan(s).offer],
				[["Chase him   •   Timed ride west","chase"],[response,"send" if trusted() else "leave"],["Look away   •   Take $3","payoff"]],16)
		"morning":
			var words={"book":"“Your eight are in Ada’s book. Will you stand by that count?”","coin":"Kit answers for you. “Never saw her cattle.” You feel the coin.","cuff":"Rain blurred your tally. Inés asks if anybody else saw them."}
			var proof="You point out the red steer. Inés recognizes the V on its side." if s.red else "You describe a white ear. Inés will have to check the herd."
			if s.tally=="coin":proof="Inés looks past Kit. She’ll be asking around at Fort Griffin."
			if s.tally=="cuff":proof="Nell steps up. “I saw all eight.”" if s.nell>0 else "Nell keeps walking. Inés leaves without a witness."
			card("A visitor at breakfast","INÉS VELA    /    DAY TWO",[
				"“I was told you were riding drag. I’m missing forty steers.”",
				words.get(s.tally,"Inés asks whether anyone kept count."),proof,
				{"sold":"The cook searches for his mare. Your pocket feels heavy.","lost":"The cook walks beside the wagon. His gray is gone.","rescued":s.helper+" led the gray home. The cook has saved you both a plate.","caught":"The cook tips his hat. “I owe you one for bringing her back.”"}.get(s.mare,""),
				Watch.plan(s).breakfast],
				[["Answer Ada about Kit","reckoning"] if s.promise=="pledged" else ["Hear Tom’s verdict","result"]],18)
		"result":
			var stat="Worked %d / 3    •    %s    •    %ds    •    Purse $%d" % [s.saved,"Dropouts %d / %d"%[s.brought,s.dropped] if s.dropped>0 else "%d bolts"%s.scares,s.seconds,s.coin]
			var reason="“Take the flank tomorrow. Keep an eye out for that white ear.”" if s.passed else ("“Work two head yourself and I’ll move you up.”" if s.saved<2 else "“Your mare was spent. Ease off the gallop and try again.”")
			if s.stampede=="turned":reason="“You turned a stampede. "+("Take the flank tomorrow.”" if s.passed else "Now work two head and flank’s yours.”")
			var note="Nell will vouch for you." if s.nell>0 else ("Nell wants your job." if s.nell<0 else "Nell is keeping her distance.")
			card("Promoted to Flank" if s.passed else "Still riding drag","TOM PRICE    /    END OF THE FIRST MILE",[reason,stat,note+"  "+("Kit adds a cabin to the sketch." if s.kit>0 else "Kit folds up his drawing.")],
				[["Day two   •   The empty saddles" if s.deal=="" or not Rustle.spoken(s) else "Day two record","day_two" if s.deal=="" or not Rustle.spoken(s) else "day_record"],["Open roundup   •   12 head","roundup"],["Ride the trial again" if not s.passed else "Practice the flank trial","retry"],["Bonus ride and crew memories","extras"],["Back to title","title"]],11)
		"score":
			card("The herd settles","OPEN ROUNDUP",[("All twelve accounted for in %d seconds." % round_time if herd.shaken==0 else "All twelve in, and %d you shook loose. %d seconds." % [herd.shaken,round_time]),"Calls for help   %d      •      Bolts   %d      •      Cut off   %d" % [herd.assist_used,herd.scares,herd.cuts],"Fell out of line   %d      •      Brought back up   %d" % [herd.dropped(),herd.brought_up()]],[["Ride again","roundup"],["Back to camp record","result"]])
func show_overlay():
	if overlay=="chart":
		chart.draw(self,true)
		return
	if rustle.menu(self,overlay):return
	if evening.menu(self,overlay):return
	match overlay:
		"brief":card("The last three","TOM PRICE    /    MEDINA COUNTRY, 1880",["“You’re riding drag. That’s the dusty end of a thousand head.","They won’t wait. Try West Windmill, Twin Oaks and Red Bluff.”","Work two yourself without draining your mare to earn Flank.","Tap the map or press Tab. Find a stray before calling Nell."],[["Take the reins","resume"]],11)
		"confirm":card("Start over?","TRAIL RECORD",["Starting a new ride replaces your local story checkpoint."],[["Keep my progress","cancel"],["Start a new ride","begin"]])
		"pause":
			var items=[["Resume","resume"],["How to play","help"],["Sound   •   "+("off" if muted else "on"),"sound"]]
			if phase=="camp":items.append(["Crew and supplies","journal"])
			elif world():items.append(["Restart this scene","restart"])
			items.append(["Return to title","title"])
			card("Trail journal","BELL OUTFIT",["Camp visit only. Your story save is safe." if visiting else "Continue restarts the current story scene." if lasting else "Saving is unavailable here. Keep this session open."],items)
		"help":card("Working the herd","FIELD NOTES",[
			"The herd keeps walking. Catch it up and strays will fall in.",
			"Tired cattle fall out of the line. Watch the back or miss them.",
			"Gold points to spotted stock. Green points toward home.",
			"Gallop close and one may bolt. Race to its shoulder to turn it.",
			"Work two of three yourself and never empty the mare’s bar.",
			"Tap map or use Tab / Y. Call only works on spotted cattle.",
			"At camp, tap labels or walk up and use Visit. J opens the journal.",
			"Move with the left thumb. Hold Ride to speed up." if touch else "Move with WASD or stick. Shift / RT speeds up. E / A acts."],
			[["Guide rings   •   "+("on" if guide else "off"),"guide"],["Back","back"]])

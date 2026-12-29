extends RefCounted
const Stock=preload("res://src/herd.gd")
const Land=preload("res://src/range_land.gd")
var visited={}
var found=0
var volunteered=false
func update(g):
	visited[Vector2i(g.player/160)]=true
	var n=0
	for a in g.herd.lot:
		if a.seen and not a.drop:n+=1
	if n>found:
		found=n
		g.cue("low")
		g.say("Spotted %d of %d   •   Push them to the walking herd."%[n,g.herd.total()],3)
	if g.phase=="roundup" and not volunteered and g.friend>0 and g.herd.helped<0:
		for a in g.herd.lot:
			if a.seen and a.worked and not a.home:
				volunteered=true
				g.herd.helped=g.herd.lot.find(a)
				g.say(g.NAMES[g.friend-1]+" rides over. “I’ve got this one. Go find the others.”",4)
				break

# Tracks are marks on the ground. They never turn to face the rider.
func tracks(g):
	var near=false
	for a in g.herd.lot:
		if a.seen:continue
		near=hoofprints(g,a.trail) or near
	if near:g.tag(g.screen(g.player)-Vector2(0,72),"Fresh tracks")

static func hoofprints(g,trail):
	var near=false
	for mark in trail:
		var d=g.player.distance_to(mark.p)
		if d>340:continue
		if d<120:near=true
		# Prints sharpen as you ride up instead of appearing at once.
		var ink=clampf((340-d)/150,0,1)
		g.draw_set_transform(g.screen(mark.p),mark.a)
		for side in [-1,1]:
			g.box(Rect2(-3,side*3,6,3),Color(Color("693b28"),ink))
			g.box(Rect2(-2,side*3,3,2),Color(Color("39201d"),ink))
	g.draw_set_transform(Vector2.ZERO)
	return near

func draw(g,full):
	var base=Vector2(56,51) if full else Vector2(301,16)
	var size=Vector2(528,222) if full else Vector2(120,36)
	var scale=size/Stock.MAP_SIZE
	if full:
		g.plate(Rect2(36,10,568,337),g.INK,g.GOLD)
		g.heading(320,39,"Medina Range",20,g.TAN)
		g.txt(550,37,"N",13,g.GOLD,true)
		g.arrow(Vector2(566,32),g.GOLD,PI)
		g.box(Rect2(base,size),Color("724e36"))
	else:g.plate(Rect2(293,10,136,48))
	for c in visited:
		g.box(Rect2(base+Vector2(c)*160*scale,scale*160),Color("996c43" if full else "694636"))
	if full:
		for i in range(1,5):g.box(Rect2(base+Vector2(i*size.x/5,0),Vector2(1,size.y)),Color("e3bd7944"))
		for i in range(1,3):g.box(Rect2(base+Vector2(0,i*size.y/3),Vector2(size.x,1)),Color("e3bd7944"))
		for i in Stock.SEARCH.size():
			var p=base+Stock.SEARCH[i]*scale
			var col=g.GOLD if i<3 and g.phase=="drive" or i in g.rustle.marked(g) else g.TAN
			g.draw_circle(p,3,col)
			g.txt(p.x,p.y+15,Land.NAMES[i],11,col,true)
		if g.herd.column:
			var worn=Stock.Column.trail()
			for i in range(int(g.herd.column.front),int(g.herd.column.last),60):g.draw_circle((base+worn.sample_baked(i)*scale).round(),1,Color("e8c98a"))
		var tail=base+(g.herd.column.place(Vector2(Stock.Column.LENGTH*.5,0)) if g.herd.column else g.herd.herd_spots()[0] if g.phase=="stampede" else Vector2(960,364))*scale
		g.txt(tail.x,tail.y-14,"Herd",12,Color("adf3bc"),true)
		g.txt(320,291,"Gold star   You     /     Light ground   Explored     /     White   Found stock",12,g.TAN,true)
		g.button(Rect2(130,300,380,36),"Back to the saddle","resume",1)
	for p in g.herd.herd_spots():g.draw_circle((base+p*scale).round(),3 if full else 2,Color("91de93"))
	for a in g.herd.lot:
		if a.seen and not a.home:g.draw_circle((base+a.p*scale).round(),4 if full else 2,g.WHITE)
	g.star((base+g.player*scale).round(),6 if full else 4,g.GOLD)

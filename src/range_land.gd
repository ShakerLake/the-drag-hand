extends RefCounted
## One ground bake per session. Hoof trails connect districts, not individual strays.
const Herd = preload("res://src/herd.gd")
const NAMES = ["West Windmill","Twin Oaks","Red Bluff","Old Well","Cactus Flat","South Tank","Deadfall","North Cairn","Dry Wash","East Windmill","Three Rocks","Cottonwood"]
static var terrain: ImageTexture
# Tall things stand on the ground instead of being painted on it. Each is drawn in depth order.
static var props = []
static var cards = {}
var page: Image
var rng = RandomNumberGenerator.new()
var oaks = preload("res://art/oaks.png")
const BARK=Color("60362b")
const STONE=Color("91634a")
const INK=Color("422d31")
const SUN=Color("ffde8b")

static func prepare(g):
	if terrain == null:
		terrain = new().bake(g.GRASS.get_image(),g.MAP.get_image())

static func paint(g):
	prepare(g)
	g.draw_texture(terrain,-g.camera.round(),g.gloom)
	if g.gloom!=Color.WHITE:g.pools(terrain,Vector2.ZERO)
	# Light on the river and the tank.
	for i in 46:
		var at=Vector2(3085+(i*37)%104+sin(i)*9,fposmod(i*83+g.clock*13,1920))
		if water(at):g.box(Rect2(g.screen(at),Vector2(5+i%9,1)),Color("bfeadb99")*g.gloom)

# Things whose foot is on screen, ready to sort with riders and cattle.
static func standing(g):
	prepare(g)
	var view=Rect2(g.camera-Vector2(80,30),Vector2(800,520))
	var out=[]
	for p in props:
		if view.has_point(p.p):out.append([p.p,-1,p,Vector2.ZERO])
	return out

static func draw_prop(g,prop):
	var at=(g.screen(prop.p)-prop.o).round()
	var size=prop.r.size
	var tint=g.shade(prop.p)
	# Ease the fade so scenery never blinks.
	prop.fade=move_toward(prop.get("fade",1.0),0.45 if covers(g,prop) else 1.0,0.06)
	tint.a=prop.fade
	g.draw_texture_rect_region(prop.t,Rect2(at,size),prop.r,tint)
	if prop.has("mill"):
		var hub=g.screen(prop.p)+Vector2(0,-80)
		for k in 12:
			var axis=Vector2.RIGHT.rotated(k*TAU/12+floor(g.clock*12)*0.03)
			g.draw_line(hub,hub+axis*28,INK*tint,2)
			g.draw_line(hub+axis*11,hub+axis*27,Color("935242")*tint,7)
			g.draw_line(hub+axis*12,hub+axis*26,SUN*tint,4)
		g.draw_circle(hub,5,INK)
		g.draw_circle(hub,3,Color("e26638"))

# Never hide the rider, spotted stock or a horse on the string behind scenery.
static func watched(g):
	var out=[g.player]
	for a in g.herd.lot:
		if a.seen and not a.home:out.append(a.p)
	if g.phase=="stampede":out.append(g.storm.lead)
	if g.phase=="string":
		for h in g.rustle.horses:out.append(h.p)
	return out

static func hides(prop,q):
	# Compare the animal's whole body with the prop, not only its feet.
	return q.y<prop.p.y and Rect2(prop.p-prop.o,prop.r.size).grow(-8).intersects(Rect2(q-Vector2(16,26),Vector2(32,24)))

static func covers(g,prop):
	return watched(g).any(func(q):return hides(prop,q))

static func river(y):
	return 3062.0+sin(y*0.008)*34+sin(y*0.021)*12

static func water(p):
	if p.x>river(p.y)+16:return true
	var d=(p-(Herd.SEARCH[5]+Vector2(-58,-44)))/Vector2(92,37)
	return d.length_squared()<1

func roll(n):
	return rng.randi_range(-n,n)

func block(x,y,w,h,c):
	page.fill_rect(Rect2i(x,y,w,h),c)

func oval(x,y,w,h,c):
	for i in range(-h,h+1,2):
		var d=roundi(w*sqrt(1.0-pow(float(i)/(h+1),2)))
		block(x-d,y+i,d*2+1,2,c)

# Paint one tall thing on its own card and remember where its foot is.
func stand(x,y,w,h,paint_it:Callable,key="",extra={}):
	var foot=Vector2i(w/2,h-12)
	var tex=cards.get(key) if key!="" else null
	if tex==null:
		var ground_page=page
		page=Image.create(w,h,false,Image.FORMAT_RGBA8)
		paint_it.call(foot.x,foot.y)
		tex=ImageTexture.create_from_image(page)
		page=ground_page
		if key!="":cards[key]=tex
	var prop={"p":Vector2(x,y),"o":Vector2(foot),"t":tex,"r":Rect2(0,0,w,h)}
	prop.merge(extra)
	props.append(prop)

func oak(x,y):
	props.append({"p":Vector2(x,y),"o":Vector2(54,100),"t":oaks,"r":Rect2((x*7+y)%4*112,0,112,112)})

func rock(x,y,r,red=false):
	oval(x+3,y,r+4,4,Color("837138"))
	oval(x,y-r*0.4,r,r/2,Color("7e392c") if red else Color("654138"))
	oval(x-2,y-r*0.6,r-2,maxi(2,r/3),Color("b75532") if red else STONE)
	oval(x-4,y-r*0.8,r-4,maxi(1,r/5),Color("e18b48") if red else Color("dca76a"))
	block(x-r+4,y-r+1,r-4,2,SUN)

func cactus(x,y):
	oval(x,y,11,3,Color("817136"))
	for v in [Vector2i(-7,-17),Vector2i(6,-20),Vector2i(0,-27)]:
		var a=x+v.x
		var b=y+v.y
		block(a-3,b,7,10 if a!=x else 27,Color("305537"))
		block(a-2,b,3,9 if a!=x else 24,Color("81a742"))
		block(min(a,x),b+8,absi(v.x)+2,3,Color("305537"))
		block(a-1,b-2,4,3,Color("db5231"))

func mill(x,y):
	oval(x,y,36,5,Color("766637"))
	for i in 40:
		for signum in [-1,1]:
			var a=x+signum*int(24-i*0.5)
			block(a-3,y-2*i,6,2,INK)
			block(a-2,y-2*i,2,2,Color("e69454"))
			block(x+signum*(i-20),y-i-10,3,2,BARK)
	block(x-18,y-46,36,4,BARK)
	block(x-13,y-66,26,5,INK)

func well(x,y):
	oval(x,y,22,8,INK)
	block(x-22,y-16,44,16,STONE)
	oval(x,y-16,22,8,SUN)
	oval(x,y-16,17,5,INK)
	for a in [-19,16]:block(x+a,y-53,5,43,BARK)
	block(x-26,y-53,52,6,INK)
	block(x,y-48,2,32,STONE)

func log_fall(x,y):
	for j in 36:
		block(x+j*3-52,y-j,4,16,INK)
		block(x+j*3-52,y-j+2,4,7,Color("ab6238"))
	block(x-18,y-32,7,27,BARK)
	oval(x+55,y-28,5,6,SUN)

func boulder(x,y,r,red):
	stand(x,y,r*2+16,r*2+20,func(a,b):rock(a,b,r,red))

func landmark(k):
	var p=Herd.SEARCH[k]+Vector2(-58,-44)
	var x=int(p.x)
	var y=int(p.y)
	match k:
		0,9:stand(x,y,84,104,mill,"mill",{"mill":true})
		1,11:
			oak(x,y)
			if k==1:oak(x+104,y-18)
		2:
			for j in 15:boulder(x-97+j*19,y-31+roll(17),30+roll(8),true)
		3:stand(x,y,64,76,well,"well")
		4:
			for j in 15:stand(x+roll(111),y+roll(66),34,46,cactus,"cactus")
		5:
			for layer in 3:
				oval(x,y,106-8*layer,46-5*layer,[Color("da9c52"),Color("7ab29d"),Color("36808a")][layer])
			for j in 52:block(x+roll(71),y+roll(23),6+roll(4),2,Color("96d8c4"))
			for j in 14:
				var a=j*0.45+0.4
				var u=x+int(cos(a)*100)
				var v=y+int(sin(a)*43)
				for z in 5:block(u+z*3-6,v-9-(z*5)%6,2,11+(z*5)%6,Color("4d6b35") if z%2 else Color("86a244"))
		6:stand(x+52,y,124,60,log_fall,"log")
		7:
			stand(x,y,70,84,func(a,b):
				for j in 5:rock(a+roll(3),b-j*10,25-4*j))
		8:
			for j in 69:
				var xx=x+int(sin(j*.14)*34)
				oval(xx,y-192+j*6,32+roll(9),8,Color("d29d5c"))
				rock(xx+roll(27),y-192+j*6,6)
		10:
			for j in 3:boulder(x+j*45,y+roll(8),29-j*5,false)

func shore():
	for y in range(0,1920,2):
		var x=int(river(y))
		for band in [[-20,"8e9f49"],[-13,"b98b45"],[-8,"e0ae59"],[-1,"f5d68b"],[8,"fff3b0"],[11,"79cdb3"],[18,"4caaa1"],[42,"388a90"],[86,"296680"]]:
			var from=x+band[0]+roll(2)
			block(from,y,3200-from,2,Color(band[1]))
	for j in 260:
		var y=roll(950)+960
		var x=int(river(y))+20+absi(roll(120))
		block(x,y,4+absi(roll(9)),1,Color("9ddac0"))
	for j in 90:
		var y=roll(940)+960
		var u=int(river(y))-9+roll(6)
		if absf(y-1790)<70:continue
		if j%3==0:rock(u,y,5+absi(roll(5)))
		else:
			for z in 4:block(u+z*3-5,y-8-(z*5)%5,2,10+(z*5)%5,Color("4d6b35") if z%2 else Color("86a244"))

func bake(grass:Image,source:Image):
	rng.seed=1880
	props.clear()
	for image in [grass,source]:
		if image.is_compressed():image.decompress()
		image.convert(Image.FORMAT_RGBA8)
	page=Image.create(3200,1920,false,Image.FORMAT_RGBA8)
	for y in range(0,1920,640):
		for x in range(0,3200,640):page.blit_rect(grass,Rect2i(0,0,640,640),Vector2i(x,y))
	# Round stamps with ragged edges for the trails.
	var masks=[]
	for n in [46,30]:
		var mask=Image.create(n,n,false,Image.FORMAT_RGBA8)
		for j in n:
			var w=min(n/2,roundi(sqrt(j*(n-j)))+rng.randi_range(0,4))
			mask.fill_rect(Rect2i(n/2-w,j,w*2,1),Color.WHITE)
		masks.append(mask)
	var worn=Herd.Column.trail()
	var dirt=source.get_region(Rect2i(653,371,46,46))
	var lane=dirt.get_region(Rect2i(0,0,30,30))
	for i in 3:
		for j in range(0,int(worn.get_baked_length()) if i==0 else 1920,7):
			var pos=Vector2i(worn.sample_baked(j))
			if i>0:
				pos=Vector2i((810 if i==1 else 2280)+int(sin(j*.005)*229+sin(j*.016)*12),j)
			var n=46 if i==0 else 30
			page.blit_rect_mask(dirt if i==0 else lane,masks[0 if i==0 else 1],Rect2i(0,0,n,n),pos-Vector2i(n/2+roll(3),n/2+roll(3)))
	for j in 490:
		var x=rng.randi_range(45,3150)
		var y=rng.randi_range(90,1900)
		if Vector2(x,y).distance_to(Herd.CENTER)<164 or worn.get_closest_point(Vector2(x,y)).distance_to(Vector2(x,y))<92:continue
		if x>river(y)-60:continue
		match j%5:
			0:oak(x,y)
			1:stand(x,y,34,46,cactus,"cactus")
			2:rock(x,y,10+roll(4))
			_:
				var flower=[Color("ffe68c"),Color("f57c37"),Color("e7f1ee"),Color("788cc7")][j%4]
				for z in 16:
					var xx=x+roll(35)
					var yy=y+roll(21)
					block(xx,yy,2,5,Color("6a8133"))
					block(xx-1,yy,4,2,flower)
	for k in Herd.SEARCH.size():landmark(k)
	shore()
	return ImageTexture.create_from_image(page)

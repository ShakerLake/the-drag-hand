extends RefCounted
## One ground bake per session. Hoof trails connect districts, not individual strays.
const Herd = preload("res://src/herd.gd")
const NAMES = ["West Windmill","Twin Oaks","Red Bluff","Old Well","Cactus Flat","South Tank","Deadfall","North Cairn","Dry Wash","East Windmill","Three Rocks","Cottonwood"]
static var terrain: ImageTexture
var page: Image
var rng = RandomNumberGenerator.new()
const BARK=Color("60362b")
const STONE=Color("91634a")
const INK=Color("422d31")
const SUN=Color("ffde8b")

static func paint(g):
	if terrain == null:
		terrain = new().bake(g.MAP.get_image())
	g.draw_texture(terrain,-g.camera.round())
	for idx in [0,9]:
		var hub=g.screen(Herd.SEARCH[idx]+Vector2(-58,-124))
		if not Rect2(-40,-40,720,440).has_point(hub):continue
		for k in 12:
			var axis=Vector2.RIGHT.rotated(k*TAU/12+floor(g.clock*12)*0.03)
			g.draw_line(hub,hub+axis*28,INK,2)
			g.draw_line(hub+axis*11,hub+axis*27,Color("935242"),7)
			g.draw_line(hub+axis*12,hub+axis*26,SUN,4)
		g.draw_circle(hub,5,INK)
		g.draw_circle(hub,3,Color("e26638"))

func roll(n):
	return rng.randi_range(-n,n)

func block(x,y,w,h,c):
	page.fill_rect(Rect2i(x,y,w,h),c)

func oval(x,y,w,h,c):
	for i in range(-h,h+1,2):
		var d=roundi(w*sqrt(1.0-pow(float(i)/(h+1),2)))
		block(x-d,y+i,d*2+1,2,c)

func tree(x,y):
	oval(x+6,y,24,6,Color("797035"))
	block(x-5,y-39,10,40,INK)
	block(x-3,y-34,5,32,Color("99502e"))
	for j in 3:
		var a=x+(j-1)*17
		var b=y-34-(14 if j==1 else 0)
		oval(a,b,23,17,Color("253c32"))
		oval(a-1,b-4,21,15,Color("416139"))
		for k in 6:
			var xx=a+roll(11)
			var yy=b+roll(8)
			oval(xx,yy-5,9,7,Color("779239"))
			oval(xx-2,yy-9,7,4,Color("b1bc42"))
			block(xx-5,yy-13,5,2,Color("eed058"))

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

func landmark(k):
	var p=Herd.SEARCH[k]+Vector2(-58,-44)
	var x=int(p.x)
	var y=int(p.y)
	match k:
		0,9:
			oval(x,y,36,5,Color("766637"))
			for i in 40:
				for signum in [-1,1]:
					var a=x+signum*int(24-i*0.5)
					block(a-3,y-2*i,6,2,INK)
					block(a-2,y-2*i,2,2,Color("e69454"))
					block(x+signum*(i-20),y-i-10,3,2,BARK)
			block(x-18,y-46,36,4,BARK)
			block(x-13,y-66,26,5,INK)
		1,11:
			tree(x,y)
			if k==1:tree(x+104,y-18)
		2:
			for j in 15:rock(x-97+j*19,y-31+roll(17),30+roll(8),true)
		3:
			oval(x,y,22,8,INK)
			block(x-22,y-16,44,16,STONE)
			oval(x,y-16,22,8,SUN)
			oval(x,y-16,17,5,INK)
			for a in [-19,16]:block(x+a,y-53,5,43,BARK)
			block(x-26,y-53,52,6,INK)
			block(x,y-48,2,32,STONE)
		4:
			for j in 15:cactus(x+roll(111),y+roll(66))
		5:
			for layer in 3:
				oval(x,y,106-8*layer,46-5*layer,[Color("da9c52"),Color("7ab29d"),Color("36808a")][layer])
			for j in 52:block(x+roll(71),y+roll(23),6+roll(4),2,Color("96d8c4"))
		6:
			for j in 36:
				block(x+j*3,y-j,4,16,INK)
				block(x+j*3,y-j+2,4,7,Color("ab6238"))
			block(x+34,y-32,7,27,BARK)
			oval(x+107,y-28,5,6,SUN)
		7:
			for j in 5:rock(x+roll(3),y-j*10,25-4*j)
		8:
			for j in 69:
				var xx=x+int(sin(j*.14)*34)
				oval(xx,y-192+j*6,32+roll(9),8,Color("d29d5c"))
				rock(xx+roll(27),y-192+j*6,6)
		10:
			for j in 3:rock(x+j*45,y+roll(8),29-j*5)

func bake(source:Image):
	rng.seed=1880
	page=Image.create(3200,1920,false,Image.FORMAT_RGBA8)
	if source.is_compressed():source.decompress()
	source.convert(Image.FORMAT_RGBA8)
	# Feather overlapping sod patches with irregular edges, borrowing the native palette.
	var masks=[]
	for n in [112,46,30]:
		var mask=Image.create(n,n,false,Image.FORMAT_RGBA8)
		for j in n:
			var w=min(n/2,roundi(sqrt(j*(n-j)))+rng.randi_range(0,4))
			mask.fill_rect(Rect2i(n/2-w,j,w*2,1),Color.WHITE)
		masks.append(mask)
	var sod=source.get_region(Rect2i(805,424,229,111))
	sod.resize(229,112,Image.INTERPOLATE_NEAREST)
	page.fill(Color("b6b949"))
	for y in range(-50,1920,68):
		for x in range(-50,3200,68):
			var patch=sod.get_region(Rect2i(rng.randi_range(0,116),0,112,112))
			if rng.randi()%2:patch.flip_x()
			page.blit_rect_mask(patch,masks[0],Rect2i(0,0,112,112),Vector2i(x+roll(3),y))
	var worn=Herd.Column.trail()
	var dirt=source.get_region(Rect2i(653,371,46,46))
	var lane=dirt.get_region(Rect2i(0,0,30,30))
	for i in 3:
		for j in range(0,int(worn.get_baked_length()) if i==0 else 1920,7):
			var pos=Vector2i(worn.sample_baked(j))
			if i>0:
				pos=Vector2i((810 if i==1 else 2280)+int(sin(j*.005)*229+sin(j*.016)*12),j)
			var n=46 if i==0 else 30
			page.blit_rect_mask(dirt if i==0 else lane,masks[1 if i==0 else 2],Rect2i(0,0,n,n),pos-Vector2i(n/2+roll(3),n/2+roll(3)))
	for j in 490:
		var x=rng.randi_range(45,3150)
		var y=rng.randi_range(90,1900)
		if Vector2(x,y).distance_to(Herd.CENTER)<164 or worn.get_closest_point(Vector2(x,y)).distance_to(Vector2(x,y))<92:continue
		match j%5:
			0:tree(x,y)
			1:cactus(x,y)
			2:rock(x,y,10+roll(4))
			_:
				var flower=[Color("ffe68c"),Color("f57c37"),Color("e7f1ee"),Color("788cc7")][j%4]
				for z in 16:
					var xx=x+roll(35)
					var yy=y+roll(21)
					block(xx,yy,2,5,Color("6a8133"))
					block(xx-1,yy,4,2,flower)
	for k in Herd.SEARCH.size():landmark(k)
	return ImageTexture.create_from_image(page)

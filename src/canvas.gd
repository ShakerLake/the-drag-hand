extends Node2D
const SKY = preload("res://art/dawn.png")
const MAP = preload("res://art/pasture.png")
const FOLK = preload("res://art/folk.png")
const GRASS = preload("res://art/grass.png")
const OAKS = preload("res://art/oaks.png")
const WAGON = preload("res://art/wagon.png")
const LIGHT = preload("res://art/light.png")
const FONT = preload("res://fonts/Lato_700Bold.ttf")
const TITLE = preload("res://fonts/Eczar_700Bold.ttf")
const INK = Color("291c29")
const TAN = Color("ffe8b2")
const GOLD = Color("ffbc4b")
const RUST = Color("a63e28")
const GREEN = Color("25634e")
const WHITE = Color("fff9df")
const SHADE = Color(0.11,0.045,0.08,0.45)
const SCREEN = Rect2(0,0,640,360)
var clock = 0.0
# Night multiplies the ground and every sprite. Lamps bring their own color back.
var gloom = Color.WHITE
var lamps = []
var camera = Vector2.ZERO
var buttons = []
var focus = 0
var touch = false
var dust = []
var move_id = -9
var stick_pos = Vector2.ZERO
var stick_center = Vector2.ZERO
var boost_id = -9

func box(r,col):
	draw_rect(r,col)
func edge(r,col):
	draw_rect(r,col,false,1)
func plate(r,col=INK,trim=Color("b27844")):
	box(Rect2(r.position+Vector2(0,3),r.size),SHADE)
	box(r.grow(-1),INK)
	box(Rect2(r.position+Vector2(2,0),r.size-Vector2(4,0)),INK)
	box(Rect2(r.position+Vector2(0,2),r.size-Vector2(0,4)),INK)
	box(r.grow(-2),col)
	edge(r.grow(-2.5),trim)

func txt(x,y,s,n=13,c=TAN,mid=false,font=FONT):
	var off=round(font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x/2.0) if mid else 0
	draw_string(font,Vector2(round(x-off),round(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)
func heading(x,y,s,n=21,col=TAN):
	txt(x,y,s,n,col,true,TITLE)
func star(p,s,c):
	var vs=PackedVector2Array()
	for i in 10:
		vs.append((p+Vector2.UP.rotated(TAU*i/10)*(s if i%2==0 else s*0.46)).round())
	draw_colored_polygon(vs,c)
func button(r,label,key,style=0):
	var selected = buttons.size()==focus and not touch
	var fill = (GOLD if selected else Color("f5ac48")) if style==1 else (Color("71432e") if selected else Color("3c2930"))
	plate(r,fill,WHITE if selected else Color("d5904c"))
	buttons.append([r,key])
	var center=r.get_center()
	txt(center.x,center.y+4,label,14,INK if style==1 else WHITE,true)
	if selected:
		star(Vector2(r.position.x+13,center.y),5,INK if style==1 else GOLD)
func screen(p):
	return (p-camera).round()
func sprite(p,row,frame=0,dir=Vector2.RIGHT,scale_by=1.0,tint=Color.WHITE):
	var side=0
	if abs(dir.y)>abs(dir.x)*1.6: side=1 if dir.y>0 else 2
	var flip = dir.x<0 and side==0
	var w=48*scale_by
	draw_set_transform(p.round(),0,Vector2(-1 if flip else 1,1))
	draw_texture_rect_region(FOLK,Rect2(-w/2,-44*scale_by,w,w),Rect2((frame%4+side*4)*48,row*48,48,48),tint)
	draw_set_transform(Vector2.ZERO)

func shade(pos):
	if gloom==Color.WHITE:return gloom
	var glow=0.0
	for l in lamps:glow=maxf(glow,1.0-pos.distance_to(l[0])/l[1])
	return gloom.lerp(Color(1.08,0.95,0.78),clampf(glow*1.5,0,1))

# Draw daylight ground back in around each lamp, fading out to the night. One batch per lamp.
func pools(ground,offset):
	var full=Vector2(ground.get_size())
	for l in lamps:
		var c=l[0]
		if not SCREEN.grow(l[1]).has_point(screen(c)):continue
		var at=PackedVector2Array([c-camera.round()])
		var uv=PackedVector2Array([(c-offset)/full])
		var col=PackedColorArray([Color(1.08,0.93,0.74,0.92)])
		var order=PackedInt32Array()
		for i in 24:
			var spoke=Vector2.from_angle(TAU*i/24)*l[1]
			for ring in [[0.42,0.72],[1.0,0.0]]:
				var q=c+spoke*ring[0]
				at.append(q-camera.round())
				uv.append((q-offset)/full)
				col.append(Color(1.08,0.93,0.74,ring[1]))
			var a=1+i*2
			var b=1+((i+1)%24)*2
			order.append_array([0,a,b,a,a+1,b+1,a,b+1,b])
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),order,at,col,uv,PackedInt32Array(),PackedFloat32Array(),ground.get_rid())

func pawn(pos,row,stride,dir,dim=false):
	var p=screen(pos)
	var w=20 if row<8 or row in [12,14,15,21,22] else 10
	box(Rect2(p.x-w+3,p.y-3,w*2-6,6),Color(0.1,0.04,0.07,0.24))
	box(Rect2(p.x-w,p.y-2,w*2,4),Color(0.1,0.04,0.07,0.27))
	sprite(p,row,int(stride/9),dir,1,Color("cec1af") if dim else shade(pos))

func tag(pos,label,col=TAN):
	var w=FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x+14
	plate(Rect2(pos.x-w/2,pos.y-15,w,22),INK,col)
	txt(pos.x,pos.y,label,11,col,true)
func arrow(pos,c=GOLD,dir=0.0):
	draw_set_transform(pos.round(),dir)
	for y in [2,0]:
		draw_colored_polygon(PackedVector2Array([Vector2(-7,-4+y),Vector2(7,-4+y),Vector2(0,4+y)]),INK if y==2 else c)
	draw_set_transform(Vector2.ZERO)
func point_to(world,col):
	var p=screen(world)
	var q=p.clamp(Vector2(25,77),Vector2(615,292))
	if (p-q).length()>10:
		draw_circle(q,10,INK)
		arrow(q,col,(p-q).angle()-PI/2)
		return true
	return false
func puffs(dt):
	for i in range(dust.size()-1,-1,-1):
		dust[i].z -= dt
		dust[i].y -= dt*14
		if dust[i].z<=0: dust.remove_at(i)
func dust_at(p):
	dust.append(Vector3(p.x+randf_range(-5,5),p.y,randf_range(0.15,0.38)))
func motes():
	for mote in dust:
		var p=screen(Vector2(mote.x,mote.y))
		box(Rect2(p.x,p.y,5,3),Color(1,0.88,0.58,mote.z*1.65))
func draw_ground():
	draw_texture(MAP,-camera.round(),gloom)
	if gloom!=Color.WHITE:pools(MAP,Vector2.ZERO)
	motes()
	for i in 17:
		var q=screen(Vector2(fmod(i*237+clock*(12+i%3),1215)-22,230+(i*139)%301+sin(clock+i)*6))
		box(Rect2(q,Vector2(2,1)),Color(1,0.94,0.58,0.8))
func fire(pos):
	var p=screen(pos)
	draw_texture_rect(LIGHT,Rect2(p-Vector2.ONE*116,Vector2.ONE*232),false)
	for i in 10:
		var q=(p+Vector2(16*cos(TAU*i/10),6*sin(TAU*i/10))).round()
		draw_circle(q,4,INK);draw_circle(q-Vector2.UP*-1,3,Color('a07459'))
	for i in 7:
		var x=p.x+i*3-9
		var h=14+6*sin(floor(clock*11)*1.3+i*2.4)-abs(i-3)*2
		box(Rect2(x,p.y-h,4,h+1),Color("f34d24"))
		box(Rect2(x,p.y-h*0.63,3,h*0.63+1),GOLD)
		box(Rect2(x,p.y-4,3,5),WHITE)
		box(Rect2(x+sin(clock*3+i)*5,p.y-9-fmod(i*23+clock*22,35),1,2),GOLD)
func pad(act,mounted_now):
	if not touch:return
	var base=stick_center if move_id!=-9 else Vector2(75,276)
	draw_circle(base,42,Color("291c2960"))
	draw_circle(base,42,Color("ffedc7aa"),false,1.8)
	draw_circle(base+stick_pos*31,18,Color("ffe1a5ad"))
	for pair in [[Vector2(583,277),"Ride" if mounted_now else "Run",boost_id!=-9],[Vector2(506,302),act,false]]:
		var q=pair[0]
		if pair[1]=="":continue
		draw_circle(q,31,INK);draw_circle(q,29,GOLD if pair[2] else Color("553933c1"))
		draw_circle(q,28,TAN,false,1)
		txt(q.x,q.y+4,pair[1],13,INK if pair[2] else TAN,true)

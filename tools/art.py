from PIL import Image, ImageDraw, ImageFont,ImageFilter
import numpy as np,random,math
from math import sin,cos,pi
random.seed(345)
R=random.randint
C=random.choice
art="game/art/"
def setim(i):
 global im,d
 im=i;d=ImageDraw.Draw(i)
def start(w=48,h=48,col=None):setim(Image.new("RGBA",(w,h),col))
def co(c):return '#'+c if type(c)==str else c
def rect(x,y,r,b,c):d.rectangle((int(x),int(y),int(r),int(b)),co(c))
def line(a,c,w=1):d.line(a,co(c),w)
def poly(a,c):d.polygon(a,co(c))
def e(x,y,w,h,c):d.ellipse((int(x-w),int(y-h),int(x+w),int(y+h)),co(c))
def save(s):im.save(art+s+'.png')
def outline(c='38202a'):
 global im
 base=Image.new('RGBA',im.size,co(c)); base.putalpha(im.getchannel(3).filter(ImageFilter.MaxFilter(3)))
 base.alpha_composite(im);setim(base)
def paste(i,x,y): im.alpha_composite(i,(int(x),int(y)))
ink='36212a';iv='fff2bf'; brown='64312b'
pelts=[('693129','aa5331','d47b41'),('393039','544344','775447'),('895535','dda66a','ffdf99'),('84301e','c44723','eb7532'),('8c5c43','e1bb87','ffedc3'),('542734','993d24','c8612e'),('615050','aaa392','ded4ae'),('61302c','a35432','df9049')]
def animal(i,f,t):
 horse=i>=4
 a,b,c=pelts[i]; k=[0,2,0,-2][t]; bob=int(t%2==1); y=30+bob
 dark='4d2c2a' if i!=1 else '261e2a'
 if f==0:
  for side in [1,-1]:
   for off in [0,3]:
    x=24+side*(9 if horse else 7)-off
    dx=(1 if off else -1)*k*side
    line([x,y+2,x+dx,y+9,x+dx*2,43],a if off else b,3)
    rect(x+dx*2-1,41,x+dx*2+1,43,ink)
    if not off:rect(x+dx*2-1,39,x+dx*2+1,40,c)
  h=6
  e(22,y,13 if horse else 11,h,a);e(22,y-2,13 if horse else 11,h-1,b);e(19,y-5,7,1,c)
  e(14,y+1,4,4,b)
  line([12,y-4,9,y-3,7,y+4,5+k,y+8],dark,4 if horse else 1)
  line([8,y+4,5+k,y+8],dark,2)
  if horse:
   poly([26,y-5,34,y-14,38,y-13,36,y-2,32,y+3],b)
   line([33,y-13,28,y-8,26,y-3],dark,4)
   line([31,y-11,27,y-5],a,2)
   line([36,y-11,33,y-3],c,2)
   e(36,y-12,4,3,b);poly([35,y-12,39,y-13,43,y-6,40,y-4,35,y-7],b)
   rect(39,y-7,43,y-5,dark)
   line([38,y-13,41,y-8],iv,2)
   rect(37,y-11,38,y-10,ink)
   line([37,y-13,38,y-17],a,2);line([35,y-13,33,y-16],dark,2)
   line([40,y-6,33,y-3,25,y-8],dark)
   rect(15,y-6,26,y,'285054');rect(15,y-3,26,y-2,'ed8839')
   rect(17,y-7,26,y-5,brown)
  else:
   if i==0 or i==2:
    e(16,y-4,4,2,iv);e(18,y-1,2,3,iv);e(25,y+2,3,2,iv)
   e(30,y-2,5,5,a);e(35,y-3,4,5,b)
   rect(34,y,40,y+2,'df996e');rect(39,y,40,y+1,ink)
   rect(36,y-5,37,y-4,ink);rect(32,y-6,34,y-5,iv if i==3 else c)
   line([34,y-7,30,y-9,27,y-13],iv,2);line([37,y-8,41,y-9,43,y-12],iv,2)
   if i==3:line([17,y-3,20,y+1,23,y-3],iv)
 else:
  for v in (-1,1):
   x=24+v*5
   rect(x-2,32,x,41+k*v,b);rect(x-2,41+k*v,x+1,42+k*v,ink)
  e(24,y-2,8,10,a);e(24,y-4,8,8,b);e(19,y-4,2,4,c)
  if f==2:
   line([24,y-1,24,y+6,24+k,y+10],dark,4 if horse else 2)
   if horse:rect(18,y-15,30,y-9,b)
   else:line([19,y-9,13,y-11,11,y-14],iv,2);line([29,y-9,35,y-11,37,y-14],iv,2)
  else:
   e(24,y-1,5,7,b)
   for v in (-1,1):
    if horse:line([24+v*4,y-5,24+v*6,y-10],a,2)
    else:line([24+v*4,y-4,24+v*10,y-6,24+v*13,y-10],iv,2)
    rect(23+v*4,y-2,24+v*4,y,ink)
   rect(23,y-6,25,y+2,c if i==1 else iv)
   rect(20,y+3,28,y+6,dark if horse else 'd78b64')
   rect(21,y+4,22,y+5,ink);rect(26,y+4,27,y+5,ink)
 if horse and not bare: person(i-4, f,t,True)
def person(i,f,t,ride):
 k=t%2
 x=21 if ride and f==0 else 24;y=(13 if ride else 21)+k
 hat,light,shirt,shade,skin=[('db913c','ffe097','38839b','215070','f4aa67'),('975136','db8044','62a286','34665c','e09154'),('c0774c','ffd38a','b54b35','80322c','f3b374'),('454155','807478','dfa34b','ac5c34','98482e')][i]
 for v in [-1,1]:
  if ride and f==0 and v<0:continue
  z=x+v*(7 if ride and f else 3)
  j=0 if ride else [0,2,0,-2][t]*v
  line([x+v*3,y+14,z+j,y+17,z+j,y+21], '283751',4)
  rect(z+j-2,y+20,z+j+2,y+22,ink)
  if v==1:rect(z+j-1,y+17,z+j,y+19,'477085')
 rect(x-5,y+6,x+5,y+14,shade);rect(x-3,y+6,x+4,y+12,shirt)
 for v in [-1,1]:
  z=x+v*6
  line([x+v*5,y+7,z,y+10,z+(3 if f==0 else 0),y+13],shade,3)
  rect(z-1,y+7,z+1,y+10,shirt)
  rect(z-1+(3 if f==0 else 0),y+12,z+1+(3 if f==0 else 0),y+13,skin)
 rect(x-5,y+5,x+5,y+7,'bf3428');rect(x-3,y+5,x+4,y+6,'ff5730')
 if f==0:poly([x-4,y+5,x-10,y+5,x-8,y+7,x-12,y+10,x-5,y+8],'e63924')
 else:poly([x-3,y+7,x,y+10,x+3,y+7],'ec3821')
 e(x,y,5,5,ink)
 if f!=2:
  u=x+(2 if f==0 else 0)
  rect(u-4,y-2,u+4,y+3,skin)
  rect(u-4,y-2,u+4,y-1,'a05a39' if i!=3 else '6f3726')
  rect(u+2,y-1,u+3,y+1,ink)
  if f==1:rect(x-3,y-1,x-2,y+1,ink)
  else:rect(x-4,y-2,x,y+1,brown)
 if i==2:line([x-4,y+1,x-5,y+10],brown,3)
 e(x,y-4,10,2,hat);rect(x-9,y-5,x+9,y-4,light)
 rect(x-5,y-10,x+5,y-5,hat);rect(x-4,y-11,x+4,y-10,light)
 rect(x-4,y-10,x-3,y-7,light);rect(x-5,y-6,x+5,y-5,ink);rect(x+2,y-6,x+3,y-5,'ffbd43')
bare=False
sheet=Image.new("RGBA",(48*12,48*13))
for i in range(12):
 for f in range(3):
  for t in range(4):
   start()
   if i<8:animal(i,f,t)
   else:person(i-8,f,t,False)
   outline()
   sheet.alpha_composite(im,((4*f+t)*48,i*48))
bare=True
for f in range(3):
 for t in range(4):
  start();animal(6,f,t);outline();sheet.alpha_composite(im,((4*f+t)*48,12*48))
sheet.save(art+'folk.png')
start(48,48,'#223438');paste(sheet.crop((0,192,48,240)),0,0);im.resize((144,144),0).save(art+'icon.png')
# pasture
W,H=1152,704
start(W,H)
xx,yy=np.meshgrid(np.arange(W),np.arange(H))
np.random.seed(489)
def cloud(k):return np.asarray(Image.fromarray(np.random.randint(0,256,(H//k,W//k)).astype('uint8')).resize((W,H),Image.Resampling.BILINEAR)).astype(float)/255
n=cloud(64)*.38+cloud(24)*.29+cloud(9)*.18+cloud(3)*.1+cloud(1)*.05
v=cloud(7)*.55+cloud(2)*.45
bank=101+np.sin(xx/67)*29+12*np.cos(xx/27)+v*9
path=368+np.sin(xx/90)*30+np.sin(xx/41)*7
dist=np.abs(yy-path)-n*40-v*9
a=np.zeros((H,W,3),dtype='uint8')
def paint(cond,col):a[cond]=[int(col[z:z+2],16) for z in (0,2,4)]
for l,col in zip([0,.31,.4,.47,.57,.67,.77],['708541','8e9f49','a8b34e','bdbe55','cbc456','d9c95e','e7ce69']):paint(n>l,col)
for l,col in zip([16,8,0,-6,-16,-24],['cebb59','ddbb61','e0ae59','e9b961','f0c875','f5d68b']):paint(dist<l,col)
for l,col in zip([26,16,10,8,4,0,-3,-9,-19,-35],['829d46','608446','90613b','d38b48','ffcd71','fff3b0','79cdb3','4caaa1','388a90','296680']):paint(yy<bank+l,col)
setim(Image.fromarray(a).convert('RGBA'))
for i in range(6000):
 x=R(0,W-1);y=R(0,H-1)
 if y<bank[y,x]:
  line([x,y,x+R(2,16),y],C(['9ddac0','69bcb4','347e89','347e89']));continue
 if dist[y,x]<4:
  line([x,y,x+R(1,6),y],C(['ffd98b','d39951','efb666']))
  if i%14==0:e(x,y,2,1,'b57949');line([x-1,y-1,x+1,y-1],'ffe497')
  continue
 for j in range(R(1,3)):
  u=x+R(-4,4);s=y+R(-3,3);h=R(1,4)
  line([u-1,s-h,u,s,u+2,s-2],C(['fff292','dddc67','9e9d41','959c38','858c3b']))
 if R(0,22)==1:
  col=C(['ffdc45','f58330','fff4b9','c46139'])
  for j in range(3):
   u=x+R(-7,7);s=y+R(-3,3)
   line([u,s,u,s-3],'647337')
   rect(u-1,s-5,u+1,s-4,col);rect(u-1,s-5,u,s-5,iv)
def rock(x,y,r):
 e(x+2,y,r+2,r//3,'70663d')
 poly([x-r,y,x-r+2,y-r//2,x-1,y-r,x+r-2,y-r+3,x+r,y-2,x+r//3,y+1], '815545')
 poly([x-r,y,x-r+2,y-r//2,x-1,y-r,x+r-2,y-r+3,x+1,y-2],'c78d63')
 line([x-r+2,y-r//2,x-1,y-r,x+r-3,y-r+2],'ffdb8a',2)
def tree(x,y,r):
 e(x+5,y,r+1,r//3,'788338')
 e(x,y,r//2,r//4,'575831')
 for j in [-1,1]:
  line([x+j*7,y,x,y-4,x,y-r,x+j*r//2,y-int(r*1.5)],'583733',6)
 line([x-2,y-6,x-2,y-r,x-r//2,y-int(r*1.5)],'a25a32',3)
 line([x-4,y-9,x-4,y-r],'d88642')
 y-=int(r*1.8)
 cl=C([['233f35','24553a','3c703b','68953e','9eb841','d5cc51'],['2c4433','315637','597837','94a035','cfb435','f9d350'],['253e39','285742','397650','579646','88b339','c0cf50']])
 for dx,dy,k in [(0,3,1),(-6,1,.67),(7,1,.66),(-1,-5,.78),(2,4,.48),(-6,3,.45),(-3,-1,.58),(6,-2,.42),(-2,-6,.43)]:
  u=x+r*dx//10;s=y+r*dy//10;w=int(r*k)
  for j in range(5):
   l=cl[j];h=int(w*(1-j*.1));q=s-w*j//7
   e(u-j,q,h,int(h*.69),l)
   for m in range(16):
    b=R(-h,h)
    e(u-j+b,q+int(sin(m)*h*.6*math.sqrt(1-(b/h)**2)),R(2,5),R(2,4),l)
  for _ in range(12):
   dx=R(-w//2,w//2);dy=R(-w//3,1)
   e(u-4+dx,q+dy,R(1,4),1,cl[5])
def cactus(x,y):
 e(x+2,y,9,2,'787c38')
 for j,col in enumerate(['335837','639744','b1c54f']):
  w=6-2*j
  line([x-j,y-1,x-j,y-24],col,w)
  for f in [-1,1]:
   line([x-j,y-9,x+f*7-j,y-11,x+f*7-j,y-15-f*3],col,w)
 e(x-1,y-25,2,2,'ee5935')
def fence(x,y,u,v):
 for h in [-9,-3]:
  line([x,y+h,u,v+h],'75452c',4);line([x,y+h-1,u,v+h-1],'ce8540',2);line([x,y+h-2,u,v+h-2],'fed479')
 n=max(abs(u-x),abs(v-y))//26+1
 for j in range(n+1):
  b=x+(u-x)*j//n;q=y+(v-y)*j//n
  rect(b-3,q-16,b+3,q+2,'52322c');rect(b-2,q-16,b+1,q,'a16035');rect(b-2,q-16,b-2,q,'edac50');rect(b-2,q-16,b+2,q-15,'ffe494')
def barn(x,y):
 rect(x-53,y-48,x+54,y,'592b27')
 for i in range(-52,53,5):
  rect(x+i,y-46,x+i+3,y-2,C(['9f4130','ac452e','c65430']))
  rect(x+i,y-40,x+i,y-3,'df7140')
 rect(x-17,y-36,x+17,y,'ffdb8e');rect(x-14,y-32,x+14,y,'38252a')
 for i in (-36,36):
  rect(x+i-7,y-30,x+i+7,y-14,'ffd980');rect(x+i-5,y-29,x+i+5,y-17,ink)
  line([x+i,y-30,x+i,y-14],'ffd980')
 poly([x-61,y-43,x-45,y-68,x+45,y-68,x+61,y-43],ink)
 for j in range(7):
  w=47+j*2;rect(x-w,y-68+j*3,x+w,y-66+j*3,['6c6960','524b48'][j%2])
 line([x-60,y-46,x+60,y-46],'e6b76c',3)
for i in range(100):
 x=R(0,W-1);y=int(bank[0,x])+R(-9,31);rock(x,y,R(3,9))
for x in range(6,1150,40):
 y=int(bank[0,x])+R(20,48)
 if x<885 or x>1050:tree(x,y,R(12,24))
barn(960,171)
for j in [0,1]:
 for y in range(190,600,33):tree(j*1136+R(-8,8),y,R(18,28))
fence(29,187,743,187);fence(40,588,1112,588)
# Leave the eastern pasture open so strays can approach the herd freely.
for i in range(100):
 x=R(52,1090);y=C([R(188,220),R(539,585)])
 if i%3:rock(x,y,R(2,8))
 else:cactus(x,y)
for x in range(0,W,26):tree(x,R(632,682),R(15,34))
for x,y,r in [(62,278,20),(347,223,27),(415,234,16),(647,218,22),(758,214,24),(1104,362,24),(1076,568,36),(790,578,23),(288,566,32),(341,587,20),(105,597,25)]:tree(x,y,r)
for x,y in [(108,283),(471,252),(393,509),(715,496),(242,497),(92,454),(1009,242),(766,293),(655,270),(578,541)]:
 rock(x+11,y,5);cactus(x,y)
save('pasture')
start(132,94)
# chuckwagon
for x in (32,94):
 for r,c in [(17,ink),(15,'d98440'),(12,(0,0,0,0))]:e(x,72,r,r,c)
 for j in range(8):
  line([x,72,x+int(14*sin(j*pi/4)),72+int(14*cos(j*pi/4))],'89492e',2)
 e(x,72,5,5,ink);e(x,72,3,3,'ffd16a')
rect(11,44,112,63,ink)
for j in range(3):
 rect(13,45+j*6,110,49+j*6,'995132');line([13,45+j*6,110,45+j*6],'ffc35e')
for x in (18,43,70,100):rect(x,45,x+3,61,'4a2b29')
for x in (34,47,60,73,86):
 e(x,33,22,25,ink);rect(x-22,33,x+22,44,ink)
 e(x,33,21,24,'d39658');rect(x-21,33,x+21,42,'d39658')
 e(x-1,29,19,19,'ffedbb');rect(x-20,31,x+18,37,'ffe0a2')
e(86,35,16,20,'693430');rect(70,34,102,43,'683831');e(86,36,13,18,ink);rect(73,34,99,43,ink)
line([103,58,130,71],'6d3c2b',4)
save('wagon')
start(640,360)
for y in range(360):
 palette=['29233e','42304a','633650','874453','aa4b4e','c85d48','e46f42','ed8040','f5943e','ffad4e','ffc957','ffdb60','ffdd6a']
 rect(0,y,639,y,palette[min(12,y//16)])
for i in range(60):
 x=R(0,640);y=R(0,73);e(x,y,0,0,'ffd689');rect(x,y,x,y,'ffc06d')
for i in range(24):
 x=R(-30,670);y=R(30,170)
 for j in range(5):
  u=x+R(-25,25);l=y+R(0,9)
  rect(u,l,u+R(15,69),l+R(0,3),'c36057' if y<96 else 'ffb445')
for r,c in [(61,'ffb346'),(54,'ffcb54'),(47,'ffdd67'),(39,'fff3ae')]:e(478,157,r,r,c)
for i in range(16):
 x=R(350,620);y=R(135,184);rect(x,y,x+R(15,68),y+R(0,2),'ffcf60')
for j,col in enumerate(['dc633c','ac4941','793342','51273a']):
 h=196+j*17
 for x in range(640):
  y=h+int(11*sin(x/63+j*5)+6*cos(x/27+j*6)+2*sin(x/7)+R(-1,1))
  line([x,y,x,360],col)
 for i in range(6):
  x=R(-20,630);y=h+R(0,16);line([x,y,x+R(14,76),y],'f78b41' if j==0 else 'c05137')
 if j==1:
  for x,y,w in [(27,144,29),(74,167,19),(171,182,25),(384,164,12),(404,155,8),(576,121,26),(614,144,15)]:
   poly([x-w*2,y+67,x-w,y+35,x-w+4,y+5,x-w+8,y,x+w-5,y,x+w,y+9,x+w+1,y+39,x+w*3,y+92],col)
   for u in range(x-w+6,x+w-4,4):
    line([u,y+4,u-2,y+R(7,32)],'9d3d3e',2)
   line([x+w-5,y,x+w,y+9,x+w+1,y+39,x+w*2,y+64],'ffae50',2)
for x in range(640):
 y=247+int(9*sin((x-194)/70)+8*sin(x/41)+4*sin(x/16)+R(-1,1))
 line([x,y,x,360],'24192a')
 if x<78 or x>543 or R(0,5)==1:
  line([x,y,x+R(-4,4),y-R(0,7)],'24192a')
for x,y in [(27,233),(570,239),(604,244)]:
 line([x,y+32,x,y+3], '24192a',6)
 for i in [-1,1]:line([x,y+19,x+8*i,y+16,x+8*i,y+11-i*4],'24192a',4)
def sil(x,y,i,k,flip=False):
 a=sheet.crop((48,48*i,96,48*(i+1))).resize((k,k),0)
 if flip:a=a.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 b=Image.new('RGBA',a.size,'#24192a');b.putalpha(a.getchannel(3));paste(b,x-k//2,y-int(k*.88))
for x,y,k in [(208,246,43),(248,251,51),(291,263,47),(334,254,43),(369,253,54),(414,257,55),(532,246,54),(572,243,48)]:sil(x,y,R(0,2),k)
sil(130,245,90,6);sil(468,249,124,4,True)
for x,y in [(345,165),(364,157),(351,148),(323,160),(533,101),(547,90)]:
 line([x-5,y-2,x-2,y-2,x,y,x+3,y-3,x+5,y-3],'56293b')
# hand-set western logo
font=ImageFont.truetype('game/fonts/Eczar_700Bold.ttf',74)
mask=Image.new('L',(690,160))
ImageDraw.Draw(mask).text((6,-3),'DRAG  HAND',fill=255,font=font,stroke_width=1)
mask=mask.crop(mask.getbbox()).resize((398,62)).point(lambda p:255 if p>100 else 0)
full=Image.new('L',(640,360));full.paste(mask,(121,53))
for dy,c,r in [(5,'392132',9),(2,'392132',9),(5,'ac4f30',3),(3,'773027',1),(0,'ffeda9',1)]:
 im.paste(co(c),(0,dy,640,dy+360),full.filter(ImageFilter.MaxFilter(r)))
im.paste('#ffcc6a',(0,98,640,119),full.crop((0,98,640,119)))
for x in (264,376):
 poly([x-6,34,x-2,33,x,27,x+2,33,x+7,34,x+3,37,x+4,42,x,39,x-4,42,x-3,37],'ffce72')
line([139,35,249,35],'f7ab60',2);line([390,35,501,35],'f7ab60',2)
d.text((320,33),'T H E',anchor='mm',font=ImageFont.truetype('game/fonts/Eczar_700Bold.ttf',20),fill=co(iv),stroke_width=1,stroke_fill='#442232')
rect(0,254,639,359,"24192a");save("dawn")
# fire and moonlight falloff
start(256,256)
for r in range(127,0,-1):e(128,128,r,r,(255,127,22,int(152*(1-r/128)**2)))
save("light")

from art import *
import art as a
from PIL import ImageEnhance
setim(Image.open(art+'pasture.png').crop((0,0,960,580)))
# Replace the farmyard with a wooded creek and a loop of packed earth.
base=a.im
src=Image.open(art+'pasture.png')
for l,col in zip([0,.31,.4,.47,.57,.67,.77],['708541','8e9f49','a8b34e','bdbe55','cbc456','d9c95e','e7ce69']):paint(n>l,col)
base.paste(Image.fromarray(a.a).crop((0,140,960,580)),(0,140))
for _ in range(5200):
 x=R(0,960);y=R(142,536)
 line([x-1,y-2,x,y,x+2,y-3],C(['fff292','dddc67','9e9d41','959c38','858c3b']))
for y in range(146):
 base.paste(src.crop((0,y,960,y+1)),(0,y))
for x in range(0,960,28):
 if not 555<x<707: tree(x,R(142,184),R(22,37))
for i in range(4200):
 t=R(0,628)*.01
 r=R(76,120)/100
 x=int(479+255*cos(t)*r);y=int(294+104*sin(t)*r)
 e(x,y,R(1,11),R(1,5),C(['d7a953','e4b35f','eabc64','dcc066']))
for x,y in [(480,322),(218,317),(743,332),(291,216)]:
 for _ in range(330):
  t=R(0,628)*.01;r=R(0,70)
  e(x+r*cos(t),y+r*.52*sin(t),R(2,10),R(1,5),C(['e7b961','d8a253','e4ae56']))
for x in range(0,980,29):
 tree(x,R(486,533),R(23,39))
 tree(x,R(553,600),R(28,45))
for x in (94,862):
 for y in range(170,490,31):tree(x+R(-15,15),y,R(20,35))
for x,y in [(743,182),(162,296),(565,467),(342,460)]:
 e(x,y,59,11,'786039')
 poly([x-52,y,x-29,y-53,x+26,y-53,x+52,y],ink)
 poly([x-49,y-2,x-28,y-51,x+24,y-51,x+49,y-2],'dda45f')
 poly([x-48,y-2,x-28,y-51,x+24,y-51,x+1,y-2],'ffdf93')
 poly([x+6,y-2,x+25,y-44,x+41,y-2],ink)
 line([x+22,y-55,x+59,y+2],brown);line([x-28,y-54,x-61,y+3],brown)
 for k in [0,12,25]:line([x-27+k,y-49,x-47+k,y-3],'eab975')
for j in range(9):
 rect(603,90+8*j,653,97+8*j,ink)
 rect(604,90+8*j,652,96+8*j,C(['c27140','d5904c']))
 line([605,91+8*j,652,91+8*j],iv)
for x in [604,653]:
 for y in [92,153]:
  rect(x-3,y-11,x+3,y,brown);e(x,y-11,4,2,iv)
paste(Image.open(art+'wagon.png'),193,125)
fence(690,271,824,271)
for x,y in [(195,353),(225,362),(213,393),(241,384)]:y-=52;rect(x-7,y,x+7,y+9,brown);rect(x-6,y,x+6,y+4,'ebaf5c')
e(216,321,27,15,ink);e(216,317,26,14,brown);e(216,315,22,11,'32705d')
for i in range(3):rect(203+i*9,313,209+i*9,319,iv)
for x,y in [(430,324),(496,354),(509,289),(400,436),(451,439)]:
 rect(x-15,y-4,x+15,y+5,ink);rect(x-14,y-4,x+14,y+2,'ac5830');e(x+14,y,4,5,'eda457')
for x,y in [(307,271),(653,343),(671,227),(177,403),(575,427),(371,191)]:
 line([x,y,x,y-37,x+10,y-37,x+10,y-28],brown,3)
 rect(x+6,y-30,x+14,y-18,ink);rect(x+7,y-28,x+13,y-20,'ffb345');rect(x+9,y-27,x+11,y-21,iv)
for i in range(40):
 x=R(132,820);y=R(412,448)
 if x<300 or x>630: rock(x,y,R(3,10))
for _ in range(750):
 x=R(142,840);y=R(190,435)
 if a.im.getpixel((x,y))[:3] in [(228,179,95),(215,169,83),(234,188,100),(220,192,102)]:
  line([x,y,x+R(1,5),y],C(['f2cd74','c88c45']))
a.im.save(art+'hollow.png')
# Moss and Juniper
more=Image.new('RGBA',(576,15*48));more.paste(sheet)
for dst,original,colors in [(13,11,{'dfa34b':'efebe0','ac5c34':'afa19a','98482e':'ca7950','454155':'e7c293','807478':'fff5ce'}),(14,12,{'615050':'754034','aaa392':'cf9356','ded4ae':'ffe3a9'})]:
 crop=sheet.crop((0,original*48,576,original*48+48))
 conv={tuple(bytes.fromhex(c))+(255,):tuple(bytes.fromhex(v))+(255,) for c,v in colors.items()}
 crop.putdata([conv.get(p,p) for p in crop.getdata()]);more.paste(crop,(0,dst*48))
more.save(art+'folk.png')

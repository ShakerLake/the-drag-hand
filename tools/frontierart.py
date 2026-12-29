"""Cast and range art added in the graphics pass. Run from the directory containing game,
after art.py and campart.py. It keeps the first 15 rows of folk.png and rebuilds the rest."""
from PIL import Image, ImageDraw
import numpy as np, random, math, sys
ART = (sys.argv[1] if len(sys.argv) > 1 else "game")+"/art/"
rgb = lambda h: tuple(bytes.fromhex(h))+(255,)

# --- cast: same drawings as the crew, own colors and hats ---
base = Image.open(ART+"folk.png").convert("RGBA").crop((0,0,576,15*48))
HAT, SHIRT, SKIN, SCARF = ("975136","db8044"), ("62a286","34665c"), "e09154", ("ff5730","bf3428","ec3821","e63924")
HAT2, SHIRT2, SKIN2, HAIR = ("c0774c","ffd38a"), ("b54b35","80322c"), "f3b374", "64312b"
def who(hat, shirt, skin, scarf, braid=None):
    src = (HAT2,SHIRT2,SKIN2) if braid else (HAT,SHIRT,SKIN)
    m = dict(zip(src[0]+src[1], hat+shirt)); m[src[2]] = skin
    m.update(zip(SCARF,(scarf[0],scarf[1],scarf[1],scarf[0])))
    if braid: m[HAIR] = braid
    return m
pike = who(("2f2a3a","5f586e"),("7a4468","4b2844"),"e6ab84",("f3e7c8","c9b48c"))
rows = [
    (5, {**pike,"993d24":"4a3f41","542734":"2b242b","c8612e":"7a6858"}, 0),              # 15 Pike mounted
    (9, pike, 0),                                                                          # 16 Pike
    (9, who(("d3ab5e","f8e1a4"),("efe4ca","b7a489"),"b9713f",("3f9a92","23625f")), 1),     # 17 Julián
    (10, who(("3a3342","6f6478"),("3a86a0","235568"),"c98350",("ffd98a","d79c48"),"2c2126"), 0), # 18 Inés
    (10, who(("5d4b3d","a48c6b"),("4c5f8c","2c3858"),"efb98f",("f7ecd2","c9b48c"),"b5aeaa"), 0), # 19 Ada
    (9, who(("9b7743","d2ab6c"),("8a9c56","5a6d3a"),"b9713f",("e9b95a","b9803a")), 1),     # 20 Vela rider
    (0, {"693129":"565260","aa5331":"8d8791","d47b41":"c3bcc0"}, 0),                       # 21 blue roan steer
    (1, {"393039":"a4937c","544344":"e6d9bd","775447":"fff5dc","261e2a":"6b5a4d"}, 0),     # 22 white steer
]
sheet = Image.new("RGBA",(576,48*(15+len(rows)))); sheet.paste(base)
for k,(src,colors,brim) in enumerate(rows):
    a = np.array(base.crop((0,src*48,576,src*48+48))); out = a.copy()
    for c,v in colors.items(): out[(a==rgb(c)).all(2)] = rgb(v)
    if brim:
        hat = rgb(list(colors.values())[0])
        for f in range(12):
            cell = out[:,f*48:f*48+48]; hits = (cell==hat).all(2)
            y = int(hits.sum(1).argmax()); xs = np.where(hits[y])[0]
            for x,edge in ((xs.min()-1,xs.min()-2),(xs.max()+1,xs.max()+2)):
                cell[y,x] = hat; cell[y,edge] = rgb("38202a"); cell[y+1,x] = rgb("38202a"); cell[y-1,x] = rgb("38202a")
    sheet.paste(Image.fromarray(out),(0,(15+k)*48))
sheet.save(ART+"folk.png",optimize=True)

# --- grass: one seamless sheet as wide as the screen, in the pasture palette ---
N = 640
rs = np.random.RandomState(1880); random.seed(1880)
def wrap(cell):
    n = N//cell; g = rs.rand(n,n); g = np.pad(g,(0,1),mode="wrap")
    t = np.arange(N)/cell; i = t.astype(int); f = t-i; f = f*f*(3-2*f)
    x0 = g[:,i]*(1-f)+g[:,i+1]*f
    return x0[i]*(1-f)[:,None]+x0[i+1]*f[:,None]
n = wrap(160)*.34+wrap(64)*.27+wrap(20)*.2+wrap(8)*.12+rs.rand(N,N)*.07
rank = n.ravel().argsort().argsort().reshape(N,N)/N/N
g = np.zeros((N,N,3),"uint8")
for lo,c in zip([0,.05,.17,.38,.66,.87,.97],["7f9345","8fa24a","a3b04d","b2b850","c0c053","ccc659","d8ca62"]): g[rank>=lo] = rgb(c)[:3]
im = Image.fromarray(g).convert("RGBA"); d = ImageDraw.Draw(im)
def px(x,y,c): im.putpixel((x%N,y%N),rgb(c))
for _ in range(5200):
    x,y = random.randrange(N),random.randrange(N); c = random.choice(["ece37a","dddc67","9aa045","8a9a40","7c8f3e"])
    for u,v in ((-1,-2),(0,-1),(0,0),(1,-2),(2,-3)): px(x+u,y+v,c)
im.convert("RGB").quantize(48,dither=Image.Dither.NONE).save(ART+"grass.png",optimize=True)

# --- oaks: four trees that stand on their own, so riders can pass behind them ---
oaks = Image.new("RGBA",(4*112,112)); 
SETS = [["233f35","24553a","3c703b","68953e","9eb841","d5cc51"],["2c4433","315637","597837","94a035","cfb435","f9d350"],["253e39","285742","397650","579646","88b339","c0cf50"],["2b4032","3a5a35","5f7f38","86983a","b9b540","ead55a"]]
for k,(cl,r) in enumerate(zip(SETS,(33,30,27,35))):
    im = Image.new("RGBA",(112,112)); d = ImageDraw.Draw(im); R = random.randint
    e = lambda x,y,w,h,c: d.ellipse((int(x-w),int(y-h),int(x+w),int(y+h)),"#"+c)
    x,y = 54,100
    e(x+6,y,r+2,8,"6d7a36"); e(x,y,r//2,5,"4f5630")
    for s in (-1,1): d.line([x+s*8,y,x,y-5,x,y-r,x+s*r//2,y-int(r*1.4)],"#4a2c2c",7)
    d.line([x-2,y-4,x-2,y-r,x-r//2,y-int(r*1.4)],"#9a5631",4); d.line([x-4,y-6,x-4,y-r],"#d88642",1)
    y -= int(r*1.55)
    for dx,dy,q in [(0,3,1),(-6,1,.67),(7,1,.66),(-1,-5,.78),(2,4,.5),(-6,3,.45),(-3,-1,.58),(6,-2,.42),(-2,-6,.43)]:
        u,s,w = x+r*dx//11,y+r*dy//11,int(r*q)
        for j in range(5):
            h = int(w*(1-j*.12)); z = s-w*j//7
            e(u-j,z,h,int(h*.69),cl[j])
            for m in range(16):
                b = R(-h,h); e(u-j+b,z+int(math.sin(m)*h*.6*math.sqrt(max(0,1-(b/max(1,h))**2))),R(2,4),R(2,3),cl[j])
        for _ in range(10): e(u-4+R(-w//2,w//2),s-w//3+R(-w//3,1),R(1,3),1,cl[5])
    a = np.array(im); solid = a[...,3]>0
    ring = np.zeros_like(solid)
    for ax,sh in ((0,1),(0,-1),(1,1),(1,-1)): ring |= np.roll(solid,sh,ax)
    ring &= ~solid; ring[88:] = False; a[ring] = rgb("22332f")
    oaks.paste(Image.fromarray(a),(k*112,0))
oaks.save(ART+"oaks.png",optimize=True)

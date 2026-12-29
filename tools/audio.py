import numpy as np,wave
from scipy.signal import butter,sosfilt
np.random.seed(3)
rate=22050
def write(n,a):
 w=wave.open('game/sound/'+n+'.wav','wb');w.setparams((1,2,rate,0,'NONE','NONE'));w.writeframes((np.clip(a,-1,1)*30000).astype('<i2').tobytes());w.close()
def axis(sec):return np.arange(round(rate*sec))/rate
def note(k,t):
 f=440*2**((k-69)/12)
 return sum(np.sin(t*f*6.2832*(i+i*i*.00025))*np.exp(-t*(2+i*.6))/(i**1.3) for i in range(1,7))*np.minimum(t*280,1)*.32
a=axis(32)*0
for i,chord in enumerate([[38,45,50,54,57,62],[35,42,50,54,59,62],[31,43,50,55,59,62],[33,45,52,57,61,64],[38,45,50,54,57,62],[35,42,50,54,59,62],[31,43,50,55,59,62],[33,45,52,55,57,61]]):
 for t,j in zip([0,.525,1,1.24,1.47,2,2.56,3,3.52],[0,3,4,5,3,1,2,4,3]):
  b=int((i*4+t)*rate);p=note(chord[j],axis(2))*(1 if j<2 else .52); np.add.at(a,(b+np.arange(len(p)))%len(a),p)
for i,k in enumerate([66,69,71,69,66,62,61,59,62,66,64,62,59,57,61,64]):
 b=int((i+16)*rate)
 a[b:b+rate]+=note(k,axis(1))*.4
write('trail',a)
t=axis(.13)
write('hoof',(np.sin(t*682*np.exp(-t*3))*.6+np.random.randn(len(t))*.16)*np.exp(-t*38))
t=axis(.8)
write('call',np.sin(6.28*(t*940+30*np.sin(t*6)))*np.sin(t*3.926)**3*.32)
t=axis(1)
write('gate',note(69,t)+np.where(t>.135,note(74,np.maximum(0,t-.135)),0))
t=axis(.9);write('low',sum(np.sin((t*98+4*np.sin(4*t))*6.28*i)*.11 for i in [1,2,3,5])*np.sin(t*3.49)**2)

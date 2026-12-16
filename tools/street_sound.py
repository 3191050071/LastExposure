"""Procedural sounds of North Bridge Lane. Synthesis at 44.1 kHz, no sample packs."""
import soundlab as s
import numpy as np

s.restart('street')
rng=s.rng

def underfoot():
    for variant in range(5):
        t=s.time(.573)
        y=s.tone(57+72*np.exp(-t*36),t)*s.env(t,.002,.041)
        y+=s.noise(t,75,435)*s.env(t,.001,.063)*.742
        y+=s.noise(t,800,3800)*s.env(t,.007,.044)*.472
        y+=s.noise(t,1600,8213)*s.env(t,.014,.089)*.202
        for j in range(29):
            z=s.time(.08)
            f=rng.uniform(461,3234)
            drop=s.tone(f*(1.+3.91*z),z)*s.env(z,.00086,.006)
            s.mix(y,drop,.01+rng.exponential(.038),rng.uniform(.074,.42))
        s.write('wet'+str(variant),s.space(y,.12,.317),rms=.117,ogg=False)

def keys():
    y=s.silence(1.11)
    for j in range(12):
        t=s.time(.447)
        f=rng.choice([2197.,1535.,3048.])*rng.uniform(.986,1.026)
        bell=s.noise(t,2182,8022)*s.env(t,.0003,.007)*.72
        for k,r in enumerate((1.,1.091,1.381,1.717,2.116)):
            bell+=s.ring(t,f*r,.039+k*.017,.76/(1.+.544*k))
        s.mix(y,bell,rng.uniform(.0,.524),rng.uniform(.43,.91))
    s.write('keys',s.space(y,.13,.516),rms=.103,ogg=False)
    t=s.time(2.131)
    a=s.silence(2.364)
    for j in range(3):
        f=1520.*rng.uniform(.999,1.002)
        bell=s.noise(t,1328,6700)*s.env(t,.00046,.007)*.51
        for r,decay,v in [(1.,.486,1.),(1.004,.53,.61),(1.514,.281,.4),(2.428,.137,.32),(3.01,.13,.31)]:
            bell+=s.ring(t,f*r,decay,v)
        s.mix(a,bell,[.0,.083,.252][j],[1.,.34,.86][j])
    s.write('cycle',s.space(a,.24,.72),rms=.106,ogg=False)

def rolling():
    y=s.silence(2.62)
    t=s.time(2.54)
    f=59+34*np.sin(t*1.864)
    y[:len(t)]+=s.noise(t,71,244)*s.shape(t,(.0,.0),(.1,.43),(.3,.04),(.45,.12),(.9,.56),(1.42,.73),(1.58,.942),(1.7,.074),(2.5,.0))
    y[:len(t)]+=.18*s.tone(f*5,t)*s.shape(t,(0.,0.),(.45,.0),(.737,.54),(1.13,.3),(1.45,.07),(1.617,.94),(1.681,.0))
    for k in range(25):
        at=.35+1.225*(k/25)**.7
        z=s.time(.48)
        a=s.noise(z,169,700)*s.env(z,.001,.038)
        a+=s.noise(z,1702,6155)*s.env(z,.001,.02)*.214
        for harmonic in [83,138,196,314,753]:
            a+=s.ring(z,harmonic*rng.uniform(.94,1.06),.072,rng.uniform(.071,.253))
        s.mix(y,a,at,rng.uniform(.483,.897))
    for at,power in [(.016,.73),(.129,.41),(.226,.64),(.417,1.08),(1.608,1.68),(1.692,.73)]:
        z=s.time(.844)
        clack=s.noise(z,118,1494)*s.env(z,.0007,.039)+s.noise(z,33,219)*s.env(z,.002,.077)
        for k in (67.,126.,185.,321.,416.):
            clack+=s.ring(z,k,.141,.281)
        s.mix(y,clack,at,power)
    s.write('rollgate',s.space(y,.252,.743,True),rms=.161,ogg=True)

def under_eaves():
    t=s.time(17.087)
    y=s.pan(s.noise(t,84,410)*.2,0.)
    for p in (-.78,.78):
        gusts=s.noise(t,160,690)*(.42+.097*s.sine(.39,t)+.176*s.sine(.143,t))
        gusts+=s.noise(t,640,4780)*(.32+.05*s.sine(.561,t))
        y+=s.pan(gusts,p)
    for j in range(1330):
        z=s.time(.169)
        a=s.tone(rng.uniform(290,2446)*(1.+z*1.31),z)*s.env(z,.002,rng.uniform(.008,.021))
        a+=s.noise(z,572,5156)*s.env(z,.001,.009)*.713
        s.mix(y,a,rng.uniform(.0,17.),rng.uniform(.22,1.15),rng.uniform(-1.,1.),True)
    s.write('eaves',s.loop_fade(y,1.087),rms=.116,ogg=True,cut=False)
if __name__=='__main__':
    underfoot()
    keys()
    rolling()
    under_eaves()

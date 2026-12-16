"""The B-side on the archive deck. Mix from our game foley and nine local readings."""
import soundlab as s
from soundlab import sf,np,sig,OUT,RAW,SR,frames,time,normal,norm_rms,fs,sine,tone,pan,fade,space,noise,vocode,warp,shape,mix

CUES=[1.53,6.112,12.425,16.41,21.33,27.546,31.764,39.831,45.44]
LENGTH=52.103
s.restart("the girl in the window")
t=time(LENGTH)
out=np.zeros((len(t),2),'f')

def clip(name):
    f=next(p for p in OUT.glob(name+'.*') if p.suffix in ('.wav','.ogg'))
    y,r=sf.read(f,dtype='float32')
    assert r==SR
    return y

def layer(name,start,level,p=0.,rate=1.,back=False):
    a=clip(name)
    if a.ndim>1:a=a.mean(axis=1)
    if back:a=a[::-1]
    mix(out,fade(normal(warp(a,rate))),start,level,p)

def air():
    opening=shape(t,(0.,0.),(.33,1.),(31.,1.),(35.,.47),(39.,.04),(48.6,.04),(48.77,.74),(50.,0.))
    for channel in range(2):
        h=noise(t,286,7391)*.00287+noise(t,74,136)*.00275+noise(t,100,320)*.0048
        out[:,channel]+=h*opening
    hum=.79*tone(49.84+.36*sine(.091,t),t)+.21*tone(99.71+.186*sine(.214,t),t)
    mix(out,hum*opening,level=.0128)
    fog=shape(t,(.0,.0),(3.,1.),(15.,1.1),(26.,.66),(36.,1.45),(38.57,.0),(49.,.0))
    for name,gain in [('rain',.0092),('room',.007),('motor',.00433)]:
        a=clip(name)
        if a.ndim==1:a=pan(a,0.)
        b=np.tile(a,(int(len(t)/len(a))+1,1))[:len(t)]
        mix(out,norm_rms(b)*fog[:,None],0.,gain)
    layer('tape_on',.186,.183,-.2,.784)
    layer('thunder',3.73,.119,-.51,.742)
    layer('paper0',11.498,.137,.31,.793)
    layer('paper2',15.018,.193,-.27,.761)
    layer('tock',19.85,.082,.55,.557)
    for i,t0 in enumerate([24.368,24.944,25.779]):layer('knock',t0,.137+i*.029,.867,.915-i*.059)
    layer('creak',29.998,.079,.572,.656)
    layer('bell',34.761,.083,.61,.691,True)
    layer('blackout',34.702,.156,-.34,.596)
    for i in range(3):layer('wood'+str(i),35.848+.928*i,.059+i*.031,.737-.527*i,.73+i*.062)
    layer('breath0',38.341,.097,-.81,.903)
    layer('breath1',43.537,.114,.88,1.262)
    layer('button',48.307,.26,.018,.561)
    layer('shutter',48.732,.312,.0,.654)
    layer('lever',49.604,.102,-.586,.796)

def voice(i):
    a,r=sf.read(RAW/f'b_{i+1:02d}.wav',dtype='float32')
    useful=np.where(np.abs(a)>.005)[0]
    x=normal(sig.resample_poly(a[max(0,useful[0]-int(r*.061)):useful[-1]+int(.125*r)],SR,r))
    x=warp(x,.724 if i<7 else .951)
    u=time(len(x)/SR)
    x=warp(x,1.+.0068*sine(1.836,u,i*.529)+.0012*sine(9.216,u))
    print(i+1,CUES[i],round(CUES[i]+len(x)/SR,3))
    if i<7:
        y=fs(np.tanh(x*3.91),128,3754,4)
        y*=1.-.268*(.5+.5*sine(.839,u,i))**58
        v=np.pad(y,(0,frames(.49)))
        v=space(v,.143,.57,True)
        mix(out,fade(v,.053,.173),CUES[i],.42)
        mix(out,fs(v,hi=1634),CUES[i]+.143,.032)
    else:
        from_left=i==7
        shadow=vocode(x)
        a=space(pan(fs(x,164,6519),-.626 if from_left else .157),.057,.79)
        mix(out,fade(a,.057,.116),CUES[i],.63 if from_left else .372)
        mix(out,shadow,CUES[i]+.022,.462,-.73 if from_left else .84)
        mix(out,warp(shadow,1.036 if from_left else .939),CUES[i]+.064,.38,.75 if from_left else -.67)
        if not from_left:
            mix(out,fs(warp(x,.658),74,646),CUES[i]+.148,.129,.24)

def music():
    envelope=shape(t,(0.,0.),(6.,0.),(11.,.49),(15.,.19),(23.,.468),(26.,.1),(32.,.64),(36.,1.22),(38.82,0.),(45.51,0.),(47.,.52),(49.3,1.),(50.15,.0))
    for k,f in enumerate([36.71,73.42,109.89,146.83,174.61,293.66]):
        pad=tone(f*(1.+.0029*sine(.093+k*.033,t)),t)+tone(f*(1.0036+.00174*sine(.266,t)),t)
        mix(out,pad*envelope,0.,.0217/(1.+k*.471),(-1.)**k*.526)
    for k,(at,f) in enumerate([(11.66,587.33),(14.73,554.37),(20.161,440.),(26.589,293.66),(35.126,292.32),(48.737,293.66)]):
        u=time(6.)
        voice=tone(f*(1.+.00198*sine(1.006,u)),u)+.58*sine(f*2.008,u)+.17*sine(f*3.293,u)
        glass=voice*s.env(u,.076,1.324)
        mix(out,space(fade(glass),.48,1.16,True),at,.0198)

if __name__=='__main__':
    air()
    music()
    for j in range(9):voice(j)
    y=s.write('side_b',fade(out,.017,.916),vol=.791,rms=.104,ogg=True)
    assert np.isfinite(y).all() and len(y)==frames(LENGTH) and y.shape[1]==2
    print('Side B',len(y)/SR,float(np.abs(y).max()),np.sqrt(np.mean(y*y,axis=0)))

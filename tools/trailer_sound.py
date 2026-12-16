"""Edit and mix 留影's 2025-frame announcement film, using the in-game recordings."""
from soundlab import SR, OUT, np, sf, fs, warp, fade, mix, frames, time, shape, tone, noise
import subprocess
import sys
import imageio_ffmpeg

captures=OUT.parents[1]/'captures'
final=OUT.parents[2]/'LastExposure-build'/'留影-预告片.mp4'
wav=captures/'teaser.wav'
length=67.5
master=np.zeros((frames(length),2),dtype='float32')

def cue(key,start,level=1.0,pan=0.,speed=1.,offset=0.,duration=0.,attack=.007,release=.034,lo=0.,hi=0.,curve=(),reverse=False):
    audio=captures/'masters'/(key+'.wav')
    if not audio.exists():
        audio=next(f for f in OUT.glob(key+'.*') if f.suffix in ['.ogg','.wav'])
    x,r=sf.read(audio,dtype='float32',start=frames(offset))
    assert r==SR
    if reverse:x=x[::-1]
    if speed!=1.:
        if x.ndim==2:x=np.stack([warp(q,speed) for q in x.T],1)
        else:x=warp(x,speed)
    if duration:
        amount=frames(duration)
        if len(x)<amount:
            x=np.concatenate([x]*(amount//len(x)+1))
        x=x[:amount]
    if lo or hi:x=fs(x,lo,hi)
    if curve:
        g=shape(np.arange(len(x))/r+start,*curve)
        x*=g[:,None] if x.ndim==2 else g
    mix(master,fade(x,attack,release),start,level,pan)

def score():
    cue('room',0,.168,.08,duration=5.85,attack=.31,release=2.3)
    cue('afterimage',.044,.468,offset=39.7,duration=7.17,attack=1.189,release=3.22)
    cue('ring',.22,.696,.09,attack=.002)
    cue('pickup',1.86,.55,-.36)
    cue('v_call1',2.045,1.016,-.134)
    cue('rain',3.52,.441,duration=13.76,attack=2.283,release=3.269)
    cue('eaves',4.29,.314,duration=11.182,attack=1.388,release=1.05)
    cue('thunder',4.374,.528,speed=.917)
    cue('theme',5.473,.808,offset=.005,duration=18.518,attack=.044,release=1.75,
        curve=[(6,1.),(12.39,.953),(13.41,.522),(15.53,.937),(18.28,.844),(19.067,.377),(23.97,.329)])
    cue('knock',8.595,.429,-.62,.93)
    cue('cycle',10.054,.554,.428,1.121)
    cue('wet2',11.248,.42,.148)
    cue('keys',11.891,.76,.113)
    cue('unlock',12.702,.603,-.13)
    cue('rollgate',13.092,.68,speed=.94)
    cue('room',14.66,.147,.08,duration=19.371,attack=1.209,release=2.)
    cue('ring',15.697,.315,-.28,speed=1.02,hi=4680.)
    for i in range(5):
        cue('tile'+str(i),15.808+i*.592,.314,-.096 if i%2==0 else .096,speed=.872+.017*i)
    cue('pickup',18.424,.561,-.141)
    cue('v_call3',19.079,1.045,-.085)
    cue('raise',21.198,.406,.046)
    cue('focus',22.427,.247,.112)
    cue('afterimage',21.71,.673,offset=8.1,duration=18.132,attack=2.486,release=3.16,
        curve=[(22,.47),(24.971,.865),(27.15,1.),(29.4,.519),(29.95,.343),(33.994,.386),(34.966,1.16)])
    cue('shutter',718/30,.916,speed=.963,attack=.001)
    cue('dip',24.435,.666,-.248,speed=.86)
    cue('liquid',24.53,.329,-.291,duration=2.978,attack=.318,release=.348)
    cue('lift',27.111,.811,-.136,.922)
    cue('found',27.372,.399,.369,.773)
    cue('vent',27.085,.294,.548,duration=2.961,attack=.38,release=.944)
    cue('tape_on',29.538,.735,.019)
    cue('motor',29.583,.202,-.373,duration=5.45,attack=.064,release=1.51)
    cue('v_tape2',29.889,1.089,.119)
    cue('glass',33.845,.473,speed=.949,attack=.121,hi=6400.)
    cue('knock',35.544,.787,.03,.648)
    cue('breath2',35.82,.458,-.841,.782)
    for i in range(8):
        cue('tick' if i%2==0 else 'tock',36.873+i*.286,.604,-.36 if i%2==0 else .319,speed=.851+i*.036)
    cue('clockbell',39.154,.638,.041,.841)
    cue('chase',38.753,.666,offset=14.837,duration=7.61,attack=.577,release=.282,hi=7770.,
        curve=[(38.753,.47),(41.528,1.),(43.719,.854),(44.37,.461),(45.519,.501),(46.345,.804)])
    for i in range(10):
        cue('tile'+str((i*3)%5),39.201+i*.417,.401,(-1)**i*.177,1.061+(i%3)*.057)
        if not i%3:cue('paper'+str((i//3)%3),39.543+i*.33,.452,(-1)**i*.48,.807)
    cue('blackout',42.197,.611,-.33)
    cue('static_burst',43.482,.668,.086,.862)
    cue('tv_noise',43.559,.279,-.04,duration=2.722,attack=.057,release=.045)
    cue('creak',44.794,.363,.329,.723,duration=1.503,release=.082)
    cue('static_burst',45.161,.694,.103,1.151,duration=1.108)
    cue('pulse',46.41,.638,.031,.713)
    cue('breath1',46.455,.464,-.442,.769,duration=1.31,release=.307)
    cue('scare',48.026,.633,speed=.848)
    cue('chase',48.022,.912,offset=30.432,duration=9.827,attack=.073,release=.121)
    for i in range(10):
        cue('wood'+str(i%5),48.131+i*.284,.418,(-1)**i*.193,.89+(i%4)*.045)
    cue('moan1',49.11,.339,-.547,.751)
    cue('shutter',1529/30,.912,.011,.884,attack=.001)
    cue('burn',51.079,.537)
    cue('bell',51.912,.618,.314,.832)
    for i in range(5):
        cue('paper'+str(i%3),52.128+i*.132,.518,-.701+i*.35,.742+i*.097)
    cue('dip',53.911,.847,-.186,.731)
    cue('moan0',54.268,.493,-.489,.73)
    cue('thunder',55.48,.522,duration=2.358,release=.36)
    for i in range(9):
        cue('tile'+str(i%5),55.647+i*.246,.545,(-1)**i*.313,1.173)
    # A short upward glissando from two slightly detuned bowed partials.
    t=time(2.994)
    q=t/2.994
    for j in range(2):
        low=(57+1.031*j)*(1.+q**2*2.37)
        v=tone(low,t)+.417*tone(low*2.005,t)+.217*tone(low*6.996,t)+noise(t,397,2411)*.107
        mix(master,fade(v*(q**2),.018,.087),54.821,.109,(-1)**j*.548)
    cue('shutter',57.765,.924,speed=1.27,duration=.464,attack=.001,release=.263)
    cue('v_whisper5',57.914,.964)
    cue('theme',59.841,.946,offset=54.113,duration=7.59,attack=.362,release=2.6)
    cue('thunder',60.029,.349,speed=.787,release=3.29)
    cue('drag2',63.776,.406,.401,.879)
    cue('hangup',66.371,.731,-.336)
    out=fs(master,lo=27.)
    out=.923*np.tanh(out*1.421)
    out=fade(out,.088,.283)
    assert np.isfinite(out).all()
    sf.write(wav,out,SR,subtype='PCM_24')
    print('MIX',len(out)/SR,'s, peak %.2f, RMS %.2f dBFS'%(20*np.log10(abs(out).max()),10*np.log10((out**2).mean())))
    print('5 s windows',[(i,round(10*np.log10(np.mean(out[i*SR:(i+5)*SR]**2)),1).item()) for i in range(0,67,5)],flush=True)

def render():
    binary=imageio_ffmpeg.get_ffmpeg_exe()
    reel=captures/'reel'
    assert all((reel/f'frame_{i:05d}.jpg').is_file() for i in range(2025))
    final.parent.mkdir(exist_ok=True,parents=True)
    cmd=[binary,'-nostdin','-y','-v','error','-framerate','30','-start_number','0','-i',str(reel/'frame_%05d.jpg'),
        '-i',str(wav),'-vf','scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p',
        '-threads','6','-c:v','libx264','-preset','medium','-crf','16','-colorspace','bt709','-color_trc','bt709',
        '-color_primaries','bt709','-c:a','aac','-b:a','256k','-movflags','+faststart','-metadata','title=留影 · Last Exposure',
        '-metadata','comment=Godot 4.8 / 永安照相馆',str(final)]
    subprocess.run(cmd,check=True)
    check=subprocess.run([binary,'-nostdin','-nostats','-progress','pipe:1','-v','error','-xerror','-i',str(final),
                          '-map','0:v:0','-map','0:a:0','-f','null','-'],check=True,capture_output=True,text=True)
    assert 'frame=2025' in check.stdout and 'progress=end' in check.stdout
    print('MOVIE_OK',final.stat().st_size,'bytes, 2025 frames')
if __name__=='__main__':
    score()
    if '--mix-only' not in sys.argv:render()

"""Signals for 留影. All foley, room tones, reverbs, musical instruments and effects
are generated here from oscillators, noise, filters and imprecise mechanisms. Spoken
text comes from optional local offline Chinese speech exports in raw/.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).parent/'packages'))
import numpy as np
from scipy import signal as sig
from scipy.ndimage import gaussian_filter1d
import soundfile as sf
import json
import hashlib

OUT=Path(__file__).resolve().parents[1]/'assets'/'audio'
RAW=Path(__file__).parent/'raw'
OUT.mkdir(parents=True,exist_ok=True)
SR=44100
tau=np.pi*2
rng=np.random.default_rng(9171996)

def restart(name):
    global rng
    rng=np.random.default_rng(int(hashlib.md5(name.encode('utf-8')).hexdigest()[:9],16))

def frames(t):
    return int(round(t*SR))
def time(t):
    return np.arange(frames(t),dtype='f')/SR
def silence(t):
    return np.zeros(frames(t),'f')
def sine(f,t,phase=0):
    return np.sin(tau*f*t+phase)
def hz(m):
    return 440.*2**((m-69)/12)
def tone(freq,t,phase=0):
    f=np.broadcast_to(freq,t.shape)
    return np.sin(np.cumsum(f,dtype='d')*(tau/SR)+phase).astype('f')
def fs(x,lo=0,hi=0,order=3):
    if lo and hi:kind,f='bandpass',[lo,hi]
    elif lo:kind,f='highpass',lo
    elif hi:kind,f='lowpass',hi
    else:return x
    return sig.sosfilt(sig.butter(order,f,btype=kind,fs=SR,output='sos'),x,axis=0).astype('f')
def noise(t,lo=0,hi=0):
    n=(t.shape[0] if isinstance(t,np.ndarray) else frames(t))
    x=fs(rng.standard_normal(n,dtype='f'),lo,hi)
    return x/(x.std()+1e-7)
def normal(x):
    return x/(np.max(np.abs(x))+1e-8)
def norm_rms(x):
    return x/(np.sqrt((x*x).mean())+1e-8)
def peak(x,level=.822):
    return normal(x)*level
def pan(a,p):
    if a.ndim==2:return a
    p=np.clip(p,-1.,1.)
    return np.stack((a*np.sqrt((1.-p)*.5),a*np.sqrt((1.+p)*.5)),axis=-1).astype('f')
def fade(x,attack=.002,release=.021):
    a=min(frames(attack),len(x))
    b=min(frames(release),len(x))
    y=x.copy()
    channels=(1,) if x.ndim>1 else ()
    if a:y[:a]*=np.linspace(0.,1.,a,dtype='f').reshape((-1,)+channels)
    if b:y[-b:]*=np.linspace(1.,0.,b,dtype='f').reshape((-1,)+channels)
    return y
def env(t,attack,decay,pow_a=1.):
    return (1.-np.exp(-t/max(attack,.00001)))**pow_a*np.exp(-t/decay)
def shape(t,*pairs):
    return np.interp(t,[k[0] for k in pairs],[k[1] for k in pairs]).astype('f')
def mix(buffer,src,at=0.,level=1.,pos=0.,wrap=False):
    i=frames(at)
    if buffer.ndim>1 and src.ndim==1:src=pan(src,pos)
    if buffer.ndim==1 and src.ndim>1:src=src.mean(axis=1)
    if wrap:
        i%=len(buffer)
        while len(src):
            n=min(len(buffer)-i,len(src))
            buffer[i:i+n]+=src[:n]*level
            src=src[n:];i=0
    else:
        j=max(i,0);k=min(len(buffer),i+len(src))
        if j<k:buffer[j:k]+=src[j-i:k-i]*level
    return buffer
def warp(x,ratio):
    if np.isscalar(ratio):
        f=np.arange(0,len(x),ratio)
    else:
        f=np.cumsum(np.maximum(ratio,.05))
    return np.interp(f,np.arange(len(x)),x,left=0.,right=0.).astype('f')
def multisine(t,f,pars,inharm=.0001):
    y=np.zeros(t.shape,'f')
    for i,v in enumerate(pars):
        y+=v*sine(f*(i+1)*np.sqrt(1+inharm*(i+1)**2),t,rng.random()*tau)
    return y
def ring(t,frequency,decay,amp=1.,start=.00075):
    return sine(frequency,t)*env(t,start,decay)*amp
def comb(n,f,g):
    length=max(2,int(SR/f))
    b=np.zeros(length+1)
    b[0]=1;b[-1]=-g
    return sig.lfilter([1],b,n).astype('f')
def ir(size=1.34,color=4600,early=.014):
    t=time(size)
    response=noise(t,83,color)*np.exp(-t*7./size)*np.minimum(t/.032,1.)
    response[:frames(early)]=0.
    for i in range(13):
        k=frames(early+rng.uniform(.008,.126))
        if k<len(t):response[k]+=rng.uniform(-4.5,4.5)
    return response/(np.sqrt((response*response).sum())+1e-7)
def space(x,send=.19,size=1.36,stereo=False,wrap=False,color=4400):
    mono=x.mean(axis=1) if x.ndim>1 else x
    def bounce():
        f=sig.fftconvolve(mono,ir(size,color)).astype('f')
        if wrap:
            f[:len(f)-len(mono)]+=f[len(mono):]
        return f[:len(mono)]
    if x.ndim>1 or stereo:
        dest=pan(x,0.) if x.ndim==1 else x.copy()
        dest+=np.stack([bounce(),bounce()],axis=1)*send*.78
    else:dest=x+bounce()*send
    return dest
def echo(x,lag,gain=.24,count=4):
    y=x.copy()
    for i in range(count):
        mix(y,x,lag*(i+1),gain**(i+1))
    return y
def loop_fade(x,seconds=.4):
    n=frames(seconds)
    out=x[n:].copy()
    ramp=np.linspace(.0,1.,n,dtype='f')
    if x.ndim>1:ramp=ramp[:,None]
    out[-n:]=out[-n:]*np.sqrt(1.-ramp)+x[:n]*np.sqrt(ramp)
    return out
def write(name,x,vol=.834,rms=None,ogg=None,cut=True,master_path=None,keep_identical=False):
    x=np.nan_to_num(x.astype('f'))
    if cut:
        x=fade(fs(x,26),.00068,.012)
    if rms:
        y=x*rms/(np.sqrt(np.mean(x*x))+1e-9)
        x=np.tanh(y/vol)*vol
    else:x=peak(x,vol)
    if ogg is None:ogg=len(x)>frames(2.47)
    path=OUT/(name+('.ogg' if ogg else '.wav'))
    if master_path is not None:
        master_path.parent.mkdir(parents=True,exist_ok=True)
        sf.write(master_path,x,SR,subtype='FLOAT')
    elif ogg:
        import io
        dest=io.BytesIO() if keep_identical else path
        with sf.SoundFile(dest,mode='w',samplerate=SR,channels=1 if x.ndim==1 else 2,subtype='VORBIS',format='OGG',compression_level=.51) as out:
            for start in range(0,len(x),8192):
                out.write(x[start:start+8192])
        # Vorbis uses a random stream serial. Match decoded audio to avoid
        # changing files or reimporting dozens of identical voice recordings.
        if keep_identical:
            same=False
            if path.is_file():
                dest.seek(0)
                a,sr=sf.read(path,dtype="float32")
                b,_=sf.read(dest,dtype="float32")
                same=sr==SR and np.array_equal(a,b)
            if not same:path.write_bytes(dest.getvalue())
    else:sf.write(path,x,SR,subtype='PCM_16')
    print('%-17s %6.2fs  %.1fdB'%(name,len(x)/SR,20*np.log10(1e-6+np.std(x))),flush=True)
    return x

def vocode(x):
    # Whispered consonants by exciting smoothed speech envelopes with filtered noise.
    y=silence(len(x)/SR)
    for a,b in zip([75,148,225,348,496,713,970,1320,1655,2160,2920,3620,4600,6350,8390],
                   [148,225,348,496,713,970,1320,1655,2160,2920,3620,4600,6350,8390,10100]):
        z=fs(x,a,b,3)
        level=np.sqrt(np.maximum(.0,fs(z*z,0,43,2)))
        y+=noise(y,a,b)*level*np.clip((a/1045)**.51,.27,2.17)
    return normal(y)

def voices():
    restart('voices')
    timings={}
    for path in sorted(RAW.glob('v_*.wav')):
        a,rate=sf.read(path,dtype='float32')
        q=np.where(np.abs(a)>.005)[0]
        x=normal(sig.resample_poly(a[max(0,q[0]-int(.078*rate)):q[-1]+int(.129*rate)],SR,rate))
        name=path.stem
        if 'call' in name:
            x=warp(x,.926)
            t=time(len(x)/SR)
            x=warp(x,1.+sine(3.015,t)*.0046+.0017*sine(17.3,t))
            x=normal(fs(.52*x+.757*vocode(x),336,3260,4))
            y=np.zeros(len(x)+frames(.53),'f')
            mix(y,np.tanh(x*4.6),.122,.56)
            mix(y,warp(x,1.06),.165,.158)
            y=echo(y,.088,.139)
            t=time(len(y)/SR)
            y+=noise(t,444,4310)*.017+sine(51.2,t)*.009
            y+=noise(t,836,4239)*.072*(np.exp(-t*29.)+np.exp((t-t[-1])*29.))
            y=fs(y,227,3497)
            y=space(y,.173,.685)
        elif 'memory' in name:
            # The remembered voice loses the metallic doubling from the shop.
            x=warp(x,.946)
            t=time(len(x)/SR)
            x=warp(x,1.+.0037*sine(1.612,t)+.0014*sine(11.4,t))
            x=normal(fs(x,184,4983,3))
            y=np.zeros(len(x)+frames(.42),'f')
            mix(y,fs(np.tanh(x*2.34),261,3427,3),.104,.866)
            mix(y,x,.107,.263)
            mix(y,x,.181,.049)
            y=space(y,.069,.731)
        elif 'tape' in name:
            x=warp(x,.712)
            t=time(len(x)/SR)
            x=warp(x,1.+sine(1.173,t)*.01+.0044*sine(8.8,t))
            y=np.zeros(len(x)+frames(.429),'f')
            mix(y,fs(np.tanh(x*3.3),137,3655,4),.089)
            t=time(len(y)/SR)
            y+=noise(t,322,7667)*.012+noise(t,50,391)*.008
            y*=1.-.658*(.5+.5*sine(.925,t))**38
            y=space(y,.13,.58)
        else:
            x=warp(x,1.04 if '7' not in name else .912)
            whisper=vocode(x)
            y=np.zeros((len(x)+frames(1.96),2),'f')
            mix(y,whisper,.07,.96,-.62)
            mix(y,warp(whisper,.981),.157,.842,.63)
            mix(y,fs(x,126,3602),.094,.119,-.17)
            mix(y,warp(whisper,1.33),.246,.154,.24)
            y=space(y,.313,1.689,True)
        y=write(name,fade(y,.019,.071),vol=.77,rms=.153 if 'whisper' not in name else .098,ogg=True)
        timings[name]=round(len(y)/SR,3)
    (RAW/'durations.json').write_text(json.dumps(timings,indent=2))

if __name__=='__main__':
    if 'voices' in sys.argv:voices()

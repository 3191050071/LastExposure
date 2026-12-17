"""Offline Foley, worn telephone / tape and close-miked voice treatments for reel 37.
Produce raw voice takes with voices37.ps1, then run python tools/record37.py.
"""
import sys
import json
from pathlib import Path
import soundlab as s
from soundlab import (np, sig, sf, env, tone, ring, shape, write, space, echo, warp,
                      frames, fs, time, fade, silence, normal, vocode, mix, pan, noise,
                      sine, SR, RAW)


def read_take(a, sr, role, ident):
    """Keep the last syllable when the tape plays more slowly than it was cut."""
    samples = np.flatnonzero(abs(a) > .005)
    if not len(samples):
        raise ValueError(f"{ident}: no speech")
    source = a[max(0, samples[0] - int(sr*.04)):samples[-1]+int(sr*.1)]
    source = sig.resample_poly(source, SR, sr)
    ratio = {"self": .966, "little": 1.178, "mother": 1.039, "phone": .978, "dad": .912,
             "hospital": 1.016, "copy": .981, "close": .915}[role]
    # Close only the two long pauses in the chair cue. The paper tears at 3.88 s.
    if ident == "pose":
        source = shorten_pauses(source, .187)
    # Rate is a function of output time. An array as long as the input loses
    # its end for a rate below 1. Leave enough room for the slowest modulation.
    t = time(len(source)/SR/max(.05, min(1.,ratio*.936)))
    speed = ratio * (1 + .009*sine(1.18, t) + .011*sine(.32, t, 1.74))
    if role in ("phone", "close", "copy"):
        speed *= 1.-.03*sine(.25, t, .37) + .003*sine(22.4, t)
    end = np.cumsum(speed, dtype=np.float64)
    last = np.searchsorted(end, len(source)-1)
    if last >= len(end):
        raise ValueError(f"{ident}: incomplete source")
    # Keep the original pause for recordings sped up for a child's voice.
    frames_out = max(len(source), int(last)+1)
    if ratio > 1.:
        return warp(source, speed[:frames_out])
    return np.interp(end[:frames_out],np.arange(len(source)),source,right=0.).astype('f')


def shorten_pauses(x, pause):
    hop = frames(.01)
    silent = abs(x[:len(x)//hop*hop].reshape(-1,hop)).max(axis=1) < .003
    changes = np.diff(np.r_[False,silent,False].astype(int))
    keep = np.ones(len(x),bool)
    for start, stop in zip(np.flatnonzero(changes==1),np.flatnonzero(changes==-1)):
        if start == 0 or stop == len(silent) or (stop-start)*hop < frames(.31):
            continue
        left = start*hop+frames(pause*.5)
        right = stop*hop-frames(pause*.5)
        if right > left:
            keep[left:right]=False
    return x[keep]


def speech():
    source = Path(__file__).resolve().parents[1] / 'scripts/film37/lines.gd'
    records = json.loads(source.read_text(encoding="utf8").split("const LINES=", 1)[1])
    for ident, (_, words, role, pace) in records.items():
        if len(sys.argv) > 2 and sys.argv[1] == "speech" and not ident.startswith(sys.argv[2]):
            continue
        name = "r37_" + ident
        s.restart(name)
        a, sr = sf.read(RAW / (name + ".wav"), dtype="float32")
        x = normal(fs(read_take(a,sr,role,ident), 81, 10100))
        x = np.tanh(x*1.44)
        if role in ("phone", "hospital"):
            blend = .13 if role == "hospital" else .57
            x = normal(fs(x + blend*vocode(x), 271, 3130, 4))
            y = silence(len(x)/SR + .43)
            mix(y, x, .06)
            mix(y, fs(warp(x, .982), 472, 1440), .079, .38)
            mix(y, noise(.174, 1025, 3970) * env(time(.174), .001, .021), .01, .08)
            t = time(len(y)/SR)
            y = fs(np.tanh(y*2.37), 228, 3460)
            y += .013*noise(t, 989, 3057) + .009*sine(100, t)
            y = space(echo(y, .082, .094), .1, .68, True)
        elif role in ("mother", "dad"):
            y = silence(len(x)/SR + .53)
            mix(y, x, .065)
            t = time(len(y)/SR)
            y = warp(y, 1. + .0015*sine(2.3, t) + .0006*sine(13., t))
            y = fs(y, 123, 6854)
            y += .12*fs(y, 231, 781) + .0051*noise(y, 763, 7541)
            y = space(y, .11, .983, True)
        elif role=="close":
            # A close whisper crosses from one ear to the other. Keep the
            # consonants together instead of delaying a second entire reading.
            breath = vocode(x)
            y = np.zeros((len(x)+frames(.42), 2), "f")
            t = time(len(x)/SR)
            side = .61*sine(.22,t,-.186)
            mix(y, pan(x,side), .031, .714)
            mix(y, pan(breath,-side), .022, .477)
            mix(y, fs(x, 136, 1317), .073, .211, .35)
            mix(y, fs(breath, 574, 4631), .082, .261, -.491)
            y = space(y, .104, .713)
        elif role=="copy":
            breath = vocode(x)
            shadow = warp(fs(x, 0, 3363), .831)
            y = np.zeros((max(len(x)+frames(.86),len(shadow)+frames(.399)), 2), "f")
            mix(y, shadow, .092, .136, .28)
            mix(y, breath, .019, .43, -.74)
            mix(y, x, .067, .84, .12)
            mix(y, warp(x, .968), .086, .258, .79)
            mix(y, warp(breath, .939), .144, .23, .94)
            y = space(y, .27, 1.415)
        else:
            y = space(np.pad(x, (frames(.043), frames(.29))), .059, .72, True)
        write(name, y, .76, .135, ogg=True, keep_identical=True)


def camera():
    for n in range(3):
        s.restart("leaf" + str(n))
        x = np.zeros((frames(1.284),2),"f")
        def mechanical(at, freq, level, release, side, high=7810):
            t = time(.182)
            b = (noise(t, 301, high)*env(t,.00023,.00332)*.67
                 +noise(t, 89, 1388)*env(t,.00047,.0131)*.73)
            for f, gain in ((1.,1.1),(1.64,.56),(3.811,.277),(8.427,.224),(13.272,.192)):
                b += ring(t,freq*f,release*(.78+.36*s.rng.random()),gain,.00019)
            mix(x,b,at,level,side)
        # The finger and latch, mirror stop, paired cloth curtains, return and rebound.
        mechanical(.006,682,.311,.009,-.312)
        mechanical(.019,349,.4,.015,-.24)
        mechanical(.034,174,1.13,.029,.068,5614)
        mechanical(.039,232,.783,.021,.27,3316)
        t = time(.162)
        for t0 in (.051,.089):
            mix(x,noise(t,730,9620)*env(t,.00084,.012)*.249,t0,.91,-.21)
            mix(x,noise(t,189,2126)*env(t,.005,.011)*.481,t0,.94,.231)
        mechanical(.069,442,.562,.013,-.22)
        mechanical(.108,321,.661,.017,.18)
        mechanical(.132+n*.003,152,.944,.033,.027,6411)
        mechanical(.142+n*.003,219,.72,.017,-.125)
        mechanical(.154+n*.003,401,.24,.011,-.2)
        # Spring brake and film winding teeth. Variable speed; the wheel coasts to a stop.
        t = time(.612)
        rot = shape(t,(.0,12),(.056,52),(.19,91),(.36,71),(.57,0))
        a = np.cumsum(rot)/SR
        gear = np.power(np.maximum(.0, sine(1,a)),10)
        hum = tone(127.+rot*4.1,t)+.21*tone(310.+rot*9.52,t)
        y = (.051*hum+(.05+.208*gear)*noise(t,423,3973))*shape(t,(0.,0),(.07,.9),(.2,1),(.46,.54),(.55,0))
        mix(x,y,.293,.69,.36)
        mechanical(.318,394,.18,.012,.28)
        mechanical(.806,249,.264,.014,.39,4120)
        mechanical(.852,467,.131,.012,.26,8126)
        x = space(x,.084,.617,True,color=3708)
        x = 1.53*fs(x,64,11112) + .36*fs(x,77,711)
        write("r37_release"+str(n), np.tanh(x*.384),.88,ogg=False)
    s.restart("charging")
    t = time(1.921)
    pitch = 1359.+3390.*(1.-np.exp(-3.*t))
    y = (tone(pitch,t)*.14+noise(t,1122,4442)*.048+tone(.282*pitch,t)*.09)*env(t,.16,.51)
    mix(y,noise(.1,418,4120)*env(time(.1),.001,.013),1.794,.16)
    mix(y,ring(time(.127),982,.027,.103),1.794)
    write("r37_charge",y,.37,ogg=False)


def cues():
    s.restart("clockwork")
    # Brass barrel rolling off the photographic easel.
    x=silence(1.496)
    t=time(.632)
    for i,t0 in enumerate([.01,.166,.233,.285,.322,.351,.376]):
        z=noise(t,169,3311)*env(t,.00028,.013)
        for hz,decay,k in [(172,.043,1.),(289,.019,.72),(651,.17,.48),(1240,.18,.34),
                           (2344,.224,.271),(3811,.114,.16),(4774,.068,.083)]:
            z+=ring(t,hz*(1-.0021*i),decay,k)
        mix(x,z,t0,.68**i)
    write("r37_brass",space(x,.164,1.12),.85)
    for n in [0,1]:
        x=silence(.874)
        t=time(.47)
        for t0,up in [(.031,1),(.36,-1)]:
            blade=noise(t,1520,11371)*env(t,.028,.076)+noise(t,93,5207)*env(t,.0004,.013)
            blade+=tone(3127+up*1315*t,t)*env(t,.02,.085)*.246
            blade+=ring(t,574,.04,.66)+ring(t,1896,.128,.16)+ring(t,4311,.097,.11)
            mix(x,blade,t0)
        write("r37_shear"+str(n),space(x,.18,1.04,stereo=True),.843)
    x=silence(2.92)
    for j,at in enumerate([.04,.31,.584,1.067]):
        t=time(.66)
        mix(x,ring(t,239,.044)+ring(t,693,.061,.42)+noise(t,142,2187)*env(t,.002,.028),at,1.-.074*j)
    write("r37_tap",space(x,.324,1.132),.743)


def spotting():
    # The bristles land at the mole, lift, then pull one line across wet paper.
    # Keep the middle clear for the second voice line.
    s.restart("spotting-ink")
    out=np.zeros((frames(1.81),2),"f")
    t=time(.19)
    for k,at in enumerate((.448,.527,.606,.682)):
        bed=noise(t,354,5313)*env(t,.004,.017)
        bristles=noise(t,1680,8301)*env(t,.00074,.028)
        dull=ring(t,214+21*k,.031,.71)+ring(t,381,.026,.22)
        mix(out,.31*bed+.156*bristles+dull,at,.78-.089*k,.29)
    t=time(.867)
    pressure=shape(t,(0,0),(.016,.93),(.08,.41),(.18,.71),(.41,.46),(.533,.76),(.59,0))
    jitter=fs(noise(t),11.,98.)*1.73
    scrape=(.174*noise(t,216,1584)+.153*noise(t,1938,7284))*(1.+jitter)
    scrape+=.31*tone(478+155*sine(1.17,t)+jitter*203,t)
    scrape+=.13*tone(960+341*sine(1.21,t)+jitter*397,t)
    mix(out,pan(scrape*pressure,np.clip(t*1.18-.34,-.38,.38)),.936,.921)
    for k in range(98):
        t=time(.032)
        grain=noise(t,708,8511)*env(t,.00035,.0027)
        at=s.rng.uniform(.94,1.528)
        mix(out,grain,at,s.rng.uniform(.041,.213),at-1.2)
    t=time(.241)
    mix(out,(ring(t,488,.026,.29)+noise(t,118,4770)*env(t,.0023,.01)*.323),1.532,.7,.42)
    write("r37_spotting",space(out,.097,.501,True),.78,.078,ogg=True)


if __name__=="__main__":
    for name, fn in (("camera",camera),("cues",cues),("spotting",spotting),("speech",speech)):
        if len(sys.argv)==1 or name in sys.argv:
            fn()

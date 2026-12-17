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
    from spool37 import record, SPLICED
    source = Path(__file__).resolve().parents[1] / 'scripts/film37/lines.gd'
    records = json.loads(source.read_text(encoding="utf8").split("const LINES=", 1)[1])
    prefix = sys.argv[2] if len(sys.argv)>2 and sys.argv[1]=="speech" else ""
    if any(key.startswith(prefix) for key in SPLICED):
        record(read_take)
    for ident, (_, words, role, pace) in records.items():
        if ident in SPLICED or not ident.startswith(prefix):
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
        elif role=="dad" and ident.startswith("lane"):
            # His end is on a copper pair. The passing train is on our
            # end of the line, before he recognises Ning in the silence.
            lead=2.06 if ident=="lanelate" else .069
            y=silence(len(x)/SR+lead+.312)
            voice=fs(np.tanh(1.81*x),309,3148,4)
            mix(y,voice,lead,.872)
            mix(y,fs(voice,470,1357),lead+.014,.23)
            t=time(len(y)/SR)
            y+=.011*noise(t,388,2961)+.0075*sine(99.8,t)
            y=pan(y,-.224)
            if ident=="lanelate":mix(y,bridge(),.0,.5)
            y=space(y,.091,.487,True)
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


def motion():
    # Only the on-camera lines need a jaw track. Sample the finished takes
    # so that picking up the phone, tape delays and speech share a clock.
    speakers=[["flatdoor","flathello","flatwash","flatstay","flatask"],
              ["flatpage","flatwho","flatlearn","flatecho","flatwrong"],
              ["lanelate","lanetrain","lanekeep","flatnews","flatnote","flatgame","flatsmart"]]
    path=Path(__file__).resolve().parents[1]/"scripts/film37/mouth_curve.gd"
    fps=24
    table=["extends RefCounted","## Generated by tools/record37.py motion. Values are 24 Hz jaw openings.",
           f"const HZ={fps}","const TRACKS={"]
    for who,names in enumerate(speakers):
        for name in names:
            a,rate=sf.read(s.OUT/("r37_"+name+".ogg"),dtype="float32",always_2d=True)
            assert rate==SR
            a=fs(a.mean(axis=1),207,1771,4)
            if name=="lanelate":a[:frames(2.06)]=0
            # Integrate over 60 ms to reject the pitch, with a slight lead.
            middle=np.rint(np.arange(0,len(a),SR/fps)+.021*SR).astype("i")
            power=np.r_[0.,np.cumsum(a*a,dtype="d")]
            energy=np.sqrt((power[np.minimum(middle+frames(.03),len(a))]-
                            power[np.maximum(middle-frames(.03),0)])/frames(.06))
            weight=np.clip((energy-.021)/(np.quantile(energy,.922)-.021),0.,1.)**.79
            weight=np.convolve(weight,[.18,.64,.18],mode="same")
            if name=="lanelate":weight[:int(2.06*fps)]=0
            digits="".join(str(int(x)) for x in np.rint(9.*weight))
            assert "8" in digits and digits[-1]=="0",name
            table.append(f'\t"{name}":[{who},"{digits}"],')
    table.append("}")
    path.write_text("\n".join(table)+"\n",encoding="utf8",newline="\n")
    print("Jaw curves",len(table)-5)


def bridge():
    t=time(3.2)
    rail=.133*noise(t,57,139)+.047*noise(t,104,1774)
    for k in range(10):
        q=time(.317)
        impact=ring(q,112,.047)+.33*ring(q,463,.08)+.48*noise(q,394,1789)*env(q,.004,.053)
        mix(rail,impact,.064+k*.231,.49)
        mix(rail,impact,.156+k*.231,.347)
    out=pan(rail*shape(t,(0,0),(.47,.91),(1.34,1),(2.7,0)),t*.44-.756)
    for at,length,level in [(.168,.641,.916),(1.016,.712,.89)]:
        q=time(length+.15)
        air=noise(q,781,3504)*.053
        pressure=shape(q,(0,.915),(.072,.987),(.179,1.),(length-.107,.994),(length+.07,.923))
        pressure*=1.018-.019*(at+q)+.0026*sine(6.37,q)
        for pitch,weight in [(326,.33),(414,.58),(492,.345),(650,.13),(828,.215),(981,.087)]:
            air+=tone(pitch*pressure,q,s.rng.random()*6.)*weight
        air=fs(np.tanh(air),210,2053)
        air*=shape(q,(0,0),(.051,.6),(.137,1.),(length-.102,.962),(length,.153),(length+.096,0))
        mix(out,pan(air,.45*(q+at)-.683),at,level)
    return space(echo(out,.147,.193),.242,1.241,True)


def keypad():
    # Index by position on the physical keypad (9 is *, 10 is 0, 11 is #).
    for i in range(12):
        name="r37_dial"+str(i)
        s.restart(name)
        a,b=(697,770,852,941)[i//3],(1209,1336,1477)[i%3]
        t=time(.174)
        body=ring(t,212+i*3,.017,.71)+ring(t,813,.012,.29)
        body+=noise(t,307,6354)*env(t,.00048,.005)*.559
        dual=(.31*sine(a,t)+.364*sine(b,t))*shape(t,(.011,0),(.016,1),(.105,1),(.116,0))
        mix(dual,body,0,.777)
        mix(dual,warp(body,1.37),.113,.526)
        write(name,dual,.71,.161,ogg=False)
    s.restart("busy")
    t=time(1.013)
    busy=sine(450,t)*shape(t,(0,0),(.01,1),(.32,1),(.33,0),(.635,0),(.643,1),(.952,1),(.96,0))
    write("r37_busy",fs(np.tanh(busy*1.5),244,2450)+.027*noise(t,255,3716),.64,.118,ogg=False)
    # Phosphor-bronze ringer heard through the carbon microphone.
    t=time(2.338)
    wire=noise(t,324,3694)*.02
    for onset in [.062,.832]:
        for j in range(15):
            q=time(.641)
            f=962 if j%2 else 1238
            gong=ring(q,f,.142,.56)+ring(q,1.655*f,.096,.338)+ring(q,2.72*f,.053,.23)
            gong+=.54*noise(q,413,3643)*env(q,.00048,.006)
            mix(wire,gong,onset+j*.034,.61+.27*s.rng.random())
    rustle=noise(t,175,952)*shape(t,(1.17,0),(1.48,.033),(1.73,.187),(2.021,.129),(2.289,0))
    write("r37_wrongline",space(fs(np.tanh(wire+rustle),247,3598),.127,.627,True),.66,.109,ogg=False)


def camera():
    for n in range(3):
        s.restart("leaf" + str(n))
        x = np.zeros((frames(.53),2),"f")
        def mechanical(at, freq, level, release, side, high=7810):
            t = time(.182)
            b = (noise(t, 301, high)*env(t,.00023,.00332)*.67
                 +noise(t, 89, 1388)*env(t,.00047,.0131)*.73)
            for f, gain in ((1.,1.1),(1.64,.56),(3.811,.277),(8.427,.224),(13.272,.192)):
                b += ring(t,freq*f,release*(.78+.36*s.rng.random()),gain,.00019)
            mix(x,b,at,level,side)
        # The button, latch, paired cloth curtains, hammer and rebound.
        mechanical(.002,749,.282,.006,-.258)
        mechanical(.011,461,.361,.007,-.114)
        mechanical(.018,226,.911,.011,.067,9451)
        mechanical(.021,329,.69,.012,.179,7216)
        t = time(.162)
        for t0,side in [(.028,-.31),(.071,.32)]:
            mix(x,noise(t,1100,10620)*env(t,.00054,.016)*.417,t0,.919,side)
            mix(x,noise(t,189,2743)*env(t,.003,.014)*.464,t0,.9,side*.39)
        mechanical(.048,633,.322,.008,-.17)
        mechanical(.085,471,.415,.011,.18)
        mechanical(.099+n*.003,134,1.14,.022,.027,6511)
        mechanical(.108+n*.003,268,.937,.015,-.125,9267)
        mechanical(.123+n*.003,385,.317,.009,-.2)
        mechanical(.173+n*.003,279,.117,.013,-.149)
        x = space(x,.032,.481,True,color=3973)
        x = 1.31*fs(x,72,12212) + .27*fs(x,69,614)
        pressed = np.tanh(x*.429)
        write("r37_release"+str(n),pressed,.892,ogg=False)
        if n==0:
            wall=space(fs(pressed.mean(axis=1),129,3650),.34,.637,color=3192)
            write("r37_bounce",wall,.712,ogg=False)
    # Manual thumb lever. Teeth do not produce a continuous motor pitch.
    s.restart("advance-one-frame")
    x=np.zeros((frames(1.047),2),"f")
    t=time(.57)
    drag=noise(t,336,3207)*shape(t,(0,0),(.064,.042),(.17,.026),(.31,.048),(.38,.0))
    mix(x,drag,.289,.83,.273)
    for j in range(18):
        u=j/17
        at=.311+.281*(.79*u+.21*u*u)+s.rng.uniform(-.0027,.0027)
        t=time(.061)
        tap=(noise(t,1800,8685)*env(t,.0003,.0039)*.228+ring(t,624-121*u,.0064,.48))
        tap+=ring(t,1597+218*u,.0049,.128)
        mix(x,tap,at,s.rng.uniform(.277,.481),.09+.33*u)
    for at,freq,vol in [(.282,381,.51),(.606,174,.732),(.642,331,.22),(.741,411,.438),(.764,912,.237)]:
        t=time(.15)
        mix(x,ring(t,freq,.016)+.62*noise(t,191,5262)*env(t,.0004,.008),at,vol,.29)
    write("r37_wind",space(x,.053,.477,True),.688,ogg=False)
    s.restart("charging")
    t = time(2.32)
    pitch = 2084.+1684.*(1.-np.exp(-1.817*t))+4.*sine(4.61,t)
    y = (.084*tone(pitch,t)+.049*noise(t,1582,4413)+.036*tone(.419*pitch,t))
    y *= shape(t,(0,0),(.214,0),(.43,.12),(.72,.61),(1.35,.33),(2.036,.137),(2.272,0))
    write("r37_charge",y,.224,ogg=False)
    t=time(.31)
    relay=noise(t,923,7819)*env(t,.0003,.0047)*.44
    relay+=ring(t,332,.018,.873)+ring(t,878,.048,.313)+ring(t,1841,.036,.179)
    mix(relay,ring(time(.117),526,.009,.362),.019)
    write("r37_ready",relay,.79,ogg=False)
    s.restart("sulphur")
    t=time(1.237)
    flick=noise(t,850,7829)*shape(t,(0,0),(.041,.51),(.141,.163),(.174,0))
    mix(flick,noise(t,97,931)*env(t,.023,.144),.105,.477)
    for i in range(49):
        mix(flick,noise(.031,2800,11146)*env(time(.031),.00034,.003),.135+.711*(i/49)**2,.172*(1.-i/49))
    write("r37_match",space(flick,.05,.663),.732,ogg=False)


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


def pursuit():
    # The source positions are advanced in Godot. Keep these sounds mono and
    # dry so two separate channels don't fight the 3D panning.
    for i in (0,1):
        s.restart("hem"+str(i))
        t=time(.527+i*.043)
        rub=shape(t,(0.,0.),(.023,.33),(.068,.08),(.16,.88),(.238,.46),(.352,.079),(.47,0.))
        weave=tone(223.+385.*rub+31.*noise(t,0.,17.),t)
        fibres=noise(t,832,6711)*(.84+.16*weave)+.68*noise(t,226,1256)
        y=rub*fibres*(1.+.32*noise(t,9.,87.))
        y+=.68*noise(t,95,686)*env(t,.0007,.016)+ring(t,186.,.032)
        for n in range(18):
            u=time(.051)
            chip=noise(u,1838,7215)*env(u,.00014,.0019)
            mix(y,chip,.081+n*.012+s.rng.uniform(.0,.008),s.rng.uniform(.18,.65))
        write("r37_hem"+str(i),y,.79,.094)
    # Finger holes rocking loose before the blades close. Leave space for
    # the player to turn around just before the first footfall.
    s.restart("snip")
    y=silence(1.682)
    for at,k in [(.023,.68),(.197,.85),(.888,1.11)]:
        t=time(.691)
        scrape=env(t,.013,.131)*(noise(t,1370,8109)+.317*tone(1600+1149*t,t))
        scrape+=noise(t,419,4106)*env(t,.0003,.008)
        mix(y,scrape,at,k)
        for f,amp in [(887,.21),(2781,.174),(4503,.121),(5327,.078)]:
            mix(y,ring(t,f*k**.134,.097+k*.095,amp),at,k)
    u=time(.487)
    shear=noise(u,1600,5337)*env(u,.005,.06)+.28*tone(2439.+1637*u,u)*env(u,.018,.09)
    mix(y,shear[::-1],.415,.71)
    mix(y,ring(u,491,.042)+.416*ring(u,1531,.083),.897,.894)
    write("r37_snip",y,.77,.075)
    # A once-per-stride inhale that gradually acquires a pitched whistle.
    s.restart("behind")
    t=time(1.714)
    flow=shape(t,(0.,0.),(.088,.146),(.263,.734),(.316,.314),(.479,.799),(.937,.964),(1.183,.137),(1.551,.016),(1.714,0.))
    flutter=noise(t,3.6,24.)*.073
    body=noise(t,207,511)*.377+noise(t,783,1233)*.278+noise(t,1651,4892)*.236
    hiss=tone(741.+flow*139.+flutter*111.,t)
    y=(body+.058*hiss+.14*noise(t,91,222))*(flow*(1.+flutter))**2
    y+=noise(t,262,2682)*env(t,.031,.154)*.14
    write("r37_inhale",y,.767,.098)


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
    for name, fn in (("camera",camera),("cues",cues),("pursuit",pursuit),("spotting",spotting),("keypad",keypad),("speech",speech),("motion",motion)):
        if len(sys.argv)==1 or name in sys.argv:
            fn()

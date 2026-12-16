"""Original small ensemble and six seamless cues. The same four-note motif
first plays on felt piano, then as reversed resonances, then as a pulse, and
is finally resolved on a music box. All tones are synthesized from scratch.
"""
from soundlab import *
import soundlab as lab

def felt(midi,vel=1.,time_mod=1.,damped=False):
    r=lab.rng
    f=hz(midi)
    life=1.468*time_mod*(293/f)**.321*(.56 if damped else 1.)
    t=time(min(8.,4.1*life+.371))
    y=np.zeros_like(t)
    weights=[1.,.587,.176,.164,.096,.055,.031,.024,.016,.014,.008,.006]
    for k,w in enumerate(weights):
        j=k+1
        if f*j>11010:break
        tone_h=f*j*np.sqrt(1+.000088*j*j)
        decay=life/(1.+k*.254)
        e=env(t,.0069/(1.+k*.23),decay,1.29)
        p=r.uniform(0.,.086)*tau
        y+=w*(.427+.573*vel**(k*.38))*(sine(tone_h,t,p)+.471*sine(tone_h*1.00193,t,p+.46))*e
    # A small soundboard and damper noise at the very front of the note.
    q=time(.177)
    mix(y,noise(q,106,1174)*env(q,.0027,.017),.0,.147)
    mix(y,ring(q,87,.037,.31)+ring(q,266,.013,.168),.0,.487)
    return fade(y,.0036,.157)*vel

def box(midi):
    t=time(4.13)
    f=hz(midi)
    y=ring(t,f,.928,.827,.0033)+ring(t,f*1.0051,.637,.407,.0028)
    y+=ring(t,f*2.47,.219,.232)+ring(t,f*3.74,.143,.126)+ring(t,f*6.01,.084,.038)
    y+=ring(t,f*.499,.384,.095)
    mix(y,noise(time(.043),876,6291)*env(time(.043),.0007,.006),.0,.038)
    return fade(y,.0012,.089)

def pluck(midi,vel=.71,bend=.47):
    r=lab.rng
    f=hz(midi)
    t=time(4.52)
    y=np.zeros_like(t)
    s=shape(t,(.0,.0),(.3,.0),(.46,.714),(.65,1.),(1.049,.52),(1.28,.14))
    vib=.073*sine(4.838,t)*np.minimum(1.,t*2.641)
    pitch=f*2**((.154*np.exp(-t*31.)+s*bend+vib)/12)
    for i in range(1,14):
        a=(np.sin(i*1.338)**2+.488)/i**1.33
        y+=tone(pitch*i*(1.+i*i*.000086),t,r.uniform(.0,.443))*a*env(t,.0023,1.151/(1.+.17*i))
    mix(y,noise(time(.166),628,2982)*np.exp(-time(.166)*87.),.0,.077)
    return fade(y,.0007,.078)*vel

def bowed(midi,duration=9.,trem=.07,sad=False):
    r=lab.rng
    t=time(duration)
    y=np.zeros_like(t)
    vibrato=1.+.00214*sine(4.37,t)*(.27+.68*np.sin(t*np.pi/duration))+.00073*sine(.673,t)
    for i,df in enumerate([-.073,.0,.042]):
        f=hz(midi+df)
        shape1=noise(t,1.12,5.3)*.00075
        freq=f*(vibrato+shape1)
        wave=tone(freq,t,r.random()*tau)
        y+=wave*.581+tone(freq*2,t)*.203+tone(freq*3.003,t)*.165+tone(freq*4.004,t)*.083
        if sad:y+=tone(freq*6.037,t)*.059+tone(freq*7.013,t)*.023
    y+=noise(t,186,1771)*.038
    e=(.908+trem*sine(.458,t,r.random()*tau))*np.maximum(0.,np.sin(np.pi*t/duration))**1.48
    return fade(y*e,.016,.127)

def breath_flute(midi,duration):
    t=time(duration)
    f=hz(midi)
    fq=f*(1.+.0048*sine(4.571,t)+.024*np.exp(-t*14.)-.022*np.maximum(0.,t-duration+.6))
    wave=tone(fq,t)+.178*tone(fq*2.017,t)+.109*tone(fq*3.002,t)+noise(t,571,3461)*.044
    return fade(wave*env(t,.174,duration*.66),.071,.361)

def drum(midi=31):
    t=time(1.46)
    f=hz(midi)
    thud=tone(f+101*np.exp(-t*40.),t)*env(t,.0028,.176)
    thud+=noise(t,63,212)*env(t,.003,.082)*.447
    thud+=noise(t,197,1151)*env(t,.001,.026)*.28
    return np.tanh(thud*1.28)

def scratch(tone_h):
    t=time(1.398)
    x=noise(t,574,3016)*.231
    x+=tone(tone_h*(1.+.021*noise(t,6,19)),t)*.347
    x+=tone(tone_h*1.396*(1.+.018*noise(t,4,29)),t)*.126
    return x*env(t,.051,.162)

def buffer(t):
    return np.zeros((frames(t),2),'f')

def note(buf,sound,start,amplitude,loc=.0):
    mix(buf,sound,start,amplitude,loc,True)

def master(name,a,send=.27,tail=3.98,volume=.128,band=11700):
    r=lab.rng
    a=space(a,send,tail,True,True,color=4217)
    for i in range(2):
        a[:,i]=fs(a[:,i],32,band,2)
    # Tape transport and an almost inaudible hiss bed. Crossfade the filter seam.
    for i in range(2):
        t=time(len(a)/SR)
        phase=t*SR+14.23*sine(.371,t)+4.78*sine(.744,t)+1.229*sine(6.437,t)
        phase=(phase+SR*.2)%len(a)
        a[:,i]=np.interp(phase,np.arange(len(a)),a[:,i],period=len(a))
        a[:,i]+=noise(t,154,7184)*.00191
    # A tiny equal-power bridge prevents a click where the analog flutter wraps.
    m=frames(.029)
    w=np.linspace(.0,1.,m,dtype='f')[:,None]
    seam=(a[0]+a[-1])*.5
    a[:m]=a[:m]*w+seam*(1.-w)
    a[-m:]=a[-m:]*(1.-w)+seam*w
    path=OUT.parents[1]/'captures'/'masters'/(name+'.wav') if '--masters' in sys.argv else None
    return write(name,a,.823,volume,True,False,path)

def theme(good=False):
    restart('homecoming' if good else 'last_exposure')
    r=lab.rng
    beat=60./(62. if good else 53.)
    measures=16
    bar=beat*4
    a=buffer(bar*measures)
    # D minor, the four-note subject A–F–E–D, and a retake with the last note displaced.
    chords=[(38,45,53,60),(34,41,50,57),(31,38,46,53),(33,40,49,55),
            (38,45,53,60),(36,43,52,58),(34,41,50,57),(33,40,49,57),
            (29,36,45,52),(36,43,52,57),(31,38,46,53),(33,40,49,57),
            (34,41,50,57),(31,38,46,53),(33,40,49,55),(38,45,53,57)]
    melody=[
      [(0,69,1.),(1.54,65,.71),(2.53,64,.62),(3.074,62,.827)],
      [(1.16,57,.46),(2.068,60,.568),(2.783,62,.748)],
      [(0,65,.746),(1.03,64,.6),(2.149,62,.53),(3.04,58,.609)],
      [(.684,57,.77),(2.22,61,.49)],
      [(.104,69,.867),(1.072,72,.682),(1.633,69,.601),(2.643,65,.743),(3.51,64,.507)],
      [(.044,67,.744),(2.05,64,.628),(2.933,60,.46)],
      [(.58,62,.814),(1.066,65,.566),(2.64,69,.668),(3.357,70,.408)],
      [(.166,69,.717),(1.775,64,.483),(2.436,61,.733)],
      [(.0,72,.917),(1.439,69,.697),(2.123,67,.586),(3.042,65,.523)],
      [(.57,64,.71),(2.584,60,.414)],
      [(.176,62,.65),(1.438,58,.614),(2.311,57,.541),(3.36,55,.71)],
      [(.006,57,.636),(.754,61,.494),(2.08,64,.67)],
      [(.15,69,.842),(1.564,65,.679),(2.464,64,.577),(3.071,62,.627)],
      [(.326,58,.65),(1.766,62,.571),(2.726,65,.59)],
      [(.0,64,.739),(1.153,61,.673),(2.54,57,.373)],
      [(.154,62 if good else 61,.813)]]
    for i,ch in enumerate(chords):
        root,second,third,top=ch
        b=i*bar
        note(a,felt(root,.698,1.48),b-.02,.358,-.114)
        if i!=15 or good:
            note(a,felt(second,.544,.97),b+.563*beat,.177,-.372)
            note(a,felt(third,.483,.86),b+1.08*beat,.173,.312)
        if i%2==0 or good:
            note(a,bowed(third,bar*1.354),b-.6,.078,.446)
            note(a,bowed(second,bar*1.373),b-.42,.086,-.492)
        if i%2==1 and not good:
            note(a,bowed(33.14,bar*1.536,.19,True),b-.941,.096,.084)
            note(a,bowed(50.147 if i not in [7,15] else 51.096,bar*1.241,.21,True),b-.514,.051,-.547)
        if i not in (3,15):
            note(a,pluck(top,.526,.267),b+2.27*beat,.298,-.291)
        if i in (2,6,10,12):
            note(a,breath_flute(top+12,beat*2.39),b+.464*beat,.166,.286)
        for j,(offset,m,v) in enumerate(melody[i]):
            at=b+offset*beat+r.normal(0.,.014)
            if not good and i in (6,10,14) and j==2:m-=1
            note(a,felt(m,v,1.013),at,.428,.177+.137*np.sin(i))
            if good or (i+j)%3==0:
                note(a,box(m+12),at+.016,.125*v if good else .076*v,.442)
            if i%4==0 and j==0:
                note(a,pluck(m-12,.613,.426),at+.052,.272,-.611)
            if j==0 and i not in [0,1,3,4,8] and not good:
                back=fade(box(m+12)[::-1],.266,.063)
                note(a,back,at-len(back)/SR,.063,-.668)
        if i%4==3 and not good:
            note(a,fade(felt(74,.6)[::-1],.8,.022),b+bar-4.55,.189,-.485)
        if good and i in (7,8,11,14):
            note(a,bowed(69 if i!=11 else 64,bar*1.15),b-.65,.084,.13)
    master('homecoming' if good else 'theme',a,.321 if good else .391,4.26 if good else 5.10,.111,11700)

def bed():
    restart('afterimage')
    r=lab.rng
    a=buffer(96.)
    for i in range(12):
        b=8.*i
        for j,m in enumerate(([26,33,45.14,50.38],[25.87,32.8,45.016,48.04],[26,34,50.1,53],[29,33,49.79,50.081])[i%4]):
            note(a,bowed(m,r.uniform(13.,19.),.194,True),b-r.uniform(4,7),[.239,.16,.075,.039][j],[-.074,.044,-.61,.523][j])
        if i in [0,3,6,8,11]:
            note(a,scratch(235.+i*4.),b+3.992,.041,.519)
        if i in [2,7,10]:
            note(a,breath_flute(61.14,6.399),b+.51,.104,-.654)
        if i in [1,4,6,9]:
            for j,m in enumerate([69,65,64,61]):
                q=box(m)
                note(a,q[::-1],b+j*1.174,.067,-.52+j*.23)
                note(a,felt(m-24,.44,.81),b+4.086+j*1.174,.168,.574)
        if i%2==0:
            q=noise(time(11.13),48,318)*np.sin(time(11.13)*np.pi/11.13)**2
            note(a,q,b-1.563,.064,r.uniform(-.8,.8))
            note(a,pluck(38,.743,-.86),b+2.601,.198,-.336)
        if i in (0,5,9):
            note(a,fade(felt(72,.541)[::-1],.136,.075),b+3.,.13,.6)
    master('afterimage',a,.47,6.422,.124,7328)

def chase():
    restart('the empty chair')
    r=lab.rng
    beat=60./126.
    bar=beat*4
    a=buffer(24*bar)
    for i in range(24):
        at=i*bar
        m=[26,26,27,25,26,34,33,25][i%8]
        note(a,bowed(m+12,bar*2.234,.327,True),at-.735,.23,-.3)
        note(a,bowed(m+12.307,bar*1.86,.2,True),at-.521,.255,.38)
        note(a,drum(m+3),at,.852)
        note(a,drum(m+8),at+beat*.715,.399)
        note(a,drum(m+3),at+beat*2.01,.722)
        if i%4==3:
            for j in range(4):
                note(a,drum(m+j*3),at+beat*(3.+j*.25),.29+j*.056,.226)
        for j in range(8):
            h=hz(m+19+[0,12,0,7,1,0,6,0][j])
            ts=time(.42)
            key=tone(h*(1.+.049*np.exp(-ts*38.)),ts)+.292*tone(h*1.011,ts)
            key=fs(np.tanh(key*2.93),71,3172)*env(ts,.004,.071)
            note(a,key,at+.5*j*beat,[.173,.043,.062,.074,.152,.058,.117,.064][j],-.24+.48*(j%2))
            if (j+i)%3==0:
                note(a,scratch(h*3.182),at+.5*j*beat,.207,(-1)**j*.617)
        if i%4==0:
            for j in (0,1):
                q=time(bar*2.)
                slide=tone((hz(m+34+j)*(.68+.59*q/(bar*2.)))*(1.+.024*sine(6.78,q)),q)
                note(a,slide*np.sin(q*np.pi/(bar*2.))**2,at,.115,(-1)**j*.536)
        if i%8>=4:
            lead=[69,65,64,61][i%4]
            note(a,pluck(lead-12,.862,-1.12),at+.12,.327,-.473)
            note(a,box(lead+12),at+.16,.117,.592)
    master('chase',a,.271,2.447,.139,9497)

def overtime():
    """Five beats to the bar, grouped as three steps and a shutter return."""
    restart('overtime')
    r=lab.rng
    beat=60./105.
    bar=beat*5
    a=buffer(28*bar)
    bass=(26,26,25,29,26,22,25,24)
    theme=(69,65,64,61,62,69,71,73)
    t=time(1.214)
    open_click=noise(t,1390,6543)*env(t,.0005,.019)
    shut_click=ring(t,617,.025,.316)+ring(t,1124,.013,.143)+noise(t,237,2216)*env(t,.0012,.041)*.45
    for i in range(28):
        b=i*bar
        base=bass[i%8]
        top=theme[i%8]
        note(a,bowed(base,bar*1.89,.14,True),b-.532,.257,-.08)
        note(a,bowed(base+19.08,bar*2.13,.16),b-1.063,.084,.32)
        note(a,drum(base+2),b,.495)
        note(a,drum(base+5),b+3*beat,.282)
        note(a,pluck(top-24,.714,-.16),b+.16,.391,-.41)
        if i>3 and i%7!=6:
            note(a,felt(top-12,.496,.81,True),b+beat*2.,.482,.45)
            note(a,felt(top-19,.387,.65,True),b+beat*4.,.309,-.38)
        for j in range(5):
            start=b+(j+r.normal(0,.009))*beat
            note(a,shut_click if j in [0,3] else open_click,start,.103 if j==0 else .064,(-1)**j*.54)
            if i%7 in [3,4,5,6]:
                note(a,open_click,start+beat*.507,.039,r.uniform(-.77,.77))
            if j in (0,1,3):
                freq=hz(base+12+(0 if j==0 else 7.079))
                osc=tone(freq+8*np.exp(-t*28.),t)*env(t,.006,.137)
                note(a,np.tanh(osc*2.357),start,.13,.07)
        if i%4==2:
            for j,m in enumerate([69,65,64,61]):
                note(a,box(m),b+beat*(j*1.49),.088,.47-j*.26)
        if i%7 in (1,4):
            x=fade(felt(top,.615,.73)[::-1],.573,.068)
            note(a,x,b+bar-len(x)/SR,.224,.43 if i%2 else -.521)
            note(a,scratch(hz(top)*.58),b-1.7,.057,.493 if i%2 else -.43)
        if i%7==5:
            note(a,breath_flute(top-12.11,bar*1.65),b+.086,.141,-.561)
    master('overtime',a,.365,3.427,.128,9301)

def callback():
    """3/4. A telephone interval finds the piano in the second half."""
    restart('the last coin')
    r=lab.rng
    beat=60./71.
    bar=beat*3
    a=buffer(bar*32)
    chords=[(38,45,53,60),(36,43,52,58),(34,41,50,57),(33,40,49,55),
            (31,38,46,53),(36,43,52,57),(29,36,45,52),(33,40,49,55),
            (38,45,53,57),(33,40,52,60),(34,41,50,53),(29,36,45,52),
            (31,38,46,53),(33,40,49,57),(38,45,52,57),(38,45,53,57)]
    melody=[[(0,69),(1.48,65),(2.11,64)],[(.17,62)],[(.15,65),(1.018,69),(2.14,72)],[(.0,73)],
            [(.0,74),(2.01,70)],[(.12,69),(1.07,67),(2.43,64)],[(.03,65)],[(1.51,64),(2.64,61)],
            [(0,62),(1.553,65),(2.531,69)],[(0,72),(2.337,76)],[(.0,77),(1.58,74)],[(.041,72),(2.32,69)],
            [(.013,70),(1.046,69),(1.556,67)],[(.038,64),(1.91,61)],[(0,62),(1.875,69)],[(.18,65),(2.334,64)]]
    for i in range(32):
        ch=chords[i%16]
        j=i%16
        b=i*bar
        note(a,bowed(ch[0],bar*2.23,.116),b-1.414,.126 if i<16 else .191,-.27)
        note(a,bowed(ch[2]+.039,bar*2.58,.213),b-1.819,.069,.42)
        note(a,felt(ch[0],.512,1.39),b,.562,-.298)
        for k in [1,2,3]:
            if i<8 and k==2:continue
            note(a,pluck(ch[k],.641,.13),b+beat*(.626*k+.142)+r.normal(0,.026),.327/k**.31,.36)
            if i>=16:
                note(a,felt(ch[k],.43,1.16),b+beat*(.549*k+.227),.291,-.41)
        for k,(t,m) in enumerate(melody[j]):
            when=b+(t+r.normal(0,.01))*beat
            if j%4==0 and k==0:
                rev=fade(felt(m,.47)[::-1],.56,.032)
                note(a,rev,when-len(rev)/SR,.092,-.47)
            if i<8:
                note(a,box(m+12),when,.138/(k*.32+1.),.486)
            else:
                note(a,felt(m,.739 if k==0 else .56),when,.684,-.117)
                note(a,box(m+12),when+.079,.046 if i<24 else .092,.537)
            if i>=16 and k==0 and j not in (7,15):
                note(a,breath_flute(m-12,bar*1.12),when+.117,.124,-.5)
        if i%8==1:
            q=time(bar*1.191)
            wav=(sine(440,q)+sine(463.18,q))*.493*env(q,.072,.815)
            note(a,wav,b+.18,.032,.317)
    master('callback',a,.387,4.021,.121,9128)
    if '--masters' in sys.argv:return
    # The unconnected line can also be checked in the opening scene.
    q=time(2.429)
    tone0=.338*(sine(450.,q)+.187*sine(900.,q))
    tone0*=.5+.5*np.tanh(40.*sine(1.124,q))
    tone0+=.022*noise(q,99,3391)
    write('disconnected',fade(tone0,.029,.103),vol=.693,rms=.133,ogg=True)

if __name__=='__main__':
    requested=[x for x in sys.argv[1:] if x!='--masters']
    for task in ('theme','bed','chase','homecoming','overtime','callback'):
        if requested and task not in requested:continue
        if task=='theme':theme()
        elif task=='homecoming':theme(True)
        elif task=='bed':bed()
        elif task=='overtime':overtime()
        elif task=='callback':callback()
        else:chase()

from soundlab import *
import soundlab as lab

def click(timbre=1.,heavy=.63,material='metal',length=.29):
    t=time(length)
    f=timbre
    metal=material=='metal'
    springs=noise(t,251,10500)*env(t,.00028,.0068)*.274
    snap=noise(t,1370,8400)*env(t,.00013,.0021)*.368
    body=ring(t,169*f,.029,.28)+ring(t,387*f,.018,.29)+ring(t,1673*f,.011,.176)
    if metal:
        body+=ring(t,2704*f,.031,.044)+ring(t,1574*f,.061,.059)+ring(t,884*f,.019,.091)
    else:
        body+=ring(t,123*f,.052,.131)+ring(t,605*f,.014,.147)
    return fade((springs+snap)*(1.-.37*heavy)+body*(.41+heavy),.00008,.016)

def heel(wood=False,drag=1.,rng1=None):
    rng1=rng1 or lab.rng
    t=time(.58)
    s=rng1.uniform(.82,1.14)
    bottom=tone(71*s+95*np.exp(-t*116),t)*env(t,.003,.048)
    body=ring(t,156*s,.049,.46)+ring(t,272*s,.036,.15)
    sole=noise(t,224,2108)*env(t,.0008,.012)*.36
    if wood:
        body+=ring(t,109*s,.101,.42)+ring(t,453*s,.063,.21)+ring(t,786*s,.042,.109)
    else:
        body+=ring(t,509*s,.027,.281)+ring(t,1258*s,.014,.105)
    grit=noise(t,560,6221)*env(t,.008,.036)
    tail=noise(t,222,1252)*env(t,.011,.056)
    shoe=(bottom+body)*.61+sole
    mix(shoe,tail,rng1.uniform(.027,.058),.27*drag)
    mix(shoe,grit,rng1.uniform(.071,.103),.131*drag)
    mix(shoe,click(.512*s,.278,'wood'),rng1.uniform(.062,.102),.168)
    return space(fs(shoe,46,7350),.17,.416,color=4075)

def foley():
    restart('foley')
    r=lab.rng
    for i in range(5):
        write('tile'+str(i),heel(False,r.uniform(.577,1.21)))
        write('wood'+str(i),heel(True,r.uniform(.74,1.36)))
    for i in range(3):
        t=time(1.04)
        body=noise(t,64,141)*env(t,.008,.101)+sine(58,t)*env(t,.023,.15)+.37*noise(t,216,543)*env(t,.006,.051)
        mix(body,heel(True),.033,.79)
        mix(body,noise(t,822,4382)*env(t,.047,.096),.105,.23)
        tail=space(body,.68,.92)
        write('drag'+str(i),np.tanh(tail))
    t=time(1.359)
    a=noise(t,880,6040)*env(t,.002,.038)*.124
    for at,tm,g in [(0,.66,1.2),(.018,1.19,.47),(.069,1.36,.89),(.112,.896,1.17),(.139,.59,.49),(.188,1.39,.263)]:
        mix(a,click(tm,1.),at,g)
    mix(a,ring(t,112,.12,.306)+ring(t,197,.17,.293),.017)
    film=tone(668+560*np.sin(t*10.),t)*.038+noise(t,436,4351)*.058
    film*=shape(t,(0,0),(.03,1),(.28,.724),(.32,0))
    for i in range(13):
        mix(film,click(1.9+i*.003,.0),i*.023,.134)
    mix(a,film,.305)
    mix(a,click(.77,.77),.619,.49)
    mix(a,click(1.66,.537),.651,.332)
    write('shutter',space(np.tanh(a*1.42),.222,.697))
    t=time(2.12)
    rise=tone(333.+2286.*(1.-np.exp(-t*2.03)),t)*.289
    a=rise*env(t,.112,.604)+noise(t,1371,6840)*env(t,.104,.338)*.202
    write('charge',a,.49)
    t=time(.5)
    for name,seq in {
      'button':[(.0,1.362,.4),(.029,.87,.65)],
      'focus':[(.0,2.487,.22),(.027,2.08,.22)],
      'tick':[(.0,.993,.58),(.048,1.122,.31)],
      'tock':[(.0,.705,.68),(.027,1.271,.376)],
      'lever':[(.0,.669,.71),(.038,.841,.382),(.086,1.327,.621)],
      'lockstep':[(.0,1.442,.62),(.039,1.278,.495),(.069,.803,.226)],
      'ui':[(0,2.262,.19)],
      'select':[(0,1.423,.36),(.046,1.82,.22)],
      'release':[(.0,.497,.862),(.084,.802,.61),(.107,1.265,.382),(.198,.993,.469)],
      'tape_on':[(0,.897,.874),(.073,.636,.713),(.089,1.782,.419),(.213,.733,.618)],
      'torch':[(.0,.661,.63),(.03,1.432,.533),(.126,1.074,.348)],
      'pickup':[(.0,.665,.799),(.047,.883,.487),(.15,1.364,.366),(.159,1.811,.301)],
      'hangup':[(.0,.437,.56),(.051,.693,.692),(.116,.872,.42)],
    }.items():
        a=silence(.539)
        for at,tm,g in seq:
            mix(a,click(tm,.65),at,g)
        if name=='focus':
            mix(a,ring(t,1188,.089,.221)+ring(t,1782,.039,.101))
        if name=='select':
            mix(a,ring(t,740,.067,.161))
        write(name,space(a,.09,.334))
    for i in range(3):
        t=time(.82)
        fib=noise(t,750,10662)+.74*noise(t,460,2110)
        sounds=shape(t,(0,.0),(.031,.41),(.062,.25),(.111,.852),(.187,.17),(.253,.297),(.311,.0))
        paper=fib*sounds*(.18+.82*np.abs(noise(t,35,83)))*.105
        creases=silence(.82)
        for j in range(21):
            mix(creases,click(r.uniform(.746,2.321),.124,'wood'),r.uniform(.012,.236),r.uniform(.018,.068))
        write('paper'+str(i),fs(space(paper+creases,.217,.528),286,7817))
    t=time(.962)
    cloth=noise(t,247,2346)*env(t,.027,.139)+noise(t,562,5110)*.369*env(t,.014,.104)
    mix(cloth,click(1.32,.6),.151,.528)
    write('raise',space(cloth,.15,.638))
    write('lower',space(cloth[::-1][frames(.487):],.131,.45))
    # Two real bells, governed by a single uneven armature.
    t=time(.48)
    def bellstrike(f):
        return sum(ring(t,f*ratio,decay,amp) for ratio,decay,amp in [(1,.133,.573),(1.011,.096,.322),(1.917,.067,.36),(2.91,.114,.207),(4.052,.081,.124),(5.615,.072,.072)])
    a=silence(2.11)
    for i in range(19):
        at=i*.0557+r.uniform(-.002,.002)
        mix(a,bellstrike(815 if i%2==0 else 913),at,r.uniform(.49,.766))
        mix(a,click(1.145,.163),at,.33)
    write('ring',space(fs(a,196,6397),.246,1.36))
    t=time(2.178)
    brass=ring(t,972,.52,.323)+ring(t,963,.417,.233)+ring(t,1966,.327,.171)+ring(t,3635,.14,.126)
    mix(brass,click(1.75,.327),0,.466)
    write('bell',space(brass,.216,1.14))
    t=time(1.737)
    a=ring(t,131,.063,.991)+ring(t,197,.084,.762)+noise(t,90,1270)*env(t,.003,.042)*.441
    mix(a,click(.446,.802,'wood'),.014,.574)
    mix(a,click(.758,.989,'wood'),.137,.442)
    write('knock',space(a,.53,1.327))
    t=time(2.445)
    q=tone(123.+17.*sine(2.21,t)+8.*noise(t,1,9),t)
    gong=fs(np.tanh(q*5.),132,1750)+noise(t,182,1421)*.57
    gong*=shape(t,(0,0),(.141,.6),(.381,.877),(.651,.331),(.812,.078),(.918,0))
    for i in range(5):
        mix(gong,click(.571,.63,'wood'),r.uniform(.0,.7),r.uniform(.5,1.))
    mix(gong,ring(t,74,.216),.726,.913)
    write('creak',space(gong,.46,1.466))
    t=time(2.391)
    a=noise(t,115,892)*.427+noise(t,741,3711)*.226
    a*=env(t,.191,.313)*(1.152+.152*sine(14.23,t))
    for i in range(16):
        mix(a,click(r.uniform(1.069,1.723)),.084+i*.046,.321)
    mix(a,click(.674,.41,'wood'),.961,.774)
    write('curtain',space(a,.41,.919))
    t=time(2.288)
    a=ring(t,61,.549,.532)+noise(t,41,146)*env(t,.029,.66)*.319
    mix(a,click(.381,1.),.04,1.53)
    mix(a,click(.67,1.),.091,1.066)
    mix(a,ring(t,206,.213,.353),.101)
    for i in range(12):
        mix(a,click(.67+i*.078),.284+i*.058,.426)
    write('unlock',space(a,.383,1.56))
    t=time(1.386)
    a=ring(t,151,.087)+ring(t,82,.226)+noise(t,50,496)*env(t,.002,.094)*.792
    mix(a,click(.586,1.),.092,1.)
    write('slam',space(np.tanh(a*1.315),.41,1.186))
    t=time(1.893)
    water=water_drops(t,131)
    mix(water,noise(t,338,2178)*env(t,.015,.173),.092,.25)
    write('dip',space(water,.272,.89))
    write('lift',space(water_drops(t,71),.291,.862))
    t=time(4.334)
    a=noise(t,142,2295)*.018
    a+=water_drops(t,156)*.203
    mix(a,water_drops(t,111),1.36,.175)
    mix(a,water_drops(t,99),2.74,.178)
    write('liquid',loop_fade(a,.334),rms=.119,cut=False)
    t=time(2.283)
    a=silence(2.283)
    mix(a,chime_note(82),.0,.51)
    mix(a,chime_note(85),.142,.32)
    write('found',space(a,.417,2.1))
    t=time(2.316)
    a=ring(t,356,.342)+ring(t,344,.357)+noise(t,105,352)*env(t,.01,.084)
    write('wrong',space(a,.356,1.857))
    t=time(1.84)
    a=noise(t,281,6167)*.325+noise(t,131,1647)*.276
    a*=env(t,.007,.209)*(.614+.386*np.sign(sine(17.96,t)))
    mix(a,click(.733,.556),.0,.647)
    write('static_burst',space(a,.198,.783))
    t=time(1.065)
    a=silence(1.065)
    for at,f,w in [(.012,62.,.99),(.193,72.,.634)]:
        pulse=tone(f+28*np.exp(-t*48),t)*env(t,.008,.054)
        pulse+=noise(t,57,163)*env(t,.012,.067)*.151
        mix(a,pulse,at,w)
    write('pulse',fs(a,39,664))
    for i in range(3):
        t=time(1.853)
        breath=noise(t,216,956)+.56*noise(t,1166,2524)+.31*noise(t,2691,6225)
        breath*=shape(t,(0,0),(.192,.325),(.344,.571),(.536,.282),(.649,.016),(.728,.011),(.961,.764),(1.161,.283),(1.498,0))
        write('breath'+str(i),space(breath,.228,1.21))
    t=time(.23)
    b=ring(t,628,.07,.52)+ring(t,1256,.044,.238)
    mix(b,click(1.12,.45),.0,.49)
    write('timer',b)
    t=time(4.662)
    a=ring(t,426,.733,.41)+ring(t,424,.55,.37)+ring(t,1214,.645,.166)+ring(t,939,.872,.311)+ring(t,1762,.299,.128)
    mix(a,click(.661,.596),.017,.31)
    write('clockbell',space(a,.751,3.214,stereo=True))

def water_drops(t,amount):
    r=lab.rng
    a=np.zeros_like(t)
    q=time(.123)
    for i in range(amount):
        f=r.uniform(261,2479)
        at=r.exponential(.25)
        bubble=tone(f*(1.+q*r.uniform(9,21)),q)*env(q,.0013,r.uniform(.004,.019))
        mix(a,bubble,at,r.uniform(.055,.43)*np.exp(-at*.74))
    return a

def chime_note(m):
    t=time(3.45)
    f=hz(m)
    return ring(t,f,.403)+ring(t,f*2.716,.242,.39)+ring(t,f*.501,.296,.11)+ring(t,f*4.131,.082,.134)

def omens():
    restart('omens')
    r=lab.rng
    for i in range(3):
        t=time(4.723)
        a=noise(t,46,206)*.099
        for j in range(4):
            f=[143.,176.,215.,359.][j]*[.97,.674,1.38][i]
            warble=f*shape(t,(0,.627),(.217,1.25),(.362,1.051),(.869,.751),(1.527,.554),(2.223,.348))
            src=tone(warble*(1.+.059*sine(4.099+j,t)+.015*noise(t,3,65)),t,r.random()*tau)
            throat=fs(np.tanh(src*3.946),199,2374)
            a+=throat*(1.-j*.122)*(.207+.12*sine(5.+i,t))
        a+=noise(t,292,2577)*.112
        a*=env(t,.106,.586)
        mix(a,noise(t,64,264)*env(t,.117,.364),.0,.365)
        write('moan'+str(i),space(a,.81,3.474))
    t=time(2.906)
    a=noise(t,76,438)*env(t,.012,.274)
    for k in [1.,1.034,1.5,1.869,2.44,3.131]:
        a+=tone((72+282*np.exp(-t*3.1))*k,t)*env(t,.014,.386)*.324
    a+=noise(t,488,7412)*env(t,.003,.141)*.149
    write('scare',space(np.tanh(a),.437,2.63,stereo=True),rms=.139)
    t=time(3.216)
    collapse=tone(59+334*np.exp(-t*14.4),t)*env(t,.006,.347)
    collapse+=noise(t,72,351)*env(t,.005,.247)*.647
    mix(collapse,noise(t,1627,8242)*env(t,.008,.076),.002,.441)
    mix(collapse,ring(t,904,1.147,.127),.037)
    write('blackout',space(collapse,.516,2.87,stereo=True))
    t=time(2.864)
    a=noise(t,245,1297)*env(t,.134,.398)+noise(t,53,284)*env(t,.041,.681)
    a*=.112
    for i in [61,62,54,74,73]:
        a+=ring(t,hz(i),.376,.169)
    mix(a,ring(t,51,.773,.234),.037)
    write('burn',space(a,.53,2.347,stereo=True))
    t=time(3.933)
    a=silence(3.933)
    for i in range(87):
        f=r.uniform(634,3706)
        at=r.exponential(.56)
        mix(a,ring(time(1.214),f,r.uniform(.02,.29),r.uniform(.074,.236)),at)
    a+=noise(t,412,4966)*env(t,.004,.26)*.175
    a+=noise(t,65,338)*env(t,.008,.453)*.324
    write('glass',space(a,.417,3.106,stereo=True))
    t=time(7.387)
    a=noise(t,31,116)*shape(t,(0,0),(.176,.35),(.254,.61),(.479,.13),(.71,.49),(1.28,.38),(1.826,.224),(2.378,.314),(4.548,.115),(7.386,0))
    a+=noise(t,78,306)*env(t,.027,.75)*.271
    a+=noise(t,226,3217)*env(t,.009,.23)*.179
    a+=tone(38+73*np.exp(-t*5.7),t)*env(t,.154,.386)*.795
    write('thunder',space(np.tanh(a),.437,3.83,stereo=True),rms=.127)

def rooms():
    restart('rooms')
    r=lab.rng
    t=time(24.927)
    rain=np.zeros((len(t),2),'f')
    distant=noise(t,125,713)
    for ch in range(2):
        drops=noise(t,3353,9521)*.041+noise(t,687,4617)*.076+distant*.048+noise(t,69,254)*.043
        drops*=.887+.169*sine(.115,t,ch*.41)+.039*sine(.727,t,ch*.23)
        for i in range(3163):
            at=r.random()*24.87
            q=time(.051)
            f=r.uniform(618,8476)
            tap=tone(f*(1.+q*11.3),q)*env(q,.0006,r.uniform(.0021,.0097))
            mix(drops,tap,at,r.uniform(.025,.334))
        rain[:,ch]=drops
    write('rain',loop_fade(rain,.927),rms=.113,cut=False)
    t=time(16.476)
    a=.31*noise(t,29,123)+.147*noise(t,125,378)+.041*noise(t,459,1854)
    a+=sine(49.92,t)*.119+sine(100.13,t)*.073+sine(150.16,t)*.048
    a*=.94+.09*sine(1.722,t)
    a+=sine(62.73,t)*.048
    mix(a,water_drops(t,7),6.19,.24)
    write('room',loop_fade(a,.476),rms=.13,cut=False)
    t=time(9.83)
    a=noise(t,347,4827)*.097+noise(t,159,1788)*.134+noise(t,0,286)*.027
    a*=1.+.163*np.sign(sine(38.,t))+.294*sine(5.44,t)*env(t,1.27,3.19)
    a+=sine(49.93,t)*.023+sine(913.56,t)*.006
    write('tv_noise',loop_fade(a,.83),rms=.11,cut=False)
    t=time(17.314)
    a=noise(t,167,911)*.139+noise(t,69,146)*.051+.217*sine(50.04,t)
    a+=.125*sine(100.17,t)*(.625+.37*sine(1.38,t))+.031*sine(608.9,t)
    for at in [.1,2.58,3.69,8.137,12.38]:
        mix(a,water_drops(time(1.7),11),at,.471)
    write('vent',loop_fade(space(a,.157,1.27),1.314),rms=.102,cut=False)
    t=time(18.874)
    a=noise(t,62,166)*.153+noise(t,162,327)*.071+noise(t,414,3650)*.038
    a+=.164*tone(172+.577*sine(.21,t),t)*(.86+.14*sine(5.33,t))
    a+=.059*sine(351.612,t)+.053*sine(397.37,t)
    write('motor',loop_fade(a,.874),rms=.103,cut=False)
    t=time(21.587)
    a=noise(t,386,3162)*.067+noise(t,43,267)*.217
    a+=tone(81.71+2.01*sine(.165,t),t)*.159
    a*=.67+.194*sine(.172,t)+.159*sine(.072,t)
    for j in range(14):
        mix(a,heel(True),r.uniform(1,20),r.uniform(.021,.196))
    write('tunnel',loop_fade(space(a,.617,3.123,True),1.587),rms=.129,cut=False)

if __name__=='__main__':
    for part in (foley,omens,rooms):
        if len(sys.argv)==1 or part.__name__ in sys.argv[1:]:part()

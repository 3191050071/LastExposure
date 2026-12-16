"""Original music and Foley for Chapter Two. All material is synthesized locally."""
import soundlab as s
from soundlab import (np, time, normal, shape, sine, tone, write, echo, fs, env,
                      frames, mix, space, noise, ring, pan, fade, hz, SR)


def blank(duration):
    return np.zeros((frames(duration), 2), "f")


def strike(x, start, note, level, decay, side, inharmonicity=.00039):
    t = time(decay * 6)
    freq = hz(note)
    a = t * 0.
    for n in (1, 2, 3, 4, 5, 7, 13):
        f = freq*n*(1+inharmonicity*n*n)
        b = tone(f*(1+.005*np.exp(-t*12.3)), t)
        b += .53*tone(f*1.0033, t, .037)
        a += b*env(t, .002, decay/n**.64)/(n**1.034)
    a += .16*noise(t, 720, 7210)*env(t, .0004, .009)
    mix(x, a, start, level, side)


def retouch():
    # Chair dragging, cloth over the lens. Silence before the paper separates.
    s.restart("mask")
    x=blank(5.57)
    t=time(1.16)
    slam = ring(t, 101, .132) + .77*ring(t, 51, .208) + .35*ring(t, 263, .172)
    slam += noise(t, 94, 1630)*env(t,.0016,.074)
    mix(x,slam,.013,.56)
    growl = tone(86 + 37*sine(1.01,t)+14*sine(31.2,t),t)
    rub = growl*.27 + noise(t,207,872)*.21 + noise(t,1276,4198)*.043
    mix(x,rub*shape(t,(0,0),(.14,1),(.49,.28),(.79,0)),.013,.8,.23)
    for k in range(11):
        mix(x, noise(t,371,6620)*env(t,.001,.027), .141+k*.014, .119, -.926+k*.137)
    t=time(3.36)
    a = tone(53. + 19*t + 1.8*sine(6.8,t),t)
    a += .39*tone(55. + 33*t + 2.*sine(7.1,t),t)
    mix(x,a*shape(t,(0,0),(.88,.16),(2.71,.196),(2.864,0)),.503,.68)
    for k in range(3):
        strike(x,.76+1.021*k,79.-k*.126,.177,.472,(-1)**k*.67)
    t=time(1.378)
    tear = .017*noise(t, 127, 10052)
    for n in range(117):
        band = noise(.051,98,7200) * env(time(.051),.00028,.0058)
        mix(tear,band,.052+1.19*(n/117)**1.7,s.rng.uniform(.113,.473))
    mix(x,tear*shape(t,(0,0),(.127,1),(.483,.16),(.769,.68),(1.133,.02),(1.34,0)),3.112,.73,-.66)
    mix(x,fs(tear,200,1271),3.31,.346,.61)
    t=time(.88)
    # A rapid descending, inharmonic scrape and a bass pulse below the click.
    v = shape(t,(0.,1630),(.093,422),(.176,262),(.3,127),(.651,62))
    screech=0
    for mul, gain in [(1.,1),(.49,.5),(2.09,.37),(3.08,.17),(5.31,.09)]:
        screech += tone(mul*(v+63.*sine(11.36,t)),t)*gain
    a=(.188*screech + .22*noise(t,160,4833))*env(t,.015,.146)
    a+=tone(64+97*np.exp(-t*14.),t)*env(t,.002,.21)*.79
    mix(x,a,3.877,.84)
    mix(x,slam,4.296,.47)
    x=space(x,.25,.749)
    write("r37_crease",fs(x,39,10776),.773,.107,ogg=True)


def clockwork():
    # A wind-up music box. The fifth note jams when the lights go out.
    s.restart("waltz")
    x=blank(16.)
    notes=[(1,64),(2,68),(2,73),(1,76),(2,75),(1,73),(1,68),(1,71),(1,64),
           (2,66),(1,68),(2,69),(3,68),(1,61),(1,64),(1,68),(2,73),(1,76),(1,75),(3,71)]
    p=0.
    for i,(dur,note) in enumerate(notes):
        strike(x,p+.05,note+12,.25, .57,.34*sine(.254,i),.0011)
        if i%3==0:
            strike(x,p+.053,45+((i//3)%3)*3,.138,.87,-.25,.00014)
        p+=.398*dur+.028*s.rng.random()
    write("r37_musicbox",space(x,.35,1.771),.734,.094,ogg=True)
    y=blank(3.19)
    for i,note in enumerate([76,80,85,88,84.45]):
        strike(y,[.045,.404,1.117,1.864,2.332][i],note,.371,.51,.11*(i-2),.0011)
    t=time(3.19)
    y*=shape(t,(0.,1.),(2.494,1.),(2.669,0.))[:,None]
    write("r37_break",space(y,.161,.62),.74,.094,ogg=True)


def ward():
    s.restart("hospital")
    duration=24.
    x=blank(duration)
    t=time(duration)
    for side in [0,1]:
        a = noise(t,87,433) + .14*noise(t,424,1517) + .052*noise(t,5230,7011)
        x[:,side]=a*.047*(.71+.13*sine(.125,t)+.13*sine(.25,t,.41))
        x[:,side]+=.061*sine(100.,t,.186*side)+.011*sine(300.,t,.246*side)
        x[:,side]+=.017*sine(50.+side*.125,t,.271*side)
        x[:,side]+=.034*sine(159.5-side*.25,t)*(.6+.3*sine(.25,t))
    for i in range(24):
        u=time(.267)
        tick = ring(u,217.+16*(i%2),.036,.237,.00017)
        tick += .15*noise(u,568,2364)*env(u,.00021,.016)
        mix(x,tick,i+.13,.44,(.561 if i%2==0 else -.451))
    for i in [3.1,3.96,4.79,14.6,15.8,16.93,21.32]:
        u=time(2.61)
        tide = tone(772.+14*sine(3.1,u),u)*env(u,.001,.036)
        tide+=.11*noise(u,292,1465)*env(u,.003,.77)
        mix(x,tide,i,.21,.71*sine(.138,i))
    x=space(x,.33,1.379,wrap=True)
    write("r37_clinic",x,.661,.109,ogg=True,cut=False)


if __name__=="__main__":
    retouch()
    clockwork()
    ward()

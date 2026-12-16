"""Build original tileable PBR materials from analytic patterns and periodic value noise.
No external images are read. Blue channel of the normal map is reconstructed in Godot.
Run from the project root with python tools/materials.py.
"""
from pathlib import Path
import sys
sys.path.insert(0, str(Path(__file__).parent / "packages"))
import numpy as np
from scipy import ndimage as nd
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1] / 'art' / 'surfaces'
ROOT.mkdir(exist_ok=True,parents=True)
R = np.random.default_rng(840917)

def grid(n):
    global N,Y,X
    N=n
    Y,X=np.mgrid[:n,:n].astype('f')/n

def noise(x,y=0):
    y=y or x
    return nd.map_coordinates(R.standard_normal((y,x),dtype='f'),[Y*y,X*x], order=1 if x>300 else 3,mode='grid-wrap')

def fb(k=4, layers=7, power=.58,sy=1.):
    return sum(noise(k*2**i,max(1,int(k*sy*2**i)))*(power**i) for i in range(layers))

def grit():
    return R.standard_normal((N,N),dtype='f')

def blur(a,k):
    return nd.gaussian_filter(a,k,mode='wrap')

def rgb(c):
    return np.array(c,dtype='f').reshape((1,1,-1))

def sat(v):
    return np.clip(v,0,1)

def mix(a,b,t):
    if isinstance(a,(list,tuple)):a=rgb(a)
    if isinstance(b,(list,tuple)):b=rgb(b)
    return a+(b-a)*t[...,None]

def save(name,c,h,r,strength=1):
    def out(n,t):
        Image.fromarray(np.clip(t,0,255).astype('uint8')).save(ROOT/(name+n+'.png'),compress_level=5)
    print(name,flush=True)
    out('',c)
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*strength
    dy=(np.roll(h,-1,0)-np.roll(h,1,0))*strength
    norm=127.49/np.sqrt(1+dx*dx+dy*dy)
    # RG stores tangent-space normal XY, B stores perceptual roughness.
    out('_n',np.stack([127.5-dx*norm,127.5+dy*norm,r*255],axis=-1))

def strokecloud(n,length,sw=1,vertical=False):
    m=Image.new('L',(N,N));d=ImageDraw.Draw(m)
    for _ in range(n):
        x,y=R.uniform(0,N,2)
        br=R.integers(40,255)
        a=R.uniform(-.054,.054)+np.pi/2 if vertical else R.uniform(-np.pi,np.pi)
        line=[(x,y)]
        for i in range(R.integers(1,8)):
            dl=R.uniform(.03,.3)*length
            a+=R.normal(0,.035 if vertical else .32)
            x+=np.cos(a)*dl;y+=np.sin(a)*dl
            line.append((x,y))
        for xi in (-N,0,N):
            for yi in (-N,0,N):
                d.line([(x+xi,y+yi) for x,y in line], fill=int(br),width=int(R.integers(1,sw+1)))
    return np.asarray(m).astype('f')/255

def plaster():
    grid(1024)
    sand=grit()
    bloom=fb(3,8,.72)
    mold=sat((fb(3,7,.69)-.9)*.57)
    drips=fb(17,5,.56,.11)
    dirt=sat((drips*.18+fb(3)*.25+mold-.17)*.87)
    veins=strokecloud(45,161,2)
    cracks=nd.map_coordinates(veins,[Y*N+fb(8,5,.62)*3,X*N+fb(9,5,.61)*3],order=1,mode='grid-wrap')
    flake=fb(5,8,.75)+dirt*.9+.31*grit()
    damage=sat((flake-2.83+blur(cracks,2)*3)*9.)
    pock=sat((flake-3.7)*12)
    scuff=strokecloud(170,45,2)
    marks=fb(9,6,.68)*.5
    tone=193+bloom*8+marks*8+drips*2+sand*6-cracks*66-dirt*46-scuff*53
    c=tone[...,None]*rgb((1,.974,.90))
    c=mix(c,(115,92,70),sat(dirt*.32+blur(cracks,4)*.5))
    c=mix(c,(161,139,111),damage)
    c=mix(c,(68,62,55),pock)
    rim=blur(damage,.94)-damage
    c+=((rim*30-mold*12)+sand*2)[...,None]
    h=blur(bloom,.9)*.8+.03*sand-.33*cracks-1.8*damage-1.*pock-.08*scuff+noise(330)*.08
    save('lime',c,h,.75+.05*bloom-.08*damage,.64)
    c=mix(mix((137,155,143),(86,98,88),dirt),(176,164,136),damage)
    c=mix(c,(53,44,41),pock)
    c+=(marks*7+bloom*10+rim*35+sand*4-scuff*52-cracks*48)[...,None]
    save('enamel',c,h+noise(195)*.021,.44+.07*bloom+.11*damage,.52)

def timber():
    grid(1024)
    knots=fb(3,5,.51,.7)
    g=fb(7,7,.70,.12)
    u=X+knots*.014+noise(6)*.01+noise(46,7)*.0011
    u+=np.sin(Y*2*np.pi*2)*.012+np.sin(Y*6.28)*.008
    trees=fb(15,6,.74,.038)
    wave=2*np.pi*(u*39+trees*.16+fb(4,5,.35))
    grain=np.sin(wave)+.58*np.sin(wave*2)+.33*np.sin(wave*4)
    pore=sat((noise(570,29)+.25*noise(333,81)-1.08)*2)
    scratch=strokecloud(520,97,2,True)+strokecloud(237,40)
    s=fb(4)+.22*g
    tint=sat(.46+s*.119+grain*.063+g*.05+noise(127,3)*.058)
    c=mix((72,42,31),(215,161,105),tint)
    c+=(-pore*28+scratch*36+grit()*3+blur(grit(),.4)*3)[...,None]
    h=g*.22+grain*.12-.27*pore-.19*scratch+.032*grit()
    save('walnut',c,h,.39+.048*s-.018*grain+.18*scratch,.46)
    # weathered tongue-and-groove studio floor
    b=8
    row=np.floor(X*b).astype(int)
    v=(Y+R.random(b)[row])%1.
    dist=np.minimum(np.minimum((X*b)%1.,1-(X*b)%1.)/b,np.minimum(v,1.-v))
    groove=sat(2.3-dist*N)
    outside=sat((6.4-dist*N)*.23)
    t=R.uniform(.65,1.10,(b,1))[row,0]
    peels=sat((fb(4,7,.75)+noise(87,8)*.7+outside*1.1-1.5)*1.4)
    nail=(np.minimum(v,1-v)-.015)**2+(np.minimum(X%(1/b),1/b-X%(1/b))-.017)**2
    nail=sat(2-nail*N*N*.31)
    dirt=fb(4,7,.57)
    c=c*rgb((.89,.975,1.07))*t[...,None]+(dirt*5+peels*20)[...,None]
    c=mix(c,(35,23,20),outside*.44)
    c=mix(c,(19,15,13),sat(groove+nail))
    save('planks',c,h-groove*1.5-outside*.72-peels*.28-nail*.71,.42+.07*dirt+.15*peels+.14*outside,.67)

def tile():
    grid(1024)
    for name,n in [('tile',8),('floor',6)]:
        xi,yi=(X*n).astype(int),(Y*n).astype(int)
        u,v=(X*n)%1,(Y*n)%1
        near=np.minimum(np.minimum(u,1-u),np.minimum(v,1-v))
        chips=sat((fb(26,5,.8)-1.72)*1.29)
        dist=near/n*N-noise(233)*.3-chips*2
        groove=sat(2.57-dist)
        bevel=sat((5.8-dist)/3.8)
        d=fb(4,7,.67)
        scuff=strokecloud(318,175,2)
        mat=R.uniform(.88,1.09,(n,n))[yi,xi]
        if name=='floor':
            diamond=np.abs(u-.5)+np.abs(v-.5)
            black=sat((diamond-.795)*100)
            inner=sat((.012-np.abs(diamond-.704))*78)
            c=mix((173,166,142),(50,66,61),black+.65*inner)
            dots=sat((grit()-1.53)*2)
            c+=(noise(104)*3+dots*17+d*6+fb(18,5,.76)*3)[...,None]
        else:
            c=rgb((176,190,179))+(d*4+noise(64)*1.6)[...,None]
        c=c*mat[...,None]-(scuff*29+bevel*16)[...,None]
        c=mix(c,(64,61,51),groove)
        c+=(grit()*(2+groove*8))[...,None]
        h=-bevel*1.45-groove*.75-scuff*.08+grit()*.011+noise(37)*.06
        save(name,c,h,.29+d*.059+.47*groove+scuff*.14,.61)

def metals():
    grid(768)
    grit1=grit()
    rust=fb(6,7,.75)
    age=sat((rust-.97)*.94)
    holes=sat((rust-2.35)*3)
    scratches=strokecloud(840,68)
    p=fb(7)+grit1*.34+noise(3,361)*.3
    c=mix((162,157,141),(98,61,41),age)
    c=mix(c,(46,42,40),holes)
    c+=(p*10+scratches*41)[...,None]
    h=-holes*.4-age*.34-scratches*.12+grit1*.024+blur(rust,.7)*.11
    save('iron',c,h,.4+.078*p+.31*age,.66)
    c=mix((227,194,115),(88,103,70),sat((rust-1.33)*.46))
    c+=(p*13+scratches*18)[...,None]
    save('brass',c,h,.32+.045*p+.21*age,.4)
    cell=np.ones((N,N))*100000
    pts=R.uniform(0,1,(13000,2))
    from scipy.spatial import cKDTree
    dist,_=cKDTree(pts,boxsize=1).query(np.stack((X.flatten(),Y.flatten()),axis=1),k=2)
    edge=sat((dist[:,1]-dist[:,0]).reshape(N,N)*420)
    c=rgb((154,148,138))+(p*8+edge*24+scratches*17)[...,None]
    save('leather',c,h*.38+edge*.41,.49+.07*p+.08*age,.72)

def fabric():
    grid(768)
    grain=grit()
    weave=np.sin(512*np.pi*X)*np.sin(512*np.pi*Y)+noise(300,8)*.42+noise(4,210)*.32
    worn=fb(7,6,.72)*.5+fb(2)*.57
    x=X*4*np.pi
    y=Y*4*np.pi
    line=3*np.sin(3*x+np.sin(4*y))+.3*np.sin(6*y)
    fl=3*np.cos(4*y)+2*np.cos(4*x)+line
    damask=sat(1.24-np.abs(fl))*.62+sat(fl*3-4)*.59
    c=rgb((185,177,168))+(grain*5+weave*8+worn*9)[...,None]
    save('linen',c,grain*.033+weave*.063+worn*.32,.82+worn*.032,.8)
    c=rgb((174,155,163))+(grain*6+weave*7+worn*11+damask*22)[...,None]
    save('silk',c,grain*.017+weave*.06+worn*.45+damask*.17,.6+worn*.065-damask*.24,.77)
    c=rgb((222,213,193))+(grain*5+fb(3,7,.65)*7+strokecloud(1410,19)*-26)[...,None]
    save('paper',c,worn*.23+grain*.048,.84+worn*.02,.59)

def rug():
    grid(1024)
    x=np.abs(X-.5)*2;y=np.abs(Y-.5)*2
    edge=np.maximum(x,y)
    a=np.arctan2(y,x)
    r=np.hypot(x,y)
    w=np.minimum(x,y)
    diamond=np.abs(x)+np.abs(y)
    pattern=.03*np.cos(24*a)+.014*np.cos(36*a)
    c=mix((109,35,30),(54,42,36),sat((edge-.7)*230))
    def band(v,mid,t=.008):
        return sat((t-np.abs(v-mid))*520)
    for v in (.995,.958,.921,.81,.74,.7,.674,.625):
        c=mix(c,(198,145,80),band(edge,v,.009))
        c=mix(c,(25,38,37),band(edge,v-.014,.005))
    ornament=np.cos(w*np.pi*23)+np.cos(edge*np.pi*25)
    c=mix(c,(196,142,73),sat((.4-np.abs(ornament))*10)*(edge>.74)*(edge<.922))
    o=pattern+diamond
    c=mix(c,(36,51,47),sat((.528-o)*130))
    for v in (.54,.49,.35,.26,.19):
        c=mix(c,(220,166,92),band(o,v,.017))
    c=mix(c,(156,44,27),sat((.27-r+pattern)*128))
    deco=sat((.24-np.abs(np.sin(x*44)+np.cos(y*44)))*10)
    c=mix(c,(208,153,103),deco*(edge<.614)*(o>.55)*.57)
    c=mix(c,(210,172,98),sat((.144-r+pattern)*200))
    dust=fb(3,8,.76)
    c=c*(.83+.1*dust+grit()*.066)[...,None]+(9*np.sin(X*512*np.pi)+grit()*5)[...,None]
    save('rug',c,grit()*.097+dust*.29,.93+dust*.02,.67)

if __name__=='__main__':
    for gen in [plaster,timber,tile,metals,fabric,rug]:
        if len(sys.argv)<2 or gen.__name__ in sys.argv[1:]:
            gen()

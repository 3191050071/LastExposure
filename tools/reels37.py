"""Prepare the audition reels and their actual, pre-mastered envelope samples."""
import json
from pathlib import Path
from soundlab import SR, sf, np, sig, shape, fs, noise, tone, ring, env, silence, time, mix, write, normal, fade, restart

base=Path(__file__).resolve().parents[1]
dest=base/"assets/audio"


def take(name):
    x,sr=sf.read(dest/("r37_"+name+".ogg"),dtype="float32")
    if x.ndim==2: x=x.mean(axis=1)
    assert sr==SR
    return normal(x)


def print_reels():
    traces=[]
    for channel,voices in enumerate([["birthday1","arcbefore","arcdoor"],["mail","questions","answer"]]):
        for index,name in enumerate(voices):
            restart("archive"+str(channel)+str(index))
            x=silence(6.2)
            t=time(6.2)
            u=time(.341)
            for j in range([2,3,1][index]):
                mix(x,ring(u,311,.044)+ring(u,164,.11,.77)+noise(u,141,3721)*env(u,.0004,.017),.323+.338*j,1.051 if j!=2 else 1.23)
            b=take(name)
            if channel==1 and index==1:b=b[::-1].copy()
            mix(x,b,1.453,.745)
            x=fs(np.tanh(x*1.14),167,4137)
            x+=noise(t,1280,4671)*.027 + tone(100.03,t)*.0091
            x=fade(x,.043,.121)
            bins=np.array([np.max(abs(cell))*.69+np.mean(abs(cell))*.31 for cell in np.array_split(x,164)])
            traces.append([int(min(100,v*108)) for v in bins])
            for d in range(2):
                write("r37_reel%d%d%d"%(channel,index,d),x[::-1] if d else x,.746,.131,ogg=True)
    program='extends RefCounted\n## Generated from the playable tracks by tools/reels37.py.\nconst ENV=[\n'
    program+=",\n".join("\t"+json.dumps(line,separators=(",",":")) for line in traces)
    (base/"scripts/film37/traces.gd").write_text(program+"\n]\n",encoding="utf-8",newline="\n")


if __name__=="__main__":
    print_reels()

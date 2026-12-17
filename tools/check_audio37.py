"""Offline speech tests. Uses distributed Ogg files, and raw takes if present."""
import ast
import json
from pathlib import Path
from record37 import read_take
from soundlab import np, sf, SR, RAW, OUT, time, frames

HERE=Path(__file__).resolve().parents[1]/"scripts"/"film37"
RECORDS=json.loads((HERE/"lines.gd").read_text("utf8").split("const LINES=",1)[1])


def verify_voice():
    # The final pulse of a ten-second take used to disappear on slow playback.
    t=time(10.)
    marker=np.sin(t*3822.)*.3
    marker[-frames(.27):-frames(.07)]=np.sin(t[-frames(.27):-frames(.07)]*3822.)*.9
    roles={item[2] for item in RECORDS.values()}
    for role in sorted(roles):
        rendered=read_take(marker,SR,role,"sample")
        assert np.abs(rendered).max()>.8, (role,"missing tail")
    active={}
    processed=0
    for ident,(_,_,role,_) in RECORDS.items():
        file=OUT/f"r37_{ident}.ogg"
        a,sr=sf.read(file,dtype="float32",always_2d=True)
        assert sr==SR and np.isfinite(a).all() and np.std(a)>.021, file
        # Leave reverb decay out of the spoken part of the cue.
        active[ident]=(np.flatnonzero(np.max(abs(a),axis=1)>.028)[-1]+1)/sr
        raw=RAW/f"r37_{ident}.wav"
        if raw.is_file():
            x,rate=sf.read(raw,dtype="float32")
            expected=read_take(x,rate,role,ident)
            assert len(a)>=len(expected), (ident,"output shorter than dry take")
            processed+=1
    print(f"VOICE {len(active)} files, {len(roles)} playback rates, {processed} matching raw takes")
    return active


def verify_timing(active):
    source=(HERE/"dawn.gd").read_text("utf8")
    def constant(name):
        return ast.literal_eval(source.split("const "+name+"=",1)[1].split("\nconst ",1)[0].split("\nvar ",1)[0])
    tracks=constant("SPEECHES")+[constant("MORNING_CUES")]
    ends=constant("DURATION")+[20.863]
    # The final timer speaks at 8, 5 and 3 seconds remaining. The chair
    # line must end before the snap, the second one continues over the card.
    tracks += [[[2.,"dawnknock"],[5.,"dawnalmost"],[7.,"dawnkeep"]],[[.242,"pose"]]]
    ends += [10.,3.877]
    margins=[]
    for track,end in zip(tracks,ends,strict=True):
        for i,(start,key) in enumerate(track):
            limit=track[i+1][0] if i+1<len(track) else end
            left=limit-start-active[key]
            assert left>.1, (key,"cue overlaps",left)
            margins.append((left,key))
    smallest,key=min(margins)
    print(f"CUES {len(margins)} scheduled lines, closest {key} with {smallest:.3f}s free")


def verify_keypad():
    # Test the rendered key sounds, after the switches and noise are mixed.
    for i in range(12):
        a,sr=sf.read(OUT/f"r37_dial{i}.wav")
        assert sr==SR and len(a)>frames(.125) and np.max(abs(a))<.8, i
        tone=a[frames(.018):frames(.104)]
        power=abs(np.fft.rfft(np.hanning(len(tone))*tone,n=SR))
        row=600+int(np.argmax(power[600:1100]))
        column=1140+int(np.argmax(power[1140:1620]))
        assert abs(row-[697,770,852,941][i//3])<=1, (i,row)
        assert abs(column-[1209,1336,1477][i%3])<=1, (i,column)
    print("KEYPAD 12 pairs of tones")


def verify_motion():
    data=(HERE/"mouth_curve.gd").read_text("utf8")
    tracks=ast.literal_eval(data.split("const TRACKS=",1)[1])
    for name,(person,level) in tracks.items():
        assert RECORDS[name][2] in (("mother","copy"),("little",),("dad",))[person], name
        audio=sf.info(OUT/f"r37_{name}.ogg")
        assert 0<=len(level)-audio.duration*24<1, (name,len(level))
        assert level.isdecimal() and max(level)>="8" and level[-1]=="0", name
    assert not tracks["lanelate"][1][:49].strip("0")
    print(f"MOTION {len(tracks)} tracks")


if __name__=="__main__":
    verify_timing(verify_voice())
    verify_keypad()
    verify_motion()

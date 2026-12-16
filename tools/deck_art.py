"""Silkscreen panels, reel labels and meters on the wire recorder."""
import math
import printshop as p
ink='#302e27'
wheat='#eed5a6'
red='#aa3922'
paper='#e6d4af'
for i in range(2):
    p.paper(480,480,'#bf422a' if i==0 else '#316057')
    for j in (13,19,220):
        p.d.ellipse((j,j,479-j,479-j),outline=wheat,width=4)
    p.fmt(240,95,'飞 声',62,wheat,0,1)
    p.fmt(240,379,'FS • 180',42,wheat,3)
    for k in range(48):
        t=k*math.pi/24
        p.d.line([(240+math.sin(t)*188,240+math.cos(t)*188),(240+math.sin(t)*203,240+math.cos(t)*203)],wheat,width=4)
    p.press('hub'+str(i),.58)

p.paper(720,432,'#f6df9d')
p.frame(12,5,ink,20)
for i in range(45):
    a=-math.pi*.286+i/44*math.pi*.572
    shade=ink if i<=34 else red
    q=27 if i%5 else 47
    p.d.line([(360+math.sin(a)*308,379-math.cos(a)*308),(360+math.sin(a)*(308-q),379-math.cos(a)*(308-q))],fill=shade,width=6)
    if i%5==0 and i>4:
        p.fmt(360+math.sin(a)*338,379-math.cos(a)*338,str(i//5-7),28,shade,3)
p.d.arc((52,71,668,687),218.6,321.4,ink,width=7)
p.d.arc((52,71,668,687),295.7,321.4,red,width=20)
p.fmt(360,215,'VU',57,ink,3,1)
p.fmt(134,320,'•   dB',28,red,3)
p.fmt(583,320,'飞声',31,ink,0)
p.press('vumeter',.58)

p.paper(508,285,'#dfcb96')
p.frame(12,4,red)
p.d.rectangle((32,131,472,267),fill=ink)
p.fmt(248,71,'B  ｜  九月十六　留话',36,red,1)
p.fmt(253,192,'D O   N O T   E R A S E',27,wheat,3)
p.press('tape_b')

p.paper(1304,178,'#242520')
for i,words in enumerate(['倒带','录音','停止','放音','快进']):
    p.fmt(132+i*260,80,words,79,'#e07e58' if i==1 else paper,2,1,track=12)
p.press('deck_type',.45)

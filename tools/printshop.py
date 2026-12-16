"""Original shop labels and diegetic graphic designs authored in type and vector shapes."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import numpy as np, math
ROOT = Path(__file__).resolve().parents[1]
OUT=ROOT/'art'/'prints'
R=np.random.default_rng(2612)
F=ROOT/'assets'/'fonts'
def font(s,face=0):
    f=ImageFont.truetype(str(F/['NotoSerifSC-VF.ttf','LXGWWenKai-Regular.ttf','NotoSansSC-VF.ttf','SourceCodePro-Regular.ttf'][face]),round(s))
    if face==0:f.set_variation_by_axes([680])
    if face==2:f.set_variation_by_axes([520])
    return f
def fmt(x,y,msg,s,c,face=0,stroke=0,anchor='mm',track=0):
    f=font(s,face)
    if track:
        w=sum(f.getlength(t) for t in msg)+(len(msg)-1)*track
        if anchor=='mm':x-=w*.5
        for t in msg:
            d.text((x,y),t,fill=c,font=f,anchor='lm',stroke_width=stroke)
            x+=f.getlength(t)+track
    else:d.text((x,y),msg,fill=c,font=f,anchor=anchor,stroke_width=stroke)
def paper(w,h,c):
    global im,d,W,H
    W,H=w,h
    im=Image.new("RGB",(w,h),c)
    d=ImageDraw.Draw(im)
def frame(s,t,c,r=0):
    d.rounded_rectangle((s,s,W-s-1,H-s-1),r,None,c,t)
def press(name,wear=1.):
    for i in range(int(W*H/1220)):
        x=R.uniform(0,W);y=R.uniform(0,H);l=R.uniform(0,19)
        if R.uniform()>.76:
            x=R.choice([R.uniform(0,W*.04),R.uniform(.96*W,W)])
        b=int(R.uniform(62,166))
        d.line([x,y,x+l*.54,y+R.uniform(-l,l)*.49],(b,int(b*.84),int(b*.65)),R.choice([1,1,2]).item())
    a=np.array(im).astype('f')
    n=R.normal(0,7,(H,W))
    for k,w in [(16,7),(32,4),(72,2),(6,8)]:
        ns=Image.fromarray(R.normal(0,w,(k,k)).astype('f')).resize((W,H),Image.Resampling.BICUBIC)
        n+=np.array(ns)
    n[:4,:]-=12;n[:,:4]-=12;n[-5:,:]-=8;n[:,-5:]-=10
    a+=n[...,None]*wear
    Image.fromarray(a.clip(0,255).astype('uint8')).save(OUT/(name+'.png'))
ink='#272620';red='#972e22';gold='#e0c289';ivory='#e3d7ad';black='#191e19';blue='#233e3c'
def advert():
    paper(1728,440,'#222c26')
    frame(9,4,'#776037',15);frame(26,7,'#a58951',21);frame(44,2,gold,21)
    for x in (73,1655):
        for y in (73,367):d.ellipse([x-9,y-9,x+9,y+9],fill=gold)
    for x in (87,1641):
        d.line((x,102,x,337),fill=gold,width=3)
    fmt(W*.5+4,195,"永安照相馆",228,'#120f0a',0,3,track=38)
    fmt(W*.5,190,"永安照相馆",228,gold,0,3,track=38)
    fmt(W*.5,350,"YONG AN  PHOTO  STUDIO    •    一九六三年开业",36,gold,0,track=8)
    press('shop')
    paper(728,1024,'#d9cba6')
    frame(19,4,red);frame(30,2,red)
    fmt(364,93,"永 安 照 相 馆",43,ink)
    fmt(364,193,"服 务 价 目",76,red)
    d.rectangle((53,266,W-53,320),fill=blue)
    fmt(140,291,'种  类',27,ivory,2);fmt(372,291,"规  格",27,ivory,2);fmt(588,291,"单价（元）",27,ivory,2)
    for i,row in enumerate([('黑白证件','一吋／八张','3.50'),('彩色证件','二吋／四张','5.00'),('全 家 福','七吋／一张','8.80'),('婚纱合影','十吋／一张','22.00'),('底片冲洗','每 卷','4.00'),('相片加印','五吋／一张','0.80'),('旧照翻新','每 张','面 议')]):
        y=360+i*72
        for j,s in enumerate(row):
            fmt([148,370,588][j],y,s,30,ink,2)
        d.line((54,y+36,W-54,y+36),ink,1)
    fmt(364,893,'留 底 十 年　凭 票 取 件',39,red,0)
    fmt(364,958,'营业时间  早八时 至 晚八时',28,ink,2)
    press('price')
    for name,cn,code,back in [('lab','暗 房','DARKROOM','#842d1d'),('portrait','影 棚','STUDIO  01','#233e37'),('records','档案室','ARCHIVE','#292d24'),('silence','冲 洗 中','DO NOT ENTER','#7d241a'),('closed','今日休息','C L O S E D','#852821'),('pickup','取 件','COLLECTION','#143f3c'),('timer','延  时','SELF TIMER','#283029')]:
        paper(480,226,back)
        frame(9,4,ivory,10);frame(19,2,ivory,6)
        fmt(240,93,cn,90,ivory)
        fmt(240,177,code,28,ivory,3,track=3)
        for x in [32,448]:
            d.ellipse((x-6,107,x+6,119),fill='#907b5b')
        press(name)
    for name,cn in [('neon','照相'),('neon2','彩扩')]:
        paper(192,528,'#211715')
        for i,t in enumerate(cn):
            fmt(96,134+253*i,t,150,'#de4731',2,4)
            fmt(96,134+253*i,t,150,'#ffba80',2,1)
        frame(8,4,'#b52f20',6)
        press(name,.4)
    paper(592,872,'#dfcfab')
    d.rectangle([0,0,592,243],fill=red)
    fmt(293,72,'永 安 照 相 馆',49,ivory)
    fmt(293,178,'一九九六年　九月',56,ivory)
    fmt(286,436,'17',302,ink,0)
    fmt(292,635,'星 期 二',64,red,0,1)
    d.line((33,697,559,697),red,5)
    fmt(295,777,'农历八月初五　丙子年',39,ink)
    press('calendar')
    paper(600,830,'#d9cfad')
    frame(12,3,blue)
    fmt(300,70,'暗 房 守 则',59,blue)
    d.line((40,126,560,126),blue,4)
    for i,(n,t) in enumerate([('一','进门先关白灯'),('二','药水没过相纸'),('三','金线处提起定影'),('四','失败可重新加印'),('五','勿将底片见光')]):
        y=192+110*i
        d.ellipse((53,y-31,115,y+31),fill=red)
        fmt(84,y,n,33,ivory)
        fmt(144,y,t,47,ink,1,anchor='lm')
    fmt(300,743,"红 灯 下　可 安 心 洗 印",34,red)
    press('rules')
    for j,(cn,en,col) in enumerate([('显影液','DEVELOPER',blue),('定影液','FIXER',red),('停显液','STOP BATH','#564532')]):
        paper(416,332,'#e3d5b6')
        frame(9,7,col)
        d.rectangle([10,32,406,95],fill=col)
        fmt(208,64,'永 安　•　照 相 材 料',25,ivory)
        fmt(208,166,cn,85,col)
        fmt(208,256,en,31,col,3,track=4)
        press('chem'+str(j))
    paper(400,266,'#b95c16')
    d.rectangle((0,166,400,222),fill='#8b2214')
    fmt(131,79,'海 鸥',67,ivory)
    fmt(200,193,'彩 色 负 片　 1 3 5',28,ivory)
    fmt(325,80,'200',48,black,3)
    fmt(200,245,'36   EXPOSURES',21,ink,3)
    press('film')
def clockface():
    paper(768,768,'#d5c6a4')
    for radius,w,col in [(378,8,ink),(354,4,ink),(245,2,ink),(85,2,'#7c7357')]:
        d.ellipse((384-radius,384-radius,384+radius,384+radius),outline=col,width=w)
    for i in range(60):
        a=i/30*math.pi
        def pt(r):
            return 384+r*math.sin(a),384-r*math.cos(a)
        d.line([pt(350),pt(319 if i%5==0 else 337)],fill=ink,width=7 if i%5==0 else 3)
        if not i%5:fmt(*pt(282),str(i//5 or 12),67,ink,0)
    fmt(384,219,"双 燕",38,ink)
    fmt(384,268,'SHUANG YAN',19,ink,3)
    fmt(384,569,'中 国 制 造',22,ink)
    press('clock')
def ephemera():
    paper(720,980,'#ccc29f')
    frame(34,3,red)
    fmt(360,101,'永安照相馆　取件联',49,ink)
    for i,(title,writing) in enumerate([('取 件 人','周　宁'),('底片编号','09 — 17'),('取件日期','九月十七日'),('冲印规格','全家福　加洗一张')]):
        y=247+i*142
        fmt(63,y,title,33,ink,anchor='lm')
        d.line((243,y+40,655,y+40),ink,2)
        fmt(424,y,writing,44,blue,1)
    fmt(360,872,'请　凭　此　联　取　件',33,red)
    press('receipt')
    paper(720,488,'#ddcda3')
    frame(16,8,red);frame(29,2,red)
    fmt(360,90,'荣 誉 证 书',66,red)
    fmt(360,231,'永安照相馆　沈棠 同志',43,ink,1)
    fmt(360,310,'荣获全市人像摄影展 一等奖',34,ink)
    fmt(480,400,'一九九二年六月',25,ink)
    d.ellipse((512,308,644,440),outline=red,width=6)
    fmt(578,366,'★',50,red)
    press('award')
    for i,(txt,n) in enumerate([('茉莉','6'),('金鱼','2'),('燕子','9')]):
        paper(436,536,'#d1c2a0')
        frame(10,5,blue);frame(19,2,blue)
        fmt(218,66,'永安 · 底片索引',34,blue)
        d.rectangle((30,119,406,238),fill=blue)
        fmt(218,174,'　'.join(txt),71,ivory)
        fmt(218,367,n,167,red)
        fmt(218,479,'第　〇　'+n+'　　柜',27,blue)
        press('index'+str(i))
    paper(384,500,'#ede2c9')
    fmt(192,94,'宁',119,'#24211d',1)
    fmt(192,258,'毕业快乐',68,'#261611',1)
    fmt(192,398,'一九九六',50,'#943123',1)
    press('card')
    paper(504,319,'#bcae93')
    frame(12,4,ink)
    d.rectangle((32,131,472,267),fill=ink)
    fmt(240,71,'A　｜　九月十七　沈棠',36,ink,1)
    fmt(253,191,'60   LOW NOISE',43,ivory,3)
    press('tape')
    paper(952,316,'#25241e')
    fmt(479,110,'留　影',163,ivory,0)
    fmt(477,256,'Y O N G   A N    •   3 5   m m',35,gold,3)
    press('logo')
    paper(160,500,ink)
    fmt(80,59,'135',30,gold,3)
    for i,t in enumerate('冲洗部'):
        fmt(80,144+112*i,t,87,ivory,0)
    press('hall')
if __name__=='__main__':
    advert()
    clockface()
    ephemera()

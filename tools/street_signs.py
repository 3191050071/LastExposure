"""Hand-set signs, painted tiles and notices lining North Bridge Lane."""
import printshop as p

def text(s, x, y, size, fill, face=0, weight=0, track=0):
    p.fmt(x,y,s,size,fill,face,weight,track=track)

def neon(word,name,border,light,height=1024):
    w=288
    p.paper(w,height,'#131719')
    p.frame(8,7,'#020809',20)
    p.frame(20,8,border,14)
    p.frame(22,2,light,14)
    for k,ch in enumerate(word):
        pos=round(50+(height-100)*(k+.5)/len(word))-10
        text(ch,144,pos,169,border,0,8)
        text(ch,144,pos,169,light,0,1)
    p.press(name,.46)

def shop():
    p.paper(1728,364,'#0a2728')
    p.frame(9,4,'#8d643e',12)
    p.frame(23,2,'#b9a373')
    text('永安照相馆',867,156,218,'#100e0d',0,9,track=66)
    text('永安照相馆',864,149,218,'#edc58b',0,4,track=66)
    text('YONG AN   ·   PHOTO STUDIO          彩 色 扩 印       快 照       照 片 修 复',864,296,32,'#ffdfa6',2,1,track=4)
    for x in (99,1629):
        p.d.ellipse((x-43,115,x+43,201),outline='#d2ac6e',width=4)
        for a in range(6):
            import math
            angle=math.pi*a/3
            p.d.line((x+math.cos(angle)*43,158+math.sin(angle)*43,x+math.cos(angle+1.5)*20,158+math.sin(angle+1.5)*20),'#d2ac6e',4)
    p.press('alley_front',.75)
    neon('永安照相','alley_neon','#dc2c16','#ff9975')
    neon('北桥理发','alley_barber','#198580','#a3ede0')
    neon('春光旅社','alley_inn','#982821','#ff7248')
    neon('公用电话','alley_phone','#39945a','#b4e2a4')
    for i,(name,extra,background,ink) in enumerate([
        ('国营五金店','配钥匙　　刀具修磨　　家用五金','#412522','#deb886'),
        ('北桥理发室','烫发　染发　修面　理发','#235155','#dfddae'),
        ('周记自行车行','修　理　　　打　气　　　补　胎','#8e301e','#efd5a0'),
        ('春光旅社','单　人　房　　　冷　热　水','#671f1d','#f2c788'),
        ('红星印务','名片　复印　打字　传真','#e3d9af','#a5271b'),
        ('南门百货','烟　酒　糖　茶　　日　用　百　货','#163f39','#d5c092'),
        ('金燕音像','录　像　带　　　出　租','#2c313a','#dfab81'),
        ('惠民洗染店','干洗　　水洗　　织补','#325962','#e6e1c3'),
        ('平安小食堂','烧　麦　　馄　饨　　阳　春　面','#562e21','#dfc585')
    ]):
        p.paper(904,234,background)
        p.frame(6,4,ink,4)
        text(name,452,96,112,ink,2 if i in [1,3,4] else 0,3,track=12)
        text(extra,452,189,23,ink,0,track=5)
        p.press('alley_store'+str(i),1.4)
    p.paper(388,306,'#153658')
    p.frame(9,6,'#d2d4b7',25)
    text('北 桥 巷',194,73,51,'#edecd1',2)
    text('17',194,187,143,'#efead1',3,5)
    p.press('alley_address')
    p.paper(540,730,'#e4d3b5')
    p.frame(14,3,'#803b31')
    text('搬 迁 通 告',270,84,62,'#942e25',0,1)
    p.d.line((38,155,502,155),'#942e25',5)
    for i,line in enumerate(['本巷各住户及商户：','　　因旧城改建，请于九月','十七日前腾空房屋。逾期','未领取的物件将统一清理。','','　　北桥巷居委会','　　二〇〇六年九月二日']):
        text(line,266,205+i*54,31,'#362d26')
    p.d.ellipse((292,485,447,640),outline='#9a4136',width=5)
    p.d.ellipse((301,494,438,631),outline='#9a4136',width=2)
    text('北桥',371,562,40,'#9a4136',0)
    p.press('alley_notice',1.2)
    p.paper(482,482,'#b6ab91')
    p.d.ellipse((29,29,453,453),outline='#771f15',width=19)
    text('拆',241,224,297,'#98251a',1,6)
    p.press('alley_mark',2.)
    p.paper(512,216,'#8e1c0f')
    p.frame(8,4,'#e9c990',10)
    text('施 工 禁 行',256,102,73,'#f2d8a2',2,3)
    p.press('alley_closed',1.2)

def kiosk():
    p.paper(829,182,'#1a4d46')
    p.frame(5,3,'#c1d7b3',3)
    text('公 用 电 话',345,80,98,'#dfebcd',0,1,14)
    text('01',728,77,105,'#efcb8a',3,2)
    p.d.line((634,12,634,167),'#bed3b4',3)
    p.press('kiosk_sign',.81)
    p.paper(536,384,'#d0c5ac')
    p.frame(6,4,'#466959',7)
    text('北 桥 话 务 站',268,54,46,'#204135',0,1)
    p.d.line((16,99,520,99),'#466959',3)
    for i,line in enumerate(['摘    机   ·   听拨号音','投    币   ·   每次两角','拨    号   ·   通话三分钟']):
        text(line,265,138+i*57,39,'#213835',2)
    text('本机号码    71  09  17',268,319,42,'#8a3924',2,1)
    p.press('kiosk_card',.94)
    p.paper(384,448,'#302e29')
    for i,k in enumerate('123456789*0#'):
        x,y=64+128*(i%3),56+112*(i//3)
        p.d.rounded_rectangle((x-53,y-42,x+53,y+42),13,fill='#b1aca3',outline='#dedbc7',width=6)
        text(k,x,y-5,76,'#19201f',3,3)
    p.press('kiosk_keys',.62)

if __name__=='__main__':
    shop()
    kiosk()

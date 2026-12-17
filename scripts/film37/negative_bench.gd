extends RefCounted
## The enlarger counts winding positions, not frames in the save slot.
## Store only physical positions, never an audio cursor or a running exposure.
const PLATE_IDS=["r37_lane","r37_jasmine","r37_summer","r37_corner","r37_emptyroom","r37_corrected"]
const SHORT=["妈妈一笑，眼角就有三道纹。","石榴树划过她的脸。","白花是穿坏的舞鞋做的。"]
const CHOICES=[1,0,1]
const BITS=["dawneyes","dawnscar","dawnpetal"]
const LABELS=["眼角","脸颊","发夹"]
const SLIPS=[
	["09 / 17",36,"r37_empty","生日，没等到人。"],
	["03 / 07",1,"r37_jasmine","试机后的第一张。"],
	["09 / 17",0,"r37_emptyroom","十二岁生日，灯太暗。"],
	["03 / 07",0,"r37_emptyroom","延时试机。人糊了。"],
	["06 / 12",0,"r37_lane","门外的照度，雨。"]]
const END=10.
const RELEASE=2.44
const PUSHES=[2.05,5.49]
var loaded:=false
var frame:=32
var removed:=false
var developed:=.0
var level:=0
var sample:=0
var turn:=2
var stops:=2
var crop:=2
var row:=0
var date:=0
var inspected:=false
var exposed:=false
var drying:=.0
var last_selection:=-1
var complete:=false
var taking:=.0
var displace:=0
var disturbance:=0
var tick_until:=-1
var seconds:=.0
var assist:=false
var allowed:=false
var side_shown:=-1
var agree:=false

func restore(values:Dictionary,stage:String)->void:
	loaded=values.get("loaded37",false)
	frame=clampi(int(values.get("position37",32)),32,37)
	removed=frame==37 and values.get("tail37",false)
	if not loaded:frame=32;removed=false
	developed=1. if removed or frame==37 else .0
	level=clampi(int(values.get("features37",0)),0,2)
	sample=clampi(int(values.get("selected37",0)),0,1)
	row=0
	date=clampi(int(values.get("waste37",0)),0,SLIPS.size()-1)
	inspected=values.get("review37",false)
	turn=posmod(int(values.get("rotation00",2)),4)
	stops=clampi(int(values.get("light00",2)),1,9)
	crop=clampi(int(values.get("trim00",2)),0,3)
	exposed=false
	drying=.0
	last_selection=-1
	if stage=="film37":level=0
	reset_relay()

func snapshot(values:Dictionary)->void:
	values.loaded37=loaded
	values.position37=frame
	values.tail37=removed
	values.features37=level
	values.selected37=sample
	values.waste37=date
	values.review37=inspected
	values.rotation00=turn
	values.light00=stops
	values.trim00=crop

func reset(stage:String)->void:
	match stage:
		"film37":
			loaded=false
			frame=32
			removed=false
			developed=.0
		"negative37":
			level=0
			sample=0
			last_selection=-1
		"refuse37":
			date=0
			inspected=false
		"proof00":
			turn=2
			stops=2
			crop=2
			row=0
			exposed=false
			drying=.0
		"join37":reset_relay()

func wind(n:int)->bool:
	if not loaded or removed:return false
	var old:=frame
	frame=clampi(frame+n,32,37)
	if frame!=old:developed=.0
	return old!=frame

func calibrate(n:int)->void:
	if exposed:return
	if row==0:turn=posmod(turn+n,4)
	if row==1:stops=clampi(stops+n,1,9)
	if row==2:crop=clampi(crop+n,0,3)
	drying=.0

func check()->String:
	if turn!=0:return "片号在右上角时，乳剂面才朝下。"
	if stops<6:return "相纸发白，暗部还没出来。把灯开久一点。"
	if stops>6:return "阴影结成一团了。试试少照一点。"
	if crop>0:return "爸爸的袖子在外面。把两个铜十字都留在画面里。"
	return ""

func advance(t:float)->void:
	if loaded:developed=minf(1.,developed+t*1.571)
	if exposed:drying=minf(2.31,drying+t)
	if side_shown>=0:taking=minf(1.,taking+t*.38)

func reset_relay()->void:
	complete=false
	taking=.0
	displace=0
	disturbance=0
	seconds=.0
	tick_until=-1
	allowed=false
	side_shown=-1
	agree=false

func prepare_run(easy:bool)->void:
	reset_relay()
	assist=easy
	tick_until=11

func adjust(n:int)->bool:
	if n==0:return false
	var old:=displace
	displace=clampi(displace+signi(n),-5,5)
	return old!=displace

func advance_timer(dt:float)->int:
	if complete:return 0
	if assist and displace!=0:return 0
	seconds+=dt
	if disturbance<2 and seconds>=PUSHES[disturbance]:
		displace=3 if disturbance==0 else -4
		disturbance+=1
		return 1
	if seconds>=END:
		allowed=displace==0
		if displace!=0:return -1
		if seconds>=END+RELEASE and not assist:return -2
		seconds=minf(seconds,END+RELEASE)
	return 0

func remaining()->float:
	if assist:return 1.
	return clampf((END+RELEASE-seconds)/RELEASE,.0,1.)

func time_left()->float:return maxf(.0,END-seconds)

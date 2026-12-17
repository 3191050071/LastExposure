extends RefCounted
## Only serialise choices. All source images, frame lengths, captions and
## solutions are immutable and stay with the game.
const Trace=preload("res://scripts/film37/traces.gd")
const ORDER=[0,1,2]
const UPRIGHT=[0,0,0]
const SYMBOLS=["燕子","茉莉","金鱼"]
const SLOTS=[9,6,2]
const DIALS=[0,0,0]
const SOURCES=["r37_lane","r37_corner","r37_summer","r37_bed","mother","r37_jasmine"]
const TITLES=["北桥巷","十二岁","母女照","十七床","证件照","缝花"]
const YEARS=["1996","1996","1994","1996","1978","1995"]
const WORDS=["眼睛","笑容","衣裳","手指"]
const MATCH=[4,2,1,5]
const FOCUS=[Vector2i(0,-1),Vector2i(-3,1),Vector2i(-2,0),Vector2i(0,-2)]
const STEP=Vector2(.084,.08)
const WINDOW=Vector2(.238,.22)
const NOTES=["照片背面是红色，眼睛下的几条细纹被他刮掉了。","我那时够不着妈妈的头顶。她坐下，我就把手搁了上去。","我一直以为她穿着一身红。找一找影棚里还有什么是红色的。","她抬起手，在我头顶别了一样东西。"]
const RECORDS=["arceye","arcsmile","arcfrock","arcfinger"]
const TUNED=[1,1,1,0]
const SETTINGS=[["Ⅰ","Ⅱ","Ⅲ"],["左  L","右  R"],["正转","反转"],["9.5","19"]]
const ROWS=["带段","声道","方向","厘米 / 秒"]
const HITS=[2,3,1]
var reels:=[0,0,0,1]
var cur:=0
var order:=[1,2,0]
var angles:=[1,3,2]
var index:=0
var digits:=[0,0,0]
var pin:=0
var layer:=0
var source:=0
var loc:=Vector2i.ZERO
var age:=.0
var progress:=.0
var seconds:=.0
var spinning:=false
var auditions:=0
var aligned:=false
var ring:=.0
var channel:AudioStreamPlayer
var turning:=false
var placing:=false

func reset(id:String)->void:
	if id=="fragments":
		order=[1,2,0]
		angles=[1,3,2]
		index=0
	if id=="index37":
		digits=DIALS.duplicate()
		pin=0
	if id=="splice":
		source=0
		loc=Vector2i.ZERO
	if id=="reels":
		reels=[0,0,0,1]
		cur=0
		stop()
	progress=.0
	aligned=false
	placing=false

func init(g,facts:Dictionary,retry:String)->void:
	for id in ["fragments","index37","splice","reels"]:reset(id)
	if channel==null:channel=g.sound.player_2d("Dialogue")
	layer=clampi(int(facts.get("layer",0)),0,4)
	age=.0
	ring=.0
	auditions=0
	turning=false
	if facts.has("negatives"):
		var n:=clampi(int(facts.negatives),0,1727)
		var permutation:=[n%3,(n/3)%3,(n/9)%3]
		if permutation.has(0) and permutation.has(1) and permutation.has(2):
			order=permutation
			angles=[(n/27)%4,(n/108)%4,(n/432)%4]
		var d:=clampi(int(facts.get("wheels",0)),0,999)
		digits=[d/100,(d/10)%10,d%10]
		pin=clampi(int(facts.get("pin",0)),0,2)
		index=clampi(int(facts.get("cut",0)),0,2)
		source=clampi(int(facts.get("source",0)),0,5)
		loc=Vector2i(clampi(int(facts.get("sx",0)),-3,3),clampi(int(facts.get("sy",0)),-2,2))
		var key:=clampi(int(facts.get("tape",12)),0,23)
		reels=[key%3,(key/3)%2,(key/6)%2,key/12]
		cur=clampi(int(facts.get("reel_knob",0)),0,3)
	if retry!="":reset(retry)

func snapshot(facts:Dictionary)->void:
	facts.negatives=order[0]+order[1]*3+order[2]*9+angles[0]*27+angles[1]*108+angles[2]*432
	facts.wheels=digits[0]*100+digits[1]*10+digits[2]
	facts.pin=pin
	facts.cut=index
	facts.layer=layer
	facts.source=source
	facts.sx=loc.x
	facts.sy=loc.y
	facts.tape=reels[0]+3*reels[1]+6*reels[2]+12*reels[3]
	facts.reel_knob=cur

func move_cut(v:Vector2i)->void:
	if v.x:
		var target:=posmod(index+v.x,3)
		var id:int=order[index]
		order[index]=order[target]
		order[target]=id
		index=target
	if v.y:angles[order[index]]=posmod(angles[order[index]]+v.y,4)

func first_error()->int:
	for i in 3:
		if order[i]!=i or angles[i]!=0:return i
	return -1

func dial(v:Vector2i)->void:
	if v.x:pin=posmod(pin+v.x,3)
	if v.y:digits[pin]=posmod(digits[pin]-v.y,10)

func current()->int:
	return mini(3,layer)

func aligned_layer()->bool:
	return source==MATCH[current()] and loc==FOCUS[current()]

func region(coords:Vector2i)->Rect2:
	return Rect2(Vector2(.5,.5)+STEP*Vector2(coords)-WINDOW*.5,WINDOW)

func alignment_score()->float:
	if source!=MATCH[current()]:return .0
	return 1.-minf(1.,Vector2(FOCUS[current()]-loc).length()*.293)

func set_piece(where:Vector2i)->void:
	loc=where.clamp(Vector2i(-3,-2),Vector2i(3,2))

func walk_source(k:int)->void:
	source=posmod(source+k,6)

func complete()->String:
	var id:String=RECORDS[current()]
	layer=mini(4,layer+1)
	reset("splice")
	return id

func tape_index()->int:
	return 3*reels[1]+reels[0]

func speed()->float:return 1. if reels[3]==0 else 2.

func song()->String:return "r37_reel%d%d%d"%[reels[1],reels[0],reels[2]]

func sample(g)->void:
	stop()
	auditions+=1
	spinning=true
	seconds=.0
	g.sound.fx("tape_on",-13.,.91)
	g.room.recorder_on=true
	channel.stream=g.sound.get_clip(song())
	channel.pitch_scale=speed()
	channel.volume_db=-9.
	if g.opts.speech:channel.play()

func stop()->void:
	spinning=false
	seconds=.0
	if is_instance_valid(channel):channel.stop()

func detent(v:Vector2i)->void:
	if v.x:cur=posmod(cur+v.x,4)
	if v.y:
		reels[cur]=posmod(reels[cur]+v.y,SETTINGS[cur].size())
		stop()

func report()->String:
	if reels[0]!=1:return "这一段只有%s声。卷盒里写着三次。" % ("两" if reels[0]==0 else "一")
	if reels[1]!=1:return "左边全是爸爸一个人的声音。换一边听。"
	if reels[2]!=1:return "每个字都先收尾，再开头。把带子反过来。"
	if reels[3]!=0:return "转速太快。让声音慢一半。"
	return "有两个人。第一句是爸爸问的。"

func tick(dt:float)->void:
	age+=dt
	if spinning:
		seconds+=dt*speed()
		ring+=dt*speed()*2.137*(-1. if reels[2] else 1.)
		if seconds>=6.2:stop()

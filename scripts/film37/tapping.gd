extends RefCounted
## The word is three independent light / heavy taps, not a timing challenge.
## The man on the sofa is a recording. The other answer is derived from the
## current word. The two sound exactly alike for the initial word.
const NAMES=["我的手","沙发上","相框里"]
const AUDIO=["door","wood","frame"]
const FIXED=1
signal glass(heavy:bool)
var selected:=FIXED
var first:=-1
var second:=-1
var pin:=0
var choice:=0
var elapsed:=.0
var queue:Array=[]
var recent:=Vector2i(-1,-1)
var blink:=.0
var human:=false
var order:=-1

func reset(facts:Dictionary)->void:
	pin=0
	choice=0
	elapsed=.0
	queue.clear()
	recent=Vector2i(-1,-1)
	blink=.0
	selected=clampi(int(facts.get("chosen_taps",FIXED)),0,7)
	first=clampi(int(facts.get("first_taps",-1)),-1,7)
	second=clampi(int(facts.get("other_taps",-1)),-1,7)
	if second==first or first<0:second=-1
	order=-1
	if ready():pin=4

func snapshot(facts:Dictionary)->void:
	facts.chosen_taps=selected
	facts.first_taps=first
	facts.other_taps=second

func ready()->bool:return first>=0 and second>=0 and first!=second

func progress()->int:return 2 if ready() else int(first>=0)

func pick(id:int)->void:
	if not queue.is_empty():return
	pin=id
	if pin<3:selected=selected^(1<<pin)
	if pin in [4,5]:choice=pin-4

func beats(source:int,word:int)->Array:
	var use_word:=FIXED if source==1 else word
	var out:Array=[use_word&1,(use_word>>1)&1,(use_word>>2)&1]
	if source>0:out.append(0)
	return out

func interval(heavy:bool)->float:
	return .361 if heavy else .217

# Ning calls, Dad answers. Only he adds the extra beat.
func last_call()->Array:
	return beats(0,second if ready() else (first if first>=0 else FIXED))

func play()->void:
	if not queue.is_empty():return
	elapsed=.0
	recent=Vector2i(-1,-1)
	blink=.0
	order=selected
	var when:=.011
	for who in 3:
		var line:=beats(who,selected)
		for j in line.size():
			var heavy:bool=line[j]>0
			queue.append([when,who,j,line[j]])
			when+=interval(heavy)
		when+=.381
	queue.append([when,-1,-1,-1])

func step(g,dt:float)->bool:
	blink=maxf(.0,blink-dt)
	if queue.is_empty():return false
	elapsed+=dt
	while not queue.is_empty() and queue[0][0]<=elapsed:
		var pulse:Array=queue.pop_front()
		if pulse[1]<0:
			human=first==order and second<0
			if first==-1:first=order
			elif order!=first:second=order
			recent=Vector2i(-1,-1)
			pin=4+choice if ready() else 0
			return true
		recent=Vector2i(pulse[1],pulse[2])
		blink=.197
		if pulse[1]==2:glass.emit(pulse[3]>0)
		g.sound.fx("r37_"+AUDIO[pulse[1]]+str(pulse[3]),-7.6)
	return false

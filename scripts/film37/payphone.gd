extends RefCounted
## A six-digit exchange. The answer is always accepted, even if the
## player remembers the number instead of visiting the laundry again.
const KEYS="123456789*0#"
const STUDIO="712486"
const BOOTH="710917"
const CONNECT_TIME=.71
const CANCEL="put_down37"
const BUTTON="dial37_"
const Sunday=preload("res://scripts/film37/sunday.gd")
var digits:=""
var pending:=.0
var down:=-1
var pressed:=.0
var response:=0
var reminder:=.0
var lifted:=false
var sunday

func open(r,restoring:=false)->void:
	var g=r.g
	Sunday.Sitter.Mounts.warm("studio2")
	r.hold_picture(false)
	r.wheel_match=.0
	r.comparison=.0
	g.player.set_aim(false,true)
	g.player.animate(.0)
	g.interaction=""
	g.notice_time=.0
	g.guide_time=.0
	g.hint_time=.0
	g.new_goal=.0
	digits=""
	down=-1
	pressed=.0
	reminder=.0
	response=0
	if restoring:
		# Count and value are separate so a saved number can start with zero.
		var n:=clampi(int(r.facts.get("dial_count37",0)),0,6)
		if n:
			digits=str(clampi(int(r.facts.get("dial_value37",0)),0,999999)).pad_zeros(n).right(n)
			down=KEYS.find(digits[-1])
			if n==6 and digits!=STUDIO:response=clampi(int(r.facts.get("dial_state37",0)),0,2)
	pending=CONNECT_TIME if complete() and not response else .0
	g.sound.fx("pickup",-12.3,.969)
	r.panel("kiosk37",BUTTON+str(down if down>=0 else 4))
	save_keys(r)

func complete()->bool:return digits.length()==6

func save_keys(r)->void:
	r.facts.dial_count37=digits.length()
	r.facts.dial_value37=int(digits)
	r.facts.dial_state37=response
	r.save(false)

func move(g,v:Vector2i)->void:
	var current:String=g.ui.action_id()
	var n:=clampi(int(current.trim_prefix(BUTTON)),0,11) if current.begins_with(BUTTON) else 4
	var item:=posmod(n/3+v.y,4)*3+posmod(n%3+v.x,3)
	g.ui.keyboard=true
	g.ui.chosen=BUTTON+str(item)
	g.sound.fx("ui",-22.,.984)

func number(r,key:int)->bool:
	var n:=key-KEY_0
	if key>=KEY_KP_0 and key<=KEY_KP_9:n=key-KEY_KP_0
	if n<0 or n>9:return false
	r.g.ui.keyboard=true
	press(r,KEYS.find(str(n)))
	return true

func action(r,id:String)->void:
	if id=="back":
		hangup(r)
		r.resume()
		r.g.new_goal=5.
		r.save(false)
	elif id=="hint37":r.prompt_hint()
	elif id=="reset37":press(r,9)
	elif id.begins_with(BUTTON):press(r,int(id.trim_prefix(BUTTON)))

func press(r,n:int)->void:
	if n<0 or n>=KEYS.length():return
	if pending>.0 and n not in [9,11]:return
	pressed=.168
	down=n
	r.g.ui.chosen=BUTTON+str(n)
	r.g.sound.fx("r37_dial"+str(n),-13.6)
	reminder=.0
	if KEYS[n]=="*":
		pending=.0
		digits=digits.left(-1)
	elif KEYS[n]=="#":
		if digits.is_empty() and r.journal.has("bridge37"):digits=STUDIO
		if not complete():
			reminder=2.86
			return
		pending=.148
	else:
		if response:digits=""
		digits+=KEYS[n]
		if complete():pending=CONNECT_TIME
	response=0
	save_keys(r)

func tick(r,dt:float)->void:
	pressed=maxf(.0,pressed-dt)
	reminder=maxf(.0,reminder-dt)
	if pending<=.0:return
	pending=maxf(.0,pending-dt)
	if pending>.0:return
	if digits==STUDIO:
		if not is_instance_valid(sunday):
			sunday=Sunday.new()
			r.g.room.add_child(sunday)
			sunday.build(r.g)
		lifted=true
		r.play_event("bridge37",CANCEL)
		r.save(false)
		return
	if digits==BOOTH:
		response=2
		r.add("local37")
		r.g.sound.fx("r37_wrongline",-7.8)
	else:
		response=1
		r.g.sound.fx("r37_busy",-13.1)
	save_keys(r)

func follow(g)->void:
	# A journal replay may occur in any chapter. Only the physical call
	# borrows the receiver and stretches its lead out to the listener.
	if not lifted or not g.street.active or g.mode!="dialogue":return
	if g.line_index>0:
		sunday.shot(g)
		return
	var phone=g.street.groups.StreetPhone
	var receiver=g.street.groups.Receiver
	var cam:Camera3D=g.player.head
	var at_ear:=cam.global_transform*Transform3D(Basis.from_euler(Vector3(-.27,1.312,-.08)),Vector3(-.234,-.146,-.056))
	var rest:=Transform3D(Basis.IDENTITY,Vector3(-.166,1.436,.411))
	var half:=Transform3D(Basis.from_euler(Vector3(-.354,-.687,-.155)),Vector3(-.097,1.508,.729))
	var t:float=g.mode_time if not g.opts.reduced else 2.
	var lift:=rest.interpolate_with(half,smoothstep(0.,.61,t))
	receiver.transform=lift.interpolate_with(phone.global_transform.affine_inverse()*at_ear,smoothstep(.519,1.483,t))
	g.street.follow_receiver(cam)

func rest(g)->void:
	if is_instance_valid(sunday):sunday.close(g)
	if lifted:g.street.rest_phone()
	lifted=false
	pending=.0

func hangup(r)->void:
	rest(r.g)
	r.g.sound.fx("hangup",-12.7,.923)
	for id in ["dial_count37","dial_value37","dial_state37"]:r.facts.erase(id)

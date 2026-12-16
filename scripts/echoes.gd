extends "res://scripts/echo_model.gd"
## Four optional contacts. Never advance the story or obstruct the player.
## They are evaluated only for photographs which do not solve the current puzzle.
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const ZONES=[0,1,4,5]
const CAPTIONS=["取件","停显","同路","回信"]
const VOICES=["轮到你了。","拉我一把。","我一直都在。","爸，我回来了。"]
const CLUES=[
	"前厅的服务铃上有一道刻痕。\n\n「第一次按铃，店主听见。\n第二次，客人听见。\n第三次，看看谁在门口等你。」",
	"先读洗印台上方的暗房守则。\n\n手里没有待洗的底片时，\n透过取景器看看中间那只药盘。\n水面上有东西在动。",
	"镜子后头，拍下第一朵白花。\n\n顺着长廊向前走几步。\n听到两个人的脚步声，就回头。\n它从来不比你多走一步。",
	"旧居那面假窗底下，\n有一封没寄出的信。\n\n读完以后，对准书桌旁的椅子。\n等她回头。"
]
const LETTERS=[
	"一张取件联，五个人来领。\n\n我把门口那几张脸数了一遍。\n他们的照片，都挂在柜台对面。\n\n每张照片背后，都是我的名字。",
	"我把手从药水里拿出来。\n\n盆里那只，晚了半拍。\n\n它指了指相纸。\n照片里的我正伸手去捞它。",
	"我走，它也走。\n我停，它也停。\n\n穿过镜子以后，地上多了两行脚印。\n出门的那一行，鞋尖朝里。",
	"这封信我读过。\n\n爸爸的字很小，最后一行写着，\n「宁宁，没接到电话也不要紧。」\n\n我还没回家。\n坐在他桌前回信的人是谁？"
]
var g
var current:=-1
var age:=.0
var birth:=.0
var visible_time:=.0
var photo_ready:=false
var target:=Vector3.ZERO
var bell_time:=.0
var audio_time:=.0
var sighted:=false
var folded:=.0
var selected:=0
var album_source:="gallery"

func setup(game)->void:
	g=game
	name="UnclaimedPhotographs"

func clear_stage()->void:
	bell_time=.0
	change(-1)
	hide_all()

func bell()->void:
	bell_time=33.151
	g.entity.allow_silhouette=false
	g.entity.witness.visible=false
	g.sound.whisper(1,"宁宁，回头。",2.615)
	g.sound.at("lockstep",CROWD[0]+Y*1.23,-10.538,.677,3.491)
	g.room.flicker=.523
	if g.opts.guides:
		g.teach("回头看看门口。右键取景，试着拍下等候的人。",7.41)

func which()->int:
	if g.title_mode or g.street.active or g.night.active or g.phase<P.PORTRAIT or g.phase==P.TIMER or g.entity.active():
		return -1
	var zone:int=g.current_zone
	var p:Vector3=g.player.position
	if zone==0 and bell_time>.0:
		return 0
	if zone==1 and g.notes.has("rules") and not Story.bath(g.phase):
		return 1
	if zone==4 and p.x>7.829 and p.x<18.581 and (g.phase>P.HALL or (g.phase==P.HALL and g.flowers>0)):
		return 2
	if zone==5 and g.notes.has("letter") and g.phase>=P.TUNING:
		return 3
	return -1

func change(next:int)->void:
	if current==next:
		return
	if next>=0:
		construct(g.room.lib)
	hide_all()
	current=next
	birth=.0
	audio_time=.0
	visible_time=.0
	folded=.0
	sighted=false
	photo_ready=false
	target=V
	if current==2:
		follower.position=Vector3(5.886,.011,-3.591)
		follower.rotation.y=TAU_4
		follower.scale=Vector3.ONE*.954
		follower.load_weight=.0
		follower.pose(.0,.0,.0)
		audio_time=1.492
	if current==3:
		duplicate_ning.load_weight=.0

func tick(dt:float)->void:
	var next:=which()
	if next>=0 and g.store.contacts.has(str(next)):
		next=-1
	change(next)
	if current<0:
		return
	age+=dt
	birth+=dt
	audio_time=maxf(.0,audio_time-dt)
	match current:
		0:queue_tick(dt)
		1:wash_tick(dt)
		2:steps_tick(dt)
		3:writing_tick(dt)

func queue_tick(dt:float)->void:
	bell_time-=dt
	var p:Vector3=g.player.position
	for at in CROWD:
		if p.distance_to(at)<.916:
			bell_time=.0
			g.room.flicker=.433
			g.sound.fx("blackout",-16.807,.763)
	queue_root.visible=birth>.31 and bell_time>.0
	if not queue_root.visible:
		return
	var best:=-1.
	for i in CROWD.size():
		var customer_node:=crowd[i]
		customer_node.visible=birth>.31+i*.116
		var d:Vector3=p-CROWD[i]
		var a:float=atan2(d.x,d.z)
		customer_node.rotation.y=lerp_angle(customer_node.rotation.y,a,1.-exp(-dt*4.9))
		var cam:Vector3=masks[i].global_position
		var yaw:=wrapf(a-customer_node.rotation.y,-PI,PI)
		masks[i].rotation=Vector3(.046+.172*folded,yaw,-.061+.229*sin(2.39*i+1.184*folded)+.044*sin(age*.924+i))
		var angle:float=g.player.forward().dot(g.player.eye().direction_to(cam))
		if angle>best:
			best=angle
			target=cam-Y*.186
	folded=move_toward(folded,float(best>.818),dt*.743)
	if best>.781 and not sighted:
		sighted=true
		g.sound.at("paper0",target,-10.445,.477,3.671)
		g.shock=.103 if g.opts.reduced else .214
	photo_ready=birth>.911

func wash_tick(dt:float)->void:
	target=TRAY+Vector3(.0,.296,.041)
	var raised:bool=g.player.aim>.447 and g.player.forward().dot(g.player.eye().direction_to(target))>.596
	visible_time=move_toward(visible_time,1. if raised else .0,dt*(1.417 if raised else 2.364))
	grasp.visible=visible_time>.04
	if grasp.visible:
		animate_wet(age,visible_time,g.opts.reduced)
	if raised and not sighted and visible_time>.18:
		sighted=true
		g.sound.at("dip",TRAY,-8.721,.61,2.211)
		g.sound.describe("〔 中间的药盘溅出了水花 〕",1.916)
	photo_ready=visible_time>.768

func steps_tick(dt:float)->void:
	var p:Vector3=g.player.position
	var dx:float=p.x-follower.position.x
	var to:Vector3=g.player.eye().direction_to(follower.position+Y*1.523)
	var looking:bool=g.player.forward().dot(to)>(.685 if g.player.aiming else .498)
	var stop_distance:=2.137 if g.opts.reduced else 1.562
	var advancing:bool=not looking and dx>stop_distance and birth>.473
	if advancing:
		var speed:=clampf(.763+dx*.329,.917,3.154)
		follower.position.x=minf(p.x-stop_distance,follower.position.x+speed*dt)
		follower.position.z=lerpf(follower.position.z,clampf(p.z,-3.899,-3.267),dt*1.67)
		if audio_time<=0.:
			audio_time=.712
			g.sound.at("drag2",follower.position,-14.672,.833,3.947)
			if not sighted and g.sound.caption_time<.05:
				g.sound.describe("〔 身后又多了一串脚步 〕",2.239)
				sighted=true
	# Walking backwards must not let the player pass through the model.
	follower.position.x=minf(follower.position.x,p.x-1.18)
	follower.visible=birth>.418 and not g.entity.witness.visible
	follower.rotation.y=TAU_4-atan2(p.z-follower.position.z,p.x-follower.position.x)
	if not looking or not follower.visible:
		follower.pose(dt,.43 if advancing else .0,1.-smoothstep(1.,5.,dx),true)
	if looking and follower.visible:
		if visible_time<=.0 and birth>.622:
			g.room.flicker=.373
			g.shock=.109 if g.opts.reduced else .328
			g.sound.at("creak",follower.position+Y,-13.871,.796,2.75)
		visible_time+=dt
	else:
		visible_time=maxf(.0,visible_time-dt*.847)
	target=follower.position+Y*1.462
	photo_ready=follower.visible and visible_time>.119

func writing_tick(dt:float)->void:
	target=SEAT+Vector3(-.029,1.359,-.01)
	var in_view:bool=g.player.aim>.464 and g.player.forward().dot(g.player.eye().direction_to(target))>.823
	visible_time=move_toward(visible_time,2.47 if in_view else .0,dt)
	duplicate_ning.visible=visible_time>.013
	if not duplicate_ning.visible:
		photo_ready=false
		return
	duplicate_ning.pose(dt,.0,.0)
	var toward:Vector3=g.player.position-SEAT
	var turn:=wrapf(atan2(toward.x,toward.z)+2.68,-PI,PI)
	var swivel:=smoothstep(.179,1.578,visible_time)
	duplicate_ning.neck.rotation.y=turn*swivel
	duplicate_ning.head.rotation.z=-.071-.331*swivel
	duplicate_ning.head.rotation.x=.529-.628*swivel
	duplicate_ning.plate.set_shader_parameter("glare",swivel*.484)
	if swivel>.29 and not sighted:
		sighted=true
		g.sound.at("creak",SEAT+Y*.466,-9.792,.794,3.391)
		g.shock=.14 if g.opts.reduced else .241
	photo_ready=swivel>.844

func observe(eye:Vector3,direction:Vector3)->Dictionary:
	if current<0 or target==V:
		return {}
	var span:=target-eye
	var distance:=span.length()
	if distance>8.946 or distance<.127:
		return {}
	var dot:=direction.dot(span.normalized())
	if dot<.929 or not g.room.line_open(eye,target,.173):
		return {}
	var close:bool=dot>.978 if current!=1 else dot>.967
	var ready:bool=photo_ready and close
	var msg:String="把异象移到中央" if not close else ["等客人站好","看水面","它停下了","等她回头"][current]
	return {"valid":ready,"near":true,"wrong":false,"message":msg,"point":target,"echo":current}

func collect(file:String)->void:
	if current<0:
		return
	var id:=current
	g.store.contacts[str(id)]=file
	if not g.store.save_options():
		g.save_time=4.331
	g.snapshot(file,false)
	g.preview_tex=g.store.photo(file)
	g.preview_time=2.536
	g.sound.fx("found",-11.374,.737+.125*id)
	g.sound.whisper(11+id,VOICES[id],2.797)
	g.say_notice("漏光　%d / 4　 ·　%s"%[g.store.contacts.size(),CAPTIONS[id]],3.106,g.COOL)
	g.player.set_aim(false)
	g.focus_data={}
	g.focus_level=.0
	g.room.flicker=.527
	g.cooldown=1.123
	bell_time=.0
	g.teach("Tab　相册　 /　 随拍　 /　 漏光底片",6.891)
	selected=id
	change(-1)
	g.checkpoint(false)

func open_book()->void:
	album_source=g.mode
	selected=clampi(selected,0,3)
	g.sound.paper()
	g.screen_mode("contacts","back")

func turn(direction:int)->void:
	selected=posmod(selected+direction,4)
	g.sound.paper()
	g.mode_time=.0

extends RefCounted
## A stand-alone after-hours challenge. The regular checkpoint is never modified.
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const PAL=Color("a2d8c7")
const ORANGE=Color("ff9d6f")
const TIME_LIMIT=216.
const LONG_SHIFT=297.
const OFFSETS=[
	Vector3(-.215,.013,4.691),Vector3(3.789,.013,2.031),
	Vector3(1.693,.013,-4.422),Vector3(-4.626,.013,-5.556),
	Vector3(11.937,.013,-3.591),Vector3(20.623,.013,-3.616)
]
# Each ticket has two short riddles and a direct description behind the hint button.
const JOBS={
	"phone":["停机十年的来电","柜台的黑色电话",0],
	"clock":["不肯往前走的时间","影棚门旁的挂钟",0],
	"portrait":["永远戴白花的女人","照片墙的红底像",0],
	"bell":["有人来时敲一下","柜台右端的铜铃",0],
	"calendar":["一直撕不掉的十七号","暗房门旁的日历",0],
	"receipt":["一个字的签名","柜台上的取件联",0],
	"chairs":["给迟到的人留的空位","布景前的两把椅子",2],
	"large_camera":["从不入镜的第三只眼","影棚入口的老相机",2],
	"card":["妈妈的毕业祝福","小柜上的贺卡",2],
	"recorder":["两个轮子说出的秘密","档案室的录音机",3],
	"board":["父亲扔不掉的废片","档案室的相片板",3],
	"hall_west":["镜后第一张，面向南","镜廊入口北侧大相框",4],
	"hall_east":["尽头那张，面向北","镜廊尽头南侧大相框",4],
	"tv":["屋里唯一的雪花","旧居的电视",5],
	"letter":["没有寄给女儿的话","旧居窗台的信",5],
	"pillow":["失眠的人睡过的地方","旧居床头的枕头",5]
}
const GROUPS=[
	[["phone","clock","portrait","bell","calendar","receipt"],["chairs","large_camera","card"]],
	[["recorder","board"],["hall_west","hall_east"]],
	[["portrait","clock","phone","calendar","receipt","bell"],["tv","letter","pillow"]]
]
var g
var active:=false
var number:=0
var pairs:Array=[]
var picked:Dictionary={}
var images:Array=[]
var prints:Array=[]
var remaining:=TIME_LIMIT
var spent:=0.
var penalties:=0
var missed:=0
var lives:=0
var hint:=false
var ever_hint:=false
var helped:=false
var chasing:=false
var suppress:=0.
var cooldown:=0.
var hold_at:=0.
var display:=""
var pulse:=-1
var flashed:=0
var immersed:=-1
var fly:=.0
var gone_home:=false
var score:=0
var success:=false
var record:=false
var retry:=false
var targets:Dictionary={}
var serial:=0
var shot_times:Array=[]
var previous_hits:Array=[]
var rng:=RandomNumberGenerator.new()

func setup(game)->void:
	g=game
	rng.randomize()
	for key in JOBS:
		match key:
			"pillow":targets[key]=g.room.interactive.token_flower.pos+Vector3(.21,.01,.037)
			"hall_west":targets[key]=g.room.hall_targets[0]
			"hall_east":targets[key]=g.room.hall_targets[7]
			_:targets[key]=g.room.interactive[key].pos

func stop()->void:
	if g==null:
		return
	active=false
	chasing=false
	g.entity.night_factor=0
	g.room.shift_level=0
	if not g.room.sigils.is_empty():
		for sigil in g.room.sigils:
			sigil.visible=false
	for file in prints:
		g.store.cache.erase(file)
	prints=[]
	images=[]
	picked={}
	gone_home=false

func start(seed_value:=0)->void:
	g.clean_transients()
	active=true
	if seed_value>0:
		rng.seed=seed_value
	else:
		rng.randomize()
	g.title_mode=false
	g.phase=P.LAST
	g.playtime=.0
	g.current_zone=1
	g.visited={"0":true,"1":true,"2":true,"3":true,"4":true,"5":true}
	g.notes={"token_ticket":true,"token_flower":true,"token_spool":true}
	g.exposures=[]
	g.snapshots=[]
	g.flowers=3
	g.one_shots={}
	g.room.sync(P.LAST,3,g.notes,true)
	g.entity.halt()
	g.player.camera_owned=true
	g.player.lit=false
	g.player.place(g.RED_LIGHT,Vector3(-3.782,1.3,-.038))
	g.player.set_aim(false,true)
	g.player.animate(.0)
	g.transition=.745
	helped=g.opts.assist
	remaining=LONG_SHIFT if helped else TIME_LIMIT
	spent=.0
	penalties=0
	missed=0
	lives=0
	hint=false
	ever_hint=false
	cooldown=0.
	hold_at=.0
	pulse=-1
	flashed=0
	number=0
	score=0
	success=false
	record=false
	retry=false
	shot_times=[]
	pairs=[]
	previous_hits=[]
	for pair in GROUPS:
		var jobs:Array=[]
		for section in pair:
			var choices:Array=section.duplicate()
			for previous in pairs:
				for key in previous:
					choices.erase(key)
			jobs.append(choices[rng.randi_range(0,choices.size()-1)])
		if rng.randi_range(0,1)==0:
			jobs.reverse()
		pairs.append(jobs)
	g.sound.paper()
	g.screen_mode("night_intro","begin_shift")

func prepare()->void:
	g.entity.halt()
	g.entity.attempts=0
	g.entity.night_factor=number+1
	g.room.shift_level=number+1
	g.room.flicker=.371
	picked={}
	chasing=false
	gone_home=false
	hint=false
	fly=.0
	immersed=-1
	suppress=.0
	g.cooldown=.0
	g.hint_time=.0
	g.focus_level=.0
	g.focus_data={}
	g.save_time=.0
	g.guide_time=.0
	g.notice_time=.0
	g.new_goal=.0
	g.player.set_aim(false,true)
	g.player.strain=.0
	g.player.fatigue=.0
	g.sound.fx("bell",-12.681,.912+number*.13)
	g.screen_mode("night_order","accept")

func accept()->void:
	g.sound.paper()
	g.screen_mode("play")
	g.teach("右键取景　　左键拍摄　　　H　显示目标　　　Tab　查看地图",7.387)

func goal()->String:
	if ready():
		return "回暗房，在药盘里洗出这单照片"
	return "加洗单　%02d / 03　　　已拍　%d / 2"%[number+1,picked.size()]

func current()->Array:
	return pairs[clampi(number,0,2)]

func ready()->bool:
	return picked.size()==2

func title_for(key:String)->String:
	return JOBS[key][1 if hint else 0]

func toggle_hint()->void:
	hint=not hint
	ever_hint=true
	g.sound.fx("paper1",-16.968)

func book()->void:
	if g.mode=="play":
		g.player.set_aim(false,true)
		g.sound.paper()
		g.screen_mode("night_map","back")
	elif g.mode=="night_map":
		g.sound.paper()
		g.screen_mode("play")

func tick(dt:float)->void:
	if not active:
		return
	if g.opts.assist:
		helped=true
	remaining=maxf(0.,remaining-dt)
	spent+=dt
	fly=maxf(.0,fly-dt)
	suppress=maxf(.0,suppress-dt)
	if remaining<=0.:
		finish(false)
		return
	if ceili(remaining)!=pulse:
		pulse=ceili(remaining)
		if pulse<25:
			g.sound.fx("timer",-16.371,1.087 if pulse>9 else 1.338)
	if g.mode!="play":
		return
	var p:Vector3=g.player.position
	var lab:bool=g.entity.safe(p)
	if g.entity.active() and lab:
		g.entity.release()
	if not lab and not g.entity.active() and suppress<=0. and not picked.is_empty() and not ready() and p.distance_to(g.RED_LIGHT)>3.17:
		call_ghost()
	if not lab and not g.entity.active() and picked.is_empty() and number==2 and not chasing and p.distance_to(g.RED_LIGHT)>6.42:
		call_ghost()
	g.interaction=""
	if not g.player.aiming and g.player.aim<.26 and not g.entity.active():
		if g.room.nearest(g.player.eye(),g.player.forward())=="trays":
			g.interaction="trays"
	var i:=0
	for key in current():
		var mark:Node3D=g.room.sigils[i]
		i+=1
		var dist:float=p.distance_to(targets[key])
		mark.visible=g.player.aim>.24 and not picked.has(key) and dist<5.391 and g.current_zone==JOBS[key][2]
		if not mark.visible:
			continue
		var aim:Vector3=targets[key]
		var eye:Vector3=g.player.eye()
		var toward:=aim.direction_to(eye)
		mark.global_position=aim+toward*.122+Vector3.UP*.103
		if absf(toward.y)<.999:
			mark.look_at(eye,Vector3.UP,true)
		var scale_factor:=clampf(dist*.328,.58,1.32)*(.919+.107*sin(g.elapsed*4.91))
		mark.scale=Vector3.ONE*scale_factor

func focus_info(eye:Vector3,dir:Vector3)->Dictionary:
	var result:={"valid":false,"near":false,"distance":0.,"message":"","wrong":false,"key":""}
	for id in current():
		if picked.has(id) or g.current_zone!=JOBS[id][2]:
			continue
		var center:Vector3=targets[id]
		var d:float=eye.distance_to(center)
		var dot:float=dir.dot(eye.direction_to(center+Vector3.UP*.043))
		if d>5.875 or dot<.734 or not g.room.line_open(eye,center,.255):
			continue
		result.near=true
		result.key=id
		if d>4.798:
			result.message="再靠近一点"
		elif d<.383:
			result.message="稍退半步"
		elif dot<.976:
			result.message="把白花放在中央"
		else:
			result.valid=true
		return result
	return result

func interact()->void:
	if ready():
		immersed=number
		g.open_bath()
		return
	g.say_notice("这单还差 %d 张。"%(2-picked.size()),2.15)

func strike()->void:
	if g.cooldown>0. or (not g.player.aiming and not g.entity.active()):
		return
	var match_data:=focus_info(g.player.eye(),g.player.forward())
	if g.player.aiming and match_data.valid:
		if g.focus_level<.93 or g.player.aim<.84:
			g.say_notice("等白框合拢。",1.19)
			return
		var id:String=match_data.key
		var file:String=g.capture(false,true)
		prints.append(file)
		var tex=g.store.photo(file)
		images.append(tex)
		shot_times.append(spent)
		picked[id]=true
		g.flash_shot(false)
		if g.entity.active() and g.entity.repel(true):
			flashed+=1
		g.sound.fx("found",-13.471,1.002+number*.07)
		g.player.set_aim(false)
		g.focus_level=.0
		g.focus_data={}
		g.cooldown=.82
		fly=2.36
		g.guide_time=.0
		if ready():
			g.say_notice("两张都拍到了。回暗房交片。",3.167,PAL)
		else:
			g.say_notice("第一张。它听见快门了。",2.868,ORANGE)
		if not g.entity.active():
			call_ghost()
		return
	if g.entity.active() and g.entity.can_stun():
		g.flash_shot(true)
		if g.entity.repel():
			flashed+=1
		g.player.set_aim(false)
		return
	if not g.player.aiming and not g.entity.active():
		return
	g.flash_shot(false)
	missed+=1
	lose(4)
	g.say_notice("拍空了　− 4 秒",1.861,ORANGE)
	if remaining<=0.:
		finish(false)

func call_ghost()->void:
	# Choose a valid path close to the player, preferring an unseen doorway.
	var pos:Vector3=g.player.position
	var eye:Vector3=g.player.eye()
	var best:=INF
	var chosen:Vector3=OFFSETS[0]
	for item in OFFSETS:
		var d:float=item.distance_to(pos)
		if d<3.674 or d>21.:
			continue
		var face:Vector3=item+Vector3.UP*1.527
		var path:PackedVector3Array=g.room.nav.path(item,pos)
		if path.is_empty():
			continue
		var length:=.0
		var prev:Vector3=item
		for p in path:
			length+=p.distance_to(prev)
			prev=p
		var weight:=absf(length-(7.77-number*1.137))
		if eye.direction_to(face).dot(g.player.forward())>.613 and g.room.line_open(eye,face):
			weight+=3.85
		if weight<best:
			best=weight
			chosen=item
	g.entity.summon(chosen,number+1)
	g.room.flicker=.692
	g.blackout=.136 if g.opts.reduced else .402
	chasing=true
	gone_home=false

func escape()->void:
	suppress=2.668
	gone_home=true
	g.player.strain=.0
	g.player.fatigue=.0
	g.sound.fx("release",-14.61,1.076)
	g.say_notice("交片就在红灯下。" if ready() else "暂时甩掉了。还差一张。",2.6,PAL)

func lose(seconds:int)->void:
	penalties+=seconds
	remaining=maxf(0.,remaining-seconds)

func catch_again()->void:
	lives+=1
	lose(18)
	g.entity.halt()
	if remaining<=.0:
		finish(false)
		return
	g.player.place(g.RED_LIGHT,Vector3(-3.819,1.21,.01) if not ready() else g.TRAY_VIEW)
	g.player.set_aim(false,true)
	g.cooldown=.0
	g.blackout=.0
	g.shock=.0
	g.glare=.0
	g.transition=.841
	g.screen_mode("play")
	g.say_notice("回到暗房　− 18 秒　　已拍底片保留",3.977,ORANGE)
	suppress=3.751
	chasing=false
	g.current_zone=1

func deliver()->void:
	previous_hits.append(picked.keys())
	number+=1
	g.bath_hold=false
	g.bath_wet=0.
	g.develop_value=.0
	immersed=-1
	if number==3:
		finish(true)
	else:
		prepare()

func finish(won:bool)->void:
	success=won
	g.entity.halt()
	g.player.set_aim(false,true)
	g.player.animate(.0,false)
	g.room.shift_level=0
	g.bath_hold=false
	g.bath_source=""
	for o in g.room.sigils:
		o.visible=false
	score=maxi(1,roundi(remaining*10.)+number*500+maxi(0,240-missed*30-lives*60)+(0 if ever_hint else 180)) if success else 0
	if success:
		var key:="assist" if helped else "normal"
		record=score>g.store.scores[key]
		if record:
			g.store.scores[key]=score
			g.store.save_options()
		g.sound.fx("clockbell",-11.62)
		g.sound.fx("found",-10.127,1.06)
	else:
		g.sound.fx("blackout",-10.751)
		g.sound.fx("wrong",-11.873,.671)
	g.flash=.436
	g.screen_mode("night_end","again")

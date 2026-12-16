extends "res://scripts/stage.gd"
## The story changes only at completed interactions, photographs and puzzles.
## Mid-chase saves always return to a fair starting position with a fresh flash.
const RED_LIGHT=Vector3(-4.251,.011,-2.108)
const TV_FLOOR=Vector3(21.201,.013,-3.553)
const HOME_FLOOR=Vector3(16.351,.01,-3.685)
const FIRST_FLOOR=Vector3(2.672,.012,3.866)
const TRAY_VIEW=Vector3(-4.231,1.039,-3.133)
const BACK_VIEW=Vector3(1.707,1.254,-5.244)
const WELCOME="W A S D　移动　　　鼠标　环顾　　　E　交互　　　F　手电　　　H　提示"

func clean_transients()->void:
	directions.clear()
	deck.close()
	press.reset()
	outro.reset()
	pieces.reset()
	other.reset()
	echoes.clear_stage()
	callback.stop()
	street.stop()
	night.stop()
	flash=0.
	shock=0.
	shut=0.
	glare=0.
	blackout=0.
	title_disturbance=0.
	notice_time=0.
	zone_time=0.
	guide_time=0.
	save_time=0.
	hint_time=0.
	new_goal=0.
	preview_time=0.
	cooldown=0.
	preview_tex=null
	countdown=0.
	focus_data.clear()
	focus_level=0.
	interaction=""
	bath_hold=false
	bath_error=""
	bath_recover=0.
	bath_wet=0.
	develop_value=.0
	settings_tab=0
	puzzle_error=0.
	from_album=false
	ending=-1
	replay=false
	page=0
	elapsed_step=.0
	autosave=0.
	lightning_at=rng.randf_range(13.,28.)
	bad_weather=.0
	room.bad_contact=0.
	room.flicker=0.
	room.bolt=0.
	room.recorder_on=false
	room.listening=false
	room.lifted=0.
	room.phone_ring=0.
	room.mute_tv=false
	player.camera_owned=false
	player.lit=false
	player.torch.visible=false
	player.flash.visible=false
	player.flash_duration=.0
	player.air=.0
	player.running=false
	player.focused=false
	player.set_aim(false,true)
	entity.halt()
	clicks=0
	moon_timer=0.
	sound.stop_all()

func title()->void:
	clean_transients()
	sound.pause_dialogue(false)
	title_mode=true
	phase=P.PHONE
	room.sync(P.PHONE,0,{},true)
	player.place(Player.START,Player.START_TARGET)
	player.animate(.0,false)
	cover_camera()
	transition=1.
	screen_mode("title")

func new_session()->void:
	clean_transients()
	title_mode=false
	phase=P.PHONE
	playtime=0.
	flowers=0
	notes={}
	exposures=[]
	snapshots=[]
	current_zone=0
	visited={"0":true}
	one_shots={}
	saved_sanctuary=false
	entity.attempts=0
	store.cache.clear()
	room.sync(phase,flowers,notes,true)
	street.first()
	checkpoint(false)

func finish_intro()->void:
	if street.active:
		street.control()

func enter_shop()->void:
	street.stop()
	if not headless:other.build()
	for key in ["first_lock","answer_the_glass","in_window"]:
		one_shots.erase(key)
	player.place(Player.START,Player.START_TARGET)
	player.lit=false
	player.set_aim(false,true)
	screen_mode("play")
	player.animate(.0)
	current_zone=0
	elapsed_step=.0
	transition=1.
	hint_time=.0
	new_goal=9.26
	teach(WELCOME,8.1)
	say_notice("这部电话……明明已经停了十年。",3.35)
	sound.fx("slam",-14.739,.784)
	sound.ring_cool=.12
	checkpoint(false)

func anchor()->Array:
	if saved_sanctuary and Story.bath(phase):
		return [RED_LIGHT,TRAY_VIEW]
	match phase:
		P.PHONE:return [Player.START,Player.START_TARGET]
		P.CAMERA:return [Vector3(-1.136,.013,4.272),room.interactive.camera.pos]
		P.PORTRAIT:return [Vector3(-2.686,.01,4.272),Story.TARGETS[0]]
		P.FIRST_BATH:return [FIRST_FLOOR,Vector3(-1.122,1.287,.796)]
		P.CLOCK,P.LOCK:return [RED_LIGHT,Vector3(-3.71,1.143,-.01)]
		P.STUDIO:return [Vector3(4.179,.014,1.67),Vector3(1.81,1.387,-.156)]
		P.SECOND_BATH:return [Story.BRASS_X+Vector3.UP*.012,Story.TARGETS[1]]
		P.TAPE:return [Vector3(-.824,.014,-5.366),room.interactive.recorder.pos]
		P.MIRROR:return [Vector3(-4.276,.014,-5.843),Vector3(-1.927,1.39,-5.322)]
		P.HALL:
			if flowers>0:
				return [Vector3(7.923+float(flowers-1)*4.02,.01,-3.598),Vector3(18.151,1.49,-3.633)]
			return [Vector3(3.371,.014,-3.592),Vector3(17.27,1.493,-3.592)]
		P.TUNING:return [HOME_FLOOR,Story.TARGETS[2]]
		P.TV:return [TV_FLOOR,Story.TARGETS[2]]
		P.THIRD_BATH:return [TV_FLOOR,Story.TARGETS[2]]
		P.LAST,P.TIMER:return [Vector3(.877,.012,-1.108),room.interactive.large_camera.pos]
	return [Player.START,Player.START_TARGET]

func checkpoint(feedback:=true)->void:
	if night.active or callback.active or title_mode or phase==P.TIMER or replay or mode in ["ending","death","proof"]:
		return
	var p:Vector3=player.position
	var data:={"phase":phase,"flowers":flowers,"notes":notes,"seconds":playtime,"safe":saved_sanctuary,
		"snapshots":snapshots,"exposures":exposures,"visited":visited,"events":one_shots,
		"torch":player.lit,"here":[p.x,p.z,player.yaw,player.pitch]}
	if entity.active() or (phase in [P.SECOND_BATH,P.THIRD_BATH] and not saved_sanctuary):
		data.erase("here")
	if street.active:
		data.street=street.step
	if not store.save_game(data):
		# A read-only installation still gets an in-memory retry for this run.
		store.checkpoint=data.duplicate(true)
		save_time=4.
	elif not store.can_write:
		save_time=4.
	elif feedback:
		save_time=1.862
	autosave=0.

func restore_session(restart_node:=false,from_ending:=false)->void:
	if not store.has_save():
		new_session()
		return
	var data:Dictionary=store.checkpoint.duplicate(true)
	clean_transients()
	title_mode=false
	phase=int(data.phase)
	flowers=int(data.flowers)
	notes=data.notes
	exposures=data.exposures
	snapshots=data.snapshots
	visited=data.get("visited",{"0":true})
	one_shots=data.get("events",{})
	playtime=float(data.get("seconds",0.))
	saved_sanctuary=data.get("safe",false)
	player.camera_owned=phase>=P.PORTRAIT
	player.lit=data.get("torch",false)
	room.sync(phase,flowers,notes,true)
	if int(data.get("street",0))>0:
		var saved_here:Array=[] if restart_node else data.get("here",[])
		street.resume(int(data.street),saved_here,player.lit)
		return
	var home:=anchor()
	var at:Vector3=home[0]
	var target:Vector3=home[1]
	var here:Array=data.get("here",[])
	if not restart_node and not from_ending and here.size()==4:
		var point:=Vector3(float(here[0]),.01,float(here[1]))
		var facing:=Vector3.FORWARD.rotated(Vector3.RIGHT,clampf(here[3],-1.4,1.38)).rotated(Vector3.UP,here[2])
		if point.is_finite() and facing.is_finite() and room.nav.clear(room.nav.closest(point)) and not room.nav.path(point,at).is_empty():
			var flat:Vector2=room.nav.grid.get_point_position(room.nav.closest(point))
			if Vector2(point.x,point.z).distance_to(flat)<.158:
				at=point
				target=point+Vector3.UP*Player.HEIGHT+facing
	player.place(at,target)
	player.set_aim(false,true)
	player.animate(.0)
	current_zone=Story.room(at)
	if not saved_sanctuary:
		entity.sync(phase,false)
	if phase==P.FIRST_BATH:
		pieces.begin_wave(true)
	other.mount_print()
	screen_mode("play")
	new_goal=7.45
	transition=.953
	if store.recovered.has("last"):
		say_notice("上次的存档不完整，已从备份恢复。",5.57,AMBER)
	if phase==P.PHONE:
		teach(WELCOME,12.)
	elif entity.active():
		teach("Shift　跑向暗房　　　对准它按左键　闪光　　　Tab　地图",9.)
	elif phase==P.PORTRAIT:
		teach("右键　举起相机　　　左键　拍摄　　　滚轮　变焦　　　Tab　相册",9.)
	elif from_ending:
		teach("可以重拍，也可以回来寻找遗漏的旧物。",5.)
	else:
		teach("Tab　相册和地图　　　H　提示　　　Esc　暂停",6.)

func advance(step_id:int)->void:
	echoes.clear_stage()
	directions.clear()
	phase=step_id
	saved_sanctuary=false
	elapsed_step=.0
	interaction=""
	focus_level=.0
	focus_data={}
	hint_time=.0
	guide_time=.0
	notice_time=.0
	preview_time=.0
	zone_time=.0
	new_goal=8.3 if step_id!=P.TIMER else .0
	player.camera_owned=phase>=P.PORTRAIT
	player.set_aim(false)
	room.sync(phase,flowers,notes)
	entity.sync(phase)
	match phase:
		P.CAMERA:
			sound.fx("hangup",-11.08)
		P.PORTRAIT:
			sound.fx("pickup",-9.74)
			teach("右键　举起相机　　　左键　拍摄　　　滚轮　变焦　　　Tab　相册",14.)
			room.flicker=.61
		P.FIRST_BATH:
			pieces.begin_wave()
			sound.fx("found",-10.23,.912)
			room.flicker=.736
			teach("Shift　奔跑　　　Tab　相册和地图　　　H　提示",8.31)
		P.CLOCK:
			room.flicker=.342
		P.STUDIO:
			sound.at("curtain",Vector3(1.82,1.31,-.054),-9.1,.84,5.04)
			sound.fx("clockbell",-9.7)
			room.bolt=.36 if opts.reduced else .87
			say_notice("影棚的红帘自己拉开了。",3.486)
		P.SECOND_BATH,P.THIRD_BATH:
			entity.attempts=0
			teach("Shift　跑向暗房　　　对准它按左键　闪光　　　Tab　地图",11.)
			sound.fx("blackout",-10.27,.812)
			blackout=.31 if opts.reduced else .779
			room.flicker=.745
			cooldown=.672
			if phase==P.THIRD_BATH:
				room.mute_tv=true
				sound.fx("static_burst",-11.47)
		P.LOCK:
			teach("靠近底片索引按 E 记录　　　Tab　查看手记",8.913)
		P.TAPE:
			sound.fx("unlock",-8.1)
			sound.at("creak",room.interactive.records.pos,-12.7,.869)
		P.MIRROR:
			room.flicker=.62
			sound.fx("tape_on",-10.912,.823)
			sound.at("knock",Story.HAND_PRINT,-7.2,.711,9.721)
			sound.describe("〔 影棚里响起敲玻璃的声音 〕",3.16)
			teach("影棚那面镜子上，慢慢浮出了一只手印。",6.711)
		P.HALL:
			pieces.mirror()
			room.palm_cracked=1.
			sound.fx("glass",-9.7,.763)
			sound.at("creak",room.interactive.secret.pos,-8.8,.82,5.1)
			sound.at("slam",room.interactive.mirror.pos,-11.,.56,4.21)
			room.flicker=.868
			if not opts.reduced:
				blackout=.872
			say_notice("镜子移开了，档案室通往暗房的门也开了。",4.38)
		P.TUNING:
			sound.at("creak",room.interactive.home.pos,-8.836,.701)
			sound.fx("unlock",-13.666,.898)
			teach("门开了。放下相机，走进旧居。",5.468)
		P.TV:
			sound.fx("found",-12.167,.856)
			say_notice("重影合上了。看看相机里有什么。",3.793)
		P.LAST:
			teach("老相机还在影棚里。打开相册，看看有没有遗漏的旧物。",9.82)
		P.TIMER:
			sound.fx("lever",-8.5)
			countdown=10.
			player.strain=.0
			player.fatigue=.0
			room.flicker=.0
			save_time=0.
			teach("沿地毯跑向两把椅子之间。",4.)
	if phase!=P.TIMER:
		checkpoint()

func go_safe()->void:
	if entity.main.visible:
		pieces.spray(entity.main.global_position+Vector3.UP*.96,1.913,true)
	if night.active:
		night.escape()
		return
	if phase not in [P.SECOND_BATH,P.THIRD_BATH]:
		return
	saved_sanctuary=true
	sound.fx("release",-11.827,.888)
	blackout=0.
	player.strain=.0
	player.fatigue=.0
	guide_time=.0
	current_zone=1
	say_notice("红灯亮着。它进不来。",3.196,COOL)
	new_goal=5.373
	checkpoint()

func caught()->void:
	if mode!="play":
		return
	death_from=player.head.global_transform
	player.set_aim(false,true)
	player.lit=false
	player.animate(.0,false)
	guide_time=.0
	screen_mode("death")
	sound.voice.stop()
	sound.fx("scare",-7.21,.91)
	sound.fx("slam",-11.4,.732)
	player.rumble=1.
	shock=.46 if opts.reduced else 1.
	glare=.74

func talk(tape:bool,recall:=false)->void:
	from_album=recall
	reel=tape
	lines=Story.TAPE_LINES if tape else Story.PHONE_LINES
	line_index=0
	line_elapsed=.0
	room.recorder_on=tape and not recall
	room.listening=not tape and not recall
	room.phone_ring=.0
	sound.phone.stop()
	sound.fx("tape_on" if tape else "pickup",-11.127)
	player.set_aim(false,true)
	line_from=player.head.global_transform
	var mark:Vector3=room.interactive.recorder.pos if tape else room.interactive.phone.pos
	var base:Vector3=line_from.origin
	var offset:=Vector3(.0,.113,.0) if tape else Vector3(.0,.097,.0)
	var dir:Vector3=base.direction_to(mark+offset)
	var d:=clampf(base.distance_to(mark)-.84,0.,.441)
	var origin:Vector3=base+dir*d
	line_target=Transform3D(Basis.looking_at(dir,Vector3.UP),origin)
	if recall:
		line_target=line_from
	screen_mode("dialogue")
	sound.say(lines[0][3])

func next_line(skip:=false)->void:
	line_index+=1
	line_elapsed=.0
	if line_index<lines.size() and not skip:
		sound.say(lines[line_index][3])
		return
	sound.voice.stop()
	if callback.active:
		callback.hangup()
		return
	room.recorder_on=false
	room.listening=false
	player.head.global_transform=line_from
	player.set_aim(false,true)
	if from_album:
		sound.fx("tape_on" if reel else "hangup",-12.537,.82)
		page=1
		screen_mode("album","note_tape" if reel else "note_call")
		from_album=false
	else:
		screen_mode("play")
		advance(P.MIRROR if reel else P.CAMERA)

func open_album(tab:int=-1)->void:
	if callback.active:
		callback.book()
		return
	if street.active:
		street.map_book()
		return
	if night.active:
		night.book()
		return
	if tab>=0:
		page=posmod(tab,4)
	elif entity.active():
		page=3
	from_album=false
	player.set_aim(false,true)
	sound.paper()
	if page==3:directions.trace()
	screen_mode("album","tab_"+str(page))

func inspect_note(id:String,recall:=false)->void:
	if not Story.NOTES.has(id):
		return
	info_key=id
	from_album=recall
	sound.paper()
	if not notes.has(id):
		notes[id]=true
		room.sync(phase,flowers,notes)
		if id in Story.KEEPSAKES:
			sound.fx("found",-10.56,1.03)
		checkpoint()
	screen_mode("info","back")

func inspect_plate(value:int,recall:=false)->void:
	if value<0 or value>=exposures.size():
		return
	from_album=recall
	photo_id=value
	other.open(value)
	sound.paper()
	screen_mode("photo","back")

func show_ending(index:int,is_replay:=false)->void:
	if is_replay and not store.endings.has(index):
		return
	echoes.clear_stage()
	replay=is_replay
	ending=index
	title_mode=false
	if not is_replay:
		if phase!=P.TIMER:
			checkpoint(false)
		store.unlock(index)
	else:
		phase=P.LAST
		room.sync(phase,3,{},true)
	screen_mode("ending","end_back" if is_replay else "end_load")
	outro.start_scene(index)

func skip_ending()->void:
	mode_time=Finale.READY_AT+.611
	sound.voice.stop()
	flash=.0
	blackout=.0
	shock=.0
	ui.queue_redraw()

func countdown_tick(dt:float)->void:
	var before:=ceili(countdown)
	countdown=maxf(.0,countdown-dt)
	if ceili(countdown)!=before:
		sound.fx("timer",-10.874,1. if countdown>=3. else 1.318)
	if countdown>0.:
		return
	if in_place():
		show_ending(2)
	else:
		advance(P.LAST)
		sound.fx("wrong",-13.18)
		say_notice("没来得及入镜。回老相机旁再试一次。",4.63,AMBER)
		guide_time=.0

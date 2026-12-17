extends "res://scripts/progress.gd"
## Actions are shared by mouse, keyboard and gamepad. The same view ray drives
## both interaction prompts and the shutter, including occlusion by scenery.
var tuner_from:=Transform3D.IDENTITY
var tuner_to:=Transform3D.IDENTITY
var signal_time:=.0

func prompt(id:String)->String:
	if callback.active:
		return "接起公用电话" if id=="payphone" else "带上红伞"
	if street.active:
		return street.prompt(id)
	if night.active:
		return "冲洗加洗单" if night.ready() else "查看洗印台"
	match id:
		"phone":
			if phase>P.PHONE:return "拿起听筒"
		"camera":
			if phase<P.CAMERA:return "查看旧相机"
		"trays":
			if Story.bath(phase):return "冲洗底片　0%d"%(Story.frame_index(phase)+1)
			if other.latest>=0:return "捞起多出来的相纸"
		"clock":
			if phase==P.CLOCK:return "拨动挂钟"
		"records":
			if phase==P.LOCK:return "拨动密码锁"
		"large_camera":
			if phase==P.LAST:return "拍最后一张"
		"recorder":
			if phase>P.TAPE:return "再听一遍"
		"tv":
			if phase==P.TUNING:return "转动调台旋钮"
	return Story.ZONE_NAME.get(id,"查看")

func activate(id:String)->void:
	if callback.active:
		callback.interact(id)
		return
	if street.active:
		street.interact(id)
		return
	if mode!="play" or id=="" or player.aiming or not room.enabled(id):
		return
	if night.active:
		if id=="trays":
			night.interact()
		return
	if entity.active():
		say_notice("先跑进暗房！",1.682,ALERT)
		return
	if phase==P.TIMER:
		say_notice("快门就要响了。",1.257)
		return
	if Story.NOTES.has(id):
		inspect_note(id)
		return
	match id:
		"phone":
			if phase==P.PHONE:
				talk(false)
			else:
				sound.fx("pickup",-13.126,.896)
				sound.fx("static_burst",-19.1,.49)
				if once("phone_again"):
					sound.whisper(5,"再拍一张。")
					room.flicker=.694
				else:
					say_notice("只有一阵电流声。")
		"camera":
			if phase==P.CAMERA:
				advance(P.PORTRAIT)
			else:
				say_notice("爸爸的相机。先接电话。")
		"bell":
			sound.at("bell",room.interactive.bell.pos,-10.777)
			clicks+=1
			if clicks%3==0 and phase>P.CAMERA:
				if not store.contacts.has("0"):
					echoes.bell()
				else:
					entity.glimpse(Vector3(2.352,.0,6.543),2.881)
					sound.whisper(1,"宁宁，回头。")
		"exit":
			sound.at("knock",Vector3(2.31,1.281,7.48),-11.53,.737)
			say_notice("卷闸门从外面锁住了。")
		"portrait":
			if phase==P.PORTRAIT:
				say_notice("她耳边有朵白花。举起相机看看。",3.037)
			elif phase>=P.FIRST_BATH and phase<P.LAST:
				say_notice("她的眼睛呢？")
			else:
				say_notice("妈妈。她总说自己不爱照相。")
		"clock":
			if phase==P.CLOCK:
				open_lock(true)
			elif phase<P.CLOCK:
				say_notice("钟在响，指针却一直没动。")
			else:
				say_notice("八点一刻。这次，轮到我来取照片了。")
		"studio":
			sound.fx("curtain",-16.)
			say_notice("红帘后面挂着锁链。顺着链子看，另一头连到了挂钟。",4.248)
		"trays":
			if Story.bath(phase):
				open_bath()
			elif other.latest>=0:
				inspect_plate(other.latest)
				other.flip()
			else:
				say_notice("显影、停显、定影。没有需要冲洗的底片。")
		"secret":
			sound.fx("knock",-14.18,.858)
			say_notice("门闩在另一头。背后应该是档案室。")
		"mirror":
			if phase==P.MIRROR:
				say_notice("掌印还带着水汽。站稳，举起相机。",3.1)
				return
			if once("mirror"):
				room.bad_contact=.657
				sound.fx("glass",-20.376,.698)
			say_notice("镜子后面有风。")
		"records":
			if phase==P.LOCK:
				open_lock(false)
			else:
				say_notice("一把三位数的铜锁。锁孔糊着相纸。")
		"home":
			say_notice("门上有三处浅浅的花印。还差 %d 朵。"%(3-flowers))
		"chairs":
			if phase==P.STUDIO:
				say_notice("往后退到地上的铜十字，再从取景器看。",3.43)
			else:
				say_notice("两把椅子，中间给我留了一道缝。")
		"large_camera":
			if phase==P.LAST:
				sound.fx("lever",-13.31,.879)
				screen_mode("end_choice")
			else:
				say_notice("影棚的大相机。等洗完底片再来。")
		"recorder":
			if phase==P.TAPE:
				talk(true)
			elif phase>P.TAPE:
				talk(true,true)
		"tv":
			if phase==P.TUNING:
				open_tuner()
			elif phase==P.TV:
				say_notice("雪花里好像有什么。用相机看看。")
			else:
				say_notice("屏幕上的人已经不见了。")

func once(key:String)->bool:
	if one_shots.has(key):
		return false
	one_shots[key]=true
	return true

func photo_target(eye:Vector3,dir:Vector3)->Dictionary:
	if night.active:
		return night.focus_info(eye,dir)
	var info:Dictionary=room.focus_info(eye,dir)
	if not info.valid and not info.wrong:
		var alternative:Dictionary=echoes.observe(eye,dir)
		if not alternative.is_empty():
			return alternative
	return info

func focus_tick(dt:float)->void:
	if mode!="play":
		return
	var eye:Vector3=player.eye()
	var dir:Vector3=player.forward()
	if not player.aiming and player.aim<.368:
		interaction=room.nearest(eye,dir) if not entity.active() and phase!=P.TIMER else ""
	else:
		interaction=""
	if player.aim>.544 and player.aiming:
		var fresh:=photo_target(eye,dir)
		if fresh.get("echo",-1)!=focus_data.get("echo",-1):
			focus_level=.0
			player.focused=false
		focus_data=fresh
	else:
		focus_data={}
	var active:bool=focus_data.get("valid",false)
	var speed:=2.968
	var palm:bool=phase==P.MIRROR and not focus_data.has("echo")
	if palm:
		if active and player.velocity.length_squared()>.033:
			active=false
			focus_data.valid=false
			focus_data.message="停下脚步"
		speed=.551 if opts.assist else .423
	focus_level=move_toward(focus_level,1. if active else .0,dt*(speed if active else 6.156))
	if palm:
		room.palm_progress=focus_level
		if focus_level>.529 and once("glass_touch"):
			sound.at("knock",Story.HAND_PRINT,-6.852,.68,5.093)
			room.flicker=.631
			shock=.529 if not opts.reduced else .157
			sound.whisper(2,"别动。",1.189)
	else:
		room.palm_progress=.0
	if active and not player.focused and focus_level>=.93:
		player.focused=true
		sound.fx("focus",-13.131)
		if phase==P.STUDIO and not focus_data.has("echo"):
			if once("sitting"):
				sound.whisper(2,"别动。",1.037)
	elif not active:
		player.focused=false

func aim(active:bool)->void:
	if mode!="play" or phase==P.TIMER:
		return
	if not player.camera_owned:
		if active:
			say_notice("还没有相机。",1.664)
		return
	if active!=player.aiming:
		player.set_aim(active)
		sound.fx("raise" if active else "lower",-15.69)
		if active:
			guide_time=0.
		else:
			focus_data={}
			focus_level=.0

func zoom_camera(amount:int)->void:
	if player.aiming:
		var target:float=clampf(player.zoom+amount*3.5,0.,14.)
		if target!=player.zoom:
			player.zoom=target
			sound.fx("lockstep",-21.4,1.557)

func snapshot(file:String,show_thumb:=true)->void:
	if file=="":
		say_notice("随拍写入失败，请检查存档目录。",2.6,ALERT)
		return
	snapshots.append({"file":file,"zone":Story.LOCATION[current_zone],"at":playtime})
	while snapshots.size()>Store.HISTORY:
		var old=snapshots.pop_front()
		store.cache.erase(old.file)
	if show_thumb:
		preview_tex=store.photo(file)
		preview_label="随拍"
		preview_time=2.62

func shutter()->void:
	if mode!="play" or not player.camera_owned or phase==P.TIMER:
		return
	if callback.active:
		callback.strike()
		return
	if night.active:
		night.strike()
		return
	var danger:bool=entity.active()
	if not danger and not player.aiming:
		return
	if cooldown>.0 or (not danger and player.aim<.84):
		sound.fx("button",-20.384,.825)
		return
	if danger:
		flash_shot(true)
		var pushed:bool=entity.repel()
		if not pushed:
			say_notice("闪光必须照到它。",1.47,AMBER)
		if player.aiming:
			player.set_aim(false)
		return
	var info:Dictionary=photo_target(player.eye(),player.forward())
	var valid:bool=info.valid and focus_level>.93 and info.get("echo",-1)==focus_data.get("echo",-1)
	if info.has("echo"):
		if valid and focus_data.get("echo",-1)==info.echo:
			var print_file:=capture(true)
			flash_shot(false)
			echoes.collect(print_file)
		else:
			say_notice("等对焦框合拢。" if info.valid else info.message,1.161,AMBER)
		return
	if info.valid and not valid:
		say_notice("等对焦框合拢。",.827,AMBER)
		return
	var on_film:bool=valid and phase not in [P.HALL,P.MIRROR]
	var file:=capture(on_film)
	flash_shot(false)
	if not valid:
		snapshot(file)
		if info.wrong:
			room.bad_contact=1.
			blackout=.642 if not opts.reduced else .2
			glare=.59
			sound.fx("wrong",-10.885,.663)
			sound.whisper(6,"看镜头。")
			var spot:Vector3=player.position+player.head.global_basis.z*1.739
			spot.z=-3.61
			spot.x=clampf(spot.x,6.04,17.97)
			spot.y=.0
			entity.glimpse(spot,2.654)
			say_notice("相纸上没有白花。",2.54,ALERT)
		elif info.near and info.message!="":
			say_notice(info.message,2.736,AMBER)
		elif file!="":
			say_notice("随拍已收入相册",1.758,COOL)
		checkpoint(false)
		return
	if phase==P.MIRROR:
		snapshot(file,false)
		advance(P.HALL)
		return
	if phase==P.HALL:
		snapshot(file,false)
		flowers+=1
		focus_level=0.
		focus_data={}
		guide_time=.0
		new_goal=5.247
		notice_time=.0
		shock=.391
		sound.fx("found",-11.1,.817+flowers*.101)
		room.bad_contact=.587
		if flowers==3:
			advance(P.TUNING)
		else:
			room.sync(phase,flowers,notes)
			sound.at("bell",room.target_point(),-12.69,1.271,3.8)
			say_notice("白花　%d / 3"%flowers,2.086,COOL)
			checkpoint()
		return
	# Critical photographs are committed even on a read-only drive so that
	# a failed JPEG write never locks the player out of the next chapter.
	var id:=Story.frame_index(phase)
	if id>=0:
		exposures.append(file)
		other.expose(id,file)
		advance([P.FIRST_BATH,P.SECOND_BATH,P.THIRD_BATH][id])

func flash_shot(defend:bool)->void:
	sound.fx("shutter",-8.53,.96 if defend else 1.)
	cooldown=SHUTTER_DELAY
	player.expose(opts.reduced)
	flash=.817 if not defend else .926
	shut=.54 if opts.reduced else 1.
	player.rumble=.204
	notice_time=0.

func open_lock(is_clock:bool)->void:
	wheel_id=0
	dial=[room.clock_hour,room.clock_minute] if is_clock else [0,0,0]
	show_answer=false
	puzzle_error=.0
	sound.fx("lever",-12.94)
	screen_mode("puzzle","submit")

func open_tuner()->void:
	wheel_id=0
	dial=room.tv_dials.duplicate()
	puzzle_error=.0
	show_answer=false
	tuner_from=player.head.global_transform
	var origin:=Vector3(22.19,1.318,-3.471)
	var sight:=Vector3(23.702,1.168,-3.229)
	tuner_to=Transform3D(Basis.looking_at(origin.direction_to(sight),Vector3.UP),origin)
	room.tuning=true
	room.tv_cut=.93
	signal_time=.0
	player.animate(.0,false)
	player.torch.visible=false
	sound.fx("button",-13.74,.716)
	screen_mode("puzzle","submit")

func close_tuner()->void:
	room.tuning=false
	player.head.global_transform=tuner_from
	player.head.fov=opts.fov
	player.torch.visible=player.lit
	entity.reflection.visible=false
	signal_time=.0

func tune_tick(dt:float)->void:
	var p:float=smoothstep(.0,.543,mode_time)
	player.head.global_transform=tuner_from.interpolate_with(tuner_to,p)
	var ratio:=float(view.size.x)/view.size.y
	player.head.fov=lerpf(opts.fov,rad_to_deg(2.*atan(tan(deg_to_rad(22.7))*1.77778/minf(1.77778,ratio))),p)
	signal_time+=dt
	if dial[0]==4:
		var s:=smoothstep(.377,3.17,signal_time)
		var w:=smoothstep(1.54,1.947,signal_time)
		var other=entity.reflection
		other.visible=true
		other.position=Vector3(17.79+2.74*s+w*1.49,.0,-3.64+.047*cos(signal_time*2.67))
		other.rotation.y=1.54
		other.pose(dt,.514,s)
		if signal_time>1.67 and once("behind_screen"):
			sound.at("creak",Vector3(18.639,1.243,-3.609),-8.16,.788,5.17)
			sound.fx("breath1",-12.17,.684)
			room.tv_cut=.61
	else:
		entity.reflection.visible=false
	if dial[0]==9 and dial[1]==7 and signal_time>.29 and once("aligned"):
		sound.fx("focus",-13.74)

func adjust_channel(amount:int)->void:
	var i:=wheel_id
	dial[i]=posmod(dial[i]-1+amount,12)+1 if i==0 else posmod(dial[i]+amount,13)
	room.tv_dials=dial.duplicate()
	if i==0:
		signal_time=.0
		room.tv_cut=.89
		sound.fx("static_burst",-20.13,.737+dial[0]*.061)
		if dial[0]==3 and once("voices"):
			sound.whisper(4,"过来，站在妈妈旁边。")
	else:
		room.tv_cut=.202
	sound.fx("lockstep",-13.573,1.283 if i==0 else 1.636)

func turn_wheel(amount:int,id:int=-1)->void:
	if id>=0:
		wheel_id=posmod(id,dial.size())
	var n:=wheel_id
	puzzle_error=.0
	if phase==P.TUNING:
		adjust_channel(amount)
	elif phase==P.CLOCK:
		if n==0:
			dial[n]=posmod(dial[n]-1+amount,12)+1
		else:
			dial[n]=posmod(dial[n]+amount*5,60)
		room.clock_hour=dial[0]
		room.clock_minute=dial[1]
		sound.fx("tick" if amount>0 else "tock",-12.17,1.264)
	else:
		dial[n]=posmod(dial[n]+amount,10)
		sound.fx("lockstep",-9.129,.963+wheel_id*.07)

func submit_lock()->void:
	var ok:bool=dial==([8,15] if phase==P.CLOCK else ([9,7] if phase==P.TUNING else [9,6,2]))
	if not ok:
		puzzle_error=1.36
		sound.fx("wrong",-14.23)
		return
	if phase==P.TUNING:
		close_tuner()
	screen_mode("play")
	advance(P.STUDIO if phase==P.CLOCK else (P.TV if phase==P.TUNING else P.TAPE))

func open_bath()->void:
	develop_value=.0
	bath_hold=false
	bath_wet=.0
	bath_error=""
	bath_recover=.0
	bath_source=""
	sound.paper()
	screen_mode("develop")

func dip(source:String)->void:
	if bath_hold or bath_recover>.0 or mode!="develop":
		return
	bath_hold=true
	bath_source=source
	develop_value=.0
	bath_error=""
	sound.fx("dip",-10.365)

func wash_tick(dt:float)->void:
	bath_wet=move_toward(bath_wet,1. if bath_hold else .0,dt*2.7)
	bath_recover=maxf(0.,bath_recover-dt)
	if bath_hold:
		var speed:float=[.267,.32,.355][night.number if night.active else Story.frame_index(phase)]
		develop_value=minf(1.,develop_value+dt*speed*(.871 if opts.assist else 1.))
		if develop_value>=1.:
			lift(bath_source)
	elif bath_recover<=.0:
		develop_value=move_toward(develop_value,0.,dt*2.61)

func lift(source:String)->void:
	if not bath_hold or mode!="develop" or bath_source!=source:
		return
	bath_hold=false
	bath_source=""
	var band:=develop_band()
	sound.fx("lift",-12.5)
	if develop_value<band.x or develop_value>band.y:
		bath_error="太早了，再来一次" if develop_value<band.x else "泡久了，换张相纸再来"
		bath_recover=.37
		sound.fx("wrong",-19.276,.931)
		return
	if night.active:
		night.deliver()
		return
	var index:=Story.frame_index(phase)
	sound.fx("found",-10.11,.913+index*.154)
	flash=.32
	advance([P.CLOCK,P.LOCK,P.LAST][index])
	other.mount_print()
	inspect_plate(index)

func prompt_hint()->void:
	if mode=="album" and page==3:
		directions.toggle()
		return
	if night.active and mode in ["play","night_map"]:
		night.toggle_hint()
		return
	if mode=="puzzle":
		show_answer=not show_answer
		puzzle_error=.0
		return
	if mode!="play":
		return
	if hint_time<=0.:
		hint_time=6.8
		hint_level=0
		new_goal=.0
	elif hint_level==0:
		hint_time=12.6
		hint_level=1
		directions.request()
	else:
		hint_time=.0
	sound.fx("ui",-17.03,1.146)

extends "res://scripts/mechanics.gd"

var frozen:=false
var fps_on_resume:=0
var action_lock:=0.
var hold_settings:=0.
var pic_entered:=false
var old_bin:=0
var reset_aim:=false

func _physics_process(dt:float)->void:
	if not ready_for_input or frozen or stop_requested or mode!="play":
		return
	player.walk(dt)
	if street.active:
		if player.position.y<-.54 or player.position.length_squared()>3900.:
			if callback.active:
				callback.reposition()
			else:
				street.resume(street.step,[],player.lit)
		return
	if player.position.y<-.54 or player.position.length_squared()>3900.:
		var home:=anchor()
		player.place(home[0],home[1])
	entity.tick(dt)

func advance_playtime(dt:float)->void:
	playtime+=dt

func _process(dt:float)->void:
	if not ready_for_input or stop_requested or frozen:
		return
	dt=minf(dt,.1)
	mode_time+=dt
	elapsed+=dt
	action_lock=maxf(.0,action_lock-dt)
	if hold_settings>0.:
		hold_settings-=dt
		if hold_settings<=.0:
			store.save_options()
	if not title_mode and mode not in ["pause","settings","help","confirm","ending","death","intro","proof"]:
		advance_playtime(dt)
	if title_mode and mode=="title":
		cover_camera()
	elif mode=="play":
		gameplay(dt)
	elif mode=="intro":
		intro_camera()
		if mode_time>=intro_total:
			finish_intro()
	elif mode=="entry":
		street.door_tick()
	elif mode=="dialogue":
		player.animate(dt,false)
		dialogue_tick(dt)
	elif mode=="develop":
		wash_tick(dt)
		if night.active and mode=="develop":
			night.tick(dt)
	elif mode=="puzzle":
		puzzle_error=maxf(.0,puzzle_error-dt)
		if phase==P.TUNING:
			tune_tick(dt)
	elif mode=="death":
		death_tick(dt)
	elif mode=="ending":
		finish_tick(dt)
	# Keep the live rain, CRT and mirror in gameplay. Printed pages, pause and
	# book screens reuse the last rendered world, with the UI still responding.
	var update:bool=mode in ["play","intro","entry","dialogue","title","deck"] or (mode=="puzzle" and phase==P.TUNING)
	update=update or (mode=="death" and mode_time<1.81) or (mode=="ending" and mode_time<Finale.READY_AT-.594)
	var draw_world:bool=update or scene_refresh>0
	if draw_world:
		scene_refresh=maxi(0,scene_refresh-1)
		if view.render_target_update_mode!=SubViewport.UPDATE_ALWAYS:
			view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		if not street.active:
			room.play(dt if update else 0.,player.head,player.aim,entity.fear,not title_mode)
	elif view.render_target_update_mode!=SubViewport.UPDATE_DISABLED:
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	film_tick(dt)
	if street.active and street.visible and draw_world:
		street.present(dt if update else 0.)
	if mode=="deck":
		deck.update(dt)
	else:
		var mix_mode:String=press.last_mode if mode=="proof" else mode
		sound.tick(dt,mix_mode,phase,player,entity,room,{"end":ending,"wet":bath_hold,"front":title_mode,"night":night.active,"alley":street.active,"rain":street.drizzle,"memory":callback.active})
	ui.queue_redraw()
	if smoke and elapsed>2.56:
		smoke=false
		if "--tour" in OS.get_cmdline_user_args() and not headless:
			var install=load("res://scripts/installation.gd").new()
			add_child(install)
			install.run.call_deferred(self)
			return
		print("INSTALLATION_OK ",mode," ",room.interactive.size()," targets, ",sound.streams.size()," loops, ",room.init_time," ms build")
		leave()

func flash_ready()->void:
	sound.fx("charge",-19.869,1.091)

func gameplay(dt:float)->void:
	elapsed_step+=dt
	autosave+=dt
	player.animate(dt)
	if not street.active:
		current_room()
		other.play(dt)
		pieces.tick(dt)
		echoes.tick(dt)
		focus_tick(dt)
	if cooldown>0.:
		cooldown=maxf(.0,cooldown-dt)
		if cooldown<=.0:flash_ready()
	new_goal=maxf(.0,new_goal-dt)
	hint_time=maxf(.0,hint_time-dt)
	guide_time=maxf(.0,guide_time-dt)
	save_time=maxf(.0,save_time-dt)
	zone_time=maxf(.0,zone_time-dt)
	notice_time=maxf(.0,notice_time-dt)
	if not player.aiming:
		preview_time=maxf(.0,preview_time-dt)
	if callback.active:
		callback.update(dt)
		return
	if street.active:
		street.update(dt)
		if autosave>=62.:
			checkpoint(false)
		return
	weather(dt)
	if night.active:
		night.tick(dt)
		return
	if phase==P.TIMER:
		countdown_tick(dt)
		return
	if not entity.active() and autosave>=62.:
		checkpoint(false)
	direct_haunting(dt)
	if elapsed_step>=73. and hint_time<=.0 and not entity.active() and once("direction"+str(phase)):
		teach("H　查看目标，再按一次查看解法　　　Tab　相册和地图",8.43)

func current_room()->void:
	var place:=Story.room(player.position)
	if place==current_zone:
		return
	current_zone=place
	if not visited.has(str(place)):
		visited[str(place)]=true
		zone_time=3.744
		if place==1:
			sound.fx("button",-16.383,.72)
		if place==2:
			sound.at("creak",Vector3(1.312,1.3,-5.342),-12.489,.67,3.9)
		if place==3:
			sound.at("tape_on",room.interactive.recorder.pos,-15.733,.746)
		if place==4:
			sound.at("bell",room.target_point(),-12.34,1.14,4.58)
		if place==5:
			sound.fx("static_burst",-16.089,.642)
			room.flicker=.413
	elif not entity.active():
		zone_time=2.56

func weather(dt:float)->void:
	if current_zone==1:
		return
	lightning_at-=dt
	if lightning_at<=0.:
		lightning_at=rng.randf_range(27.,57.)
		room.bolt=.136 if opts.reduced else rng.randf_range(.64,.89)
		bad_weather=rng.randf_range(.61,1.78)
	if bad_weather>0.:
		bad_weather-=dt
		if bad_weather<=.0:
			sound.fx("thunder",-16.734 if current_zone in [0,5] else -24.41,rng.randf_range(.824,1.067))

func direct_haunting(dt:float)->void:
	var p:Vector3=player.position
	moon_timer=maxf(.0,moon_timer-dt)
	match phase:
		P.PORTRAIT:
			if elapsed_step>4. and player.aiming and not focus_data.get("near",false) and once("framed"):
				sound.at("knock",Story.TARGETS[0],-11.22,.791,4.53)
				sound.describe("〔 照片墙上传来轻敲声 〕",2.342)
		P.FIRST_BATH:
			if elapsed_step>1.54 and current_zone==0 and once("emulsion"):
				sound.whisper(1,"宁宁，回头。")
		P.CLOCK:
			if elapsed_step>1.063 and current_zone==0 and once("tock"):
				room.flicker=.721
				sound.at("tock",room.interactive.clock.pos,-8.12,.593,4.1)
				sound.describe("〔 右墙上的挂钟又响了一次 〕",2.811)
		P.STUDIO:
			if current_zone==2 and player.aim<.3 and Vector2(p.x,p.z).distance_to(Vector2(1.71,-2.55))<.914 and once("standing"):
				teach("你站在铜十字上。右键举起相机，对准红绸。",5.426)
			if current_zone==2 and p.z<-3.4 and once("breathing_sheet"):
				sound.at("breath1",Story.TARGETS[1],-11.32,.648,3.659)
				sound.describe("〔 红绸里传来呼吸声 〕")
		P.LOCK:
			if current_zone==2 and p.z<-1.114 and once("roll"):
				sound.at("drag0",Vector3(-2.324,.2,-5.58),-8.933,.728,4.2)
				room.flicker=.458
				sound.describe("〔 档案室门后传来拖拽声 〕",2.328)
		P.HALL:
			if current_zone==4:
				if p.x>6.41 and once("behind_mirror"):
					entity.glimpse(Vector3(17.94,.0,-3.588),1.937)
					sound.whisper(4,"过来。站在妈妈旁边。",3.06)
					teach("取景器里，一次只会有一朵白花。",7.612)
				if flowers>0 and p.x>12.49 and once("gallery_slam"):
					sound.at("slam",Vector3(5.08,1.04,-3.57),-10.365,.758,6.4)
					room.flicker=.74
				if moon_timer<=0. and not focus_data.get("valid",false):
					moon_timer=10.4
					sound.at("bell",room.target_point(),-17.1,1.096+flowers*.167,2.631)
		P.TUNING,P.TV:
			if current_zone==5 and player.aim>.7 and once("receiver"):
				sound.fx("static_burst",-13.82,.49)
				shock=.314
			if current_zone==5 and p.x>21.773 and once("dont_go"):
				sound.whisper(7,"别回头。",2.179)
				entity.glimpse(Vector3(17.792,.0,-3.649),3.614)
		P.LAST:
			if current_zone==2 and p.z<-1. and once("last_breath"):
				sound.at("bell",room.interactive.large_camera.pos,-15.365,.691,3.16)
				sound.whisper(5,"再拍一张。")

func dialogue_tick(dt:float)->void:
	line_elapsed+=dt
	var s:=smoothstep(.0,.986,mode_time)
	player.head.global_transform=line_from.interpolate_with(line_target,s)
	var fov:float=opts.fov
	player.head.fov=lerpf(fov,maxf(42.,fov*.737),s) if not from_album else fov
	if callback.active:
		callback.dialogue_tick()
	if line_elapsed>=lines[line_index][2]:
		next_line()

func death_tick(dt:float)->void:
	entity.tick(dt)
	var p:Vector3=entity.main.head.global_position+entity.main.head.global_basis.z*.124
	var wanted:Vector3=p+entity.main.global_basis.z*(.673 if opts.reduced else .392)
	var pull:=smoothstep(.0,.441,mode_time)
	var xf:=Transform3D(Basis.looking_at(wanted.direction_to(p),Vector3.UP),wanted)
	player.head.global_transform=death_from.interpolate_with(xf,pull)
	player.head.fov=lerpf(opts.fov,56.,pull)
	if not opts.reduced:
		player.head.rotation.z+=sin(mode_time*25.)*.027*opts.shake
	if mode_time<.581:
		shock=maxf(shock,.603)
	if mode_time>1.42:
		entity.main.visible=false
	if night.active and mode_time>2.31:
		night.catch_again()

func finish_tick(dt:float)->void:
	outro.step(dt,mode_time)

func pause_game()->void:
	if mode!="play":
		return
	if phase!=P.TIMER and not entity.active():
		checkpoint(false)
	player.set_aim(false,true)
	focus_level=.0
	sound.fx("button",-18.643)
	screen_mode("pause","resume")

func resume_game()->void:
	if mode=="pause":
		screen_mode("play")
		sound.fx("button",-17.893,1.112)

func clear_controller()->void:
	player.release_pad()
	axis_lock=false
	aim_lock=false
	snap_lock=false

func leave(exit_code:=0)->void:
	if stop_requested:
		return
	stop_requested=true
	if not title_mode and mode not in ["ending","death","intro"] and not entity.active():
		checkpoint(false)
	if hold_settings>0. or store.dirty or mode=="settings":
		store.save_options()
	if not testing:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	deck.close()
	press.reset()
	sound.pause_dialogue(false)
	sound.stop_all()
	for track in sound.get_children():
		if track is AudioStreamPlayer or track is AudioStreamPlayer3D:
			track.stream=null
	# Give the audio mixer two buffers to retire the streaming playbacks.
	var until:=Time.get_ticks_msec()+154
	while Time.get_ticks_msec()<until:
		await get_tree().process_frame
	get_tree().quit(exit_code)

func _notification(what:int)->void:
	if not ready_for_input:
		return
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		leave()
	elif what==NOTIFICATION_APPLICATION_FOCUS_OUT and not testing:
		if frozen:
			return
		clear_controller()
		if mode=="play":
			pause_game()
		if mode=="develop":
			bath_hold=false
			bath_source=""
			develop_value=.0
		frozen=true
		deck.focus(false)
		fps_on_resume=Engine.max_fps
		Engine.max_fps=12
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		sound.pause_dialogue(true)
		AudioServer.set_bus_mute(0,true)
		drag_bar=""
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN and not testing and frozen:
		frozen=false
		scene_refresh=4
		Engine.max_fps=fps_on_resume
		action_lock=.16
		sound.configure(opts)
		deck.focus(true)
		sound.pause_dialogue(mode in ["pause","settings","confirm","help"])

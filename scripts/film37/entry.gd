extends "res://scripts/game.gd"
## The original campaign uses its own chapter and interaction tables.
## Only route actions to the new roll while it owns the scene.
const Roll=preload("res://scripts/film37/dawn.gd")
const Frame=preload("res://scripts/film37/dawn_ui.gd")
var roll=Roll.new()
var pause_hint:=0
var mechanism=preload("res://scripts/film37/shutter.gd").new()

func _init()->void:
	ui.free()
	ui=Frame.new()
	sound.free()
	sound=preload("res://scripts/film37/sound_reel.gd").new()
	store=Roll.Storage.new()
	roll.g=self

func clean_transients()->void:
	mechanism.stop()
	roll.stop_title()
	if roll.active:roll.stop()
	roll.cover_checked=false
	roll.work=""
	super.clean_transients()

func advance_playtime(dt:float)->void:
	if roll.story() and not roll.review.track(roll,dt):return
	super.advance_playtime(dt)

func dialogue_paused()->bool:
	# The post-credits recording lives on the title's clock. A menu stops
	# that clock, so it must stop the tape too, even across a focus change.
	return super.dialogue_paused() or (roll.morning and title_mode and mode!="title")

func _process(dt:float)->void:
	if ready_for_input and not stop_requested:
		Roll.Flat.Mounts.cache_photos(room.lib)
		sound.pump()
		store.finish_pending()
		if store.notify_saved and not store.exposure:
			store.notify_saved=false
			save_time=2.4 if store.can_write else 5.
	if ready_for_input and not frozen and not stop_requested and mode=="work":
		roll.work_tick(minf(dt,.1))
	super._process(dt)
	if ready_for_input and roll.active and not stop_requested:
		sound.acoustics.tick(self,minf(.1,dt))
		mechanism.tick(self,minf(.1,dt))
		sound.pursuit.update(minf(.1,dt))
	if ready_for_input and not frozen and not stop_requested:roll.title_tick(minf(dt,.1))
	if roll.active and not frozen and not stop_requested:
		roll.light_tick(minf(dt,.1) if mode in ["work","play"] else .0)

func anchor()->Array:
	return roll.anchor() if roll.active else super.anchor()

func checkpoint(feedback:=true)->void:
	if roll.active:
		roll.save(feedback)
		store.finish_pending(true)
	else:super.checkpoint(feedback)

func restore_session(restart_node:=false,from_ending:=false)->void:
	if roll.active:roll.restart(restart_node)
	else:super.restore_session(restart_node,from_ending)

func goal_text()->String:
	return roll.objective()[0] if roll.active else super.goal_text()

func chapter_text()->String:
	return roll.chapter() if roll.active else super.chapter_text()

func prompt_hint()->void:
	if roll.review.opened:return
	if mode=="pause" and roll.active:
		pause_hint=(pause_hint+1)%3
		if roll.story() and pause_hint>0:roll.review.clue(roll.stage,pause_hint+1)
		sound.paper()
	elif roll.work=="book" and roll.section==3:roll.action("trace")
	elif roll.work=="align37":roll.action("hint37")
	elif roll.active:roll.prompt_hint()
	else:super.prompt_hint()

func pause_game()->void:
	if mode=="play":
		pause_hint=0
		if roll.story() and roll.use_photo:roll.hold_picture(false)
	super.pause_game()

func aim(want:bool)->void:
	if roll.story() and mode=="play" and street.active and roll.inside_yard:return
	if roll.story() and mode=="play" and street.active and roll.stage=="rain":
		roll.hold_picture(want if opts.hold or not want else not roll.use_photo)
	else:super.aim(want)

func gameplay(dt:float)->void:
	super.gameplay(dt)
	if roll.story() and street.active and mode=="play":roll.road_tick(dt)

func finish_intro()->void:
	if roll.story():roll.finish_intro()
	else:super.finish_intro()

func enter_shop()->void:
	if roll.story():roll.enter_shop()
	else:super.enter_shop()

func next_line(skip:=false)->void:
	if roll.story():roll.next_line(skip)
	else:super.next_line(skip)

func flash_ready()->void:
	if roll.active:mechanism.ready()
	else:super.flash_ready()

func flash_shot(defend:bool)->void:
	if not roll.active:
		super.flash_shot(defend)
		return
	mechanism.press(self,defend)
	cooldown=SHUTTER_DELAY
	player.expose(opts.reduced)
	flash=.85 if not defend else .948
	shut=.51 if opts.reduced else 1.
	player.rumble=.216
	notice_time=.0

func prompt(id:String)->String:
	if roll.active:return roll.task_targets().get(id,"")
	return super.prompt(id)

func activate(id:String)->void:
	if roll.active:roll.activate(id)
	else:super.activate(id)

func focus_tick(dt:float)->void:
	if roll.active:roll.focus_tick(dt)
	else:super.focus_tick(dt)

func direct_haunting(dt:float)->void:
	if roll.active:roll.gameplay(dt)
	else:super.direct_haunting(dt)

func shutter()->void:
	if roll.active:roll.shot()
	else:super.shutter()

func open_album(tab:int=-1)->void:
	if roll.active:
		if roll.story():roll.book(tab)
		else:roll.prompt_hint()
		return
	super.open_album(tab)

func review_available()->bool:
	if roll.album.watching and not roll.album.personal:return false
	return roll.story() and (mode=="pause" or (mode=="work" and roll.work=="cardend"))

func execute(id:String)->void:
	if roll.review.opened:
		if id=="review_copy":roll.review.copy(roll)
		elif id in ["review_back","back","review37"]:roll.review.close(self)
		return
	if id=="review37" and review_available():
		roll.review.show(self)
		return
	if mode=="death" and roll.story():
		if not roll.retouch.can_retry():return
		if id=="retry_now":restore_session(true)
		elif id=="assist_retry":
			if opts.assist:title()
			else:
				opts.assist=true
				apply_settings()
				store.save_options()
				restore_session(true)
		elif id=="back":title()
		return
	if mode=="pause" and roll.active and id=="pause_hint37":prompt_hint()
	elif mode=="gallery" and id=="gallery37":roll.album.open(roll,-1,true)
	elif mode=="title" and id=="collection":
		super.execute(id)
		if roll.medals>0 and store.endings.is_empty():ui.reset_focus("gallery37")
	elif mode=="title" and id=="roll37":roll.load_menu()
	elif mode=="work":roll.action(id)
	else:super.execute(id)

func back()->void:
	if roll.review.opened:roll.review.close(self)
	elif roll.story() and mode=="death":execute("back")
	elif roll.story() and mode=="play" and roll.use_photo:roll.hold_picture(false)
	elif mode=="work":roll.action("back")
	else:super.back()

func primary(source:String)->void:
	if roll.review.opened or (review_available() and ui.action_id()=="review37"):
		execute(ui.action_id())
		return
	if roll.story() and mode=="death":
		execute("assist_retry" if ui.action_id()=="assist_retry" else "retry_now")
		return
	if mode=="work" and roll.primary():return
	super.primary(source)

func lift(source:String)->void:
	if mode=="work" and source=="mouse":roll.plate.release()
	if mode=="work" and roll.work=="align37" and source=="mouse":roll.splice_box.dragging=false
	super.lift(source)

func _input(event:InputEvent)->void:
	if ready_for_input and not frozen and not stop_requested and mode=="death" and roll.story() and event is InputEventMouseMotion:
		roll.retouch.steer(event.screen_relative*.00171)
	super._input(event)
	if not ready_for_input or frozen or stop_requested or mode!="work":return
	if roll.work=="align37":
		if event is InputEventMouseMotion and roll.splice_box.dragging:roll.splice_box.drag_to(roll,ui.action_at(ui.pointer))
		if event is InputEventJoypadMotion and event.axis==JOY_AXIS_LEFT_X and absf(event.axis_value)<.38:roll.splice_box.held=0
		if event is InputEventJoypadButton and not event.pressed and event.button_index in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:roll.splice_box.held=0
		if event is InputEventKey and not event.pressed and (event.keycode in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT] or event.physical_keycode in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]):roll.splice_box.held=0
	if event is InputEventMouseMotion and roll.plate.slip:
		roll.plate.drag(ui.point(event.position))

func key_event(event:InputEventKey)->void:
	var key:=event.keycode if event.keycode!=KEY_NONE else event.physical_keycode
	if event.pressed and not event.echo and review_available():
		if key==KEY_TAB:
			execute("review37")
			return
		if roll.review.opened and key==KEY_P:
			back()
			return
	if event.pressed and not event.echo and mode=="work" and roll.work=="cardend" and key==KEY_P:
		roll.action("receipt37")
		return
	if event.pressed and not event.echo and mode=="work" and roll.work=="kiosk37":
		if key in [KEY_BACKSPACE,KEY_KP_MULTIPLY,KEY_ASTERISK] or event.unicode==42:
			roll.action("reset37")
			return
		if key==KEY_NUMBERSIGN or event.unicode==35:
			roll.dial.press(roll,11)
			return
		if not event.alt_pressed and not event.ctrl_pressed and roll.dial.number(roll,key):return
	if event.pressed and not event.echo and mode=="work" and roll.work=="book" and key==KEY_X:
		if roll.sleeve.available(roll):roll.action("sleeve37")
		elif roll.splice_box.available(roll):roll.action("align37")
		return
	if event.pressed and not event.echo and mode=="work" and roll.work=="align37" and key==KEY_SPACE:
		roll.action("reset37")
		return
	if event.pressed and not event.echo and mode=="work" and roll.work=="rhythm" and key==KEY_SPACE:
		roll.action("tap3")
		return
	if event.pressed and mode=="work" and roll.work=="book" and key in [KEY_M,KEY_TAB] and not event.echo:
		if key==KEY_M and roll.section!=3:roll.action("tab37_3")
		else:back()
		return
	if event.pressed and mode=="work" and not event.echo and key==KEY_BACKSPACE and roll.work in ["rope37","pair","lamps","crop","double","fuse","arrange","switchboard","cuts","wheels","splice","reels","rhythm","tail","proofs","basket","zero","bind"]:
		roll.action("reset37")
		return
	super.key_event(event)

func pad_button(event:InputEventJoypadButton)->void:
	if event.pressed and event.button_index==JOY_BUTTON_Y and review_available():
		execute("review37")
		return
	if event.pressed and event.button_index==JOY_BUTTON_X and roll.review.opened:return
	if event.pressed and mode=="pause" and roll.active and event.button_index==JOY_BUTTON_X:
		prompt_hint()
		return
	if event.pressed and mode=="work" and roll.active:
		if event.button_index==JOY_BUTTON_X:
			if roll.work=="cardend":roll.action("receipt37")
			elif roll.work=="book" and roll.sleeve.available(roll):roll.action("sleeve37")
			elif roll.work=="book" and roll.splice_box.available(roll):roll.action("align37")
			else:prompt_hint()
			return
		if event.button_index==JOY_BUTTON_Y:
			if roll.work=="book":back()
			else:roll.action("reset37")
			return
	super.pad_button(event)

func menu_direction(delta:Vector2i)->void:
	if roll.review.opened:
		ui.focus_change(delta.y if delta.y!=0 else delta.x)
		return
	if mode=="work" and roll.adjust(delta):return
	super.menu_direction(delta)

func menu_scroll(step:int,p:Vector2)->void:
	if roll.review.opened:
		ui.focus_change(-step)
		return
	if mode=="work" and roll.turn(-step):return
	super.menu_scroll(step,p)

func sheet(direction:int)->void:
	if roll.review.opened:
		ui.focus_change(direction)
		return
	if mode=="work" and roll.turn(direction):return
	super.sheet(direction)


func go_safe()->void:
	if roll.story():roll.survived()
	else:super.go_safe()


func caught()->void:
	if roll.story():roll.taken()
	else:super.caught()

func death_tick(dt:float)->void:
	if roll.story():roll.death_tick(dt)
	else:super.death_tick(dt)


func current_room()->void:
	if roll.story() and roll.offsite_zone()!=-1:
		current_zone=roll.offsite_zone()
		zone_time=.0
		return
	super.current_room()

func cover_camera()->void:
	if not roll.title_camera():super.cover_camera()

func leave(exit_code:=0)->void:
	store.finish_pending(true)
	Roll.Flat.Mounts.drain()
	sound.finish_requests()
	super.leave(exit_code)

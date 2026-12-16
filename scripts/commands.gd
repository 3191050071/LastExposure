extends "res://scripts/flow.gd"
## Menu and book actions, shared by all input devices.

func confirm(key:String)->void:
	confirm_key=key
	confirm_return=mode
	screen_mode("confirm","cancel")

func back()->void:
	match mode:
		"title":confirm("quit")
		"play":
			if player.aiming:
				aim(false)
			else:
				pause_game()
		"pause":resume_game()
		"settings":
			store.save_options()
			hold_settings=.0
			screen_mode(settings_return,"settings")
		"help":screen_mode("pause","help")
		"gallery":screen_mode("title","collection")
		"deck":
			title()
			screen_mode("gallery","deck")
		"credits":screen_mode("gallery","credits")
		"proof":press.back()
		"contacts":
			sound.paper()
			screen_mode(echoes.album_source,"contacts")
		"confirm":screen_mode(confirm_return,confirm_key)
		"intro":finish_intro()
		"dialogue":next_line(true)
		"memory_book":callback.book()
		"memory_intro","memory_end":
			title()
			screen_mode("gallery","callback")
		"develop":
			bath_hold=false
			bath_source=""
			sound.paper()
			screen_mode("play")
		"puzzle":
			if phase==P.TUNING:
				close_tuner()
			screen_mode("play")
			sound.fx("button",-12.611)
		"night_intro","night_end":title()
		"night_order":
			confirm("title")
		"night_map":night.book()
		"street_map":street.map_book()
		"street_note":
			sound.paper()
			screen_mode("play")
		"info","photo":
			sound.paper()
			if from_album:
				screen_mode("album","note_"+info_key if mode=="info" else "plate_"+str(photo_id))
			else:
				screen_mode("play")
			from_album=false
		"album":
			sound.paper()
			screen_mode("play")
		"zoom":screen_mode("album","shot_"+str(snapshot_id))
		"end_choice":screen_mode("play")
		"ending":
			if replay:
				var index:=ending
				title()
				screen_mode("gallery","ending_"+str(index))
			elif mode_time>Finale.READY_AT:
				title()
			else:
				skip_ending()
		"death":
			if night.active:
				return
			if mode_time>1.5:
				title()

func execute(id:String)->void:
	if id=="":
		return
	if id=="print_page":
		press.preview()
		return
	if mode=="photo" and id=="second":
		other.flip()
		return
	if id=="contacts" and mode in ["gallery","album"]:
		echoes.open_book()
		return
	if id in ["back","cancel","end_back"]:
		back()
		return
	if mode in ["title","confirm","pause","settings","help","credits","gallery","end_choice","ending","death"]:
		sound.fx("select",-15.16)
	match mode:
		"title":
			match id:
				"continue":restore_session()
				"new":
					if store.has_save():
						confirm("new")
					else:
						new_session()
				"settings":open_settings()
				"night":
					if not store.endings.is_empty():
						night.start()
				"collection":screen_mode("gallery")
				"quit":confirm("quit")
		"pause":
			match id:
				"resume":resume_game()
				"retry","title","quit":confirm(id)
				"settings":open_settings()
				"help":screen_mode("help","back")
		"confirm":
			if id=="ok":
				match confirm_key:
					"new":new_session()
					"retry":
						if callback.active:
							callback.start(true)
						elif night.active:
							night.start()
						else:
							restore_session(true)
					"title":title()
					"quit":leave()
		"gallery":
			if id.begins_with("ending_"):
				show_ending(int(id.right(1)),true)
			elif id=="credits":
				screen_mode("credits","back")
			elif id=="deck":
				deck.open()
			elif id=="callback" and not store.endings.is_empty():
				callback.start()
			elif id=="memory_album" and store.interlude.finished:
				screen_mode("memory_end","memory_return")
		"deck":deck.action(id)
		"proof":
			if id=="stamp_page":press.save()
			elif id=="folder":press.folder()
		"memory_intro":
			if id=="memory_start":
				callback.begin_walk()
		"memory_end":
			if id=="memory_return":
				back()
			elif id=="memory_again":
				callback.start()
		"night_intro":
			if id=="begin_shift":
				night.prepare()
		"night_order":
			if id=="accept":
				night.accept()
		"night_map":
			if id=="clue":
				night.toggle_hint()
		"night_end":
			if id=="again":
				night.start()
				night.prepare()
			elif id=="end_title":
				title()
		"settings":
			if id.begins_with("group_"):
				choose_settings(int(id.right(1)))
			elif id.begins_with("opt_"):
				set_option(id.trim_prefix("opt_"),1)
			elif id=="defaults":
				store.temporary_options.clear()
				store.prefs=Store.DEFAULTS.duplicate(true)
				opts=store.prefs
				apply_settings()
				store.save_options()
		"album":
			if id=="trace" and page==3:
				directions.toggle()
			elif id.begins_with("tab_"):
				open_album(int(id.right(1)))
			elif id.begins_with("note_"):
				var key:=id.trim_prefix("note_")
				if key in ["call","tape"]:
					talk(key=="tape",true)
				else:
					inspect_note(key,true)
			elif id.begins_with("plate_"):
				inspect_plate(int(id.right(1)),true)
			elif id.begins_with("shot_") and snapshots.size()>0:
				snapshot_id=clampi(int(id.trim_prefix("shot_")),0,snapshots.size()-1)
				sound.paper()
				screen_mode("zoom")
		"contacts":
			if id in ["previous","next"]:
				echoes.turn(-1 if id=="previous" else 1)
			elif id.begins_with("contact_"):
				echoes.selected=clampi(int(id.right(1)),0,3)
				sound.paper()
				mode_time=.0
		"zoom":
			if id in ["previous","next"] and snapshots.size()>1:
				snapshot_id=posmod(snapshot_id+(-1 if id=="previous" else 1),snapshots.size())
				sound.paper()
		"puzzle":
			if id=="submit":
				submit_lock()
			elif id=="solution":
				prompt_hint()
			elif id.begins_with("wheel_") or id.begins_with("inc_") or id.begins_with("dec_"):
				turn_wheel(-1 if id.begins_with("dec_") else 1,int(id.right(1)))
		"end_choice":
			match id:
				"manual":show_ending(0)
				"expose":show_ending(1)
				"timer":
					if token_count()==3:
						checkpoint(false)
						screen_mode("play")
						advance(P.TIMER)
		"ending":
			if id=="end_load":
				restore_session(true,true)
			elif id=="end_title":
				title()
		"death":
			if night.active or mode_time<1.47:
				return
			if id=="retry_now":
				restore_session(true)
			if id=="assist_retry":
				if opts.assist:
					title()
				else:
					opts.assist=true
					apply_settings()
					store.save_options()
					restore_session(true)

func toggle_fullscreen()->void:
	store.temporary_options.erase("fullscreen")
	opts.fullscreen=not opts.fullscreen
	apply_settings()
	store.save_options()

func open_settings()->void:
	settings_return=mode
	settings_tab=0
	screen_mode("settings","opt_master")

func choose_settings(n:int)->void:
	settings_tab=posmod(n,ui.GROUPS.size())
	drag_bar=""
	var group:Array=ui.option_groups()
	ui.reset_focus("opt_"+str(group[0][0]))
	ui.queue_redraw()

func set_option(key:String,amount:int=1,normalized:float=-1.)->void:
	if not opts.has(key):
		return
	var group:Array=ui.option_groups()
	for row in group:
		if row[0]!=key:
			continue
		store.temporary_options.erase(key)
		if row.size()==2:
			opts[key]=not opts[key]
		else:
			var value:float=opts[key]+amount*row[4]
			if normalized>=0.:
				value=lerpf(row[2],row[3],clampf(normalized,.0,1.))
				if key=="quality":
					value=roundf(value)
			elif key=="quality":
				value=posmod(roundi(value),4)
			value=clampf(value,row[2],row[3])
			if key=="quality":
				opts[key]=roundi(value)
			else:
				opts[key]=snappedf(value,.001)
		apply_settings()
		hold_settings=.369
		return

func slider_at(key:String,p:Vector2,drag:=false)->bool:
	if not ui.bar_rects.has(key):
		return false
	var r:Rect2=ui.bar_rects[key]
	if drag or r.grow(12.).has_point(p):
		drag_bar=key
		var t:=clampf((p.x-r.position.x)/r.size.x,.0,1.)
		set_option(key,0,t)
		return true
	return false

func select_setting(id:String,p:Vector2)->void:
	var key:=id.trim_prefix("opt_")
	if slider_at(key,p):
		return
	if key=="quality" and p.x>=1048. and p.x<=1255.:
		set_option(key,0,clampf((p.x-1083.)/132.,.0,1.))
	else:
		set_option(key,-1 if p.x>=1263. and p.x<1349. else 1)
	sound.fx("ui",-19.33)

func cursor_button(p:Vector2)->void:
	var hit:String=ui.action_at(p)
	if mode=="develop" and hit!="back":
		dip("mouse")
	elif mode=="deck" and hit=="drag_deck":
		deck.touch(p)
	elif mode=="settings" and hit.begins_with("opt_"):
		select_setting(hit,p)
	elif mode=="ending" and mode_time<Finale.READY_AT and mode_time>.471:
		skip_ending()
	elif mode in ["info","photo"] and hit=="":
		back()
	else:
		execute(hit)

func menu_direction(delta:Vector2i)->void:
	var dx:=delta.x
	var dy:=delta.y
	var id:String=ui.action_id()
	if mode=="deck":
		if dx!=0:deck.jump(deck.position+dx*5.)
		else:deck.change(dy)
		return
	if mode=="puzzle":
		if dx!=0:
			wheel_id=posmod(wheel_id+dx,dial.size())
			sound.fx("ui",-16.18)
		else:
			turn_wheel(-dy)
		return
	if mode=="settings" and dx!=0:
		if id.begins_with("opt_"):
			set_option(id.trim_prefix("opt_"),dx)
			sound.fx("ui",-17.76)
		else:
			choose_settings(settings_tab+dx)
		return
	if mode in ["zoom","contacts"] and dx!=0:
		execute("previous" if dx<0 else "next")
		return
	if mode=="album" and dx!=0 and id.begins_with("tab_"):
		open_album(posmod(page+dx,4))
		return
	if mode=="photo" and dx!=0:
		other.flip()
		return
	ui.focus_change(dy if dy!=0 else dx)

func menu_scroll(step:int,p:Vector2)->void:
	if mode=="puzzle":
		var id:String=ui.action_at(p)
		if id.begins_with("wheel_") or id.begins_with("inc_") or id.begins_with("dec_"):
			wheel_id=int(id.right(1))
		turn_wheel(step)
	elif mode=="album":
		open_album(posmod(page-step,4))
	elif mode in ["zoom","contacts"]:
		execute("next" if step<0 else "previous")
	elif mode=="photo":
		other.flip()
	elif mode=="deck":
		deck.change(-step)
	elif mode=="settings":
		var key:String=ui.action_at(p)
		if key.begins_with("opt_"):
			set_option(key.trim_prefix("opt_"),step)
		else:
			choose_settings(settings_tab-step)
	else:
		ui.focus_change(-step)

func primary(source:String)->void:
	match mode:
		"night_order":night.accept()
		"night_intro":
			if ui.action_id()=="back":
				title()
			else:
				night.prepare()
		"play":
			if entity.active() or player.aiming:
				shutter()
			elif interaction!="":
				activate(interaction)
		"intro":
			if mode_time>.074:
				finish_intro()
		"street_map","street_note","memory_book":back()
		"dialogue":next_line()
		"photo","info":back()
		"deck":deck.toggle()
		"puzzle":submit_lock()
		"develop":dip(source)
		"ending":
			if mode_time<Finale.READY_AT:
				skip_ending()
			else:
				execute(ui.action_id())
		_:
			execute(ui.action_id())

func sheet(direction:int)->void:
	if mode=="deck":
		deck.change(direction)
	elif mode=="album":
		open_album(posmod(page+direction,4))
	elif mode=="photo":
		other.flip()
	elif mode=="settings":
		choose_settings(settings_tab+direction)
	elif mode in ["zoom","contacts"]:
		execute("previous" if direction<0 else "next")

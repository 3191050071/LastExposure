extends "res://scripts/commands.gd"

func _ready()->void:
	setup_stage()
	entity.caught.connect(caught)
	entity.escaped.connect(go_safe)
	Input.joy_connection_changed.connect(pad_connection)
	title()

func pad_connection(device:int,connected:bool)->void:
	if connected or last_pad!=device:
		return
	clear_controller()
	if mode=="play" and pad_active:
		pause_game()
	if mode=="develop" and bath_source in ["pad","trigger"]:
		bath_hold=false
		bath_source=""
		develop_value=.0
	last_pad=-1
	pad_active=false

func select_pad(device:int)->void:
	if device!=last_pad:
		clear_controller()
		last_pad=device
	pad_active=true
	if not ui.keyboard:
		if ui.hot!="":
			ui.chosen=ui.hot
		ui.keyboard=true

func _input(event:InputEvent)->void:
	if not ready_for_input or frozen or stop_requested:
		return
	if action_lock>0. and not event is InputEventJoypadMotion and event.is_pressed():
		return
	if event is InputEventMouseMotion:
		if mode=="play":
			if not testing and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
				return
			player.mouse(event.screen_relative)
		elif (mode in SCREENS or mode=="develop") and (not pad_active or event.relative.length_squared()>7.):
			ui.move_cursor(event.position)
			if drag_bar!="" and mode=="settings":
				slider_at(drag_bar,ui.pointer,true)
			if mode=="deck" and deck.dragging:
				deck.touch(ui.pointer)
		if event.relative.length_squared()>7.:
			pad_active=false
	elif event is InputEventMouseButton:
		pad_active=false
		mouse_button(event)
	elif event is InputEventKey:
		pad_active=false
		key_event(event)
	elif event is InputEventJoypadButton:
		if event.pressed:
			select_pad(event.device)
		elif event.device!=last_pad:
			return
		pad_button(event)
	elif event is InputEventJoypadMotion:
		pad_motion(event)

func mouse_button(event:InputEventMouseButton)->void:
	var key:=event.button_index
	if not event.pressed:
		if key==MOUSE_BUTTON_LEFT:
			drag_bar=""
			if mode=="deck":deck.release()
			lift("mouse")
		elif key==MOUSE_BUTTON_RIGHT and opts.hold:
			aim(false)
		return
	if mode=="play":
		if not testing and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
			return
		match key:
			MOUSE_BUTTON_LEFT:primary("mouse")
			MOUSE_BUTTON_RIGHT:aim(true if opts.hold else not player.aiming)
			MOUSE_BUTTON_WHEEL_UP:zoom_camera(1)
			MOUSE_BUTTON_WHEEL_DOWN:zoom_camera(-1)
			MOUSE_BUTTON_MIDDLE:player.toggle_light()
		return
	if mode in ["intro","dialogue"]:
		if key==MOUSE_BUTTON_LEFT:
			primary("mouse")
		return
	ui.move_cursor(event.position,false)
	match key:
		MOUSE_BUTTON_LEFT:cursor_button(ui.pointer)
		MOUSE_BUTTON_RIGHT:back()
		MOUSE_BUTTON_WHEEL_UP:menu_scroll(1,ui.pointer)
		MOUSE_BUTTON_WHEEL_DOWN:menu_scroll(-1,ui.pointer)

func key_event(event:InputEventKey)->void:
	var key:=event.keycode if event.keycode!=KEY_NONE else event.physical_keycode
	if event.echo:
		return
	var source:="key"+str(key)
	if not event.pressed:
		lift(source)
		if key==KEY_Q and opts.hold:
			aim(false)
		return
	if key==KEY_F11 or (key==KEY_ENTER and event.alt_pressed):
		toggle_fullscreen()
		return
	if key==KEY_ESCAPE:
		back()
		return
	if key in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		primary(source)
		return
	if mode=="play":
		match key:
			KEY_F:player.toggle_light()
			KEY_Q:aim(true if opts.hold else not player.aiming)
			KEY_H:prompt_hint()
			KEY_TAB:open_album()
			KEY_M:open_album(3)
			KEY_Z,KEY_EQUAL,KEY_KP_ADD:zoom_camera(1)
			KEY_X,KEY_MINUS,KEY_KP_SUBTRACT:zoom_camera(-1)
			KEY_P:pause_game()
		return
	if mode not in SCREENS:
		return
	match key:
		KEY_UP,KEY_W:menu_direction(Vector2i.UP)
		KEY_DOWN,KEY_S:menu_direction(Vector2i.DOWN)
		KEY_LEFT,KEY_A:menu_direction(Vector2i.LEFT)
		KEY_RIGHT,KEY_D:menu_direction(Vector2i.RIGHT)
		KEY_Q,KEY_PAGEUP:sheet(-1)
		KEY_R,KEY_PAGEDOWN:sheet(1)
		KEY_H:prompt_hint()
		KEY_P:
			if mode=="pause":resume_game()
			elif press.can_print():press.preview()
		KEY_TAB,KEY_M:
			if mode=="night_map":
				night.book()
			elif mode=="street_map":
				street.map_book()
			elif mode=="memory_book":
				callback.book()
			elif mode=="contacts":
				back()
			elif mode in ["album","zoom"] or (mode in ["photo","info"] and from_album):
				from_album=false
				sound.paper()
				screen_mode("play")
			elif mode=="settings":
				sheet(1)
			else:
				ui.focus_change(1)
		KEY_BACKSPACE:back()
		_:
			if mode=="puzzle" and phase==P.LOCK:
				if key>=KEY_0 and key<=KEY_9:
					dial[wheel_id]=int(key)-int(KEY_0)
					wheel_id=posmod(wheel_id+1,3)
					puzzle_error=0.
					sound.fx("lockstep",-10.3)

func pad_button(event:InputEventJoypadButton)->void:
	var b:=event.button_index
	if b==JOY_BUTTON_LEFT_STICK:
		player.run_pressed=event.pressed
		return
	if not event.pressed:
		if b==JOY_BUTTON_A:
			lift("pad")
		elif b==JOY_BUTTON_LEFT_SHOULDER and opts.hold:
			aim(false)
		return
	if b==JOY_BUTTON_A:
		primary("pad")
		return
	if b==JOY_BUTTON_B:
		back()
		return
	if b==JOY_BUTTON_START:
		if mode=="play":
			pause_game()
		else:
			back()
		return
	if mode=="play":
		match b:
			JOY_BUTTON_X:player.toggle_light()
			JOY_BUTTON_Y,JOY_BUTTON_BACK:open_album()
			JOY_BUTTON_LEFT_SHOULDER:aim(true if opts.hold else not player.aiming)
			JOY_BUTTON_RIGHT_SHOULDER:shutter()
			JOY_BUTTON_DPAD_UP:zoom_camera(1)
			JOY_BUTTON_DPAD_DOWN:zoom_camera(-1)
			JOY_BUTTON_DPAD_LEFT:open_album(3)
			JOY_BUTTON_DPAD_RIGHT:prompt_hint()
		return
	match b:
		JOY_BUTTON_DPAD_UP:menu_direction(Vector2i.UP)
		JOY_BUTTON_DPAD_DOWN:menu_direction(Vector2i.DOWN)
		JOY_BUTTON_DPAD_LEFT:menu_direction(Vector2i.LEFT)
		JOY_BUTTON_DPAD_RIGHT:menu_direction(Vector2i.RIGHT)
		JOY_BUTTON_LEFT_SHOULDER:sheet(-1)
		JOY_BUTTON_RIGHT_SHOULDER:sheet(1)
		JOY_BUTTON_Y,JOY_BUTTON_BACK:
			if mode in ["album","night_map","street_map","memory_book","contacts"]:back()
		JOY_BUTTON_X:
			if mode in ["puzzle","night_map"] or (mode=="album" and page==3):prompt_hint()
			elif press.can_print():press.preview()

func pad_motion(event:InputEventJoypadMotion)->void:
	var which:=event.axis
	var analog:=event.axis_value
	if absf(analog)>.287:
		select_pad(event.device)
	if event.device!=last_pad:
		return
	match which:
		JOY_AXIS_LEFT_X:player.left_stick.x=analog
		JOY_AXIS_LEFT_Y:player.left_stick.y=analog
		JOY_AXIS_RIGHT_X:player.right_stick.x=analog
		JOY_AXIS_RIGHT_Y:player.right_stick.y=analog
	if action_lock>0.:
		return
	if which==JOY_AXIS_TRIGGER_LEFT:
		if analog>.56 and not aim_lock:
			aim_lock=true
			aim(true if opts.hold else not player.aiming)
		elif analog<.28 and aim_lock:
			aim_lock=false
			if opts.hold:
				aim(false)
	elif which==JOY_AXIS_TRIGGER_RIGHT:
		if analog>.587 and not snap_lock:
			snap_lock=true
			if mode=="play":
				shutter()
			elif mode=="develop":
				dip("trigger")
		elif analog<.29 and snap_lock:
			snap_lock=false
			lift("trigger")
	elif which in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
		if absf(analog)>.53 and not axis_lock:
			axis_lock=true
			if mode in SCREENS:
				var n:=signi(roundi(analog))
				menu_direction(Vector2i(n,0) if which==JOY_AXIS_LEFT_X else Vector2i(0,n))
		elif player.left_stick.length()<.31:
			axis_lock=false

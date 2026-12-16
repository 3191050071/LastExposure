extends "res://tests/playthrough.gd"
## Synthetic joypad events use the same dispatch and stick curves as the game.
## The device id deliberately differs from zero. No OS-level gamepad required.
const PAD_ID=6

func button(b:JoyButton,down:=true,device:=PAD_ID)->void:
	var e:=InputEventJoypadButton.new()
	e.device=device
	e.button_index=b
	e.pressed=down
	g._input(e)

func press(b:JoyButton)->void:
	button(b)
	button(b,false)

func stick(a:JoyAxis,value:float,device:=PAD_ID)->void:
	var e:=InputEventJoypadMotion.new()
	e.device=device
	e.axis=a
	e.axis_value=value
	g._input(e)

func snap(label:String)->void:
	if g.headless or failed or ("all" not in cmd and label not in cmd):
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://captures/pad_"+label+".png")

func go()->void:
	g=Game.new()
	g.testing=true
	g.sandbox="synthetic_pad"
	root.add_child(g)
	g.opts=Game.Store.DEFAULTS.duplicate(true)
	g.store.prefs=g.opts
	g.apply_settings()
	g.store.checkpoint={}
	g.ui.reset_focus("new")
	await wait_for(.975)
	stick(JOY_AXIS_LEFT_Y,1.)
	stick(JOY_AXIS_LEFT_X,.01)
	expect(g.axis_lock and g.last_pad==PAD_ID and g.pad_active,"initial left stick")
	if not g.ui.buttons.is_empty():
		expect(g.ui.chosen=="settings","title dpad")
	stick(JOY_AXIS_LEFT_Y,.789)
	if not g.ui.buttons.is_empty():
		expect(g.ui.chosen=="settings","axis lock on diagonal jitter")
	stick(JOY_AXIS_LEFT_Y,0.)
	expect(not g.axis_lock,"released axis")
	if not g.ui.buttons.is_empty():
		press(JOY_BUTTON_DPAD_UP)
	await snap("title")
	press(JOY_BUTTON_A)
	expect(g.mode=="intro","A begins story")
	await wait_for(.31)
	press(JOY_BUTTON_A)
	expect(g.mode=="play","A advances intro")
	expect(g.street.active,"exterior entrance")
	press(JOY_BUTTON_Y)
	expect(g.mode=="street_map","exterior map")
	press(JOY_BUTTON_B)
	g.enter_shop()
	var p:Vector3=g.player.position
	var yaw:float=g.player.yaw
	stick(JOY_AXIS_RIGHT_X,.109)
	await wait_for(.18)
	expect(is_equal_approx(yaw,g.player.yaw),"stick deadzone")
	stick(JOY_AXIS_RIGHT_X,.559)
	stick(JOY_AXIS_LEFT_Y,-1.)
	button(JOY_BUTTON_LEFT_STICK)
	await wait_for(.301)
	expect(g.player.running and p.distance_to(g.player.position)>.68,"stick sprint")
	expect(absf(g.player.yaw-yaw)>.084,"right stick turns")
	stick(JOY_AXIS_RIGHT_X,.0)
	stick(JOY_AXIS_LEFT_Y,.0)
	button(JOY_BUTTON_LEFT_STICK,false)
	press(JOY_BUTTON_X)
	expect(g.player.lit,"X flashlight")
	press(JOY_BUTTON_DPAD_RIGHT)
	press(JOY_BUTTON_DPAD_RIGHT)
	await wait_for(.25)
	expect(g.hint_time>0. and g.hint_level>0,"dpad hint")
	await snap("game")
	press(JOY_BUTTON_Y)
	expect(g.mode=="album","Y opens album")
	press(JOY_BUTTON_RIGHT_SHOULDER)
	expect(g.page==1,"RB page")
	press(JOY_BUTTON_LEFT_SHOULDER)
	expect(g.page==0,"LB page")
	press(JOY_BUTTON_B)
	press(JOY_BUTTON_DPAD_LEFT)
	await wait_for(.292)
	expect(g.mode=="album" and g.page==3,"quick map")
	await snap("map")
	press(JOY_BUTTON_Y)
	expect(g.mode=="play","Y closes album")
	press(JOY_BUTTON_START)
	expect(g.mode=="pause","Start pause")
	g.execute("help")
	await wait_for(.417)
	await snap("help")
	press(JOY_BUTTON_B)
	g.execute("settings")
	press(JOY_BUTTON_RIGHT_SHOULDER)
	press(JOY_BUTTON_RIGHT_SHOULDER)
	await wait_for(.29)
	expect(g.settings_tab==2,"settings tab")
	await snap("settings")
	press(JOY_BUTTON_B)
	press(JOY_BUTTON_B)
	g.player.place(Vector3(-1.13,.01,4.37),g.room.interactive.phone.pos)
	await wait_for(.34)
	expect(g.interaction=="phone","phone")
	await snap("use")
	press(JOY_BUTTON_A)
	expect(g.mode=="dialogue","A interact")
	press(JOY_BUTTON_B)
	expect(g.phase==P.CAMERA,"B skip")
	g.player.place(Vector3(-2.685,.01,4.272),g.room.interactive.camera.pos)
	await wait_for(.34)
	press(JOY_BUTTON_A)
	expect(g.player.camera_owned,"camera")
	g.player.place(g.FIRST_FLOOR,S.TARGETS[0])
	stick(JOY_AXIS_TRIGGER_LEFT,1.)
	stick(JOY_AXIS_TRIGGER_LEFT,.691)
	expect(g.player.aiming,"LT held no repeat")
	stick(JOY_AXIS_TRIGGER_LEFT,0.)
	expect(g.player.aiming,"toggle aim")
	press(JOY_BUTTON_DPAD_UP)
	expect(g.player.zoom>0.,"zoom in")
	press(JOY_BUTTON_DPAD_DOWN)
	await wait_for(.841)
	expect(g.focus_level>.92,"focus")
	await snap("focus")
	stick(JOY_AXIS_TRIGGER_RIGHT,.83)
	stick(JOY_AXIS_TRIGGER_RIGHT,.71)
	stick(JOY_AXIS_TRIGGER_RIGHT,.0)
	expect(g.phase==P.FIRST_BATH and g.exposures.size()==1,"RT photo")
	await wait_for(.83)
	g.player.place(g.RED_LIGHT,g.TRAY_VIEW)
	await wait_for(.5)
	press(JOY_BUTTON_A)
	expect(g.mode=="develop","A open bath")
	stick(JOY_AXIS_TRIGGER_RIGHT,1.)
	await wait_for(.394)
	expect(g.bath_hold and g.bath_source=="trigger","hold RT")
	await snap("bath")
	var band:Vector2=g.develop_band()
	while g.develop_value<(band.x+band.y)*.5 and not failed:
		await frame_tick()
	stick(JOY_AXIS_TRIGGER_RIGHT,.0)
	expect(g.mode=="photo","release RT")
	press(JOY_BUTTON_A)
	expect(g.mode=="play" and g.phase==P.CLOCK,"accept photo")
	g.open_lock(true)
	press(JOY_BUTTON_X)
	press(JOY_BUTTON_DPAD_RIGHT)
	var was:int=g.dial[1]
	press(JOY_BUTTON_DPAD_UP)
	expect(g.show_answer and g.wheel_id==1 and g.dial[1]!=was,"puzzle adjustment")
	await wait_for(.355)
	await snap("puzzle")
	press(JOY_BUTTON_B)
	g.opts.hold=true
	stick(JOY_AXIS_TRIGGER_LEFT,.70)
	expect(g.player.aiming,"hold mode active")
	stick(JOY_AXIS_TRIGGER_LEFT,.02)
	expect(not g.player.aiming,"hold mode released")
	button(JOY_BUTTON_LEFT_SHOULDER)
	expect(g.player.aiming,"LB aim")
	button(JOY_BUTTON_LEFT_SHOULDER,false)
	expect(not g.player.aiming,"LB release")
	press(JOY_BUTTON_Y)
	tap(KEY_ESCAPE)
	expect(not g.pad_active and g.mode=="play","switch to keyboard")
	stick(JOY_AXIS_LEFT_X,.89)
	stick(JOY_AXIS_RIGHT_Y,-.64)
	button(JOY_BUTTON_LEFT_STICK)
	g.pad_connection(PAD_ID,false)
	expect(g.mode=="pause" and g.player.left_stick.is_zero_approx() and g.player.right_stick.is_zero_approx() and not g.player.run_pressed,"unplug pauses and releases")
	if not failed:
		print("PAD_OK ",checks," checks, simulated id ",PAD_ID)
		g.leave()

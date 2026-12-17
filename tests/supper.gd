extends "res://tests/second_reel.gd"
## Deliberately fail both the timer and the identification. Compare two routes.
var root37:Vector3

func go()->void:
	await setup_game()
	r.start("passage37")
	await physics_frame
	use("home",Vector3(16.871,.015,-3.611))
	verify(r.in_flat(),"Open the door")
	if not r.in_flat():finish();return
	await physics_frame
	root37=r.Flat.ROOT
	tick(.84)
	await photo("supper37")
	skip_dialogue()
	verify(g.current_zone==5 and not g.room.visible and r.apartment.visible,"Living room")
	flat_use("flat_room",2.357,-.237)
	verify(r.stage=="wash37","Go to kitchen before opening door")
	flat_use("mum",-4.496,-1.949)
	skip_dialogue()
	flat_use("tap",-2.491,-5.238)
	verify(r.stage=="call37","Wash")
	tick(.41)
	verify(r.apartment.groups.Stream.visible and r.apartment.ink_on_water==.0 and not r.journal.has("washvoice"),"Plain water without the darkroom voice")
	skip_dialogue()
	reload_stage()
	verify(g.current_zone==5 and r.apartment.visible and r.apartment.plan.clear(g.player.position,.16),"Stable kitchen checkpoint")
	flat_use("flat_room",2.357,-.237)
	skip_dialogue()
	tick(.8)
	verify(r.apartment.hatch.disabled and r.apartment.door_gap>.99,"Bedroom unlocked")
	await physics_frame
	flat_use("little",3.083,-3.336)
	var kin:Array=r.apartment.relatives
	tick(.184)
	verify(kin[1].opening>.61 and kin[0].opening==.0 and kin[2].opening==.0,"Only the child asks who's here")
	tick(1.1)
	await photo("home_who")
	key(KEY_E)
	tick(1.599)
	verify(g.lines[g.line_index][3]=="flatstay" and kin[1].opening>.54 and kin[0].opening<.12,"The child mouths the reply before her mother")
	await photo("echo37")
	skip_dialogue()
	tick(.067)
	verify(kin[1].opening==.0 and kin[0].opening==.0,"Skip resets both faces")
	verify(r.stage=="verify37","Girl")
	if errors:finish();return
	keys([KEY_M,KEY_H])
	verify(r.section==3 and r.map_trace,"Family plan")
	await photo("flat_map")
	key(KEY_M)
	if "other" in options:
		await evidence("news",2.652,1.569)
		await evidence("tv",2.618,1.319)
	else:
		await evidence("fish",-2.834,3.317)
		await evidence("bowl",-4.471,-2.058)
	verify(r.one_sided() and r.repeating() and r.stage=="seat37","Two categories")
	if errors:finish();return
	if "early" in options:
		flat_use("mounted",-1.933,2.787)
		verify(g.mode=="dialogue" and r.stage=="seat37" and r.watch==.0,"Ask before starting the timer")
		skip_dialogue()
		verify(r.stage=="watch37" and r.watch>=9.7,"Start after the signal, not during the dialogue")
		flat_use("mounted",-1.933,2.787)
	else:
		tick(2.38)
		skip_dialogue()
	verify(r.journal.has("secret37"),"Diary")
	await evidence("letters",3.156,-3.383)
	verify(r.prints.size()==3,"Optional evidence")
	flat_use("framed",5.373,1.615)
	verify(r.stage=="seat37" and r.last_alert>.0,"Cannot take with camera in hand")
	flat_use("mounted",-1.933,2.787)
	tick(.527)
	verify(r.watch>9. and not g.player.camera_owned,"Timer")
	g.checkpoint(false)
	g.restore_session()
	verify(r.stage=="seat37" and g.player.camera_owned and r.journal.has("letters"),"No unsafe reload during timer")
	flat_use("mounted",-1.933,2.787)
	tick(3.41)
	await photo("tenclock")
	tick(13.31)
	verify(r.stage=="seat37" and r.facts.get("retry_watch",false),"Timer reset")
	flat_use("mounted",-1.933,2.787)
	verify(r.watch_span==(16. if g.opts.assist else 10.),"Accessible timer")
	flat_use("framed",5.835,1.614)
	skip_dialogue()
	verify(r.stage=="knock37" and r.work=="rhythm","Found glass")
	if errors:finish();return
	await beats()
	if errors:finish();return
	await doors()
	finish()

func flat_use(name:String,x:float,z:float)->void:
	use(name,root37+Vector3(x,.014,z))

func finish()->void:
	g.title()
	verify(g.room.visible and (not is_instance_valid(r.apartment) or not r.apartment.visible),"Main hall restored")
	verify(before==g.store.read_dict("last"),"Classic save untouched")
	print("SUPPER ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)

func evidence(id:String,x:float,z:float)->void:
	flat_use(id,x,z)
	verify(r.look_for==id,"Moved "+id)
	if r.look_for!=id:return
	if id=="fish":
		var fish:Node3D=r.apartment.groups.PrintFish
		var platter:Node3D=r.apartment.groups.BluePlate
		var origin:=platter.global_transform
		tick(.316)
		verify(fish.visible and fish.position.y>.122 and fish.scale.y<.81 and fish.rotation.x<-.3,"Fish peels up and flattens")
		await photo("turn_carp")
		tick(.423)
		verify(not fish.visible and platter.visible and platter.global_transform.is_equal_approx(origin),"Only the fish disappears")
	tick(.91)
	if r.stage=="verify37" and not r.one_sided() and not r.repeating():
		reload_stage()
		verify(r.look_for==id and r.apartment.shown[id]>.99,"Save modified object")
		if id=="fish":verify(not r.apartment.groups.PrintFish.visible,"The fish stays gone across a reload")
	key(KEY_Q)
	tick(1.373)
	verify(g.player.focused and g.focus_data.get("valid",false),"Expose "+id)
	await photo("check_"+id)
	key(KEY_E)
	verify(r.prints.has(id) and r.journal.has(id),"Evidence "+id)

func beats()->void:
	var model=r.taps
	var room=r.apartment
	tick(.526)
	verify(r.frame_lens.current and not g.player.head.current,"Switch to a close-up during the puzzle")
	verify(glass_gap(room)>.02,"Index finger rests behind the pane")
	await tap_photo("knock0")
	key(KEY_ESCAPE)
	tick(.175)
	verify(g.player.head.current and not r.frame_lens.current and g.mode=="play","Put the picture down")
	flat_use("framed",5.835,1.614)
	verify(r.frame_lens.current and r.work=="rhythm","Lift the same picture again")
	r.action("tap4")
	verify(r.warning_time>.0 and r.work=="rhythm","No early guessing")
	key(KEY_SPACE)
	tick(2.22)
	await tap_photo("knock1")
	verify(model.recent.x==1 and room.knock_age>.51 and glass_gap(room)>.02,"The sofa cannot move the hand")
	var contacts:=[]
	for i in 40:
		tick(.064)
		var recent:Vector2i=model.recent
		if recent.x!=2 or contacts.has(recent.y):continue
		contacts.append(recent.y)
		verify(glass_gap(room)>=-.00005 and glass_gap(room)<.003,"Pad contacts glass without passing through "+str(recent.y))
		verify(room.knock_strength==float(model.beats(2,model.order)[recent.y]),"Match the physical tap to the sound")
		if recent.y==0:await tap_photo("finger_heavy")
		if recent.y==3:await tap_photo("finger_extra")
	verify(contacts==[0,1,2,3] and glass_gap(room)>.02,"Respond in the glass then add a fourth tap")
	verify(model.first==1 and model.beats(1,1)==model.beats(2,1),"Initial coincidence")
	keys([KEY_SPACE])
	tick(5.21)
	verify(not model.ready(),"Need a different word")
	reload_stage()
	tick(.08)
	verify(r.frame_lens.current,"Reload under the close-up lens")
	verify(r.work=="rhythm" and model.first==1,"Keep comparison")
	tap(JOY_BUTTON_A)
	await tap_photo("frame_pad")
	tap(JOY_BUTTON_DPAD_DOWN)
	tap(JOY_BUTTON_A)
	verify(g.pad_active and not model.queue.is_empty(),"Change the first beat and send it using a pad")
	tick(5.26)
	verify(model.ready() and model.first!=model.second,"Answers recorded")
	await tap_photo("knock2")
	key(KEY_E)
	verify(g.mode=="dialogue","Wrong answer")
	verify(g.player.head.current,"Look at the sofa with the player's eyes")
	skip_dialogue()
	verify(r.work=="rhythm" and model.ready(),"Retry listening")
	key(KEY_E)
	verify(r.journal.has("answer37") and g.mode=="dialogue","Glass")
	verify(g.player.head.current,"Return to the player before the room changes")
	key(KEY_ESCAPE)
	verify(g.mode=="dialogue" and r.stage=="escape37","They notice")
	tick(1.226)
	await photo("turn37")
	tick(1.941)
	await photo("turn38")
	skip_dialogue()

func glass_gap(room)->float:
	var pad:Vector3=room.groups.Tapper.transform*(room.groups.Finger.transform*room.TIP)
	return room.PANE_Z-pad.z-room.PAD_RADIUS

func tap_photo(id:String)->void:
	if g.headless or ("all" not in options and id not in options):return
	# The simulated clock can advance through a whole phrase before drawing.
	# Render its current pose once, including an idle frame after a phrase.
	g.view.render_target_update_mode=SubViewport.UPDATE_ONCE
	await photo(id)

func doors()->void:
	flat_use("exit37_0",-4.13,5.223)
	verify(r.stage=="escape37" and g.player.position.distance_to(root37+r.STAND_POINT)<.31,"False door sends back")
	flat_use("exit37_2",4.913,5.119)
	verify(r.stage=="escape37","Require inspection")
	key(KEY_Q)
	tick(.8)
	verify(r.facts.get("found_door",false),"Uneven flower")
	await photo("door37")
	key(KEY_Q)
	tick(.42)
	key(KEY_E)
	verify(r.stage=="corridor37" and g.entity.active(),"Start chase")
	if r.stage!="corridor37":return
	await physics_frame
	reload_stage(true)
	verify(g.entity.active() and g.player.position.distance_to(r.FALLBACK)<.16,"Hall reset")
	await photo("run37")
	for j in 610:
		if g.mode!="play":break
		g.entity.tick(.01667)
	verify(g.mode=="death","Caught at home")
	tick(6.879)
	g.execute("retry_now")
	verify(g.mode=="play" and g.entity.active(),"Retry hallway")
	place(g.RED_LIGHT,g.TRAY_VIEW)
	g.entity.tick(.01667)
	verify(r.stage=="film37" and not g.entity.active(),"Reach darkroom alive")
	skip_dialogue()
	reload_stage()
	verify(r.stage=="film37","Last roll")

extends "res://tests/reel_run.gd"
## Continuous play through public input. Physics, gates, time and focus run at
## their normal rate. No position, mode, save, chapter, inventory or AI writes.
var meters:=.0
var movement_frames:=0
var last_target:Vector3
var running_time:=0.
var started:=0.
var threat_min:=999.
var chases:=0
var safe_frames:=0
var shot_count:=0
var interrupted:=false
var probe:=.0

func elapsed(seconds:float)->void:
	if interrupted:return
	var stop:float=g.elapsed+seconds
	while g.elapsed<stop and not g.stop_requested:
		await physics_frame
		trace_store()

func step()->void:
	var old:Vector3=g.player.position
	await physics_frame
	trace_store()
	meters+=g.player.position.distance_to(old)
	movement_frames+=1
	if g.entity.active():
		threat_min=minf(threat_min,g.entity.main.position.distance_to(g.player.position))

func look(to:Vector3,frames:=12)->void:
	if interrupted:return
	for j in frames:
		var p=g.player
		var dir:Vector3=p.eye().direction_to(to)
		var yaw:=wrapf(atan2(-dir.x,-dir.z)-p.yaw,-PI,PI)
		var pitch:float=clampf(asin(dir.y),-1.395,1.376)-p.pitch
		var rate:float=.00231*p.sensitivity*lerpf(1.,.676,p.aim)
		var ev:=InputEventMouseMotion.new()
		ev.screen_relative=Vector2(-yaw,-pitch)/rate/float(frames-j)
		g._input(ev)
		await physics_frame
	await physics_frame

func walk(x:float,z:float,run:=false,exact:=true)->void:
	if interrupted:return
	var to:=Vector3(x,.0,z)
	if g.street.active:to+=r.Yard.ROOT if r.inside_yard else g.street.ROAD_ORIGIN
	if r.in_hospital():to+=r.Ward.ROOT
	var path:PackedVector3Array
	if r.inside_yard:
		path=r.yard.plan.path(g.player.position,to)
	elif r.in_vault():
		to+=r.Vault.ROOT
		path=r.cold_store.plan.path(g.player.position,to)
	elif r.in_flat():
		to+=r.Flat.ROOT
		path=r.apartment.plan.path(g.player.position,to)
	elif g.street.active or r.in_hospital():path=PackedVector3Array([to])
	else:path=g.room.nav.path(g.player.position,to)
	if path.is_empty():
		verify(false,"Path to "+str(to))
		interrupted=true
		return
	var stagnant:=0
	var last:=100.
	var count:=0
	g.player.test_run=run
	while path.size()>0 and g.mode=="play" and stagnant<60 and count<1500:
		var delta:Vector3=path[0]-g.player.position
		delta.y=0.
		var d:=delta.length()
		if d<(.097 if path.size()>1 else .066):
			path.remove_at(0)
			last=100.
			continue
		stagnant=stagnant+1 if d>=last-.00031 else 0
		last=d
		var dir:=delta.normalized()
		var yaw:=wrapf(atan2(-dir.x,-dir.z)-g.player.yaw,-PI,PI)
		var event:=InputEventMouseMotion.new()
		event.screen_relative=Vector2(-yaw,(g.player.pitch+.086))*.14/(.00231*g.player.sensitivity)
		g._input(event)
		var local:Vector3=g.player.global_basis.inverse()*dir
		g.player.test_move=Vector2(local.x,local.z)*clampf(d*(3.41 if run else 4.64),.13,1.)
		await step()
		count+=1
	g.player.test_move=Vector2.ZERO
	g.player.test_run=false
	await elapsed(.138)
	if exact and (g.mode!="play" or g.player.position.distance_to(to)>.348):
		verify(false,"Walk to "+str(to)+" route "+str(path))
		interrupted=true
	elif "verbose" in options:print("WALK ",r.stage," ",g.player.position," ",g.mode)

func visit(key_id:String,x:float,z:float,run:=false)->void:
	if interrupted:return
	await walk(x,z,run)
	if interrupted:return
	await look(r.point(key_id).pos)
	if g.interaction!=key_id:
		verify(false,"Touch "+key_id)
		interrupted=true
		return
	key(KEY_E)
	await elapsed(.083)

func follow_lane(id:String)->void:
	if interrupted:return
	var objective:Vector3=r.goal_point()
	key(KEY_M)
	if id=="yard37":key(KEY_R)
	elif id=="payphone":tap(JOY_BUTTON_LEFT_SHOULDER)
	elif not r.map_trace:key(KEY_E)
	var path:PackedVector3Array=r.pencilled.duplicate()
	verify(r.choosing_stop() and r.goal_point()==objective,"Optional route keeps the investigation")
	verify(not path.is_empty() and r.lane_marker()==r.point(id).pos,"Route to "+id)
	await photo("route_"+id)
	key(KEY_ESCAPE)
	for waypoint in path:
		var here:Vector3=waypoint-g.street.ROAD_ORIGIN
		await walk(here.x,here.z)
		if interrupted:return
	await look(r.point(id).pos)
	if g.interaction!=id:
		verify(false,"Interact at the drawn endpoint "+id)
		interrupted=true
		return
	key(KEY_E)
	await elapsed(.083)
	verify(r.stop_index==0,"Return to main route from "+id)

func in_court()->void:
	await follow_lane("yard37")
	if interrupted:return
	verify(r.inside_yard and g.mode=="play","Through the laundry")
	await visit("slots37",-4.147,7.566)
	key(KEY_E)
	await visit("slip37",1.21,4.644)
	key(KEY_ESCAPE)
	await visit("rope37",.0,4.716)
	if interrupted:return
	await elapsed(.73)
	key(KEY_A)
	await elapsed(1.421)
	key(KEY_D)
	key(KEY_D)
	await elapsed(2.107)
	key(KEY_A)
	await elapsed(2.127)
	verify(r.journal.has("panes37") and r.journal.has("loose37"),"Four windows and a receiver")
	key(KEY_E)
	await visit("out37",-1.46,8.013)
	verify(not r.inside_yard and r.stage=="rain","Back in North Bridge Lane")
	if interrupted:return
	await follow_lane("payphone")
	if interrupted:return
	verify(r.work=="kiosk37","Lift the payphone receiver")
	keys([KEY_7,KEY_1,KEY_2,KEY_4,KEY_8,KEY_6])
	await elapsed(1.03)
	verify(g.mode=="dialogue" and r.journal.has("bridge37"),"Sunday phone call")
	key(KEY_ESCAPE)
	verify(g.mode=="play" and r.stage=="rain","Hang up and continue under the shop awning")

func route()->void:
	g.execute("roll37")
	g.execute("begin37")
	if r.work=="replace":g.execute("begin37")
	key(KEY_E)
	await elapsed(.47)
	key(KEY_ESCAPE)
	await elapsed(.28)
	if "courtyard" in options:
		await in_court()
		if interrupted:return
		await walk(5.678,4.918)
	await walk(4.2,5.62)
	await look(g.street.ROAD_ORIGIN+r.Wheel.VIEW)
	key(KEY_Q)
	await elapsed(1.47)
	verify(r.work=="matched","Recreate photo in motion")
	key(KEY_E)
	if "courtyard" in options:
		await follow_lane("key37")
		await follow_lane("street_gate")
	else:
		await visit("key37",7.94,2.65)
		await visit("street_gate",2.34,1.98)
	await elapsed(2.32)
	if "courtyard" in options:
		verify(r.stage=="power" and not g.street.active,"Optional detour still leads to the dark shop")
		return
	await visit("fuse37",1.641,6.011)
	key(KEY_E)
	key(KEY_D)
	key(KEY_E)
	key(KEY_D)
	key(KEY_E)
	await elapsed(.46)
	await visit("phone",-1.24,4.616)
	key(KEY_ESCAPE)
	await visit("camera",-2.51,4.57)
	await visit("shoes37",4.063,1.683)
	key(KEY_ESCAPE)
	await walk(3.67,3.87)
	await look(r.Foyer.CLIPS[1])
	key(KEY_Q)
	await elapsed(.312)
	key(KEY_Z)
	key(KEY_Z)
	await elapsed(.57)
	key(KEY_E)
	verify(r.stage=="crop","In play capture")
	await visit("trays",-4.18,-2.025)
	key(KEY_E)
	await elapsed(1.54)
	for j in 4:key(KEY_Q)
	for j in 3:key(KEY_A)
	key(KEY_E)
	await elapsed(1.54)
	key(KEY_E)
	key(KEY_ESCAPE)
	await look(Vector3(-3.74,1.31,-.08))
	await look(g.TRAY_VIEW)
	key(KEY_E)
	await elapsed(.12)
	key(KEY_E)
	await elapsed(.12)
	key(KEY_E)
	for j in 3:
		key(KEY_E)
		await elapsed(1.54)
	key(KEY_E)
	key(KEY_ESCAPE)
	verify(r.stage=="birthday","Two prints to second chapter")
	await elapsed(1.38)
	await walk(1.632,-1.258)
	verify(g.current_zone==2,"Pass studio curtain")
	if not interrupted:await act_two()

func keys(list:Array)->void:
	for k in list:key(k)

func act_two()->void:
	await visit("large_camera",1.578,-1.784)
	keys([KEY_A,KEY_W,KEY_R,KEY_A,KEY_S,KEY_R,KEY_W,KEY_E])
	verify(g.mode=="dialogue" and r.stage=="candles","Restore birthday")
	key(KEY_ESCAPE)
	await visit("candles37",2.186,-3.125)
	await elapsed(3.75)
	verify(r.stage=="ward","Enter county hospital")
	if interrupted or not r.in_hospital():return
	await visit("roster37",-.32,3.529)
	key(KEY_E)
	await walk(-.368,.097)
	await walk(-3.24,.061)
	await visit("bed37",-4.113,-2.26)
	key(KEY_E)
	await walk(-3.271,-.048)
	await walk(-.336,.022)
	await walk(.184,-7.473)
	await visit("ward_note",1.557,-7.515)
	key(KEY_E)
	await visit("jack37",1.541,-8.13)
	keys([KEY_S,KEY_S,KEY_D,KEY_S,KEY_D,KEY_W,KEY_E])
	await elapsed(1.28)
	verify(g.mode=="dialogue","County telephone call")
	key(KEY_ESCAPE)
	if interrupted or r.in_hospital():return
	await visit("large_camera",1.404,-1.674)
	keys([KEY_W,KEY_W,KEY_E,KEY_D,KEY_S,KEY_S,KEY_E,KEY_D,KEY_W,KEY_E])
	await elapsed(1.69)
	await look(r.lamps.TARGET)
	key(KEY_Q)
	await elapsed(.862)
	key(KEY_E)
	verify(g.mode=="dialogue","Photograph the impostor")
	key(KEY_ESCAPE)
	await elapsed(.46)
	verify(g.entity.active(),"Evade the figure")
	chases+=1
	if "flash" in options:
		await look(g.entity.main.global_position+Vector3.UP*1.45)
		key(KEY_E)
		verify(g.entity.stun>1. and g.cooldown>0.,"Stun with a head-on flash")
		shot_count+=1
	await walk(g.RED_LIGHT.x,g.RED_LIGHT.z,true)
	verify(r.stage=="fragments" and not g.entity.active(),"Safe in the lab")
	if "verbose" in options:print("Closest during flight ",threat_min)
	if r.stage!="fragments":interrupted=true
	if not interrupted and not "early" in options:await act_three()

func act_three()->void:
	await visit("trays",-4.227,-2.066)
	keys([KEY_Q,KEY_A,KEY_A,KEY_W,KEY_R,KEY_S,KEY_R,KEY_W,KEY_W,KEY_E])
	key(KEY_ESCAPE)
	verify(r.stage=="index37","Ink marks in order")
	await visit("index0",-4.266,1.503)
	key(KEY_E)
	await visit("index2",-.665,-.985)
	key(KEY_E)
	await visit("index1",4.387,-1.5)
	key(KEY_E)
	await visit("records",-.884,-5.274)
	keys([KEY_S,KEY_D,KEY_S,KEY_S,KEY_S,KEY_S,KEY_D,KEY_W,KEY_W,KEY_E])
	await elapsed(1.364)
	await visit("board",-4.642,-5.664)
	var layer_controls:=[[KEY_Q,KEY_Q,KEY_W],[KEY_R,KEY_R,KEY_A,KEY_A,KEY_A,KEY_S],[KEY_R,KEY_A,KEY_A],[KEY_Q,KEY_W,KEY_W]]
	for choice in layer_controls:
		keys(choice)
		key(KEY_E)
		await elapsed(1.52)
		key(KEY_E)
	key(KEY_ESCAPE)
	await visit("recorder",-4.673,-5.594)
	keys([KEY_S,KEY_D,KEY_S,KEY_D,KEY_S,KEY_D,KEY_S,KEY_E])
	await elapsed(.847)
	keys([KEY_ESCAPE,KEY_ESCAPE])
	verify(r.stage=="reverse","Interview and shortcut")
	await elapsed(1.721)
	await visit("trays",-4.217,-1.958)
	keys([KEY_R,KEY_R,KEY_R])
	for i in 8:key(KEY_A)
	for i in 5:key(KEY_S)
	key(KEY_E)
	await elapsed(2.367)
	await visit("base37",-3.417,-2.114)
	key(KEY_ESCAPE)
	await visit("large_camera",1.476,-1.855)
	await elapsed(12.17)
	verify(g.mode=="dialogue" and r.prints.has("dryrun"),"Timed witness")
	key(KEY_ESCAPE)
	await elapsed(.317)
	verify(r.stage=="glass37","Try mirror")
	await act_store()

func trace_store()->void:
	if not "trace" in options or not r.in_vault() or g.elapsed<probe:return
	probe=g.elapsed+.641
	var ai=r.lookout
	var p:Vector3=g.player.position-r.Vault.ROOT
	var q:Vector3=ai.actor.position
	print("%s pos %.1f %.1f  hunter %.1f %.1f θ%.0f  alert %.3f  sight %s  clock %.1f"%[r.stage,p.x,p.z,q.x,q.z,rad_to_deg(ai.actor.rotation.y),ai.alert,ai.clear_view,ai.ticking])

func act_store()->void:
	await visit("mirror",3.777,-3.591)
	if interrupted or not r.in_vault():return
	await elapsed(1.921)
	await visit("alarm37",-3.826,6.649)
	await walk(-1.17,6.415)
	await walk(3.981,6.164)
	await visit("tripod37",3.92,-.106)
	verify(r.stage=="evade" and r.lookout.ticking>8.9,"Set timer")
	await walk(3.953,-2.815 if "exposed" in options else -4.359)
	await elapsed(9.5)
	verify(r.lookout.locked,"Camera flash opens vault")
	await visit("escape37",4.133,-7.647)
	key(KEY_ESCAPE)
	await elapsed(.514)
	verify(r.stage=="passage37","Leave the store")
	if r.stage=="passage37":await act_four()

func take_experiment(id:String,x:float,z:float)->void:
	await visit(id,x,z)
	if interrupted:return
	await elapsed(.91)
	key(KEY_Q)
	await elapsed(1.126)
	key(KEY_E)
	verify(r.journal.has(id),"Photograph "+id)
	if not r.journal.has(id):interrupted=true

func act_four()->void:
	await visit("home",16.871,-3.611)
	key(KEY_ESCAPE)
	if interrupted or not r.in_flat():return
	await visit("tap",-2.49,-5.213)
	key(KEY_ESCAPE)
	await visit("flat_room",2.347,-.258)
	key(KEY_ESCAPE)
	await elapsed(.748)
	await visit("little",3.098,-3.348)
	key(KEY_ESCAPE)
	if interrupted:return
	if "flash" in options:
		await take_experiment("tv",2.597,1.32)
		await take_experiment("news",2.521,1.603)
	else:
		await take_experiment("fish",-2.748,3.291)
		await take_experiment("bowl",-4.475,-2.121)
	if interrupted:return
	await elapsed(2.414)
	key(KEY_ESCAPE)
	verify(r.stage=="seat37","Reach table")
	await visit("mounted",-1.924,2.784)
	await visit("framed",5.842,1.631,true)
	key(KEY_ESCAPE)
	verify(r.work=="rhythm","Reach frame before shutter")
	if interrupted or r.work!="rhythm":return
	key(KEY_SPACE)
	await elapsed(5.4)
	keys([KEY_E,KEY_SPACE])
	await elapsed(5.4)
	keys([KEY_D,KEY_E,KEY_ESCAPE,KEY_ESCAPE])
	verify(r.stage=="escape37","Identify father")
	if interrupted or r.stage!="escape37":return
	await walk(4.873,5.243)
	await look(r.point("exit37_2").pos)
	key(KEY_Q)
	await elapsed(.91)
	key(KEY_Q)
	await elapsed(.431)
	key(KEY_E)
	verify(r.stage=="corridor37" and g.entity.active(),"Through the mirror")
	if r.stage!="corridor37":return
	chases+=1
	await elapsed(.56)
	if "flash" in options:
		await look(g.entity.main.global_position+Vector3.UP*1.364)
		key(KEY_E)
		verify(g.entity.stun>1. and g.cooldown>0.,"Flash during final chase")
	await walk(g.RED_LIGHT.x,g.RED_LIGHT.z,true,false)
	verify(r.stage=="film37" and not g.entity.active(),"Back under the red light")
	if r.stage!="film37":interrupted=true
	if g.mode=="dialogue":key(KEY_ESCAPE)
	if not interrupted:await act_five()

func watch_to_end(index:int)->void:
	verify(r.work=="show37" and r.end_index==index,"Start ending "+str(index))
	if r.work!="show37":return
	var before_card:float=g.playtime
	await elapsed(r.DURATION[index]-.27)
	verify(r.work=="show37","Show the last shots of ending "+str(index))
	await elapsed(.91)
	verify(r.work=="cardend" and r.end_index==index,"Finish ending "+str(index))
	verify(g.playtime==before_card and is_equal_approx(g.playtime,r.review.total()),"Review excludes the film")
	if "last" not in options and "cold" not in options and "flat" not in options:
		for chapter in r.review.summary():
			verify(chapter.active and chapter.seconds>0. and chapter.falls==0,"One unbroken route through each chapter")

func act_five()->void:
	await visit("trays",-4.203,-1.913)
	if interrupted:return
	for i in 7:key(KEY_E)
	await elapsed(1.344)
	key(KEY_E)
	key(KEY_ESCAPE)
	verify(r.stage=="negative37","Roll without film")
	if "joinseat" in options or "sun" in options:
		if "joinseat" in options:await visit("chairs",1.733,-3.873)
		else:await visit("shade37",-3.538,-1.296)
		await elapsed(3.167)
		keys([KEY_D,KEY_E])
		await watch_to_end(0 if "joinseat" in options else 1)
		return
	await visit("recorder",-4.714,-5.625)
	if interrupted:return
	keys([KEY_ESCAPE,KEY_D,KEY_E,KEY_E,KEY_D,KEY_E,KEY_ESCAPE,KEY_ESCAPE])
	verify(r.stage=="refuse37","Find mother's face")
	await visit("basket37",-5.414,-5.438)
	keys([KEY_A,KEY_A,KEY_E,KEY_E,KEY_ESCAPE])
	verify(r.stage=="proof00","Choose 00")
	await visit("trays",-4.205,-1.924)
	keys([KEY_D,KEY_D,KEY_S,KEY_D,KEY_D,KEY_D,KEY_D,KEY_S,KEY_A,KEY_A,KEY_E])
	await elapsed(2.)
	keys([KEY_E,KEY_ESCAPE,KEY_ESCAPE])
	verify(r.stage=="join37","Ink on 00")
	await visit("trays",-4.205,-1.924)
	keys([KEY_Q,KEY_Q,KEY_D,KEY_D,KEY_D,KEY_D,KEY_D,KEY_D,KEY_W,KEY_W,KEY_W,KEY_W,KEY_E])
	if interrupted:return
	verify(r.work=="transfer","Projection")
	await elapsed(2.438)
	keys([KEY_A,KEY_A,KEY_A])
	await elapsed(3.819)
	keys([KEY_D,KEY_D,KEY_D,KEY_D])
	await elapsed(5.203)
	verify(r.negatives.allowed,"Last moment")
	key(KEY_E)
	await watch_to_end(2)
	key(KEY_E)
	await elapsed(.631)
	verify(g.mode=="title" and r.morning,"Home")

func go()->void:
	await setup_game()
	started=g.elapsed
	if "last" in options:
		r.start("film37")
		await act_five()
	elif "flat" in options:
		r.start("passage37")
		await act_four()
	elif "cold" in options:
		r.start("glass37")
		await act_store()
	else:await route()
	print("WALK_37 ",movement_frames," frames, %.1f m, %.1f s, %d failures"%[meters,g.elapsed-started,errors])
	g.leave(0 if errors==0 and not interrupted else 1)

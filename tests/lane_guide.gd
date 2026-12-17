extends "res://tests/reel_run.gd"
## Check optional routes at the three points where players can leave the street.
var routes:=0
var samples:=0
var detours:=0
var invalid:=0

func check_segment(a:Vector3,b:Vector3)->bool:
	var steps:=maxi(1,ceili(a.distance_to(b)/.074))
	for i in steps:
		samples+=1
		if not r.alley.clear(a.lerp(b,(i+1.)/steps),.236):return false
	return true

func sweep(route_end:Vector3)->void:
	var road:Vector3=g.street.ROAD_ORIGIN
	for ix in 29:
		for iz in 10:
			var x:float=-12.334 if ix==28 else lerpf(-13.398,12.063,ix/27.)
			var origin:=road+Vector3(x,.015,lerpf(.561,7.83,iz/9.))
			if not r.alley.clear(origin,.259):continue
			var waypoints:PackedVector3Array=r.lane_path(origin,route_end)
			var pos:=origin
			routes+=1
			if waypoints.size()>1:detours+=1
			for p in waypoints:
				if not check_segment(pos,p):
					invalid+=1
					if "verbose" in options:print("OBSTRUCTION ",pos-road," to ",p-road)
					break
				pos=p
			if not pos.is_equal_approx(route_end):
				if "verbose" in options:print("NO END ",origin-road," to ",route_end-road," ended ",pos-road," turns ",waypoints.size())
				invalid+=1

func test_stage(stage:String)->void:
	r.start(stage)
	if stage=="rain":
		key(KEY_E)
		tick(.67)
		key(KEY_ESCAPE)
	tick(.87)
	var objective:Vector3=r.goal_point()
	var hint:String=g.goal_text()
	var closed:Vector3=g.street.ROAD_ORIGIN+Vector3(-13.398,.015,6.215)
	verify(not r.valid_place([closed.x,closed.y,closed.z,.0,.0]),"Never reload behind the cordon")
	key(KEY_M)
	verify(r.choosing_stop() and r.stop_index==0,"Main bookmark by default "+stage)
	key(KEY_E)
	verify(r.map_trace and r.pencilled[-1].is_equal_approx(r.lane_approach()),"Route to main goal "+stage)
	sweep(r.lane_approach())
	key(KEY_R)
	verify(r.stop_index==1 and r.lane_marker()==r.point("yard37").pos,"Keyboard to yard")
	if stage=="rain":sweep(r.lane_approach())
	tap(JOY_BUTTON_RIGHT_SHOULDER)
	verify(r.stop_index==2 and r.lane_marker()==r.point("payphone").pos,"Controller to kiosk")
	if stage=="rain":sweep(r.lane_approach())
	tap(JOY_BUTTON_X)
	verify(not r.map_trace and r.pencilled.is_empty() and r.stop_index==2,"Put pencil down without losing marker")
	key(KEY_H)
	verify(r.pencilled[-1].is_equal_approx(r.lane_approach()),"Resume route")
	key(KEY_D)
	verify(r.section==0 and r.pencilled.is_empty(),"Return to field notes")
	key(KEY_A)
	verify(r.choosing_stop() and r.stop_index==2 and not r.pencilled.is_empty(),"Remember marker between pages")
	key(KEY_ESCAPE)
	verify(r.stage==stage and r.goal_point()==objective and g.goal_text()==hint,"Unchanged investigation")
	reload_stage()
	key(KEY_M)
	verify(r.stop_index==0 and not r.map_trace and r.lane_marker()==objective,"Pins are temporary")
	key(KEY_ESCAPE)
	g.title()

func go()->void:
	await setup_game()
	for stage in ["rain","hook","gate"]:test_stage(stage)
	print("SWEEP ",routes," routes, ",samples," positions, ",detours," routes with turns, ",invalid," invalid segments/endpoints")
	verify(routes>1000 and invalid==0 and detours>0 and detours<routes,"Route sweep")
	verify(g.store.read_dict("last")==before,"No classic progress")
	print("LANE_GUIDE ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)

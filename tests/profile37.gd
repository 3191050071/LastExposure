extends "res://tests/walk37.gd"
## Run in a real window with the audio driver set to Dummy, using the same
## movement/interaction route as the fixed-rate physics checks. No frame cap.
var samples:Dictionary={}
var slow:Array=[]
var stamp:=0
var previous:=""
var start_us:=0

func frame()->void:
	if g.stop_requested:return
	var now:=Time.get_ticks_usec()
	var scene:String=r.stage
	var state:String=g.mode if g.mode!="work" else "panel/"+r.work
	if state=="play":
		if g.entity.active():state="chase"
		elif r.in_hospital():state="hospital"
		elif r.in_vault():state="film store"
		elif r.in_flat():state="flat"
		elif g.street.active:state="street"
		else:state="shop"
	if stamp>0:
		var dt:=now-stamp
		var group:String=state
		if state in ["panel/show37","panel/transfer"]:group="cinematic"
		elif state.begins_with("panel/"):group="desk"
		for band in ["all",group]:
			if not samples.has(band):samples[band]=[]
			samples[band].append(dt)
		if dt>=33333:
			slow.append([dt,(now-start_us)*1e-6,scene,state])
		if previous!=scene:print("PASS ",scene,"  %.1f s"%((now-start_us)*1e-6))
	previous=scene
	stamp=now

func report(band:String,measurements:Array)->void:
	var n:=measurements.size()
	measurements.sort()
	var total:=0
	var heavy:=0
	for t in measurements:
		total+=t
		heavy+=int(t>=33333)
	print("PROFILE %-12s %6d frames  %6.1f fps   median %5.2f ms   p95 %5.2f ms    p99 %5.2f ms  >33 ms %4d   peak %6.2f ms"%[band,n,1e6*n/total,measurements[n/2]*.001,measurements[int(.95*n)]*.001,measurements[int(.99*n)]*.001,heavy,measurements[-1]*.001])

func setup_game()->void:
	await super.setup_game()
	start_us=Time.get_ticks_usec()
	RenderingServer.frame_post_draw.connect(frame)

func go()->void:
	await super.go()
	RenderingServer.frame_post_draw.disconnect(frame)
	for state in samples:report(state,samples[state])
	slow.sort_custom(func(a,b):return a[0]>b[0])
	for spike in slow.slice(0,11):
		print("SPIKE %.1f ms  @ %.2f  %s / %s"%[spike[0]*.001,spike[1],spike[2],spike[3]])
	print("PROFILE_37_END ",errors," failures")

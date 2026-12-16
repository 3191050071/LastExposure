extends "res://tests/playthrough.gd"
## Track actual time between rendered frames during a continuous playthrough.
## Run with preview.ps1 -Script walk_profile -Shots standard -Size 1920x1080 -Limit 420
## Uses the same isolated "continuous" save as playthrough. Run these sequentially.
var previous_tick:=0
var frames_by_mode:Dictionary={}
var peaks:Array=[]
var worst_us:=0

func _initialize()->void:
	RenderingServer.frame_post_draw.connect(capture_timing)
	super._initialize()

func capture_timing()->void:
	if not is_instance_valid(g) or not g.ready_for_input:return
	var now:=Time.get_ticks_usec()
	if previous_tick>0:
		var delta:=now-previous_tick
		var group:String="pursuit" if g.mode=="play" and g.entity.active() else g.mode
		if g.mode=="play" and g.street.active:group="street"
		if not frames_by_mode.has(group):frames_by_mode[group]=[]
		frames_by_mode[group].append(delta)
		if delta>=33000 or delta>worst_us:
			peaks.append([delta,play_time,group,g.phase])
			worst_us=maxi(delta,worst_us)
	previous_tick=now

func report(label:String,v:Array)->void:
	if v.is_empty():return
	v.sort()
	var n:=v.size()
	var sum_ms:=.0
	var large:=0
	var stalls:=0
	for us in v:
		sum_ms+=us*.001
		if us>33333:large+=1
		if us>50000:stalls+=1
	print("WALK_FRAME %-13s  %6d samples | %.2fs | %.2f fps | p50 %.2f ms | p95 %.2f ms | p99 %.2f ms | >33.33 ms %d | >50 ms %d | peak %.2f ms"%[label,n,sum_ms*.001,1000.*n/sum_ms,v[n/2]*.001,v[int(.95*n)]*.001,v[int(.99*n)]*.001,large,stalls,v[-1]*.001])

func stamp(label:String)->void:
	super.stamp(label)
	if label!="FAMILY ENDING":return
	RenderingServer.frame_post_draw.disconnect(capture_timing)
	var all:Array=[]
	for key in frames_by_mode:
		var temp:Array=frames_by_mode[key]
		if temp.size()>0:all.append_array(temp)
		if temp.size()>=120:report(key,temp)
	report("all",all)
	peaks.sort_custom(func(a,b):return a[0]>b[0])
	for j in mini(10,peaks.size()):
		var p:Array=peaks[j]
		print("WALK_PEAK %.2f ms at %.2f s (%s, step %d)"%[p[0]*.001,p[1],p[2],p[3]])
	expect(not g.headless and all.size()>1000,"no frame data")

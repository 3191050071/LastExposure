extends SceneTree
const Game=preload("res://scripts/game.gd")
const P=Game.P
const Track=preload("res://scripts/player.gd")
var g
var samples:=90
var rows:PackedStringArray=[]
var isolate:=""
var args:PackedStringArray

func _initialize()->void:
	go.call_deferred()

func go()->void:
	args=OS.get_cmdline_user_args()
	if "fast" in args:
		samples=49
	elif "accurate" in args:
		samples=205
	g=Game.new()
	g.testing=true
	g.sandbox="perf"
	root.add_child(g)
	g.new_session()
	Engine.max_fps=0
	RenderingServer.viewport_set_measure_render_time(g.view.get_viewport_rid(),true)
	print("Renderer: ",RenderingServer.get_current_rendering_method(),"   GPU ",RenderingServer.get_video_adapter_name())
	var qualities:=[2]
	if "tiers" in args:qualities=[2,1,0,3]
	if "lite" in args:qualities=[0]
	g.finish_intro()
	var base:Vector3=g.street.ROAD_ORIGIN
	if "entry" not in args and "profiles" not in args:
		for quality in qualities:
			g.opts.quality=quality
			g.apply_settings()
			g.player.place(base+g.street.ALLEY_START,base+g.street.ALLEY_VIEW)
			g.guide_time=.0
			g.new_goal=.0
			await record(str(quality)+"_street")
			if quality==2:
				g.player.place(base+Vector3(5.857,.02,3.143),base+Vector3(-1.962,1.599,1.49))
				g.player.lit=true
				await record(str(quality)+"_across")
	g.enter_shop()
	g.player.camera_owned=true
	g.phase=P.STUDIO
	g.exposures=[""]
	g.room.sync(P.STUDIO,0,{},true)
	var phases:=[
		["entry",0,Track.START,Track.START_TARGET],
		["desk",0,Vector3(-1.02,0.,4.517),Vector3(-1.113,1.083,3.243)],
		["mirror",0,Vector3(2.691,0.,-3.617),Vector3(5.321,1.181,-3.637)],
		["studio",1,Vector3(1.71,0.,-2.55),Vector3(1.05,1.274,-5.36)],
		["lab",0,Vector3(-3.688,0.,-.83),Vector3(-4.352,1.473,-3.176)],
		["hall",0,Vector3(7.273,0.,-3.572),Vector3(18.61,1.603,-3.61)],
		["flashlight",2,Vector3(1.121,.01,5.881),Track.START_TARGET],
		["home",0,Vector3(19.412,0.,-3.63),Vector3(22.78,1.23,-3.302)]]
	if "profiles" in args:phases=[phases[0],phases[2],phases[6]]
	for quality in qualities:
		g.opts.quality=quality
		g.apply_settings()
		for row in phases:
			if quality!=2 and row[0] not in ["entry","mirror","home"]:
				continue
			if "entry" in args and row[0]!="entry":
				continue
			var step:int=P.HALL if row[0]=="hall" else (P.TV if row[0]=="home" else P.STUDIO)
			g.phase=step
			g.exposures=["",""] if step>P.SECOND_BATH else [""]
			g.flowers=3 if step>P.HALL else 0
			g.entity.sync(step)
			g.room.sync(step,g.flowers,{},true)
			g.player.place(row[2]+Vector3.UP*.01,row[3])
			g.player.lit=row[1]==2
			g.player.set_aim(row[1]==1,true)
			g.new_goal=0.
			g.guide_time=.0
			g.lightning_at=500.
			var key:String=str(row[0])
			await record(str(quality)+"_"+key)
			if "profiles" in args:
				g.rig.env.volumetric_fog_enabled=false
				await record("no fog")
				g.room.quality(0)
				await record("no shadows")
				g.rig.env.ssao_enabled=false
				g.rig.env.glow_enabled=false
				await record("basic")
				g.room.quality(quality)
				g.rig.options(quality,1.)
	print("BENCHMARK_DONE ",g.view.size)
	g.title()
	g.leave()

func record(label:String)->void:
	for j in 23:
		await RenderingServer.frame_post_draw
	var values:Array[float]=[]
	var gpu:Array[float]=[]
	var cpu:Array[float]=[]
	var started:=Time.get_ticks_usec()
	var last:=started
	var calls:=0.
	var total:=0.
	for i in samples:
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		values.append((now-last)*.001)
		last=now
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(g.view.get_viewport_rid()))
		cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(g.view.get_viewport_rid()))
		calls+=g.view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		total+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	values.sort()
	gpu.sort()
	cpu.sort()
	var sec:float=(last-started)*.000001
	var row:="%12s | %6.1f fps | %5.2f ms | p95 %5.2f | gpu %5.2f cpu %5.2f | draws %d / %d | %s"%[label,samples/sec,values[samples/2],values[floori(.95*samples)],gpu[samples/2],cpu[samples/2],roundi(calls/samples),roundi(total/samples),g.view.size]
	print(row)
	rows.append(row)

extends "res://tests/performance.gd"
## Verify the same scene against the original per-material shadow maps.
var failures:=0

func batches(enabled:bool)->void:
	for pair in g.room.depth_batches:
		pair[0].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if enabled else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		pair[1].visible=enabled

func freeze(on:bool)->void:
	g.set_physics_process(not on)
	g.set_process(not on)
	g.view.render_target_update_mode=SubViewport.UPDATE_ALWAYS

func take(tag:String)->Image:
	for k in 11:await RenderingServer.frame_post_draw
	var frame:Image=g.view.get_texture().get_image()
	if "all" in args:frame.save_png("res://captures/light_"+tag+".png")
	return frame

func compare(a:Image,b:Image)->void:
	var err:=0.
	var affected:=0
	var worst:=0.
	var total:=0
	for y in range(3,a.get_height(),4):
		for x in range(3,a.get_width(),4):
			var d:Color=a.get_pixel(x,y)-b.get_pixel(x,y)
			var n:=maxf(absf(d.r),maxf(absf(d.b),absf(d.g)))
			err+=n
			if n>.075:affected+=1
			worst=maxf(worst,n)
			total+=1
	var ratio:=float(affected)/total
	print("delta  avg %.5f peak %.5f pixels>0.075 %.4f%%"%[err/total,worst,ratio*100.])
	if ratio>.014 or err/total>.006:failures+=1

func go()->void:
	args=OS.get_cmdline_user_args()
	samples=191 if "accurate" in args else 70
	g=Game.new()
	g.testing=true
	g.sandbox="test_depth"
	root.add_child(g)
	Engine.max_fps=0
	RenderingServer.viewport_set_measure_render_time(g.view.get_viewport_rid(),true)
	g.title_mode=false
	g.opts.quality=2
	g.apply_settings()
	# Keep moving casters in both samples to isolate the batch change.
	for fan in g.room.spins:
		for blade:MeshInstance3D in fan[0].find_children("*","MeshInstance3D",true,false):
			blade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	g.screen_mode("play")
	g.transition=.0
	g.new_goal=.0
	g.guide_time=.0
	g.lightning_at=500.
	print("Batches ",g.room.depth_batches.size())
	for row in [
		["entry",P.STUDIO,Track.START,Track.START_TARGET],
		["cabinet",P.PHONE,Vector3(-1.02,.01,4.517),Vector3(-1.113,1.083,3.243)],
		["lab",P.LOCK,Vector3(-3.688,.01,-.83),Vector3(-4.352,1.473,-3.176)],
		["studio",P.STUDIO,Vector3(1.71,.01,-2.55),Vector3(1.05,1.274,-5.36)],
		["home",P.TV,Vector3(19.412,.01,-3.63),Vector3(22.78,1.23,-3.302)],
		["hall",P.HALL,Vector3(7.273,.01,-3.572),Vector3(18.61,1.603,-3.61)],
		["shelf",P.LAST,Vector3(-4.333,.01,-5.678),Vector3(-4.535,1.05,-6.897)]
	]:
		g.phase=row[1]
		g.room.sync(g.phase,0,{},true)
		g.entity.sync(g.phase)
		g.player.place(row[2],row[3])
		for j in 9:await RenderingServer.frame_post_draw
		g.room.flicker=.0
		batches(false)
		await record(row[0]+"_raw")
		batches(true)
		await record(row[0]+"_new")
		freeze(true)
		batches(false)
		var old:=await take(row[0]+"_raw")
		batches(true)
		var fused:=await take(row[0]+"_new")
		compare(old,fused)
		freeze(false)
	print("SHADOW_MERGE ",failures," failures")
	g.title()
	g.leave(1 if failures>0 else 0)

extends SceneTree
const Game=preload("res://scripts/game.gd")
const P=Game.P
var g
var fails:=0
var checks:=0
var args:PackedStringArray

func _initialize()->void:
	go.call_deferred()

func expect(value:bool,desc:String)->void:
	checks+=1
	if not value:
		fails+=1
		push_error("ENDINGS "+desc)

func until(t:float)->void:
	while g.mode=="ending" and g.mode_time<t:
		await process_frame
	if not g.headless:await RenderingServer.frame_post_draw

func snap(i:int,point:int)->void:
	if g.headless or "none" in args:return
	var id:=str(i)+"_"+str(point)
	if not "all" in args and not id in args and not str(i) in args:return
	var image:=root.get_texture().get_image()
	image.save_png("res://captures/cine_"+id+".png")
	print(id," at ",snappedf(g.mode_time,.01))

func go()->void:
	args=OS.get_cmdline_user_args()
	g=Game.new()
	g.testing=true
	g.sandbox="endfilm" if DisplayServer.get_name()!="headless" else "endfilm_logic"
	root.add_child(g)
	g.opts.quality=0 if "lite" in args else 2
	g.opts.reduced="reduced" in args
	g.apply_settings()
	g.store.endings.clear()
	g.store.checkpoint={"version":2,"phase":P.LAST,"flowers":3,"notes":{},"exposures":["","",""],"serial":0,"seconds":8.003,"snapshots":[]}
	g.restore_session(true)
	for index in [2,0,1]:
		if "fast" in args and str(index) not in args:
			continue
		g.show_ending(index)
		expect(g.mode=="ending" and g.ending==index and not g.replay,"start")
		var checksum:=FileAccess.get_sha256(g.store.root+"last.json")
		var points:=[1.19,3.09,4.93,6.118,7.729,9.913,12.569]
		for j in points.size():
			await until(points[j])
			await snap(index,j)
			expect(g.mode=="ending" and g.player.head.global_transform.is_finite(),"stable")
			if j==2:
				if index==0:
					expect(g.street.active and g.outro.window_frame.visible,"show window")
				if index==1:
					expect(g.room.clock_resumed and g.room.clock_minute==16,"passing time")
				if index==2 and not g.headless:
					expect(g.outro.family.visible and not g.room.groups.veil.visible,"family present")
					for i in 2:
						var family=g.outro.family
						expect(absf(family.upper[i].position.distance_to(family.cuffs[i].position)-family.ARM)<.001,"upper arm")
						expect(absf(family.hands[i].position.distance_to(family.cuffs[i].position)-family.FOREARM)<.001,"forearm")
			if j==4 and index==1:expect(g.street.active and g.street.dawn==1.,"morning")
		expect(index in g.store.endings,"unlocked")
		g.execute("end_load")
		expect(g.mode=="play" and not g.street.active and g.outro.chapter==-1,"go back")
		expect(not g.room.clock_resumed and g.room.clock_minute==15,"clock restored")
		expect(g.room.groups.veil.visible,"reset cloth")
		expect(g.phase==P.LAST and g.room.visible,"restore scene")
		g.title()
		g.execute("collection")
		g.execute("ending_"+str(index))
		await until(3.474)
		expect(g.replay and g.mode=="ending","repeat")
		g.primary("skip")
		expect(g.mode_time>g.Finale.READY_AT,"skip")
		await process_frame
		g.back()
		expect(g.mode=="gallery" and not g.street.active and g.outro.chapter==-1,"return to scrapbook")
		expect(FileAccess.get_sha256(g.store.root+"last.json")==checksum,"no replay progress writes")
		g.back()
		g.restore_session()
	print("ENDING_FILMS ",checks," checks / ",fails," failures")
	g.leave(1 if fails else 0)

extends "res://tests/playthrough.gd"
var road
var job
var origin:Vector3
var digest:String

func snap(label:String)->void:
	if failed or g.headless or ("all" not in cmd and label not in cmd):
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://captures/cb_"+label+".png")
	stamp(label)

func check_store(stage:int,finished:=false)->void:
	var store=Game.Store.new()
	store.setup(g.sandbox)
	expect(store.interlude.step==stage,"expected stage saved "+str(stage))
	expect(store.interlude.finished==finished,"expected unlock")
	expect(store.interlude.photos.size()==mini(2,stage),"file count")
	expect(FileAccess.get_sha256(g.store.root+"last.json")==digest,"main save untouched")
	expect(store.has_save() and store.checkpoint.street==1,"valid story save")
	for file in store.interlude.photos:
		expect(store.photo(file)!=null,"readable independent photograph")

func resume_at(stage:int)->void:
	tap(KEY_P)
	await wait_for(.07)
	g.execute("title")
	g.execute("ok")
	expect(g.mode=="title" and not job.active and not road.active,"quit short story")
	g.store.setup(g.sandbox)
	g.opts=g.store.prefs
	g.apply_settings()
	g.execute("collection")
	g.execute("callback")
	await wait_for(.276)
	expect(job.stage==stage and g.mode=="memory_intro","retained progress")
	tap(KEY_E)
	await wait_for(.729)
	expect(g.mode=="play" and job.active,"continued from story menu")

func go()->void:
	g=Game.new()
	g.testing=true
	g.sandbox="last_coin"
	root.add_child(g)
	g.opts=Game.Store.DEFAULTS.duplicate(true)
	g.opts.quality=0 if "lite" in cmd else 2
	g.opts.assist="assist" in cmd
	g.opts.reduced="assist" in cmd
	g.opts.hold="hold" in cmd
	g.store.prefs=g.opts
	g.apply_settings()
	road=g.street
	job=g.callback
	origin=road.ROAD_ORIGIN
	g.new_session()
	await wait_for(.212)
	g.title()
	g.store.endings=[]
	g.store.interlude={"step":0,"finished":false,"photos":[]}
	g.store.save_options()
	digest=FileAccess.get_sha256(g.store.root+"last.json")
	g.execute("collection")
	g.execute("callback")
	expect(g.mode=="gallery" and not job.active,"story locked")
	g.store.unlock(2)
	await wait_for(1.06)
	await snap("gallery")
	g.execute("callback")
	if not expect(g.mode=="memory_intro" and job.active,"intro"):
		return
	await wait_for(1.021)
	await snap("intro")
	tap(KEY_ENTER)
	await wait_for(.791)
	expect(g.mode=="play","start")
	tap(KEY_TAB)
	await wait_for(.213)
	expect(g.mode=="memory_book","first plate")
	await snap("map")
	tap(KEY_M)
	tap(KEY_H)
	tap(KEY_H)
	await wait_for(.277)
	expect(g.hint_level==1,"instructions")
	await snap("hint")
	tap(KEY_H)
	await wait_for(.34)
	trigger(KEY_Q,true)
	await wait_for(.427)
	await snap("offset")
	tap(KEY_E)
	expect(not job.valid_pose and job.stage==0,"reject bad location")
	trigger(KEY_Q,false)
	if g.player.aiming:tap(KEY_Q)
	await wait_for(.351)
	for i in 2:
		var target:Vector3=origin+road.SUBJECTS[i]
		var destination:Vector3=origin+road.STATIONS[i]
		await walk(destination.x,destination.z,false,target)
		if failed:return
		await look_at_point(target)
		await snap("pose"+str(i))
		trigger(KEY_Q,true)
		await wait_for(.703)
		if i==1 and not g.opts.assist:
			expect(job.valid_pose and job.aligned and not job.matched,"bad focal length")
			await snap("zoom")
			tap(KEY_E)
			expect(job.stage==1,"reject wrong zoom")
			tap(KEY_Z)
			tap(KEY_Z)
			await wait_for(1.123)
		await snap("match"+str(i))
		if not expect(job.matched and g.focus_level>.93,"focused "+str(i)+" "+job.cue()):
			return
		tap(KEY_E)
		trigger(KEY_Q,false)
		await wait_for(.38)
		expect(job.stage==i+1 and not g.player.aiming,"exposure received")
		check_store(i+1)
		await snap("echo"+str(i))
		if i==0:
			tap(KEY_M)
			await wait_for(.144)
			await snap("map1")
			tap(KEY_TAB)
		if "reload" in cmd:
			await resume_at(i+1)
	await wait_for(2.428)
	expect(not g.entity.witness.visible,"the street clears")
	tap(KEY_TAB)
	await wait_for(.184)
	await snap("phone_map")
	tap(KEY_E)
	await walk(origin.x+6.661,6.093,false,origin+road.RECEIVER)
	await look_at_point(origin+road.RECEIVER)
	expect(g.interaction=="payphone","reachable pay phone")
	await snap("phone")
	tap(KEY_E)
	await wait_for(1.651)
	expect(g.mode=="dialogue","answering")
	await snap("answer")
	if speedrun:
		tap(KEY_ESCAPE)
	else:
		await wait_for(18.037)
		await snap("sun")
		await wait_for(7.621)
	await wait_for(.527)
	expect(g.mode=="play" and job.stage==3,"hang up")
	check_store(3)
	if "reload" in cmd:
		await resume_at(3)
	await snap("ret")
	await walk(origin.x-3.001,2.321,false,origin+road.PARASOL)
	await look_at_point(origin+road.PARASOL)
	expect(g.interaction=="parasol","return to the umbrella")
	await snap("umbrella")
	tap(KEY_E)
	await wait_for(1.357)
	expect(g.mode=="memory_end","completed interlude")
	await snap("end")
	check_store(0,true)
	tap(KEY_E)
	expect(g.mode=="gallery" and not g.callback.active and not road.active,"gallery menu restored")
	await wait_for(.629)
	await snap("final")
	var persisted=Game.Store.new()
	persisted.setup(g.sandbox)
	expect(persisted.interlude.get("album",[]).size()==2,"print archive")
	g.execute("memory_album")
	await wait_for(.367)
	expect(g.mode=="memory_end" and not job.active,"archived spread")
	tap(KEY_ESCAPE)
	g.execute("callback")
	tap(KEY_E)
	tap(KEY_P)
	g.execute("retry")
	g.execute("ok")
	expect(g.mode=="memory_intro" and job.stage==0,"restart")
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	expect(g.mode=="title","back")
	g.execute("continue")
	await wait_for(.523)
	expect(not job.active and road.active and not g.player.camera_owned,"no cross-contamination")
	expect(g.sound.phone.position==g.Sound.RING_POS,"phone restored")
	if not failed:
		print("CALLBACK_OK ",checks," checks ",snappedf(walked,.1)," m traveled")
		g.leave()

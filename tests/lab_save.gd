extends "res://tests/reel_run.gd"
## In particular, exercise the paths where not a single frame is rendered
## between clicking the shutter and loading, retrying or leaving the game.

func new_print()->String:
	var picture:=Image.create(1600,1066,false,Image.FORMAT_RGBA8)
	picture.fill(Color("dd7032"))
	var name_:String=g.store.add_photo(picture,true)
	r.prints["clip"]=name_
	return name_

func check_disk(file:String)->void:
	var absolute:String=g.store.root+"prints/"+file
	verify(FileAccess.file_exists(absolute) and not FileAccess.file_exists(absolute+".part"),"Final path only")
	var clean=r.Storage.new()
	clean.setup(g.sandbox)
	var result=clean.photo(file)
	verify(result!=null and result.get_width()==1440 and result.get_height()==959,"Full-size JPEG from disk")
	if result:
		var color:Color=result.get_image().get_pixel(73,57)
		verify(color.r>.8 and color.g>.4 and color.b<.28,"Original colors preserved")
	verify(clean.read_dict(r.slot).prints.get("clip","")==file,"New game can read print reference")

func go()->void:
	await setup_game()
	r.start("clip")
	var store=g.store
	var first:=new_print()
	verify(store.exposure!=null and store.photo(first)!=null,"Immediate preview, pending disk result")
	r.save()
	verify(store.deferred_slot==r.slot and store.deferred_content.prints.clip==first,"Pending checkpoint")
	var eye:Vector3=g.player.position
	g.player.position+=Vector3.LEFT
	var saved:Dictionary=store.read_dict(r.slot)
	verify(is_equal_approx(float(saved.place[0]),eye.x),"Use position at capture, not at completion")
	verify(store.exposure==null and store.deferred_slot.is_empty(),"Read waits for commit")
	check_disk(first)
	var next:=new_print()
	r.save(false)
	r.facts["just_seen"]=true
	r.save(false)
	var cutoff:=Time.get_ticks_msec()+8000
	while store.exposure and Time.get_ticks_msec()<cutoff:await process_frame
	verify(store.exposure==null and store.read_dict(r.slot).facts.get("just_seen",false),"Multiple updates keep the latest snapshot")
	check_disk(next)
	var repeated:=new_print()
	r.save(false)
	var last:=new_print()
	verify(FileAccess.file_exists(store.root+"prints/"+repeated),"Next shutter waits for prior photo")
	r.save(false)
	g.restore_session(false)
	verify(store.exposure==null and r.prints.clip==last,"Restore without yielding")
	check_disk(last)
	# Simulate a disk failure after the preview, without altering permissions.
	store.exposure=r.Storage.PrintJob.new()
	store.exposure.task=WorkerThreadPool.add_task(func():pass)
	r.save(false)
	store.finish_pending(true)
	verify(not store.can_write and store.failures.has("photos"),"Photo failure reaches HUD state")
	verify(store.read_dict(r.slot).stage==r.stage,"Progress recovered independently of images")
	var recovered:=new_print()
	r.save(false)
	g.title()
	verify(store.can_write and not store.in_lab and not store.exposure,"Title waits for retry and exits lab")
	check_disk(recovered)
	r.start("film37")
	r.station37("tail")
	for press in 5:r.feed()
	verify(store.deferred_slot==r.slot and store.deferred_content.facts.position37==36,"Batch the feed lever inputs")
	g._process(.01)
	verify(store.deferred_slot.is_empty() and store.read_dict(r.slot).facts.position37==36,"One frame publishes the last position")
	r.feed()
	g.checkpoint(false)
	verify(store.deferred_slot.is_empty() and store.read_dict(r.slot).facts.position37==37,"Explicit save flushes unrendered controls")
	g.title()
	var legacy:String=store.add_photo(Image.create(24,16,false,Image.FORMAT_RGB8),false)
	verify(not store.exposure and FileAccess.file_exists(store.root+"prints/"+legacy),"Classic photos still synchronous")
	verify(before==store.read_dict("last"),"Classic save unchanged")
	r.start("clip")
	var final_shot:=new_print()
	r.save()
	g.leave()
	verify(store.exposure==null and g.stop_requested,"Quit drains pending photograph")
	check_disk(final_shot)
	print("LAB_SAVE ",checks," checks, ",errors," failures")

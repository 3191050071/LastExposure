extends "res://tests/last_roll.gd"

func go()->void:
	await setup_game()
	r.start("film37")
	if "assist" not in options:
		r.taps.reset({"first_taps":1,"other_taps":6,"chosen_taps":7})
		r.taps.snapshot(r.facts)
	await physics_frame
	await tail()
	if errors:done();return
	var fork_data:Dictionary=g.store.read_dict(r.Storage.FORK)
	for k in 2:
		use("chairs" if k==0 else "shade37",Vector3(1.716,.015,-3.764) if k==0 else Vector3(-3.71,.017,-1.126))
		tick(3.14)
		key(KEY_D)
		key(KEY_E)
		await through(k)
		if errors:done();return
		r.action("watchend")
		verify(r.work=="show37","Rewatch")
		verify(r.last_knocks.is_empty(),"Rewind the last call on replay")
		tick(2.)
		key(KEY_ESCAPE)
		verify(r.work=="cardend","Skip")
		r.action("fork37")
		if r.work=="rewind37":g.execute("confirm_visit")
		verify(r.stage=="negative37" and g.mode=="play" and r.work=="" and g.player.camera_owned,"Restore decision")
		verify(fork_data==g.store.read_dict(r.Storage.FORK),"Fork unchanged")
		await physics_frame
	if errors:done();return
	await spots()
	await align()
	if errors:done();return
	key(KEY_E)
	for pair in [[1.34,"projection01"],[1.35,"projection03"]]:
		tick(pair[0])
		await photo(pair[1])
	keys([KEY_A,KEY_A,KEY_A])
	tick(2.67)
	await photo("projection05")
	tick(1.41)
	await photo("projection06")
	keys([KEY_D,KEY_D,KEY_D,KEY_D])
	tick(1.21)
	await photo("projection08")
	tick(1.27)
	await photo("projection09")
	tick(10.23-r.negatives.seconds)
	await photo("projection10")
	verify(r.negatives.allowed,"Release enabled")
	if errors:done();return
	key(KEY_E)
	await through(2)
	if errors:done();return
	verify(g.store.collected()==7,"All endings unlocked")
	g.execute("take37")
	tick(2.67)
	verify(g.mode=="title" and r.morning and not r.active,"Dawn title")
	await photo("dawntitle")
	tick(5.)
	verify(r.cue_key=="dawnrecord","Hidden tape begins")
	await photo("dawntape")
	var age:float=r.title_age
	var speaking:bool=g.sound.voice.playing
	g.execute("collection")
	tick(.91)
	verify(g.mode=="gallery" and g.sound.is_paused and r.title_age==age,"The morning voice pauses with the subtitle clock behind the album")
	if speaking:verify(g.sound.voice.stream_paused,"Pause the playing voice itself")
	key(KEY_ESCAPE)
	verify(g.mode=="title" and not g.sound.is_paused and r.title_age==age,"Resume the same line")
	if speaking:verify(not g.sound.voice.stream_paused,"Resume voice output")
	tick(14.)
	verify(r.music_on and r.underscoring=="piano","Piano after tape")
	g.execute("roll37")
	await photo("rollfinished")
	verify(not r.fork.is_empty(),"Story selection finds fork")
	g.execute("return_fork")
	if r.work=="rewind37":g.execute("confirm_visit")
	verify(r.stage=="negative37" and not r.morning and not r.dawn.visible and g.sound.score_scene=="","Studio cleared")
	verify(g.store.read_dict(r.Storage.FORK)==fork_data,"Original branch data preserved")
	g.title()
	verify(before==g.store.read_dict("last"),"Original save unaffected before explicitly starting classic")
	var story_save:Dictionary=g.store.read_dict(r.Storage.STORY)
	g.new_session()
	verify(story_save==g.store.read_dict(r.Storage.STORY),"Starting classic keeps story checkpoint")
	before=g.store.read_dict("last")
	verify(not r.active and not r.dawn.visible and g.room.groups.shop_camera.visible,"No photo in classic campaign")
	done()

func through(index:int)->void:
	verify(r.work=="show37" and r.end_index==index,"Begin ending "+str(index))
	if r.work!="show37":return
	var checkpoint:Dictionary=g.store.read_dict(r.Storage.STORY)
	for moment in [[1.652,"a"],[4.917,"b"],[6.041,"c"],[10.816,"d"],[15.616,"e"],[18.184,"f"],[21.437,"g"],[24.226,"h"]]:
		if moment[0]>r.DURATION[index]-.9:continue
		if index==2 and moment[1]=="g":
			tick(19.59-r.ending_time)
			await photo("reaching")
			var tip:Vector3=r.dawn.groups.Paintbrush.transform*(Vector3.DOWN*.046)
			verify(tip.y>.022 and tip.y<.038,"Brush stops above the print")
			tick(20.32-r.ending_time)
			await photo("settled")
			verify(r.dawn.groups.NingHand.visible and r.dawn.groups.NingHand.global_basis.z.y<-.95,"Ning's palm faces Dad's writing hand")
		tick(moment[0]-r.ending_time)
		await photo("end"+str(index)+moment[1])
		if index==0 and moment[1]=="f":
			verify(r.last_knocks.is_empty(),"Leave room for the last line")
			var code:=[1,0,0] if "assist" in options else [0,1,1]
			var when:float=r.FINAL_CALL
			for i in 3:
				tick(when-r.ending_time+.004)
				verify(r.last_knocks==code.slice(0,i+1),"Same call after a fork and a reload")
				var finger:Node3D=r.dawn.groups.BehindGlass
				var tip:Vector3=finger.transform*r.dawn.MIRROR_PAD
				verify(finger.is_visible_in_tree() and tip.z>.072 and tip.z<.084,"Inside the mirror at beat "+str(i))
				if i==2:await photo("knocking")
				when+=r.taps.interval(code[i]==1)
			tick(.483)
			verify(r.last_knocks.size()==3 and r.dawn.groups.BehindGlass.position.z<.047,"No answering fourth beat")
	tick(r.DURATION[index]-r.ending_time+1.48)
	if index>0:verify(r.last_knocks.is_empty(),"The other endings have no trapped reflection")
	verify(r.work=="cardend" and r.award_ok,"Ending card")
	verify((g.store.collected()&(1<<index))!=0,"Badge saved")
	g.checkpoint()
	verify(g.store.read_dict(r.Storage.STORY)==checkpoint,"Keep return point")
	await photo("result_"+str(index))

func done()->void:
	g.title()
	verify(before==g.store.read_dict("last"),"Classic still unchanged")
	print("DAWN ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)

extends Node
## Optional packaged self-test. Invoked only with '-- --verify --tour'. It owns a
## dedicated subdirectory and never reads or writes the player's story progress.
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const Disk=preload("res://scripts/store.gd")
var g
var errors:=0
var checks:=0
var evidence:=""
var durations:Array=[]
var elapsed_start:=0

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		errors+=1
		push_error("Package test failed: "+label)

func wait(duration:float)->void:
	var limit:float=g.elapsed+duration
	while g.elapsed<limit:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw

func sample(key:String,duration:=.17)->void:
	await wait(duration)
	var img:=get_viewport().get_texture().get_image()
	if img==null or img.is_empty():
		check(false,key+" empty")
		return
	var lo:=1.
	var hi:=0.
	for i in 41:
		for j in 28:
			var pixel:=img.get_pixel(img.get_width()*i/41,img.get_height()*j/28)
			lo=minf(lo,pixel.v)
			hi=maxf(hi,pixel.v)
	check(hi-lo>.133,key+" image range")
	check(img.save_png(evidence+key+".png")==OK,key+" save")

func hand_in(n:int)->void:
	await move(g.RED_LIGHT,g.TRAY_VIEW)
	g.activate("trays")
	check(g.mode=="develop","trays "+str(n))
	if g.mode!="develop":
		return
	g.dip("test")
	var band:Vector2=g.develop_band()
	g.develop_value=(band.x+band.y)*.5
	g.lift("test")
	check(g.mode=="photo","print "+str(n))
	await sample("print"+str(n),.667)
	check(g.other.selected!=null,"second photo "+str(n))
	g.sheet(1)
	await sample("other"+str(n),.503)
	check(g.other.showing,"second print "+str(n))
	g.sheet(-1)
	g.back()

func move(p:Vector3,to:Vector3)->void:
	g.player.place(Vector3(p.x,.011,p.z),to)
	await wait(.177)

func expose(p:Vector3,label:String,expect:int)->void:
	if g.player.aiming:
		g.aim(false)
	await move(p,g.room.target_point())
	g.cooldown=.0
	g.aim(true)
	await sample(label,2.641 if g.phase==P.MIRROR else .713)
	check(g.focus_level>=.93,label+" focus")
	g.shutter()
	check(g.phase==expect,label+" stage")
	await wait(.427)

func tour_extras(base:Vector3)->void:
	g.store.contacts.clear()
	var where:=Vector3(-.606,.01,4.313)
	await move(where,g.room.interactive.bell.pos)
	check(g.interaction=="bell","desk bell")
	for i in 3:
		g.activate("bell")
		await wait(.237)
	await move(where,g.echoes.CROWD[0]+Vector3.UP*1.521)
	g.aim(true)
	await sample("waiting",1.496)
	check(g.focus_data.get("echo",-1)==0 and g.focus_level>=.93,"hidden plate is visible")
	g.shutter()
	await wait(.421)
	check(g.store.contacts.has("0") and g.phase==P.LAST,"hidden plate developed")
	g.title()
	var untouched:=FileAccess.get_sha256(g.store.root+"last.json")
	g.callback.start(true)
	await sample("short",.517)
	g.callback.begin_walk()
	for i in 2:
		await move(base+g.street.STATIONS[i],base+g.street.SUBJECTS[i])
		g.aim(true)
		g.player.zoom=g.street.FOCAL[i]
		await sample("match"+str(i),1.118)
		check(g.focus_level>.93 and g.callback.matched,"corner registration "+str(i))
		g.shutter()
		await wait(1.063)
		check(g.callback.stage==i+1,"contact saved "+str(i))
	await move(base+Vector3(6.661,.01,6.093),base+g.street.RECEIVER)
	check(g.interaction=="payphone","public phone")
	g.activate(g.interaction)
	await sample("lastcoin",1.432)
	check(g.mode=="dialogue","conversation")
	if g.mode=="dialogue":
		g.next_line(true)
	await wait(.713)
	check(g.callback.stage==3,"dawn")
	await move(base+Vector3(-3.001,.01,2.321),base+g.street.PARASOL)
	check(g.interaction=="parasol","umbrella")
	g.activate(g.interaction)
	await sample("memory",1.189)
	check(g.mode=="memory_end","short complete")
	var archive=Disk.new()
	archive.setup("installation_check")
	check(archive.interlude.finished and archive.interlude.get("album",[]).size()==2,"short film roll")
	check(archive.contacts.has("0") and archive.photo(archive.contacts.get("0",""))!=null,"hidden album")
	check(FileAccess.get_sha256(g.store.root+"last.json")==untouched,"independent progress")
	g.title()
	g.restore_session()
	check(g.phase==P.LAST and g.mode=="play" and not g.callback.active,"main route restored")

func run(game)->void:
	g=game
	if not g.testing or g.store.root!="user://tests/installation_check/":
		g.leave(1)
		return
	elapsed_start=Time.get_ticks_msec()
	evidence=g.store.root+"images/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(evidence))
	if g.low_spec:
		check(g.opts.quality==0 and is_equal_approx(g.opts.resolution,.75) and not g.opts.fullscreen,"safe launch")
		check(g.store.temporary_options.size()==3,"temporary display profile")
	check(g.room.interactive.size()==28,"hotspots")
	check(g.ui.style_title!=null,"calligraphy")
	check(g.sound.music.size()==14,"music and room tones")
	check(g.ui.heading.has_char("影".unicode_at(0)),"heading font")
	check(g.ui.HAND.has_char("棠".unicode_at(0)),"handwriting")
	for id in ["v_call1","v_tape3","burn","shutter","thunder","found","focus","curtain","ring","charge","button","wrong","scare","bell","v_whisper8","v_whisper9","v_whisper10","rollgate","wet4","keys","cycle","eaves","v_memory1","v_memory4","v_whisper14","callback"]:
		var clip=g.sound.get_clip(id)
		check(clip!=null and clip.get_length()>.018,"sound "+id)
	await sample("title")
	g.new_session()
	g.finish_intro()
	await sample("alley",1.01)
	check(g.street.active,"alley")
	var base:Vector3=g.street.ROAD_ORIGIN
	await move(base+Vector3(6.971,.02,2.659),g.street.interactive.street_bike.pos)
	check(g.interaction=="street_bike","bike")
	await sample("key")
	g.activate(g.interaction)
	await move(base+Vector3(2.376,.02,2.15),base+g.street.DOOR_CENTER)
	check(g.interaction=="street_gate","gate")
	g.activate(g.interaction)
	await wait(2.319)
	check(not g.street.active and g.mode=="play","street complete")
	await sample("shop",.88)
	await move(Vector3(-1.18,.0,4.384),g.room.interactive.phone.pos)
	check(g.interaction=="phone","counter")
	g.activate("phone")
	await sample("voice",1.01)
	check(g.sound.voice.stream!=null,"phone voice")
	g.next_line(true)
	g.activate("camera")
	await expose(g.FIRST_FLOOR,"frame",P.FIRST_BATH)
	await hand_in(0)
	g.activate("clock")
	g.dial=[8,15]
	g.submit_lock()
	await wait(1.16)
	await expose(Story.BRASS_X,"chair",P.SECOND_BATH)
	await sample("hunt",.39)
	check(g.entity.active() and g.entity.main.visible,"shadow")
	g.open_album(3)
	await sample("route",.29)
	check(g.directions.drawing and g.directions.route.size()>1,"route to darkroom")
	g.back()
	await hand_in(1)
	g.activate("records")
	g.dial=[9,6,2]
	g.submit_lock()
	await wait(1.13)
	g.activate("recorder")
	g.next_line(true)
	await expose(Vector3(2.844,.0,-3.488),"mirror",P.HALL)
	await wait(1.18)
	for i in 3:
		var goal:Vector3=g.room.target_point()
		await expose(Vector3(goal.x,.0,-3.6),"flower"+str(i),P.TUNING if i==2 else P.HALL)
		if errors>4:
			g.leave(1)
			return
	await wait(.78)
	await move(Vector3(22.317,.0,-3.65),Story.TARGETS[2])
	g.activate("tv")
	await sample("signal",2.516)
	g.turn_wheel(5,0)
	g.turn_wheel(5,1)
	await sample("station",.684)
	g.submit_lock()
	await expose(g.TV_FLOOR,"television",P.THIRD_BATH)
	await hand_in(2)
	var d=Disk.new()
	d.setup("installation_check")
	check(d.has_save() and int(d.checkpoint.get("phase",-1))==P.LAST,"save rotation")
	if d.has_save():
		check(d.checkpoint.exposures.size()==3,"three photographs")
		for file in d.checkpoint.exposures:
			check(d.photo(file)!=null,"read back JPEG")
			check(d.photo(d.other_name(file))!=null,"read back reverse JPEG")
	g.show_ending(1)
	g.skip_ending()
	await sample("ending")
	g.title()
	g.night.start(719)
	g.night.prepare()
	g.night.accept()
	await sample("night",.861)
	check(g.night.active,"night tickets")
	g.title()
	g.restore_session()
	check(g.phase==P.LAST and g.mode=="play","return to story")
	await tour_extras(base)
	g.title()
	g.execute("collection")
	g.execute("deck")
	await sample("soundtrack",1.279)
	check(g.mode=="deck" and g.deck.active and g.deck.machine.playing,"soundtrack")
	check(absf(g.deck.lengths[6]-52.103)<.09,"B-side present")
	check(g.sound.music.theme.stream.loop and not g.deck.machine.stream.loop,"reel stream isolation")
	g.deck.toggle()
	g.deck.jump(37.)
	check(g.deck.halted and absf(g.deck.position-37.)<.01,"scrub")
	g.back()
	check(g.mode=="gallery" and not g.deck.machine.playing,"close deck")
	g.back()
	g.restore_session(true)
	g.show_ending(2)
	await sample("reunion",5.723)
	check(g.outro.family!=null and g.outro.family.visible,"three sitters")
	g.skip_ending()
	g.execute("print_page")
	await sample("proof",.857)
	check(g.mode=="proof" and g.press.ready and g.press.photos.size()==6,"proof preview")
	g.execute("stamp_page")
	await wait(.42)
	check(g.press.saved!="" and FileAccess.file_exists(g.press.saved),"save contact sheet")
	g.back()
	check(g.mode=="ending","return from photo printing")
	g.execute("end_load")
	check(g.mode=="play" and not g.outro.family.visible,"reset after film")
	print("INSTALLATION_OK tour ",checks," checks / ",errors," failures, ",Time.get_ticks_msec()-elapsed_start," ms. Images ",ProjectSettings.globalize_path(evidence))
	g.leave(1 if errors>0 else 0)

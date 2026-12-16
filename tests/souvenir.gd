extends "res://tests/double.gd"
## Test saving personalised prints using no files from a normal session.

func validate(tag:String)->void:
	check(g.mode=="proof" and g.press.ready,"ready "+tag)
	if not g.press.ready:return
	await wait(.557)
	snap("proof_"+tag)
	g.execute("stamp_page")
	await wait(.214)
	var path:String=g.press.saved
	check(path.begins_with(g.store.root+"prints/proofs/"),"private path")
	check(FileAccess.file_exists(path),"saved")
	if not FileAccess.file_exists(path):return
	var source:=Image.new()
	var error:=source.load_jpg_from_buffer(FileAccess.get_file_as_bytes(path))
	check(error==OK and source.get_size()==Vector2i(2400,1600),"print size")
	check(source.get_pixel(199,133).v>.06,"paper visible")
	print(tag," ",path.get_file()," ",FileAccess.get_file_as_bytes(path).size())
	snap("saved_"+tag)
	g.execute("stamp_page")
	check(g.press.saved==path,"no double saves")
	g.back()
	check(g.press.printer==null,"teardown")

func begin()->void:
	args=OS.get_cmdline_user_args()
	g=Game.new()
	g.testing=true
	g.sandbox="proofs"
	root.add_child(g)
	g.title_mode=false
	g.opts.quality=0 if "lite" in args else 2
	g.apply_settings()
	g.exposures=[]
	g.store.contacts.clear()
	g.store.checkpoint={}
	var places:=[g.FIRST_FLOOR,S.BRASS_X,g.TV_FLOOR]
	for i in 3:
		g.clean_transients()
		g.phase=[P.PORTRAIT,P.STUDIO,P.TV][i]
		g.flowers=3 if i==2 else 0
		g.room.sync(g.phase,g.flowers,g.notes,true)
		g.entity.sync(g.phase)
		g.screen_mode("play")
		g.player.camera_owned=true
		g.player.place(places[i]+Vector3.UP*.01,S.TARGETS[i])
		g.player.set_aim(true,true)
		g.transition=0.
		await wait(.734)
		g.shutter()
		await wait(.43)
		check(g.exposures.size()==i+1,"photo")
		if fails>0:
			g.leave(1)
			return
		g.player.place(g.RED_LIGHT,g.TRAY_VIEW)
		await wait(.584)
		g.activate("trays")
		g.dip("test")
		g.develop_value=g.develop_band().x+.063
		g.lift("test")
		g.back()
		await wait(.283)
		if i==0 and not g.headless:
			g.open_album(0)
			g.execute("print_page")
			await wait(.317)
			check(g.press.photos[0]!=null and g.press.photos[1]==null and g.press.photos[3]!=null,"one pair")
			await validate("first")
			check(g.mode=="album" and g.page==0,"album back")
			g.back()
	for key in S.KEEPSAKES:
		g.notes[key]=true
	g.player.place(Vector3(2.061,.01,5.973),Vector3(-.423,1.071,2.388))
	g.player.set_aim(true,true)
	g.cooldown=.0
	await wait(.653)
	g.shutter()
	await wait(.627)
	check(g.snapshots.size()==1 and g.snapshots[0].zone=="前厅","taking a real print")
	g.show_ending(2)
	g.skip_ending()
	var unchanged:=FileAccess.get_sha256(g.store.root+"last.json")
	if not g.headless:
		await wait(.382)
		snap("proof_link")
		var old_time:float=g.mode_time
		g.execute("print_page")
		await wait(.34)
		check(g.press.photos.size()==6 and g.press.edition==2 and not null in g.press.photos,"all six")
		await validate("full")
		check(g.mode=="ending" and g.mode_time>=old_time and g.ending==2,"restore end screen")
		check(unchanged==FileAccess.get_sha256(g.store.root+"last.json"),"unchanged story")
		g.execute("end_load")
		g.open_album(2)
		g.execute("shot_0")
		await wait(.215)
		snap("zoom_link")
		g.execute("print_page")
		await wait(.189)
		check(g.press.single,"single photo")
		await validate("solo")
		check(g.mode=="zoom","return zoom")
		g.execute("print_page")
		g.back()
		await wait(.089)
		check(g.mode=="zoom" and not g.press.ready,"fast return")
		g.snapshots[g.snapshot_id].file="print_missing_shot.jpg"
		g.execute("print_page")
		check(g.mode=="proof" and g.press.error!="" and not g.press.ready,"missing negative")
		g.back()
	else:
		g.execute("print_page")
		check(g.mode=="ending","headless no export")
	g.title()
	print("SOUVENIR ",checks," checks / ",fails," failures")
	g.leave(1 if fails else 0)

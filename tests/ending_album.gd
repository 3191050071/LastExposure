extends "res://tests/return_visit.gd"
## Use three different sessions, then return while a fourth is in the street.
## An old collection may contain only a three-bit mask and no decision point.
var files:Dictionary={}
var clipped:=""
var call:Array=[]

func remember()->void:
	for id in [r.Storage.MEDALS,r.Storage.FORK,r.Storage.STORY,r.Storage.VISIT,r.Storage.TRIAL,"last"]:
		for suffix in [".prev",".json"]:
			var path:String=g.store.root+id+suffix
			files[path]=FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""

func untouched()->void:
	for path in files:
		var hash_now:=FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""
		verify(files[path]==hash_now,"No write during replay "+path.get_file())

func skip()->void:
	tick(1.91)
	key(KEY_ESCAPE)
	verify(r.work=="cardend","Reach end card")

func legacy()->void:
	verify(g.testing and g.store.root.begins_with("user://tests/"),"Isolated test slot")
	verify(g.store.write_dict(r.Storage.MEDALS,{"version":1,"mask":2}),"Load a pre-album collection")
	g.title()
	g.execute("roll37")
	remember()
	await button("album37")
	verify(r.work=="archive37" and r.album.entries.is_empty() and g.ui.action_id()=="screen37_1","First unlocked card")
	await photo("album_legacy")
	g.execute("screen37_2")
	verify(r.work=="archive37","Hide an unearned ending")
	if not g.headless:
		for i in 3:await RenderingServer.frame_post_draw
		verify(not g.ui.regions.has("screen37_2") and g.ui.regions.has("screen37_1"),"No hit area on hidden frames")
	tap(JOY_BUTTON_A)
	verify(r.album.watching and not r.album.personal and r.work=="show37" and r.end_index==1,"Old ending is still playable")
	skip()
	key(KEY_TAB)
	verify(not g.review_available() and not r.review.opened and r.work=="cardend","Do not invent a review")
	await photo("album_legacy_card")
	tap(JOY_BUTTON_X)
	verify(r.work=="slipprint" and r.receipt.own.is_empty() and r.receipt.past.size()==1,"Only stock photos on old slot")
	key(KEY_ESCAPE)
	g.execute("fork37")
	verify(r.work=="cardend","Do not access another playthrough's fork")
	tap(JOY_BUTTON_B)
	verify(not r.active and r.work=="archive37" and not r.album.watching and g.ui.action_id()=="screen37_1","Return to the same negative")
	key(KEY_ESCAPE)
	verify(r.work=="roll" and g.ui.action_id()=="album37","Return to selection")
	untouched()

func record()->void:
	r.start("negative37")
	r.taps.reset({"first_taps":3,"other_taps":5})
	call=r.taps.last_call()
	r.add("answer37")
	r.add("bridge37")
	place(Vector3(2.119,.016,1.158),Vector3(-2.973,1.34,3.883))
	g.player.set_aim(true,true)
	tick(.95)
	if not g.headless:
		for i in 4:await RenderingServer.frame_post_draw
	clipped=g.capture(false)
	r.prints.shot1=clipped
	r.prints.sill37="print_0000000000_00000.jpg"
	g.store.finish_pending(true)
	r.review.counter("rain")[0]=427.
	g.playtime=r.review.total()
	g.checkpoint(false)
	r.commit_choice(0)
	skip()
	verify(g.store.collected()==3,"Keep old mask when saving a new print")
	var record:Dictionary=g.store.read_dict(r.Storage.MEDALS)
	verify(record.editions["0"].prints.shot1==clipped and record.editions["0"].facts.other_taps==5,"Keep the print ID and tap code")
	g.execute("watchend")
	skip()
	verify(g.store.read_dict(r.Storage.MEDALS)==record,"Repeat button does not replace the souvenir")
	g.execute("fork37")
	if r.work=="rewind37":g.execute("confirm_visit")
	r.taps.reset({"first_taps":4,"other_taps":6})
	r.add("candid37")
	r.prints={"shot1":"print_0000000000_00000.jpg"}
	r.review.counter("join37")[0]=211.
	g.playtime=r.review.total()
	r.commit_choice(2)
	skip()
	verify(g.store.collected()==7,"Keep all three")
	g.title()
	r.start("rain")
	key(KEY_E)
	key(KEY_ESCAPE)
	tick(.75)
	g.checkpoint(false)
	g.title()
	remember()

func gallery()->void:
	g.execute("collection")
	verify(g.mode=="gallery" and r.medals==7,"Gallery reads the new roll as well")
	if g.store.endings.is_empty():verify(g.ui.action_id()=="gallery37","An empty classic album focuses the available roll")
	await photo("gallery37")
	await button("credits")
	verify(g.mode=="credits","Credits are still reachable")
	await photo("credit37")
	tap(JOY_BUTTON_B)
	await button("gallery37")
	verify(r.work=="archive37" and r.album.from_gallery,"Use gallery entrance")
	key(KEY_ESCAPE)
	verify(g.mode=="gallery" and g.ui.action_id()=="gallery37" and r.work=="","Cancel in place")
	tap(JOY_BUTTON_A)
	verify(r.album.from_gallery and r.work=="archive37","Gamepad opens the focused gallery entry")
	await button("screen37_2")
	verify(r.album.watching and r.album.from_gallery and r.end_index==2,"Carry the entrance across the projection")
	skip()
	tap(JOY_BUTTON_B)
	verify(r.work=="archive37" and r.album.from_gallery and g.ui.action_id()=="screen37_2","Keep the same film")
	key(KEY_ESCAPE)
	verify(g.mode=="gallery" and g.ui.action_id()=="gallery37" and not r.active,"Back from a complete projection")
	tap(JOY_BUTTON_B)
	verify(g.mode=="title" and not r.album.from_gallery and g.ui.action_id()=="collection","Gallery restores title focus")
	untouched()

func project()->void:
	g.execute("roll37")
	await photo("album_menu")
	await button("album37")
	verify(r.work=="archive37" and r.album.entries.size()==2,"Two detailed cards, one legacy")
	await photo("album_all")
	await button("screen37_0")
	verify(r.album.watching and r.album.personal and not r.album.was_visit and r.end_index==0,"Original edition")
	verify(r.prints.shot1==clipped and r.taps.last_call()==call and not r.journal.has("candid37"),"No later memories")
	tick(21.91)
	verify(r.work=="show37" and r.last_knocks==call,"Replay the original knocks")
	tick(4.23)
	verify(r.work=="cardend" and g.review_available(),"Review available")
	key(KEY_TAB)
	verify(r.review.opened and "回放" in r.review.content(r) and "07:07" in r.review.content(r),"Use original investigation time")
	await photo("album_review")
	key(KEY_TAB)
	key(KEY_P)
	verify(r.work=="slipprint" and r.receipt.error!="" and r.receipt.past.size()==3,"Missing original is not silently replaced")
	await photo("album_missing")
	key(KEY_E)
	verify(r.receipt.stock and r.receipt.label=="北桥巷旧照" and r.receipt.saved=="" and r.receipt.pair_key()==Vector2i(2,0),"Stock photo is a separate explicit preview")
	key(KEY_D)
	if r.receipt.missing:key(KEY_D)
	verify(r.receipt.error=="" and r.receipt.own[r.receipt.selected]=="shot1","Alternate surviving photograph")
	await photo("album_print")
	key(KEY_ESCAPE)
	g.checkpoint(false)
	g.execute("take37")
	verify(r.work=="archive37" and g.ui.action_id()=="screen37_0","Return to original photo")
	await button("screen37_2")
	verify(r.album.was_visit and r.taps.second==6 and r.end_index==2 and r.journal.has("candid37"),"Saved visit is independent")
	skip()
	g.execute("watchend")
	skip()
	verify(r.album.watching and "重访回放" in r.review.caption(r),"Repeat keeps replay status")
	await photo("album_card")
	tap(JOY_BUTTON_X)
	verify(r.receipt.own.size()==1 and r.receipt.missing,"Only missing photo")
	await button("stock37")
	verify(r.receipt.stock and not r.receipt.missing and r.receipt.saved=="","Explicit preview if all photos missing")
	await photo("album_stock")
	if not g.headless:
		for frame in 4:await RenderingServer.frame_post_draw
		verify(r.receipt.ready,"Stock preview ready")
		tap(JOY_BUTTON_A)
		for frame in 4:await RenderingServer.frame_post_draw
		var path:String=r.receipt.saved
		verify(path.begins_with(g.store.root+"prints/proofs/YA_37_3_") and FileAccess.file_exists(path),"Third ending saved to test prints only")
		if not path.is_empty():
			var jpg:=Image.new()
			verify(jpg.load_jpg_from_buffer(FileAccess.get_file_as_bytes(path))==OK and jpg.get_size()==Vector2i(2400,1600),"Stock proof is a full resolution JPEG")
			print("ALBUM_PRINTED ",path.get_file())
	tap(JOY_BUTTON_DPAD_LEFT)
	verify(r.receipt.missing and not r.receipt.stock,"Return to the player's missing frame")
	tap(JOY_BUTTON_B)
	tap(JOY_BUTTON_B)
	verify(r.work=="archive37" and g.ui.action_id()=="screen37_2","Restore selected frame")
	untouched()
	key(KEY_ESCAPE)
	g.execute("read37")
	verify(r.stage=="rain" and g.street.active and not r.album.watching,"Continue the new story")
	g.title()

func partial()->void:
	var book:Dictionary=g.store.read_dict(r.Storage.MEDALS)
	book.editions["0"].prints.shot1="../invalid.jpg"
	book.editions["1"]={"revisit":false}
	verify(g.store.write_dict(r.Storage.MEDALS,book),"Malformed optional metadata fixture")
	g.execute("roll37")
	g.execute("album37")
	verify(r.album.unlocked(r,0) and not r.album.entries.has(0) and r.album.entries.has(2),"Drop corrupt metadata without losing earned endings")
	verify(r.album.unlocked(r,1) and not r.album.entries.has(1),"Incomplete records keep their legacy ending without a fake review")
	g.title()
	verify(g.store.read_dict("last")==before,"Classic campaign unaffected")

func go()->void:
	await setup_game()
	await legacy()
	if errors==0:await record()
	if errors==0:await gallery()
	if errors==0:await project()
	if errors==0:partial()
	print("ENDING_ALBUM ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)

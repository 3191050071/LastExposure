extends SceneTree

const Game=preload("res://scripts/game.gd")
var g
var args:PackedStringArray
var failures:=0
var checks:=0
var stereo:=Vector2.ZERO

func _initialize()->void:
	test.call_deferred()

func expect(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error("LISTENING "+what)

func snap(tag:String)->void:
	if g.headless:return
	await RenderingServer.frame_post_draw
	if "all" in args or tag in args:
		root.get_texture().get_image().save_png("res://captures/deck_"+tag+".png")

func tick(t:float)->void:
	var until:=Time.get_ticks_usec()+roundi(t*1000000)
	if g.headless:
		for i in 4:await process_frame
	else:
		while Time.get_ticks_usec()<until:
			stereo=stereo.max(g.deck.level)
			await process_frame

func test()->void:
	args=OS.get_cmdline_user_args()
	g=Game.new()
	g.testing=true
	g.sandbox="playback_dry" if DisplayServer.get_name()=="headless" else "playback"
	root.add_child(g)
	g.opts=Game.Store.DEFAULTS.duplicate(true)
	g.store.prefs=g.opts
	g.store.endings=[]
	g.store.contacts={}
	g.store.interlude={"step":0,"finished":false,"photos":[]}
	g.opts.quality=0 if "lite" in args else 2
	g.apply_settings()
	var deck=g.deck
	await tick(.719)
	g.execute("collection")
	await tick(.083)
	await snap("gallery")
	g.execute("deck")
	await tick(1.727)
	expect(g.mode=="deck" and deck.active,"opened")
	expect(deck.count()==6 and deck.lengths.size()==7,"lock")
	expect(deck.machine.playing and not deck.machine.stream_paused,"started")
	expect(not g.sound.music.theme.playing,"muted title")
	expect(g.sound.music.theme.stream.loop and not deck.machine.stream.loop,"separate looping")
	expect(not g.room.groups.deck_reverse.visible,"A label")
	for i in 5:
		var key=g.room.groups["deck_key_"+str(i)]
		expect(key.global_position.distance_to(g.room.interactive.recorder.pos)<.303,"key on top "+str(i))
	expect(g.room.groups.deck_key_3.position.y<g.room.groups.deck_key_2.position.y,"play pressed")
	await snap("open")
	if not g.headless:
		expect(stereo.x>.13 and stereo.y>.13,"meter")
		expect(deck.position>1.1,"progress")
	g.execute("cut_6")
	expect(deck.index==0,"locked")
	g.primary("key")
	expect(deck.halted and deck.machine.stream_paused,"pause")
	await tick(.129)
	expect(g.room.groups.deck_key_3.position.y>g.room.groups.deck_key_2.position.y,"stop pressed")
	var p:float=deck.position
	await tick(.183)
	expect(deck.position==p,"paused cursor")
	g.menu_direction(Vector2i.RIGHT)
	expect(absf(p+5.-deck.position)<.001,"seek")
	deck.focus(false)
	deck.focus(true)
	expect(deck.halted and deck.machine.stream_paused,"keep paused")
	g.primary("key")
	await tick(.228)
	if not g.headless:expect(absf(deck.position-p-5.)<.864,"resume after seek %.3f to %.3f"%[p,deck.position])
	g.menu_direction(Vector2i.UP)
	expect(deck.index==5 and not deck.halted,"wrap")
	g.menu_scroll(-1,Vector2.ZERO)
	expect(deck.index==0,"scroll")
	g.sheet(1)
	g.sheet(1)
	expect(deck.index==2,"shoulder")
	deck.touch(Vector2(515.,769.))
	expect(deck.dragging and deck.machine.stream_paused,"begin drag")
	deck.touch(Vector2(859.,759.))
	await tick(.063)
	expect(g.room.groups.deck_key_4.position.y<g.room.groups.deck_key_2.position.y,"wind pressed")
	expect(absf(deck.position/deck.duration-.91)<.036,"scrub")
	deck.release()
	expect(not deck.machine.stream_paused,"release")
	await tick(.374)
	await snap("chase")
	for i in 6:
		g.execute("cut_"+str(i))
		expect(deck.index==i and not deck.halted,"track "+str(i))
		expect(deck.duration>=42. and deck.duration<=100.,"length")
		await tick(.179)
	g.store.contacts={"0":"a","1":"b","2":"c","3":"d"}
	deck.jump(deck.duration-.321)
	if g.headless:deck.advance()
	await tick(.777)
	expect(deck.index==0 and not deck.halted,"automatic queue")
	g.sheet(-1)
	expect(deck.index==6 and deck.count()==7 and deck.machine.bus=="Dialogue","bonus")
	await tick(.229)
	deck.jump(26.)
	g.pad_active=true
	await tick(.367)
	expect(deck.caption().contains("三次"),"spatial caption")
	expect(g.room.groups.deck_reverse.visible,"label")
	await snap("knock")
	deck.jump(40.)
	await tick(1.438)
	expect(deck.caption().contains("给谁"),"line")
	await snap("secret")
	deck.jump(deck.duration-.42)
	if g.headless:deck.advance()
	await tick(.947)
	expect(deck.finished and deck.halted,"stop")
	g.primary("button")
	expect(deck.machine.playing and not deck.halted,"play again")
	g.back()
	await tick(.273)
	expect(not deck.active and g.mode=="gallery" and not g.room.groups.deck_reverse.visible,"return")
	expect(not deck.machine.playing and g.sound.music.theme.playing,"restore title")
	g.store.endings=[0,1,2]
	g.store.interlude.finished=true
	await snap("gallery_complete")
	g.opts.speech=false
	g.execute("deck")
	g.execute("cut_6")
	expect(deck.machine.volume_db<=-80.,"speech disabled")
	g.back()
	g.back()
	print("PLAYBACK ",checks," checks / ",failures," failures  peaks ",stereo)
	g.leave(1 if failures else 0)

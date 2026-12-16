extends "res://tests/playthrough.gd"
var actors

func snap(label:String)->void:
	if failed or g.headless or ("all" not in cmd and label not in cmd):
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://captures/echo_"+label+".png")
	stamp(label)

func set_camera(at:Vector3,facing:Vector3)->void:
	if failed:return
	g.player.place(at,facing)
	last=Vector3.ZERO
	await wait_for(.283)

func snap_object(idx:int,facing:Vector3,delay:float)->void:
	if failed:return
	await look_at_point(facing)
	tap(KEY_Q)
	await wait_for(delay)
	await snap("focus"+str(idx))
	if not expect(g.focus_data.get("valid",false) and g.focus_level>.93 and g.focus_data.get("echo",-1)==idx,"focus "+str(idx)+" "+str(g.focus_data)+" target "+str(actors.target)):
		return
	tap(KEY_E)
	await wait_for(.376)
	var d=g.Store.new()
	d.setup(g.sandbox)
	expect(d.contacts.has(str(idx)),"saved extra")
	expect(d.photo(d.contacts.get(str(idx),""))!=null,"valid contact JPEG")
	expect(g.phase==P.LAST and not g.entity.active(),"independent of story")
	expect(g.echoes.current==-1,"no duplicates")
	await snap("captured"+str(idx))
	await wait_for(.891)

func go()->void:
	g=Game.new()
	g.sandbox="echo_album"
	g.testing=true
	root.add_child(g)
	g.store.contacts={}
	g.store.interlude={"step":0,"finished":false,"photos":[]}
	g.store.endings=[]
	g.opts=g.Store.DEFAULTS.duplicate(true)
	g.opts.quality=0 if "lite" in cmd else 2
	g.opts.reduced="calm" in cmd
	g.store.prefs=g.opts
	g.apply_settings()
	g.store.save_options()
	g.execute("collection")
	g.execute("contacts")
	await wait_for(.969)
	actors=g.echoes
	expect(g.mode=="contacts","title gallery")
	await snap("missing")
	tap(KEY_RIGHT)
	expect(actors.selected==1,"contact turn")
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	expect(g.mode=="title","leave gallery")
	g.store.checkpoint={"phase":P.LAST,"notes":{},"flowers":3,"seconds":372.3,"serial":0,"version":2,
		"exposures":["","",""],"snapshots":[],"visited":{},"events":{},"torch":false,"safe":false}
	g.restore_session(true)
	await wait_for(1.179)
	await set_camera(Vector3(-.606,.01,4.313),g.room.interactive.bell.pos)
	expect(g.interaction=="bell","interact with counter bell")
	for j in 3:
		tap(KEY_E)
		await wait_for(.283)
	await look_at_point(actors.CROWD[0]+Vector3.UP*1.43)
	await wait_for(1.125)
	await snap("late")
	await snap_object(0,actors.CROWD[0]+Vector3.UP*1.53,.68)
	if failed:return
	await set_camera(Vector3(-4.713,.01,-2.199),g.room.interactive.rules.pos)
	expect(g.interaction=="rules","see rules")
	tap(KEY_E)
	await wait_for(.16)
	tap(KEY_E)
	await set_camera(Vector3(-4.257,.01,-1.951),actors.TRAY+Vector3.UP*.33)
	await snap_object(1,actors.TRAY+Vector3.UP*.316,1.954)
	if failed:return
	await set_camera(Vector3(8.123,.011,-3.624),Vector3(18.,1.117,-3.6))
	await walk(12.912,-3.671,false,Vector3(18.062,1.627,-3.6))
	await wait_for(.943)
	var prev:Vector3=actors.follower.position
	expect(prev.x>6.4,"approaches unseen")
	await look_at_point(prev+Vector3.UP*1.48)
	await wait_for(.436)
	prev=actors.follower.position
	await wait_for(.738)
	await snap("still")
	expect(actors.follower.position.distance_to(prev)<.001,"frozen by attention")
	await snap_object(2,actors.follower.position+Vector3.UP*1.487,.81)
	if failed:return
	await set_camera(Vector3(21.699,.01,-5.158),g.room.interactive.letter.pos)
	expect(g.interaction=="letter","letter")
	tap(KEY_E)
	await wait_for(.178)
	tap(KEY_E)
	await set_camera(Vector3(21.047,.011,-3.365),actors.SEAT+Vector3.UP*1.413)
	await snap_object(3,actors.SEAT+Vector3.UP*1.411,2.471)
	if failed:return
	tap(KEY_TAB)
	g.execute("tab_2")
	await wait_for(.227)
	await snap("album")
	g.execute("contacts")
	await wait_for(.519)
	expect(g.store.contacts.size()==4 and g.mode=="contacts","four contacts shown")
	await snap("complete")
	tap(KEY_RIGHT)
	await wait_for(.38)
	await snap("read")
	tap(KEY_ESCAPE)
	expect(g.mode=="album" and g.page==2,"return to snapshot page")
	tap(KEY_TAB)
	g.title()
	g.new_session()
	expect(g.store.contacts.size()==4,"kept over restart")
	await wait_for(.361)
	if not failed:
		print("CONTACTS_OK ",checks," checks")
		g.leave()

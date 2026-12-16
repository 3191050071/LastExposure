extends "res://tests/playthrough.gd"
var s
var origin:Vector3

func snap(label:String)->void:
	if failed or g.headless or ("all" not in cmd and label not in cmd):
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://captures/out_"+label+".png")
	stamp(label)

func aim_item(at:Vector3,id:String)->void:
	g.player.place(origin+at,s.interactive[id].pos)
	await wait_for(.223)
	expect(g.interaction==id,"unavailable: "+id+" at "+str(at))

func checkpoint(expected:int)->void:
	var saved=Game.Store.new()
	saved.setup(g.sandbox)
	expect(saved.has_save() and saved.checkpoint.get("street",0)==expected,"loadable state "+str(expected))
	g.store.checkpoint=saved.checkpoint.duplicate(true)
	g.restore_session()
	await wait_for(.377)
	expect(s.step==expected and s.active==(expected!=0),"resumed step")

func go()->void:
	g=Game.new()
	g.sandbox="street_trip"
	g.testing=true
	root.add_child(g)
	s=g.street
	origin=s.ROAD_ORIGIN
	g.opts=Game.Store.DEFAULTS.duplicate(true)
	g.opts.quality=0 if "lite" in cmd else 2
	g.opts.reduced="calm" in cmd
	g.store.prefs=g.opts
	g.apply_settings()
	g.new_session()
	await wait_for(1.223)
	tap(KEY_ESCAPE)
	await wait_for(.891)
	if not expect(s.active and g.mode=="play","alley begins"):
		return
	await snap("wide")
	await checkpoint(1)
	await aim_item(Vector3(-1.947,.01,2.306),"street_glass")
	await snap("glass")
	tap(KEY_E)
	await wait_for(.841)
	expect(g.one_shots.has("answer_the_glass"),"answering knock")
	await aim_item(Vector3(4.258,.01,1.832),"street_notice")
	tap(KEY_E)
	await wait_for(.23)
	expect(g.mode=="street_note","notice")
	await snap("notice")
	tap(KEY_E)
	await aim_item(Vector3(2.429,.01,1.576),"street_gate")
	tap(KEY_E)
	await wait_for(.14)
	expect(s.step==2,"locked")
	tap(KEY_M)
	await wait_for(.334)
	await snap("map")
	expect(g.mode=="street_map","map")
	tap(KEY_M)
	await checkpoint(2)
	tap(KEY_H)
	tap(KEY_H)
	await wait_for(.362)
	await snap("hint")
	await aim_item(Vector3(7.329,.01,1.96),"street_bike")
	tap(KEY_E)
	expect(s.step==3 and s.street_guest,"picked up")
	await look_at_point(origin+s.GUEST+Vector3.UP*1.34)
	await wait_for(.467)
	await snap("guest")
	await wait_for(1.67)
	expect(not s.street_guest,"vanished")
	await checkpoint(3)
	await aim_item(Vector3(2.232,.01,2.166),"street_gate")
	tap(KEY_E)
	expect(g.mode=="entry","open the gate")
	await wait_for(1.28)
	await snap("entry")
	await wait_for(1.632)
	expect(g.mode=="play" and not s.active and g.room.visible,"shop open")
	await snap("shop")
	await checkpoint(0)
	expect(g.player.position.distance_to(g.Player.START)<.19,"indoor anchor")
	g.title()
	g.new_session()
	await wait_for(.181)
	tap(KEY_E)
	last=Vector3.ZERO
	await street_walk(true)
	if failed:return
	expect(not s.active and not g.store.checkpoint.has("street"),"bike first checkpoint")
	g.title()
	g.new_session()
	await wait_for(.153)
	tap(KEY_E)
	await wait_for(.241)
	g.pause_game()
	g.execute("retry")
	g.execute("ok")
	await wait_for(.336)
	expect(s.active and s.step==1 and g.mode=="play","restart the street")
	tap(KEY_ESCAPE)
	g.execute("title")
	g.execute("ok")
	await wait_for(.703)
	expect(g.mode=="title" and not s.active and g.room.visible,"return to title")
	await snap("title")
	if not failed:
		print("EXTERIOR_OK ",checks," checks")
		g.leave()

extends "res://tests/reel_run.gd"
## Rendered smoke test. Deliberately avoid direct commands and scene changes.
## Feed the window coordinates back to the mouse handler, including letterboxing.

func painted()->void:
	for i in 5:await RenderingServer.frame_post_draw

func click(id:String)->void:
	await painted()
	verify(g.ui.regions.has(id),"Visible button "+id)
	if not g.ui.regions.has(id):return
	var at:Vector2=g.ui.regions[id].get_center()*g.ui.fit+g.ui.margin
	verify(root.get_visible_rect().has_point(at),"In viewport "+id)
	var move:=InputEventMouseMotion.new()
	move.position=at
	move.relative=Vector2(16.,8.)
	g._input(move)
	verify(g.ui.hot==id,"Hover "+id)
	var evt:=InputEventMouseButton.new()
	evt.position=at
	evt.button_index=MOUSE_BUTTON_LEFT
	evt.pressed=true
	g._input(evt)
	evt.pressed=false
	g._input(evt)

func enter()->void:
	await painted()
	verify(g.mode=="title" and g.ui.action_id()=="roll37","First title focus")
	await photo("first_title")
	key(KEY_ENTER)
	await painted()
	verify(r.work=="roll","Enter new chapter menu")
	if not r.story_save.is_empty():
		verify(g.ui.action_id()=="read37","Resume by default")
		await click("begin37")
		verify(r.work=="replace" and g.ui.action_id()=="back","Protect an earlier test session")
		await click("begin37")
	else:
		verify(g.ui.action_id()=="begin37","First-time letter by default")
		await photo("first_entry")
		tap(JOY_BUTTON_A)
	verify(r.work=="letter" and r.stage=="rain","Read the letter")
	if errors:return
	tick(.91)
	await photo("first_letter")
	await click("accept")
	verify(g.mode=="intro","Rain intro")
	tick(1.19)
	key(KEY_ESCAPE)
	tick(1.19)
	verify(g.mode=="play" and g.street.active,"In North Bridge Lane")
	tap(JOY_BUTTON_START)
	verify(g.mode=="pause" and g.ui.action_id()=="resume","Pause by controller")
	await click("review37")
	verify(r.review.opened and not r.review.steps.is_empty(),"First review")
	await painted()
	tap(JOY_BUTTON_B)
	verify(g.mode=="pause" and not r.review.opened,"Back to pause")
	await click("title")
	verify(g.mode=="confirm" and g.ui.action_id()=="cancel","Confirm before leaving")
	await click("ok")
	verify(g.mode=="title" and not r.active,"Title again")
	await click("collection")
	await painted()
	verify(g.mode=="gallery" and not g.ui.regions.has("gallery37"),"No unusable button before a first ending")
	await photo("first_gallery")
	key(KEY_ESCAPE)
	verify(g.mode=="title" and g.ui.action_id()=="collection","Back from empty gallery")

func resume()->void:
	var saved:Dictionary=g.store.read_dict(r.Storage.STORY)
	verify(saved.get("stage")=="rain" and saved.get("work")!="letter","Saved after reading")
	await click("roll37")
	await painted()
	verify(g.ui.action_id()=="read37","Select Continue")
	await photo("first_return")
	await click("begin37")
	await painted()
	verify(r.work=="replace" and g.ui.action_id()=="back","Keep by default after a mouse click")
	tap(JOY_BUTTON_A)
	await painted()
	verify(r.work=="roll" and g.ui.action_id()=="read37" and g.store.read_dict(r.Storage.STORY)==saved,"A keeps the current roll")
	tap(JOY_BUTTON_A)
	verify(g.mode=="play" and g.street.active and r.stage=="rain","A resumes the street")
	key(KEY_M)
	verify(r.work=="book" and r.section==3,"Street map")
	key(KEY_H)
	verify(r.map_trace and not r.pencilled.is_empty(),"From the saved position to the first mark")
	await photo("first_directions")
	await click("bay_yard37")
	verify(r.stop_index==1 and r.lane_marker()==r.point("yard37").pos,"Choose laundry on the shop front")
	await photo("first_laundry")
	await click("pin_payphone")
	verify(r.stop_index==2 and r.lane_marker()==r.point("payphone").pos,"Choose phone on the bookmark")
	await photo("first_payphone")
	await click("pin_main")
	verify(r.stop_index==0 and r.lane_marker()==r.goal_point(),"Back to the story objective")
	await click("bay_payphone")
	verify(r.stop_index==2,"Choose the phone from the shop front")
	await click("pin_yard37")
	verify(r.stop_index==1,"Choose the side door from the bookmark")
	key(KEY_Q)
	verify(r.stop_index==0,"Keyboard back to the first mark")
	key(KEY_ESCAPE)
	verify(g.mode=="play" and g.store.read_dict("last")==before,"Classic progress intact")

func go()->void:
	await setup_game()
	verify(not g.headless and g.testing and g.store.root=="user://tests/reel_first_visit_v/","Rendered test sandbox only")
	if errors==0:await enter()
	if errors==0:await resume()
	print("FIRST_VISIT ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)

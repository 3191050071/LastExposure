extends "res://tests/reel_run.gd"
const Manual=preload("res://scripts/film37/field_manual.gd")

func rows()->String:
	var result:=""
	var list:=Manual.instructions(g)
	verify(list.size()==8,"Eight instructions")
	for row in list:
		result+=row[0]+row[1]+row[2]
		verify(g.ui.line_width(row[2],g.ui.medium,21)<752.,"Action fits help page "+row[1])
	return result

func pages()->void:
	for pad in [true,false]:
		g.pad_active=pad
		for key in r.Guide.STEPS:
			var data:Array=r.Guide.STEPS[key]
			var title:String=g.ui.bindings(data[1])
			verify(g.ui.line_width(title,g.ui.medium,27)<665.,"Heading fits "+key)
			for n in [2,3]:
				var hint:String=g.ui.bindings(data[n])
				verify(g.ui.line_width(hint,g.ui.HAND,24)<564.*3,"Hint fits "+key)
				if pad:
					for term in ["按 E","左键","右键","Q/R","H 可以","滚轮","Shift"]:
						if term in hint:verify(false,"Keyboard prompt on pad "+key+" "+term)

func go()->void:
	await setup_game()
	r.start("rain")
	key(KEY_E)
	key(KEY_ESCAPE)
	await physics_frame
	pages()
	g.opts.hold=true
	g.aim(true)
	verify(r.use_photo,"Holding the print")
	key(KEY_P)
	g.aim(false)
	verify(not r.use_photo,"Putting the print away while paused")
	g.opts.hold=false
	var start:float=g.playtime
	verify(g.mode=="pause" and g.pause_hint==0 and "经典篇" in Manual.progress(g),"Pause new game")
	await photo("pause_lane")
	key(KEY_H)
	tick(16.5)
	verify(g.pause_hint==1 and g.playtime==start,"Untimed clue holds for reading")
	tap(JOY_BUTTON_X)
	verify(g.pause_hint==2 and g.pad_active,"Pad X expands to solution")
	await photo("pause_solution")
	if not g.headless and g.ui.regions.has("pause_hint37"):
		g.cursor_button(g.ui.regions.pause_hint37.get_center())
		verify(g.pause_hint==0,"Mouse folds the page")
	g.execute("help")
	verify(g.mode=="help" and "公用电话" in rows(),"Lane controls")
	await photo("help_lane")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	use("yard37",g.street.ROAD_ORIGIN+r.Gate.BACK-Vector3.BACK*.333)
	tap(JOY_BUTTON_START)
	verify(g.mode=="pause" and g.pause_hint==0 and "院内" in g.ui.bindings(g.guide) and not "M　" in g.ui.bindings(g.guide),"Yard controls use pad glyphs")
	g.execute("help")
	verify("晾衣绳" in rows(),"Crank controls")
	await photo("help_yard")
	tap(JOY_BUTTON_B)
	g.execute("retry")
	verify("晾衣院" in g.ui.confirm_text(""),"Yard retry")
	g.execute("ok")
	verify(r.inside_yard and g.mode=="play","Return to vestibule")
	r.start("splice")
	tap(JOY_BUTTON_START)
	tap(JOY_BUTTON_X)
	tap(JOY_BUTTON_X)
	await photo("pause_long")
	g.execute("help")
	verify("闪光" in rows() and "LB" in rows(),"Camera controls")
	await photo("help_camera")
	r.start("lights37")
	r.advance("flight")
	tap(JOY_BUTTON_START)
	var keep:Dictionary=g.store.read_dict(r.slot)
	verify(keep.stage=="flight" and "追逐起点" in Manual.progress(g),"Keep chase checkpoint")
	var pose:Vector3=g.entity.main.position
	tick(8.)
	verify(g.entity.main.position==pose,"Hunter freezes")
	g.execute("title")
	verify("追逐起点" in g.ui.confirm_text(""),"Safe location in confirmation")
	await photo("confirm_hunt")
	g.execute("cancel")
	key(KEY_H)
	await photo("pause_chase")
	g.execute("retry")
	g.execute("ok")
	verify(g.mode=="play" and r.stage=="flight" and g.store.read_dict(r.slot)==keep,"Retry chase")
	r.start("seat37")
	use("mounted",r.Flat.ROOT+Vector3(-1.933,.016,2.787))
	skip_dialogue()
	verify(r.stage=="watch37","Start timer with the tripod")
	tick(.67)
	key(KEY_P)
	var remains:float=r.watch
	tick(22.)
	verify(r.watch==remains and remains>0. and "餐桌" in Manual.progress(g),"Hold the timer during pause")
	verify(g.store.read_dict(r.slot).stage=="seat37","Resume beside camera")
	g.execute("title")
	g.execute("ok")
	g.execute("roll37")
	g.execute("read37")
	verify(r.stage=="seat37" and g.player.camera_owned,"Resume from title at camera")
	r.start("lamps")
	key(KEY_P)
	g.execute("help")
	verify("独立试片" in rows() and "调查手册" not in rows(),"Trial help")
	await photo("help_trial")
	g.title()
	verify(g.store.read_dict("last")==before,"Classic save untouched")
	verify(g.ui.confirm_text("classic")=="classic","Classic question unchanged")
	print("FIELD_MANUAL ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)

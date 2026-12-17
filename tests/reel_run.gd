extends SceneTree
## Inputs and camera poses are driven through the runtime controller. Use
## preview.ps1 for rendered frames, or check.ps1 for isolated headless runs.
const Game=preload("res://scripts/film37/entry.gd")
var g
var r
var errors:=0
var checks:=0
var options:Array=[]
var before:Dictionary={}
var prefix:="37_"

func _initialize()->void:go.call_deferred()

func verify(value:bool,label:String)->void:
	checks+=1
	if not value:
		errors+=1
		printerr("FAIL ",label," | ",r.stage," ",g.mode," ",r.work," under cursor=",g.interaction," position=",g.player.position)

func key(k:Key)->void:
	var event:=InputEventKey.new()
	event.keycode=k
	event.pressed=true
	g._input(event)
	event.pressed=false
	g._input(event)

func tap(button:JoyButton)->void:
	var event:=InputEventJoypadButton.new()
	event.device=2
	event.button_index=button
	event.pressed=true
	g._input(event)
	event.pressed=false
	g._input(event)

func tick(seconds:float)->void:
	for j in ceili(seconds*15.):g._process(1./15.)

func photo(id:String)->void:
	if g.headless or (not "all" in options and not id in options):return
	g.transition=0.
	for i in 6:await RenderingServer.frame_post_draw
	var img:Image=root.get_texture().get_image()
	img.save_png("res://captures/"+prefix+id+".png")
	print("SHOT ",id)

func place(pos:Vector3,to:Vector3)->void:
	g.player.place(pos,to)
	g.player.set_aim(false,true)
	tick(.14)

func approach(id:String,pos:Vector3=Vector3.INF)->void:
	var here:Vector3=g.player.position if not pos.is_finite() else pos
	place(here,r.point(id).pos)
	verify(g.interaction==id,"Approach "+id)

func use(id:String,pos:Vector3=Vector3.INF)->void:
	approach(id,pos)
	key(KEY_E)

func reload_stage(retry:=false)->void:
	g.checkpoint(false)
	verify(g.store.can_write,"Store writable")
	var expected:String=r.stage
	g.restore_session(retry)
	verify(r.stage==expected and r.story(),"Restore "+expected)

func skip_dialogue()->void:
	verify(g.mode=="dialogue","In speech")
	key(KEY_ESCAPE)
	verify(g.mode!="dialogue","Skip dialogue")

func make_game():
	return Game.new()

func setup_game()->void:
	options=Array(OS.get_cmdline_user_args())
	g=make_game()
	g.testing=true
	var sandbox="reel_"+get_script().resource_path.get_file().get_basename()
	g.sandbox=sandbox+("_h" if DisplayServer.get_name()=="headless" else "_v")
	root.add_child(g)
	r=g.roll
	g.opts.quality=0 if "low" in options else 2
	g.opts.resolution=1.
	g.opts.hold=false
	g.opts.assist="assist" in options
	g.opts.reduced="reduced" in options
	g.opts.speech=not "silent" in options
	g.apply_settings()
	await physics_frame
	await physics_frame
	before=g.store.read_dict("last")

func go()->void:
	await setup_game()
	g.execute("roll37")
	await photo("menu")
	g.execute("begin37")
	if r.work=="replace":g.execute("begin37")
	verify(r.stage=="rain" and r.work=="letter","Letter")
	await photo("mail")
	key(KEY_E)
	tick(1.71)
	await photo("intro")
	key(KEY_ESCAPE)
	verify(g.street.active and g.mode=="play","Intro skippable")
	var road:Vector3=g.street.ROAD_ORIGIN
	tick(.66)
	await photo("entry")
	key(KEY_M)
	verify(r.work=="book" and r.section==3,"Map")
	key(KEY_H)
	verify(r.map_trace and not r.pencilled.is_empty() and r.pencilled[-1].distance_to(road+r.Wheel.MARK)<.23,"Trace to the old camera mark")
	await photo("streetmap")
	key(KEY_E)
	verify(not r.map_trace and r.pencilled.is_empty(),"Tuck pencil away")
	key(KEY_TAB)
	key(KEY_Q)
	tick(.5)
	verify(r.use_photo and r.stage=="rain","Hold photo")
	await photo("compare")
	key(KEY_Q)
	tick(.4)
	place(road+r.Wheel.MARK,road+r.Wheel.VIEW)
	key(KEY_Q)
	tick(.44)
	await photo("matching")
	tick(1.2)
	verify(r.stage=="hook" and r.work=="matched","Matched camera")
	await photo("past")
	key(KEY_E)
	reload_stage()
	verify(g.street.active and r.stage=="hook","Restore street")
	key(KEY_M)
	key(KEY_E)
	verify(not r.pencilled.is_empty() and r.pencilled[-1].distance_to(road+Vector3(7.826,.015,2.421))<.25,"Trace to the key")
	await photo("hookmap")
	key(KEY_TAB)
	approach("key37",road+Vector3(7.826,.015,2.421))
	await photo("hook")
	key(KEY_E)
	verify(r.stage=="gate" and not r.wheel.groups.Hook.visible,"Pickup key")
	key(KEY_M)
	verify(not r.pencilled.is_empty() and r.pencilled[-1].distance_to(road+Vector3(2.37,.015,1.896))<.25,"Trace to shutter")
	await photo("gatemap")
	key(KEY_E)
	key(KEY_M)
	use("street_gate",road+Vector3(2.37,.015,1.896))
	verify(g.mode=="entry","Open shutter")
	tick(2.62)
	verify(g.mode=="play" and not g.street.active and r.stage=="power","Arrival")
	await photo("power")
	use("fuse37")
	await photo("fuse")
	g.execute("circuit2")
	verify(r.facts.get("breakers")==0,"Incorrect breaker")
	g.execute("circuit1")
	reload_stage()
	verify(r.work=="fuse" and r.facts.breakers==2,"Switch restore")
	g.execute("circuit0")
	g.execute("circuit2")
	tick(1.74)
	verify(r.stage=="ring" and not g.player.camera_owned,"Lamp on")
	approach("phone",Vector3(-1.272,.018,4.507))
	await photo("phone")
	key(KEY_E)
	tick(.61)
	await photo("speech")
	skip_dialogue()
	verify(r.stage=="rangefinder","Call resolved")
	key(KEY_TAB)
	await photo("book")
	key(KEY_D)
	key(KEY_E)
	verify(r.replaying,"Replay from journal")
	skip_dialogue()
	verify(r.work=="book" and r.stage=="rangefinder","Replay isolated")
	key(KEY_TAB)
	use("camera",Vector3(-2.558,.015,4.368))
	verify(g.player.camera_owned and r.stage=="shoes","Camera")
	approach("shoes37",Vector3(4.015,.015,1.547))
	await photo("shoes")
	key(KEY_E)
	skip_dialogue()
	verify(r.stage=="clip","Read clues")
	key(KEY_M)
	g.execute("trace")
	await photo("map")
	key(KEY_TAB)
	place(Vector3(3.71,.016,3.855),r.Foyer.CLIPS[0])
	g.aim(true)
	tick(1.)
	verify(not g.player.focused and g.focus_data.get("wrong",false),"Reject another flower")
	g.shutter()
	verify(r.stage=="clip" and not r.prints.has("clip"),"Do not spend story plate")
	await photo("wrong")
	g.aim(false)
	tick(2.59)
	place(Vector3(3.372,.015,3.874),r.Foyer.CLIPS[1])
	await photo("wall")
	g.aim(true)
	tick(1.2)
	verify(not g.player.focused,"Need zoom")
	g.zoom_camera(3)
	tick(.72)
	await photo("flower")
	verify(g.player.focused,"Flower focus")
	g.shutter()
	verify(r.stage=="crop" and r.prints.has("clip"),"Obtain negative")
	g.restore_session(true)
	use("trays")
	await photo("crop")
	key(KEY_E)
	tick(1.58)
	verify(r.facts.developed,"First print")
	key(KEY_E)
	verify(r.detail_phase<=0. and r.warning_time>.0,"Reject crop")
	key(KEY_Q)
	reload_stage()
	verify(r.work=="crop" and int(r.facts.enlarge)==3,"Reload crop")
	for i in 3:key(KEY_Q)
	for i in 3:key(KEY_A)
	await photo("wide")
	key(KEY_E)
	tick(1.58)
	verify(r.work=="whole","Whole negative")
	await photo("whole")
	key(KEY_E)
	skip_dialogue()
	verify(r.stage=="offscreen","Behind")
	use("trays")
	verify(r.work=="","No second picture until turned")
	place(g.player.position,Vector3(-3.7,1.316,.265))
	verify(r.facts.get("turned",false),"Turn around")
	use("trays")
	verify(r.work=="backphoto","Photographed from behind")
	await photo("backphoto")
	key(KEY_E)
	use("trays")
	for n in 3:
		key(KEY_E)
		tick(1.53)
		verify(r.facts.get("proofs")==n+1,"Repeat "+str(n+1))
		await photo("duplicate"+str(n))
		if n==0:reload_stage()
	key(KEY_E)
	skip_dialogue()
	verify(r.stage=="birthday" and g.phase==g.P.STUDIO,"Enter chapter two")
	verify(r.journal.has("phone") and r.journal.has("repeat"),"Evidence")
	key(KEY_TAB)
	key(KEY_D)
	key(KEY_D)
	await photo("prints")
	key(KEY_TAB)
	reload_stage()
	g.title()
	verify(not r.active and not r.foyer.visible and not r.wheel.visible,"World cleaned")
	verify(g.store.read_dict("last")==before,"Original save")
	print("FIRST_REEL ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)

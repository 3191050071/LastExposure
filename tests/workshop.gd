extends SceneTree
## Launch via preview.ps1 or pass --headless to exercise only the rules.
const Game=preload("res://scripts/film37/entry.gd")
var g
var r
var checks:=0
var errors:=0
var options:Array=[]
var before:Dictionary

func _initialize()->void:
	go.call_deferred()

func verify(value:bool,label:String)->void:
	checks+=1
	if not value:
		errors+=1
		printerr("FAIL ",label,"   ",r.stage," / ",g.mode," / ",r.work,"  ",g.interaction)

func photo(id:String)->void:
	if g.headless or (not "all" in options and not id in options):return
	g.transition=0.
	for i in 7:await RenderingServer.frame_post_draw
	var img:Image=root.get_texture().get_image()
	img.save_png("res://captures/37_"+id+".png")
	print("FRAME ",id," ",img.get_size())

func key(k:Key)->void:
	var event:=InputEventKey.new()
	event.keycode=k
	event.pressed=true
	g._input(event)
	event.pressed=false
	g._input(event)

func move_to(id:String)->void:
	var to:Vector3=r.point(id).pos
	g.player.face(to)
	g.gameplay(.021)
	verify(g.interaction==id,"Reach "+id)
	g.primary("test")

func go()->void:
	options=Array(OS.get_cmdline_user_args())
	g=Game.new()
	g.testing=true
	g.sandbox="ws37h" if DisplayServer.get_name()=="headless" else "ws37"
	root.add_child(g)
	r=g.roll
	g.opts.quality=0 if "low" in options else 2
	g.opts.resolution=1.
	g.apply_settings()
	g.opts.hold=false
	await physics_frame
	await physics_frame
	before=g.store.read_dict("last")
	await photo("title")
	g.execute("roll37")
	await photo("roll")
	g.execute("light37")
	verify(g.mode=="play" and r.stage=="lamps","Begin")
	await physics_frame
	g.gameplay(.016)
	await photo("studio")
	move_to("large_camera")
	verify(r.work=="lamps","Open lights")
	await photo("lamps")
	key(KEY_E)
	key(KEY_D)
	key(KEY_E)
	key(KEY_D)
	key(KEY_E)
	verify(not true in r.lamps.live and not r.lamps.ready(),"Unfitted lamps")
	await photo("off")
	key(KEY_BACKSPACE)
	key(KEY_W)
	key(KEY_W)
	key(KEY_E)
	key(KEY_D)
	key(KEY_S)
	g.checkpoint()
	verify(g.store.can_write,"Write")
	g.restore_session()
	verify(r.work=="lamps" and r.lamps.slide==[2,-1,0] and not r.lamps.live[0],"Save lamp turn")
	key(KEY_S)
	key(KEY_E)
	key(KEY_D)
	key(KEY_W)
	await photo("aligned")
	key(KEY_E)
	verify(r.lamps.ready(),"Fitted lamps")
	for i in 30:g._process(.067)
	verify(r.stage=="shadow" and g.mode=="play","Shadow stage")
	await photo("shade")
	g.aim(true)
	for i in 20:g._process(.067)
	verify(g.player.focused and g.entity.main.visible,"Finder")
	await photo("ghost")
	g.shutter()
	verify(r.stage=="pair" and r.prints.has("shadow"),"Photograph")
	g.restore_session(true)
	await physics_frame
	move_to("trays")
	verify(r.work=="pair","Darkroom")
	await photo("pair")
	var marker:=Vector2(5.,-4.)
	r.plate.lift(Vector2(500.,300.))
	r.plate.drag(Vector2(404.,360.)+marker)
	r.plate.release()
	verify(r.plate.offset==marker and not r.plate.aligned(),"Two distinct registrations")
	r.plate.rotate(3)
	r.plate.release()
	verify(r.plate.offset==Vector2.ZERO and r.plate.aligned(),"Fine snap")
	key(KEY_BACKSPACE)
	key(KEY_E)
	verify(r.plate.error>0.,"Reject bad pairing")
	key(KEY_R)
	key(KEY_R)
	key(KEY_A)
	g.back()
	g.checkpoint()
	g.restore_session()
	await physics_frame
	move_to("trays")
	verify(r.plate.turn==-1 and r.plate.offset==Vector2(84.,-60.),"Partial registration")
	key(KEY_R)
	for i in 7:key(KEY_A)
	for i in 5:key(KEY_S)
	verify(r.plate.aligned(),"Pair registered")
	await photo("fitted")
	key(KEY_E)
	key(KEY_E)
	for i in 36:g._process(.07)
	verify(r.stage=="brass" and r.props.groups.timer.visible,"Return object")
	await photo("dropped")
	g.restore_session()
	verify(r.stage=="brass" and r.props.groups.timer.visible,"Persistent world object")
	g.player.face(r.Props.TIMER)
	g.gameplay(.01)
	await photo("timer")
	move_to("base37")
	verify(r.stage=="done" and not r.props.groups.timer.visible,"Collect")
	g.restore_session()
	verify(r.stage=="done" and r.journal.has("timer") and not r.props.groups.timer.visible,"Timer unique")
	await photo("done")
	g.title()
	verify(not r.active and not r.props.visible and r.lamps.muslin.get_surface_override_material(r.lamps.idx)==null,"Clean return")
	verify(g.store.read_dict("last")==before,"Original save untouched")
	g.execute("roll37")
	g.execute("pair37")
	verify(r.stage=="pair" and not r.props.groups.timer.visible and r.prints.is_empty(),"Direct pair")
	g.title()
	print("WORKSHOP ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)

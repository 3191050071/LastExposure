extends SceneTree
const Game=preload("res://scripts/game.gd")
const Store=Game.Store
const S=Game.Story
var g
var task
var args:PackedStringArray
var failed:=0
var checks:=0
var heads:=false
var token:Dictionary={}
var checkpoint_hash:=0
const FOOT={
	"phone":Vector3(-1.147,0.,4.719),
	"clock":Vector3(3.985,0.,2.73),
	"portrait":Vector3(2.648,.0,3.612),
	"bell":Vector3(-.714,.0,4.664),
	"calendar":Vector3(-4.441,.0,1.875),
	"receipt":Vector3(-3.251,.0,4.61),
	"chairs":Vector3(1.724,.0,-2.618),
	"large_camera":Vector3(1.518,.0,-1.61),
	"card":Vector3(-.438,.0,-1.284),
	"recorder":Vector3(-4.393,.0,-5.329),
	"board":Vector3(-4.611,.0,-5.894),
	"hall_west":Vector3(8.113,.0,-3.35),
	"hall_east":Vector3(16.31,.0,-3.84),
	"tv":Vector3(21.442,.0,-3.617),
	"letter":Vector3(21.39,.0,-5.18),
	"pillow":Vector3(20.341,.0,-2.673)
}

func _initialize()->void:
	run.call_deferred()

func check(expected:bool,what:String)->void:
	checks+=1
	if not expected:
		failed+=1
		push_error("failed "+what+"  "+g.mode+"  order "+str(task.number))

func wait_for(t:float)->void:
	var to:float=g.elapsed+t
	while g.elapsed<to:
		await process_frame

func image(name:String)->void:
	if heads or not ("all" in args or name in args):
		return
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.save_png("res://captures/n_"+name+".png")
	print("image ",name)

func key(k:Key,pressed:bool)->void:
	var event:=InputEventKey.new()
	event.keycode=k
	event.physical_keycode=k
	event.pressed=pressed
	g._input(event)

func tap(k:Key)->void:
	key(k,true)
	key(k,false)

func aim_at(p:Vector3,target:Vector3)->void:
	g.player.place(p+Vector3.UP*.011,target)
	await physics_frame
	await wait_for(.091)

func prep()->void:
	if g.mode=="night_intro":
		tap(KEY_E)
	await wait_for(.473)
	await image("ticket"+str(task.number))
	check(g.mode=="night_order","get slip")
	tap(KEY_E)
	await wait_for(.09)
	check(g.mode=="play","accept")

func fire(id:String,i:int)->void:
	if g.cooldown>0.:
		await wait_for(g.cooldown+.09)
	await aim_at(FOOT[id],task.targets[id])
	tap(KEY_Q)
	await wait_for(.71)
	check(g.focus_level>.93 and g.focus_data.get("key")==id,"focused "+id+" "+str(g.focus_data))
	await image("job%d_%d"%[task.number,i])
	tap(KEY_E)
	await wait_for(.213)
	check(task.picked.has(id),"photographed "+id)
	check(g.entity.active(),"stalker pursuing "+id)
	await image("hunt"+str(task.number))

func exposure()->void:
	await aim_at(g.RED_LIGHT,g.TRAY_VIEW)
	await wait_for(.293)
	check(g.interaction=="trays","can wash")
	tap(KEY_E)
	check(g.mode=="develop","washing")
	if g.mode!="develop":
		return
	key(KEY_E,true)
	var band:Vector2=g.develop_band()
	var to:float=g.elapsed+4.
	while g.develop_value<(band.x+band.y)*.5 and g.elapsed<to:
		await process_frame
	await image("dev"+str(task.number))
	key(KEY_E,false)
	await wait_for(.113)

func run()->void:
	heads=DisplayServer.get_name()=="headless"
	args=OS.get_cmdline_user_args()
	g=Game.new()
	g.testing=true
	g.sandbox="night_headless" if heads else "night_render"
	root.add_child(g)
	g.new_session()
	g.enter_shop()
	g.store.endings=[1]
	g.store.save_options()
	token=g.store.checkpoint.duplicate(true)
	checkpoint_hash=hash(FileAccess.get_file_as_bytes(g.store.root+"last.json"))
	g.title()
	task=g.night
	await wait_for(.87)
	await image("menu")
	g.execute("night")
	check(task.active and g.mode=="night_intro","unlocked challenge")
	await wait_for(.887)
	await image("intro")
	if heads:
		var chosen:Dictionary={}
		for i in range(1,67):
			task.start(11423*i)
			var draw:Dictionary={}
			for row in task.pairs:
				for goal in row:
					chosen[goal]=true
					draw[goal]=true
			check(draw.size()==6,"unique targets per shift")
		check(chosen.size()==task.JOBS.size(),"sample creates every target")
		task.start(81196)
		for id in FOOT:
			task.pairs[0][0]=id
			var floor:Vector3=FOOT[id]
			var eye:Vector3=floor+Vector3.UP*1.59
			g.current_zone=S.room(floor)
			var dir:Vector3=eye.direction_to(task.targets[id])
			var info:Dictionary=task.focus_info(eye,dir)
			check(info.valid and info.key==id,"possible target "+id+" "+str(info))
			var path:PackedVector3Array=g.room.nav.path(g.RED_LIGHT,floor)
			check(path.size()>0 and path[-1].distance_to(floor)<.31,"reachable "+id)
	g.opts.assist=false
	task.start(17440)
	print("draw ",task.pairs)
	await prep()
	await wait_for(.59)
	tap(KEY_H)
	check(task.ever_hint and task.hint,"hint")
	await image("status")
	tap(KEY_TAB)
	var remaining:float=task.remaining
	await wait_for(.34)
	await image("map")
	check(g.mode=="night_map" and is_equal_approx(remaining,task.remaining),"map suspends clock")
	tap(KEY_TAB)
	tap(KEY_Q)
	await wait_for(.454)
	tap(KEY_E)
	check(task.missed==1 and task.penalties==4,"empty frame penalty")
	tap(KEY_Q)
	for j in 3:
		if j>0:await prep()
		var pair=task.pairs[j]
		for i in 2:
			await fire(pair[i],i)
		check(task.ready(),"two targets")
		await exposure()
		check(task.number==j+1,"delivered")
	await wait_for(.848)
	await image("results")
	check(g.mode=="night_end" and task.success and task.score>0,"completed")
	var record=Store.new()
	record.setup(g.sandbox)
	check(record.scores.normal>=task.score,"high score on disk")
	check(g.store.checkpoint==token,"checkpoint not touched in memory")
	check(hash(FileAccess.get_file_as_bytes(g.store.root+"last.json"))==checkpoint_hash,"checkpoint not touched on disk")
	g.execute("again")
	await prep()
	await aim_at(Vector3(1.36,0.,4.891),Vector3(-1.1,1.101,3.31))
	g.entity.summon(Vector3(1.15,.0,2.118),2)
	await wait_for(1.247)
	g.player.face(g.entity.main.head.global_position)
	tap(KEY_Q)
	await wait_for(.61)
	var stopped:Vector3=g.entity.main.position
	await wait_for(.364)
	check(g.entity.held_still and g.entity.main.position.distance_to(stopped)<.001,"stops under lens")
	await image("still")
	tap(KEY_E)
	check(task.flashed==1,"can flash")
	await wait_for(7.613)
	check(task.lives==1 and task.penalties==18 and g.mode=="play","caught and returned")
	task.remaining=.116
	await wait_for(.572)
	await image("failed")
	check(g.mode=="night_end" and not task.success,"clock runs out")
	g.execute("end_title")
	check(not task.active and g.mode=="title","back to title")
	g.execute("continue")
	check(g.mode=="play" and g.phase==S.Step.PHONE and g.entity.night_factor==0,"story restored")
	print("NIGHT ",checks," assertions, ",failed," failures")
	g.leave(1 if failed else 0)

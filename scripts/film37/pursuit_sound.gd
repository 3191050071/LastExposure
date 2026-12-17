extends RefCounted
## One audible source per action. A door or a corner can be the apparent
## source, even while the pursuer is somewhere on the other side of a wall.
var game
var running:=false
var first:=true
var muted_by_flash:=false
var next_breath:=.0
var next_caption:=.0
var beat:=0
var scrape:AudioStreamPlayer3D
var skirt:AudioStreamPlayer3D
var inhale:AudioStreamPlayer3D
var blades:AudioStreamPlayer3D
var where:=Vector3.ZERO
var meters:=.0
var indirect:=false
var cue:=""
var cue_detail:=""
var snip_time:=.0
var snip_at:=.0

func begin(g,studio:bool)->void:
	end()
	game=g
	running=true
	first=studio
	if not is_instance_valid(scrape):
		scrape=g.sound.player_3d("Reflections")
		skirt=g.sound.player_3d("Effects")
		inhale=g.sound.player_3d("Effects")
		blades=g.sound.player_3d("Reflections")
		inhale.stream=g.sound.get_clip("r37_inhale")
		blades.stream=g.sound.get_clip("r37_snip")
		for sound in [scrape,skirt,inhale,blades]:
			sound.max_distance=24.
			sound.panning_strength=1.18
	muted_by_flash=false
	next_breath=.0
	next_caption=.0
	beat=0
	cue=""

func silence()->void:
	for sound in [scrape,skirt,inhale,blades]:
		sound.stop()
		sound.stream_paused=false

func end()->void:
	if not running:return
	silence()
	if cue!="" and game.sound.caption==cue:game.sound.caption_time=.0
	running=false
	game=null

func score(name:String,db:float)->float:
	if not running or name not in ["afterimage","chase"]:return db
	if name=="afterimage":return -80.
	if muted_by_flash:return db-16.
	if not first:return db-2.
	# Wait for at least two steps before admitting the previous score.
	if beat<2:return -80.
	return db-3.-13.*(1.-smoothstep(2.,5.,float(beat)))

func locate(origin:Vector3)->void:
	var at:Vector3=game.player.global_position
	meters=at.distance_to(origin)
	where=origin
	indirect=not game.room.line_open(game.player.eye(),origin+Vector3.UP*1.28)
	if not indirect:return
	var route:PackedVector3Array=game.entity.path
	if route.size()<2 or route[-1].distance_to(at)>1.6:
		route=game.room.nav.path(origin,at)
	if route.size()<2:return
	var previous:=origin
	var length:=.0
	for node in route:
		length+=previous.distance_to(node)
		previous=node
	meters=maxf(meters,length)
	# Last point is the listener's feet, so the previous one is the bend.
	where=route[-2]

func direction()->String:
	var local:Vector3=game.player.global_basis.inverse()*(where-game.player.global_position)
	var sector:=posmod(roundi(atan2(local.x,-local.z)*4./PI),8)
	return ["前方","右前方","右侧","右后方","身后","左后方","左侧","左前方"][sector]

func label(action:String,seconds:float)->void:
	cue_detail=action
	cue="〔 "+direction()+"　·　"+action+" 〕"
	game.sound.describe(cue,seconds)
	next_caption=seconds-.104

func place(node:AudioStreamPlayer3D,height:float,level:float,span:float,rate:float,offset:=.0)->void:
	var behind:float=meters-where.distance_to(game.player.global_position)
	node.global_position=where+Vector3.UP*height
	node.unit_size=span
	node.volume_db=level-(4.3+maxf(.0,behind)*.94 if indirect else .0)
	node.attenuation_filter_cutoff_hz=2130. if indirect else 7730.
	node.max_db=node.volume_db+1.2
	node.pitch_scale=rate
	node.play(offset)

func snap(origin:Vector3)->void:
	var recovering:=muted_by_flash
	muted_by_flash=false
	locate(origin)
	var close_call:bool=recovering and not indirect and meters<3.82
	snip_at=.835 if close_call else .0
	snip_time=game.entity.clock
	place(blades,1.12,-6.39,5.94,1.039 if first else .817,snip_at)
	label("剪刀开合" if not indirect else "隔墙的剪刀声",.68 if close_call else 1.77)
	next_breath=.104 if close_call else 1.337

func foot(origin:Vector3)->void:
	locate(origin)
	beat+=1
	var rate:float=.827+.044*(beat%4)
	scrape.stream=game.sound.get_clip("drag"+str(beat%3))
	place(scrape,.094,-10.437,3.74,rate)
	skirt.stream=game.sound.get_clip("r37_hem"+str(beat%2))
	place(skirt,.396,-12.2,2.4,rate+.12)
	if next_caption<=.0:
		var detail:="脚步逼近"
		if indirect:detail="转角传来拖地声"
		elif meters<2.47:detail="衣摆擦地"
		elif meters>5.8:detail="远处的脚步"
		label(detail,1.284)
	if meters<3.82 and not indirect and next_breath<=.0:
		place(inhale,1.515,-10.85,1.87,.856+beat%3*.069)
		next_breath=2.66
		label("贴近的吸气声",1.39)

func update(dt:float)->void:
	if not running:return
	if not game.entity.active():
		end()
		return
	var suspended:bool=game.frozen or game.mode!="play"
	for node in [scrape,skirt,blades,inhale]:
		if node.stream_paused!=suspended:node.stream_paused=suspended
	if suspended:return
	if game.sound.caption==cue and cue!="" and game.sound.caption_time>.0:
		cue="〔 "+direction()+"　·　"+cue_detail+" 〕"
		game.sound.caption=cue
	next_breath-=dt
	next_caption-=dt
	if game.entity.stun>.0 and not muted_by_flash:
		silence()
		muted_by_flash=true
	if inhale.playing:
		inhale.global_position=game.entity.main.head.global_position

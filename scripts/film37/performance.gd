extends "res://scripts/film37/second.gd"
## Scoring and the captured POV can also be used by later sets.
const Retouch=preload("res://scripts/film37/retouch.gd")
const Shears=preload("res://scripts/film37/shears.gd")
var retouch
var shears
var chase_lights=preload("res://scripts/film37/chase_lights.gd").new()
var record_player:AudioStreamPlayer
var underscoring:=""
var loop_record:=false
var death_stage:=""

func stop()->void:
	chase_lights.end(g)
	if is_instance_valid(shears):shears.put_away()
	g.sound.pursuit.end()
	if is_instance_valid(retouch):retouch.end_shot()
	soundtrack("")
	super.stop()

func soundtrack(id:String,db:=-14.,again:=true,bus:="Score")->void:
	if id==underscoring:return
	if not is_instance_valid(record_player):
		record_player=g.sound.player_2d(bus)
	record_player.stop()
	record_player.stream=null
	underscoring=id
	if id.is_empty():return
	record_player.bus=bus
	record_player.stream=g.sound.get_clip("r37_"+id)
	record_player.volume_db=db
	loop_record=again
	record_player.play()

func prepare_shears()->void:
	if is_instance_valid(shears):return
	chase_lights.make(g)
	shears=Shears.new()
	g.entity.main.palms[0].add_child(shears)
	shears.make(g)

func prepare_sitting()->void:
	if is_instance_valid(retouch):return
	prepare_shears()
	retouch=Retouch.new()
	g.view.add_child(retouch)
	retouch.make(g)

func apply_stage(instant:bool)->void:
	chase_lights.end(g)
	super.apply_stage(instant)
	if not story():return
	if stage in ["flight","corridor37"]:
		g.sound.pursuit.begin(g,stage=="flight")
		chase_lights.begin(g,stage=="flight")
	else:
		g.sound.pursuit.end()
		if is_instance_valid(shears):shears.put_away()
	if stage in ["lights37","apparition","flight"]:prepare_sitting()
	if stage=="candles":soundtrack("musicbox",-13.5)
	elif in_hospital():soundtrack("clinic",-15.,true,"Weather")
	elif Guide.chapter(stage)<=2:soundtrack("")

func light_tick(dt:float)->void:
	super.light_tick(dt)
	if not story():return
	if g.mode=="play" and g.sound.pursuit.running:shears.animate(g)
	if chase_lights.active:chase_lights.tick(g,dt if g.mode=="play" else .0)
	if g.mode=="death":
		if is_instance_valid(retouch) and retouch.initiated:
			g.stock.set_shader_parameter("fade",.0)
			g.stock.set_shader_parameter("fear",.0 if retouch.elapsed>=retouch.PLATE else .22+.337*retouch.rush)
		return
	if not underscoring.is_empty():
		record_player.stream_paused=g.mode in ["pause","settings","help","confirm"]
		if loop_record and not record_player.playing and not record_player.stream_paused:record_player.play()

func activate(id:String)->void:
	if stage=="candles" and id=="candles37" and strike<=.0:soundtrack("break",-10.8,false)
	super.activate(id)

func taken()->void:
	if g.mode!="play":return
	review.caught(stage)
	chase_lights.end(g)
	if is_instance_valid(shears):shears.put_away()
	g.sound.pursuit.end()
	death_stage=stage
	soundtrack("")
	g.sound.score_scene="quiet"
	prepare_sitting()
	retouch.catch(g)

func death_tick(dt:float)->void:
	if not is_instance_valid(retouch):return
	if g.pad_active:
		var vec:Vector2=g.player.right_stick
		if vec.length()>.21:retouch.steer(vec*dt*1.35)
	retouch.advance(g,dt)

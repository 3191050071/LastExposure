extends Node
## Interactive score, pooled foley and directional cues. All levels are local to the game.
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const TRACKS=["theme","afterimage","chase","homecoming","overtime","callback"]
const LOOPS=["room","rain","vent","tv_noise","tunnel","motor","liquid","eaves"]
const RING_POS=Vector3(-1.104,1.112,3.367)
const TV_POS=Vector3(23.687,1.144,-3.599)
const CLOCK_POS=Vector3(4.123,1.719,.262)
const TAPE_POS=Vector3(-4.532,1.112,-6.84)
const SILENT=-80.
var streams:Dictionary={}
var music:Dictionary={}
var score_scene:=""
var sounds:Array[AudioStreamPlayer]=[]
var locations:Array[AudioStreamPlayer3D]=[]
var volume:Dictionary={}
var pending:Dictionary={}
var voice:AudioStreamPlayer
var phone:AudioStreamPlayer3D
var breath:AudioStreamPlayer
var clock:AudioStreamPlayer3D
var safety:AudioEffectLimiter
var g:=RandomNumberGenerator.new()
var timer:=0.
var count:=0
var ring_cool:=0.
var tick_cool:=0.
var breath_cool:=0.
var pulse_cool:=0.
var drip_cool:=4.
var room_cool:=13.
var surf:=0
var prev_step:=-1
var mix_intensity:=1.
var last_zone:=0
var caption:=""
var caption_time:=0.
var master:=.81
var action:=.91
var score:=.77
var voices:=1.
var bass:=.97
var narration_on:=true
var headphones:=true
var is_paused:=false
var ambient_bus:int=-1

func setup() -> void:
	g.randomize()
	for id in ["Score","Weather","Effects","Dialogue","Reflections"]:
		if AudioServer.get_bus_index(id)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,id)
			AudioServer.set_bus_send(AudioServer.bus_count-1,"Master")
	var reflections:=AudioServer.get_bus_index("Reflections")
	AudioServer.set_bus_send(reflections,"Effects")
	if AudioServer.get_bus_effect_count(reflections)==0:
		var reverb:=AudioEffectReverb.new()
		reverb.room_size=.48
		reverb.predelay_msec=23.
		reverb.damping=.713
		reverb.hipass=.24
		reverb.wet=.201
		reverb.dry=.99
		AudioServer.add_bus_effect(reflections,reverb)
	ambient_bus=AudioServer.get_bus_index("Weather")
	if AudioServer.get_bus_effect_count(0)==0:
		safety=AudioEffectLimiter.new()
		safety.ceiling_db=-1.4
		safety.threshold_db=-2.8
		AudioServer.add_bus_effect(0,safety)
	for i in 16:
		sounds.append(player_2d("Effects"))
	for i in 14:
		locations.append(player_3d("Reflections"))
	voice=player_2d("Dialogue")
	phone=player_3d("Reflections")
	phone.position=RING_POS
	phone.unit_size=4.5
	phone.max_distance=15.
	phone.max_db=-6.
	clock=player_3d("Reflections")
	clock.position=CLOCK_POS
	clock.unit_size=1.264
	clock.max_distance=6.616
	breath=player_2d("Effects")
	for key in TRACKS+LOOPS:
		var p
		if key in ["tv_noise","motor"]:
			p=player_3d("Weather")
			p.unit_size=1.97
			p.position=TV_POS if key=="tv_noise" else TAPE_POS
			p.max_distance=8.21
		else:
			p=player_2d("Score" if key in TRACKS else ("Effects" if key=="liquid" else "Weather"))
		var stream=get_clip(key)
		if stream is AudioStreamOggVorbis:
			stream.loop=true
		p.stream=stream
		p.name="Loop_"+key
		p.volume_db=SILENT
		music[key]=p
		pending[key]=0.
		volume[key]=0.
	configure({})

func player_2d(bus:String) -> AudioStreamPlayer:
	var p:=AudioStreamPlayer.new()
	add_child(p)
	p.bus=bus
	return p

func player_3d(bus:String) -> AudioStreamPlayer3D:
	var p:=AudioStreamPlayer3D.new()
	add_child(p)
	p.bus=bus
	p.unit_size=2.731
	p.attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p.max_distance=15.
	p.panning_strength=1.
	p.max_db=0.
	p.attenuation_filter_cutoff_hz=5600.
	p.attenuation_filter_db=-13.
	return p

func get_clip(key:String):
	if not streams.has(key):
		var path:="res://assets/audio/"+key
		var full:=path+(".ogg" if ResourceLoader.exists(path+".ogg") else ".wav")
		if not ResourceLoader.exists(full):
			push_error("Audio asset missing "+key)
			return null
		streams[key]=load(full)
	return streams[key]

func configure(config:Dictionary)->void:
	master=config.get("master",master)
	score=config.get("score",score)
	action=config.get("effects",action)
	voices=config.get("voices",voices)
	narration_on=config.get("speech",narration_on)
	for pair in [["Master",master],["Score",score],["Effects",action],["Weather",action*.9],["Dialogue",voices]]:
		var bus:=AudioServer.get_bus_index(pair[0])
		AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(pair[1],.0001)))
		AudioServer.set_bus_mute(bus,pair[1]<=.001)
	if not narration_on:
		voice.stop()

func stop_all()->void:
	for s in sounds+locations+[phone,voice,clock,breath]:
		s.stop()
	for key in music:
		music[key].stop()
		music[key].volume_db=SILENT
		volume[key]=0.
		pending[key]=0.
	caption=""
	caption_time=0.
	phone.position=RING_POS
	phone.pitch_scale=1.
	ring_cool=.389
	tick_cool=.584
	breath_cool=.2
	pulse_cool=.032
	room_cool=19.

func select_2d()->AudioStreamPlayer:
	for p in sounds:
		if not p.playing:
			return p
	return sounds[g.randi_range(0,sounds.size()-1)]

func select_3d()->AudioStreamPlayer3D:
	for p in locations:
		if not p.playing:
			return p
	return locations[g.randi_range(0,locations.size()-1)]

func fx(key:String,db:float=-10.,pitch:=1.,offset:=0.,bus:="Effects") -> void:
	var s:=select_2d()
	s.stop()
	s.bus=bus
	s.stream=get_clip(key)
	s.pitch_scale=pitch
	s.volume_db=db
	if s.stream:
		s.play(offset)

func at(key:String,origin:Vector3,db:float=-10.,pitch:=1.,span:=2.3) -> void:
	var s:=select_3d()
	s.stop()
	s.position=origin
	s.unit_size=span
	s.max_db=db+2.
	s.volume_db=db
	s.pitch_scale=pitch
	s.stream=get_clip(key)
	if s.stream:
		s.play()

func say(key:String) -> void:
	voice.stop()
	if not narration_on or key.is_empty():
		return
	voice.stream=get_clip(key)
	voice.volume_db=-5.8 if "whisper" not in key else -8.1
	if voice.stream:
		voice.play()

func whisper(index:int,words:String,seconds:float=2.35)->void:
	say("v_whisper"+str(index))
	describe("「"+words+"」",seconds)

func describe(words:String,seconds:float=1.81)->void:
	caption=words
	caption_time=seconds

func underfoot(pos:Vector3,outside:bool)->String:
	if outside:return "wet"
	var id:=Story.room(pos)
	if (id==2 and absf(pos.x-1.72)<1.97 and absf(pos.z+5.011)<1.72) or (id==5 and absf(pos.x-21.584)<1.4 and absf(pos.z+3.632)<1.1):return "rug"
	return "wood" if id in [2,3,5] else "tile"

func step_bus()->String:return "Effects"

func foot(pos:Vector3,loud:float,outside:=false)->void:
	var flooring:=underfoot(pos,outside)
	var variant:=g.randi_range(0,4)
	if variant==prev_step:
		variant=(variant+1)%5
	prev_step=variant
	var db:float=-13.9+linear_to_db(maxf(loud,.186))
	if flooring=="wet":
		fx("wet"+str(variant),db+.78,g.randf_range(.91,1.08),.0,step_bus())
		return
	if flooring=="rug":
		db-=5.16
		flooring="wood"
	fx(flooring+str(variant),db,g.randf_range(.864,1.069),.0,step_bus())

func ghost_step(pos:Vector3)->void:
	at("drag"+str(g.randi_range(0,2)),pos,-9.98,g.randf_range(.699,.903),3.18)

func scream(pos:Vector3)->void:
	at("moan"+str(g.randi_range(0,2)),pos,-7.48,g.randf_range(.87,1.056),5.71)
	describe("〔 拖着底片的脚步逼近 〕",2.026)

func paper()->void:
	fx("paper"+str(g.randi_range(0,2)),-13.77,g.randf_range(.913,1.067))

func pause_dialogue(paused:bool)->void:
	is_paused=paused
	voice.stream_paused=paused
	phone.stream_paused=paused
	breath.stream_paused=paused

func aim_mix(key:String,db:float) -> void:
	pending[key]=0. if db<=SILENT else db_to_linear(db)

func blend(delta:float)->void:
	for key in music:
		var audio=music[key]
		var target:float=pending[key]
		var speed:=1.482 if key in TRACKS else 2.965
		if key=="chase" or key=="liquid":
			speed=4.582
		var level:=lerpf(volume[key],target,1.-exp(-speed*delta))
		volume[key]=level
		if target>.0 and not audio.playing:
			audio.play(.0)
		if level<.00038 and target==.0 and audio.playing:
			audio.stop()
		audio.volume_db=maxf(SILENT,linear_to_db(maxf(.0001,level)))
		pending[key]=.0

func tick(delta:float,mode:String,step_id:int,hero,entity,world,extra:Dictionary={}) -> void:
	timer+=delta
	var paused:=mode in ["pause","settings","help","confirm"]
	var is_title:bool=mode in ["title","gallery","credits"] or extra.get("front",false)==true
	var acting:=mode=="play"
	if not paused:
		caption_time=maxf(.0,caption_time-delta)
		if caption_time<=.0:
			caption=""
	var shift:float=0.
	if paused:
		shift=-10.
	elif mode in ["photo","info","intro","dialogue","zoom","develop","album","puzzle","end_choice"]:
		shift=-4.925
	if voice.playing and not paused:
		shift-=3.957
	mix_intensity=lerpf(mix_intensity,shift,1.-exp(-delta*4.786))
	shift=mix_intensity
	var dark:float=entity.fear
	var p:Vector3=hero.position
	var here:=Story.room(p)
	last_zone=here
	var in_lab:=here==1
	var tension:=clampf(dark*1.41,.0,1.)
	if extra.get("alley",false) and mode!="ending":
		var rain:float=extra.get("rain",1.)
		var level:=linear_to_db(maxf(.001,rain))
		aim_mix("rain",-11.04+shift+level)
		aim_mix("eaves",-10.81+shift+level)
		if extra.get("memory",false):
			aim_mix("callback",-7.01+shift-3.73*rain)
			if rain>.36:
				aim_mix("afterimage",-24.53+shift+level)
		else:
			aim_mix("afterimage",-13.61+shift-1.65*rain)
		blend(delta)
		return
	if score_scene!="":
		if score_scene!="quiet":aim_mix("room",-24.6+shift)
		if score_scene=="kitchen":aim_mix("rain",-27.7+shift)
		blend(delta)
		return
	if is_title:
		aim_mix("theme",-7.4+shift)
		aim_mix("rain",-19.125+shift)
	elif mode=="ending":
		aim_mix("homecoming" if extra.get("end",0)==2 else "theme",-6.924+shift)
		if extra.get("end",0)==0:
			aim_mix("rain",-17.623+shift)
		elif extra.get("end",0)==2:
			aim_mix("room",-25.863+shift)
	else:
		if extra.get("night",false):
			aim_mix("overtime",(-16.451 if in_lab else -10.941)+shift-9.147*tension)
		else:
			aim_mix("afterimage",(-22.181 if in_lab else -15.466)+shift-12.*tension)
		if dark>.046 or mode=="death":
			aim_mix("chase",-15.47+tension*8.313+shift)
		var rain_db:=clampf(-11.064-p.distance_to(Vector3(-2.381,1.38,7.38))*1.576,-36.,-12.646)
		if here==5:
			rain_db=-18.388
		aim_mix("rain",rain_db+shift)
		aim_mix("room",-22.13+shift)
		if in_lab:
			aim_mix("vent",-14.736+shift)
		if here in [3,2] and world.recorder_on:
			aim_mix("motor",-19.727+shift)
		if here in [4,5]:
			aim_mix("tunnel",(-15.425 if here==4 else -24.61)+shift)
			if not world.mute_tv:
				var db:float=-19.441
				if world.tuning:
					db=-13.431
					if world.tv_dials[0]==9:
						db=-31.5+absf(7.-world.tv_dials[1])*2.06
					elif world.tv_dials[0]==12:
						db=-39.21
					music.tv_noise.pitch_scale=.812+.047*world.tv_dials[1]
				else:
					music.tv_noise.pitch_scale=1.
				aim_mix("tv_noise",db+shift)
		if mode=="develop" and extra.get("wet",false):
			aim_mix("liquid",-15.7)
	blend(delta)
	if not acting:
		world.phone_ring=0.
		return
	ring_cool-=delta
	tick_cool-=delta
	pulse_cool-=delta
	drip_cool-=delta
	room_cool-=delta
	breath_cool-=delta
	if step_id==P.PHONE:
		if ring_cool<=.0:
			ring_cool=3.984
			phone.stream=get_clip("ring")
			phone.volume_db=-11.368
			phone.play()
			describe("〔 柜台上的电话铃 〕",1.75)
		world.phone_ring=1. if ring_cool>2.946 else 0.
	elif phone.playing:
		phone.stop()
	if tick_cool<=.0 and here==0 and step_id<P.STUDIO:
		tick_cool=1.
		count+=1
		clock.stream=get_clip("tick" if count%2==0 else "tock")
		clock.volume_db=-18.67
		clock.play()
	if (dark>.094 or hero.strain>.718) and pulse_cool<=.0:
		pulse_cool=.938-.518*dark
		fx("pulse",-20.42+dark*10.1,.857+.312*dark)
	if (dark>.57 or hero.strain>.49) and breath_cool<=.0 and not breath.playing:
		breath.stream=get_clip("breath"+str(g.randi_range(0,2)))
		breath.volume_db=-21.97+maxf(hero.strain,dark)*5.183
		breath.pitch_scale=.974+.192*maxf(hero.strain,dark)
		breath.play()
		breath_cool=1.93-.417*maxf(hero.strain,dark)
	if in_lab and drip_cool<=.0:
		drip_cool=g.randf_range(6.89,12.11)
		at("lift",Vector3(-5.164,1.147,-3.4),-24.49,g.randf_range(.462,.778))
	if room_cool<=0. and not entity.active() and not in_lab and step_id>P.PHONE and step_id<P.LAST:
		room_cool=g.randf_range(24.,48.)
		var locs:=[Vector3(2.395,1.477,7.206),Vector3(-4.994,1.198,2.251),Vector3(1.724,1.281,-5.37),Vector3(5.155,1.49,-3.664)]
		if here<4:
			var loc:Vector3=locs[g.randi_range(0,3)]
			at("knock" if g.randf()<.5 else "creak",loc,-16.826,g.randf_range(.591,.947),3.971)
		else:
			at("paper1",p+hero.head.global_basis.z*3.288,-14.372,.611,2.732)

extends "res://tests/reel_run.gd"

var space

func here(p:Vector3,name_:String,material:String)->void:
	g.player.place(p,p+Vector3.FORWARD)
	for i in 16:space.tick(g,.1)
	verify(space.room==name_ and space.value.is_equal_approx(space.ROOMS[name_]),"Room "+name_)
	verify(g.sound.underfoot(p,g.street.active)==material,"Surface "+name_+" "+material)

func decay()->float:
	# Measure the effect, not the speakers. A short pulse followed by digital
	# silence keeps the mixer awake while we collect the late energy.
	var tap_out:=AudioEffectCapture.new()
	tap_out.buffer_length=1.2
	var bus:=AudioServer.get_bus_index("Reflections")
	var index:=AudioServer.get_bus_effect_count(bus)
	var rate:=int(AudioServer.get_mix_rate())
	var a:=AudioStreamWAV.new()
	a.format=AudioStreamWAV.FORMAT_16_BITS
	a.mix_rate=rate
	var data:=PackedByteArray()
	data.resize(2*rate)
	data.encode_s16(0,24000)
	a.data=data
	g.sound.stop_all()
	var p:AudioStreamPlayer=g.sound.select_2d()
	p.bus="Reflections"
	p.stream=a
	p.volume_db=.0
	p.pitch_scale=1.
	AudioServer.add_bus_effect(bus,tap_out)
	tap_out.clear_buffer()
	p.play()
	var until:=Time.get_ticks_msec()+2000
	while tap_out.get_frames_available()<int(rate*.747) and Time.get_ticks_msec()<until:
		OS.delay_msec(10)
		await process_frame
	p.stop()
	var frames:=tap_out.get_buffer(tap_out.get_frames_available())
	AudioServer.remove_bus_effect(bus,index)
	var head:=0
	while head<frames.size() and frames[head].length_squared()<.1:head+=1
	var late:=.0
	var usable:=head+int(rate*.595)<frames.size()
	verify(usable,"Pulse and data from audio bus")
	if not usable:return .0
	for i in range(head+int(rate*.18),head+int(rate*.59)):
		late+=frames[i].length_squared()
	late/=frames[head].length_squared()
	print("ROOM_RESPONSE ",space.room," ",rate," Hz 180-590 ms ",linear_to_db(sqrt(late))," dB")
	return late

func go()->void:
	await setup_game()
	g.set_process(false)
	g.set_physics_process(false)
	var sound=g.sound
	space=sound.acoustics
	var bus:=AudioServer.get_bus_index("Reflections")
	var tail:AudioEffectReverb=AudioServer.get_bus_effect(bus,0)
	var baseline:=Vector3(tail.room_size,tail.damping,tail.wet)
	var delay:=tail.predelay_msec
	r.start("rain")
	verify(space.room=="lane" and sound.step_bus()=="Reflections","First street step")
	verify(sound.underfoot(g.player.position,true)=="wet","Rain on stone")
	r.occupy(true)
	here(r.Yard.ROOT+r.Yard.START,"yard","wet")
	r.start("shoes")
	here(Vector3(1.41,.017,1.19),"front","tile")
	here(Vector3(1.73,.017,-4.404),"studio","rug")
	var studio:Vector3=space.value
	g.player.place(Vector3(9.27,.016,-3.591),g.RED_LIGHT)
	space.tick(g,.054)
	var doorway:Vector3=space.value
	verify(studio.z<doorway.z and doorway.z<space.ROOMS.hallway.z,"No jump at threshold")
	key(KEY_P)
	tick(3.5)
	verify(g.mode=="pause" and space.value==doorway,"Pause holds the room")
	key(KEY_ESCAPE)
	here(g.RED_LIGHT,"lab","tile")
	var lab:float=await decay() if "measure" in options else .0
	here(Vector3(-5.27,.017,-5.16),"records","wood")
	here(Vector3(9.27,.016,-3.591),"hallway","tile")
	if "measure" in options:
		var hall:=await decay()
		verify(lab>.0 and hall>lab*2.,"Hall has more late energy than lab")
	sound.stop_all()
	sound.foot(g.player.position,1.)
	var player:AudioStreamPlayer=sound.sounds[0]
	verify(player.bus=="Reflections" and player.stream.resource_path.contains("tile"),"Audible reflected step")
	player.stop()
	sound.fx("button")
	verify(player.bus=="Effects" and sound.voice.bus=="Dialogue","Same player, dry UI and isolated voice")
	r.start("ward")
	here(r.Ward.ROOT+r.Ward.START,"clinic","tile")
	here(r.Ward.ROOT+Vector3(-3.271,.01,-3.628),"ward","tile")
	r.start("bell37")
	here(r.Vault.ROOT+r.Vault.START,"vault","tile")
	r.start("wash37")
	here(r.Flat.ROOT+Vector3(-2.57,.018,-4.74),"kitchen","tile")
	here(r.Flat.ROOT+Vector3(1.61,.014,-3.513),"bedroom","wood")
	here(r.Flat.ROOT+Vector3(3.806,.018,-3.513),"bedroom","rug")
	here(r.Flat.ROOT+Vector3(.302,.018,5.984),"living","rug")
	here(r.Flat.ROOT+Vector3(2.37,.018,1.117),"living","rug")
	here(r.Flat.ROOT+Vector3(-1.407,.018,2.765),"living","wood")
	sound.configure({"effects":.0})
	space.tick(g,.1)
	verify(AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")) and AudioServer.get_bus_send(bus)=="Effects","Quiet setting keeps priority")
	verify(tail.predelay_msec==delay,"Predelay unchanged")
	g.title()
	verify(not space.tail and space.room.is_empty() and sound.step_bus()=="Effects","Classic routing")
	verify(baseline==Vector3(tail.room_size,tail.damping,tail.wet),"Title restores room mix")
	print("ACOUSTICS ",checks," checks, ",errors," failures")
	g.leave(1 if errors else 0)

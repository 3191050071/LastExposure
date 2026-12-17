extends RefCounted
## The latch and winding lever are held next to the listener. The first
## reflection is placed on the scenery, and the relay follows gameplay time.
const SPEED_OF_SOUND=343.
var shutter:AudioStreamPlayer
var advance:AudioStreamPlayer
var charge:AudioStreamPlayer
var relay:AudioStreamPlayer
var bounce:AudioStreamPlayer3D
var bodies:Array[AudioStream]=[]
var armed:=false
var delay:=-1.
var distance:=.0
var variation:=0

func setup(sound)->void:
	if shutter:return
	shutter=sound.player_2d("Effects")
	advance=sound.player_2d("Effects")
	charge=sound.player_2d("Effects")
	relay=sound.player_2d("Effects")
	bounce=sound.player_3d("Reflections")
	for i in 3:bodies.append(sound.get_clip("r37_release"+str(i)))
	advance.stream=sound.get_clip("r37_wind")
	charge.stream=sound.get_clip("r37_charge")
	relay.stream=sound.get_clip("r37_ready")
	bounce.stream=sound.get_clip("r37_bounce")
	shutter.volume_db=-3.97
	advance.volume_db=-10.75
	charge.volume_db=-19.63
	relay.volume_db=-11.67
	bounce.max_db=-15.3
	bounce.max_distance=16.

func stop()->void:
	if not shutter:return
	armed=false
	delay=-1.
	for p in [shutter,advance,charge,relay,bounce]:
		p.stop()
		p.stream_paused=false

func measure(hero)->void:
	# Three short rays on the scenery layer, only when the shutter fires.
	var origin:Vector3=hero.eye()
	var forward:Vector3=hero.forward().slide(Vector3.UP).normalized()
	var space:PhysicsDirectSpaceState3D=hero.get_world_3d().direct_space_state
	var point:=Vector3.INF
	distance=10.1
	for turn:float in [-1.38,.0,1.38]:
		var ray:=forward.rotated(Vector3.UP,turn)
		var query:=PhysicsRayQueryParameters3D.create(origin,origin+ray*10.,1)
		var hit:=space.intersect_ray(query)
		if hit.is_empty():continue
		var d:=origin.distance_to(hit.position)
		if d<.203 or d>=distance:continue
		point=hit.position
		distance=d
	if not point.is_finite():return
	bounce.global_position=point
	bounce.unit_size=maxf(.7,distance*.878)
	bounce.volume_db=-16.94-distance*.931
	bounce.pitch_scale=clampf(1.013-distance*.039,.783,.989)
	delay=2.*distance/SPEED_OF_SOUND

func press(g,defend:bool)->void:
	setup(g.sound)
	stop()
	shutter.stream=bodies[variation]
	shutter.pitch_scale=.921 if defend else 1.
	advance.pitch_scale=[1.,.973,1.041][variation]
	variation=posmod(variation+1,bodies.size())
	shutter.play()
	advance.play()
	charge.play()
	armed=true
	measure(g.player)

func ready()->void:
	if not armed:return
	armed=false
	delay=-1.
	charge.stop()
	relay.stream_paused=false
	relay.play()

func tick(g,dt:float)->void:
	if not shutter:return
	if g.mode=="death" or (armed and g.cooldown<=.0):
		if armed or relay.playing:stop()
		return
	if not armed and not relay.playing:return
	var paused:bool=g.frozen or g.mode in ["pause","settings","help","confirm"]
	# A successful exposure can cut directly to speech. Let its latch finish,
	# but freeze the capacitor while the cooldown is suspended.
	shutter.stream_paused=paused
	advance.stream_paused=paused
	relay.stream_paused=paused
	charge.stream_paused=paused or g.mode!="play"
	if delay>=.0 and not paused:
		delay-=dt
		if delay<=.0:
			delay=-1.
			bounce.play()
	bounce.stream_paused=paused

extends Node3D
## A single persistent pursuer. Never teleports between the player and the exit.

const Figure=preload("res://scripts/figure.gd")
const Story=preload("res://scripts/story.gd")
const Phase=Story.Step
enum Mode { QUIET, WAIT, HUNT, BLINDED, LEAVE, CAUGHT }
signal caught
signal escaped
signal step(pos:Vector3)
signal scream(pos:Vector3)
signal stunned
signal seen

var world
var player
var main
var sitting
var witness
var reflection
var state:=Mode.QUIET
var stage:=0
var wait:=0.
var clock:=0.
var stun:=0.
var alert:=0.
var distance:=100.
var path:=PackedVector3Array()
var cooldown:=0.
var hit_time:=0.
var sight:=false
var face_dot:=-1.
var next_foot:=0.
var fear:=0.
var assist:=false
var counted:=0
var standing:=0.
var pose_clock:=0.
var resolve_time:=0.
var disappear_time:=0.
var gaze_timer:=0.
var disarmed:=false
var allow_silhouette:=false
var active_scare:=0.
var far_at:=Vector3.ZERO
var last_start:=Vector3.ZERO
var progress:=-1
var actual_speed:=0.
var sound_gate:=0.
var attempts:=0
var night_factor:=0
var held_still:=false

func setup(level,hero) -> void:
	world=level
	player=hero
	main=Figure.new()
	add_child(main)
	main.name="TheNegative"
	main.build(level.lib)
	main.visible=false
	sitting=Figure.new()
	add_child(sitting)
	sitting.name="TheExposure"
	sitting.build(level.lib,2,true)
	sitting.position=Vector3(1.051,.016,-5.337)
	sitting.rotation.y=.204
	sitting.visible=false
	witness=Figure.new()
	add_child(witness)
	witness.name="AtTheEdge"
	witness.build(level.lib,1,false,true)
	witness.visible=false
	reflection=Figure.new()
	add_child(reflection)
	reflection.name="Silvering"
	reflection.build(level.lib,8)
	reflection.plate.set_shader_parameter("print_light",.61)
	reflection.visible=false

func active()->bool:
	return state in [Mode.WAIT,Mode.HUNT,Mode.BLINDED]

func halt() -> void:
	main.visible=false
	witness.visible=false
	sitting.visible=false
	reflection.visible=false
	state=Mode.QUIET
	clock=0.
	fear=0.
	counted=0
	hit_time=0.
	alert=0.
	stun=.0
	gaze_timer=.0
	allow_silhouette=false
	active_scare=.0
	disarmed=false
	standing=.0
	distance=100.
	face_dot=-1.
	sight=false
	actual_speed=0.
	path.clear()
	held_still=false

func sync(value:int,fresh:=true) -> void:
	progress=value
	halt()
	sitting.visible=progress==Phase.STUDIO
	if progress==Phase.SECOND_BATH or progress==Phase.THIRD_BATH:
		begin_chase(progress==Phase.THIRD_BATH,fresh)
	elif progress==Phase.FIRST_BATH:
		allow_silhouette=true
		far_at=Vector3(-.057,.0,1.374)
	elif progress==Phase.CLOCK:
		allow_silhouette=true
		far_at=Vector3(2.389,.0,6.484)

func begin_chase(final:bool,fresh:bool)->void:
	stage=2 if final else 1
	state=Mode.WAIT
	wait=1.89 if final else 2.267
	if not fresh:
		wait+=1.046
	if assist:
		wait+=1.093
	stun=.0
	actual_speed=0.
	next_foot=.0
	last_start=Vector3(23.028,.0,-3.627) if final else Vector3(1.073,.0,-4.756)
	main.position=last_start
	main.rotation.y=atan2(player.position.x-last_start.x,player.position.z-last_start.z)
	main.visible=false
	main.scale=Vector3.ONE
	main.stagger=0.
	main.load_weight=0.
	main.blink=0.
	main.pose(.0,.0,.0)
	cooldown=0.
	clock=.0
	alert=.0
	hit_time=.0
	sight=false
	disarmed=false

func summon(source:Vector3,difficulty:int)->void:
	halt()
	progress=Phase.LAST
	night_factor=difficulty
	begin_chase(false,true)
	last_start=source
	main.position=source
	main.rotation.y=atan2(player.position.x-source.x,player.position.z-source.z)
	wait=1.28-difficulty*.151+(.713 if assist else .0)

func glimpse(point:Vector3,duration:=.874) ->void:
	if active():
		return
	active_scare=duration
	allow_silhouette=true
	standing=0.
	gaze_timer=0.
	far_at=point

func haunting(delta:float) ->void:
	if progress==Phase.MIRROR:
		var q:float=world.palm_progress
		reflection.visible=player.position.x>-.7 and player.position.z<0.
		if reflection.visible:
			var rush:=smoothstep(.198,.777,q)
			var beat:=smoothstep(.542,.575,q)
			var target_eye:Vector3=player.eye()
			var offset:float=clampf(target_eye.z+3.6,-1.3,1.3)
			var d:float=lerpf(3.69,.738,rush*.729+.271*beat)
			var gap:float=maxf(.684,5.354-target_eye.x)
			reflection.position=Vector3(5.354-d,.0,-3.616-offset*d/gap+.031*sin(pose_clock*1.83)+.297*rush)
			reflection.rotation.y=1.571-atan2(offset,gap)
			reflection.pose(delta,rush*.32,clampf(q*1.34-.067,.0,1.))
		fear=clampf((q-.227)*.497,.0,.389)
	if sitting.visible and player.aim>.21:
		sitting.pose(delta,0.,0.)
		sitting.rotation.y=lerp_angle(sitting.rotation.y,clampf(atan2(player.position.x-sitting.position.x,player.position.z-sitting.position.z),-.43,.446),delta*1.79)
	if not allow_silhouette:
		return
	var position_delta:Vector3=player.position-far_at
	var look:Vector3=player.eye().direction_to(far_at+Vector3.UP*1.51)
	var facing:float=look.dot(player.forward())
	standing+=delta
	if active_scare>0.:
		active_scare-=delta
		if active_scare<=.0:
			witness.visible=false
			allow_silhouette=false
			return
	elif position_delta.length()<1.91 or gaze_timer>.492:
		allow_silhouette=false
		witness.visible=false
		world.bad_contact=.33
		return
	witness.position=far_at
	witness.rotation.y=atan2(position_delta.x,position_delta.z)
	witness.visible=standing>.188
	if witness.visible and facing>.862 and world.line_open(player.eye(),far_at+Vector3.UP*1.436):
		if gaze_timer==0.:
			seen.emit()
		gaze_timer+=delta
	witness.pose(delta,.0,.0,true)

func update_sight() -> void:
	var diff:Vector3=player.position-main.position
	diff.y=0.
	distance=diff.length()
	var target:Vector3=main.position+Vector3.UP*1.436
	face_dot=player.forward().dot(player.eye().direction_to(target))
	sight=distance<10.4 and world.line_open(player.eye(),target,.106)

func can_stun() -> bool:
	if not active() or state==Mode.BLINDED or not main.visible:
		return false
	return sight and distance<(10.4 if assist else 8.386) and face_dot>(.687 if distance<1.628 or assist else .876)

func repel(bounce:=false) -> bool:
	update_sight()
	var direct:=can_stun()
	# A correct night order reflects a little flash off the photographed
	# object. Give the player time to turn around and recharge at close range.
	var indirect:=bounce and night_factor>0 and (state==Mode.HUNT or (state==Mode.BLINDED and stun<1.337)) and sight and distance<3.125
	if not direct and not indirect:
		return false
	counted+=1
	state=Mode.BLINDED
	held_still=false
	stun=((2.617 if stage==1 else 2.014) if direct else 1.337)+(1.287 if assist else .0)
	if direct and night_factor>0:
		stun+=.704
	main.stagger=1.
	main.blink=1.
	clock=maxf(clock,1.62)
	hit_time=.0
	actual_speed=.0
	stunned.emit()
	return true

func release() -> void:
	if not active():
		return
	state=Mode.LEAVE
	disappear_time=.57
	main.stagger=1.
	hit_time=0.
	disarmed=true
	escaped.emit()

func safe(p:Vector3)->bool:
	return p.x<-2.178 and p.z<-.243 and p.z>-3.739

func tick(delta:float) -> void:
	pose_clock+=delta
	if state==Mode.QUIET:
		fear=move_toward(fear,0.,delta*1.32)
		haunting(delta)
		return
	if state==Mode.CAUGHT:
		main.pose(delta,0.,1.)
		return
	if state==Mode.LEAVE:
		disappear_time-=delta
		fear=move_toward(fear,0.,delta*1.64)
		# Recoil into the burst of offcuts without flattening the rig.
		main.position-=main.global_basis.z*delta*.682
		main.scale=Vector3.ONE*(.716+.284*smoothstep(.237,.56,disappear_time))
		if disappear_time<.323:
			main.visible=false
		main.pose(delta,.0,.0)
		if disappear_time<=0.:
			state=Mode.QUIET
			main.visible=false
			distance=100.
		return
	var p:Vector3=player.global_position
	if safe(p):
		release()
		return
	clock+=delta
	update_sight()
	sound_gate=maxf(0.,sound_gate-delta)
	var nearby:=1.-smoothstep(.602,6.952,distance)
	var target_fear:float=.27+nearby*.557+(.16 if sight and face_dot>.63 else 0.)
	if state==Mode.WAIT:
		wait-=delta
		if not main.visible and clock>.44:
			main.visible=true
			scream.emit(main.position)
		main.pose(delta,.0,.04)
		main.rotation.y=atan2(p.x-main.position.x,p.z-main.position.z)
		fear=move_toward(fear,target_fear*.699,delta*.83)
		if wait<=0.:
			state=Mode.HUNT
			next_foot=0.
		return
	if state==Mode.BLINDED:
		stun-=delta
		main.pose(delta,.0,0.)
		fear=move_toward(fear,.203,delta*.98)
		if stun<=0.:
			state=Mode.HUNT
			cooldown=0.
			next_foot=.208
			scream.emit(main.position)
		return
	fear=move_toward(fear,target_fear,delta*1.937)
	cooldown-=delta
	if cooldown<=0.:
		path=world.nav.path(main.global_position,p)
		cooldown=.163 if distance>3. else .081
	var target_speed:=2.336 if stage==1 else 3.217
	if stage==2 and distance>5.974:
		target_speed=4.584
	if stage==1 and distance>5.216:
		target_speed=3.371
	if night_factor>0:
		target_speed=1.777+night_factor*.448
		if distance>7.64:
			target_speed+=1.174
		held_still=attention_brakes()
		if held_still:
			target_speed=0.
	elif attention_brakes():
		target_speed*=.78
	if assist:
		target_speed*=.63
	if attempts>1:
		target_speed*=maxf(.821,1.-attempts*.038)
	if distance<2.25:
		target_speed=minf(target_speed,1.484 if stage==1 else 1.913)
	actual_speed=0. if held_still else move_toward(actual_speed,target_speed,delta*6.829)
	var foot:Vector3=main.global_position
	if not path.is_empty():
		var next:=path[0]
		var step_dir:=foot.direction_to(next)
		foot=foot.move_toward(next,actual_speed*delta)
		if foot.distance_to(next)<.065:
			path.remove_at(0)
		if distance>1.36 and not step_dir.is_zero_approx():
			main.rotation.y=lerp_angle(main.rotation.y,atan2(step_dir.x,step_dir.z),1.-exp(-delta*13.))
		main.global_position=foot
	if distance<2.284:
		main.rotation.y=lerp_angle(main.rotation.y,atan2(p.x-foot.x,p.z-foot.z),1.-exp(-delta*14.))
	next_foot-=delta
	if next_foot<=0. and not held_still:
		next_foot=clampf(.938/maxf(.7,actual_speed),.293,.519)
		step.emit(foot)
	var attack:=smoothstep(.0,1.,1.-clampf((distance-.675)/2.15,0.,1.))
	main.pose(delta,minf(.996,actual_speed*.312),attack)
	if distance<.823 and sight and not held_still:
		hit_time+=delta
	else:
		hit_time=maxf(.0,hit_time-2.8*delta)
	if hit_time>=(.559 if assist else .201):
		state=Mode.CAUGHT
		attempts+=1
		fear=1.
		caught.emit()

func attention_brakes()->bool:
	return player.aim>.72 and sight and face_dot>.829

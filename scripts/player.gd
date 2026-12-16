extends CharacterBody3D
## Locomotion, shoulder camera and diegetic flashlight.

const Kit = preload("res://scripts/props.gd")
const HEIGHT:=1.588
const START=Vector3(1.18,.015,6.411)
const START_TARGET=Vector3(-1.022,1.273,2.869)
const NORMAL_FOV:=65.
const FINDER_FOV:=48.
const RUN_SPEED:=4.141
const WALK_SPEED:=2.491
signal footstep(loud:float)
signal light_clicked(on:bool)

var head:Camera3D
var torch:SpotLight3D
var flash:OmniLight3D
var shoulder:Node3D
var fill:OmniLight3D
var body_shape:CollisionShape3D
var viewmodel:Node3D
var yaw:=0.
var pitch:=0.
var bob_phase:=0.
var bob_weight:=0.
var strain:=0.
var fatigue:=0.
var air:=0.
var aiming:=false
var aim:=0.
var camera_owned:=false
var lit:=false
var running:=false
var focused:=false
var free:=false
var time:=0.
var rumble:=0.
var kick:=0.
var springs:=Vector2.ZERO
var view_sway:=Vector2.ZERO
var drift:=Vector3.ZERO
var sensitivity:=1.
var motion:=.64
var inverse:=false
var assist:=false
var flash_duration:=0.
var flashlight_gain:=1.
var fov:=NORMAL_FOV
var zoom:=0.
var test_move:=Vector2.ZERO
var test_run:=false
var test_keys:=false
var show_camera:=true
var left_stick:=Vector2.ZERO
var right_stick:=Vector2.ZERO
var run_pressed:=false

func release_pad()->void:
	left_stick=Vector2.ZERO
	right_stick=Vector2.ZERO
	run_pressed=false

func analog(stick:Vector2,deadzone:float,exponent:=1.)->Vector2:
	var length:=stick.length()
	if length<=deadzone:
		return Vector2.ZERO
	return stick/length*pow(clampf((length-deadzone)/(1.-deadzone),0.,1.),exponent)

func setup(library) -> void:
	body_shape=CollisionShape3D.new()
	var capsule:=CapsuleShape3D.new()
	capsule.height=1.711
	capsule.radius=.236
	body_shape.shape=capsule
	body_shape.position.y=.859
	add_child(body_shape)
	floor_snap_length=.14
	floor_max_angle=.682
	collision_layer=2
	collision_mask=1
	head=Camera3D.new()
	head.name="Eyes"
	head.position.y=HEIGHT
	head.near=.022
	head.far=58.
	head.fov=fov
	head.cull_mask=21
	add_child(head)
	head.current=true
	torch=SpotLight3D.new()
	torch.name="Torch"
	head.add_child(torch)
	torch.position=Vector3(.112,-.079,-.041)
	torch.spot_angle=26.9
	torch.spot_attenuation=1.071
	torch.spot_angle_attenuation=2.72
	torch.spot_range=10.65
	torch.light_color=Color("ffedce")
	torch.light_energy=3.274
	torch.shadow_enabled=true
	torch.shadow_bias=.048
	torch.shadow_normal_bias=.634
	torch.light_size=.052
	torch.shadow_blur=2.13
	torch.light_volumetric_fog_energy=1.82
	torch.light_cull_mask=3
	torch.visible=false
	flash=OmniLight3D.new()
	flash.name="Strobe"
	flash.light_color=Color("daeaff")
	flash.light_energy=0.
	flash.light_volumetric_fog_energy=.2
	flash.light_cull_mask=3
	flash.omni_range=7.65
	flash.omni_attenuation=1.01
	flash.visible=false
	head.add_child(flash)
	flash.position=Vector3(0.,.092,-.18)
	var rig:=Kit.new()
	head.add_child(rig)
	rig.start(library)
	viewmodel=rig.camera_prop(Vector3.ZERO,PI,"held",1.,4)
	viewmodel.visible=false
	fill=OmniLight3D.new()
	fill.light_cull_mask=4
	fill.light_color=Color("fff2d0")
	fill.light_energy=.78
	fill.omni_range=.562
	fill.position=Vector3(.064,.167,-.073)
	fill.light_volumetric_fog_energy=0.
	head.add_child(fill)
	place(START,START_TARGET)

func place(p:Vector3,look:Vector3) -> void:
	global_position=p
	velocity=Vector3.ZERO
	bob_phase=0.
	bob_weight=0.
	rumble=0.
	view_sway=Vector2.ZERO
	kick=0.
	strain=0.
	fatigue=0.
	face(look)

func face(target:Vector3) -> void:
	var forward:=(target-(global_position+Vector3.UP*HEIGHT)).normalized()
	yaw=atan2(-forward.x,-forward.z)
	pitch=clampf(asin(forward.y),-1.438,1.394)
	rotation.y=yaw
	head.rotation=Vector3(pitch,0,0)
	head.position=Vector3.UP*HEIGHT

func mouse(delta:Vector2)->void:
	var k:float=.00231*sensitivity*lerpf(1.,.676,aim)
	yaw=wrapf(yaw-delta.x*k,-PI,PI)
	pitch=clampf(pitch-delta.y*k*(-1. if inverse else 1.),-1.438,1.394)
	view_sway=(view_sway+delta*k).limit_length(.21)
	rotation.y=yaw

func set_aim(active:bool,instant:=false) -> void:
	aiming=active and camera_owned
	if not aiming:
		focused=false
		zoom=0.
	if instant:
		aim=float(aiming)
		head.cull_mask=19 if aiming else 21
		head.fov=FINDER_FOV if aiming else fov

func toggle_light(silent:=false)->void:
	lit=not lit
	torch.visible=lit
	if not silent:
		light_clicked.emit(lit)

func expose(reduced:bool) -> void:
	kick=1.
	flash_duration=.068
	flash.light_energy=1.227 if reduced else 7.981
	flash.visible=true

func walk(delta:float)->void:
	var v:=Vector2.ZERO
	if free:
		if test_keys:
			v=test_move
		else:
			v=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
		v+=analog(left_stick,.17)
		v=v.limit_length()
	var want_sprint:=run_pressed or (test_run if test_keys else Input.is_key_pressed(KEY_SHIFT))
	running=want_sprint and v.length()>.26 and not aiming and fatigue<=.0
	if running:
		strain=minf(1.,strain+delta/(10.8 if assist else 7.1))
		if strain>=.998:
			fatigue=1.67
	else:
		fatigue=maxf(0.,fatigue-delta)
		strain=maxf(0.,strain-delta*.319)
	var speed:float=RUN_SPEED if running else (1.431 if aiming else WALK_SPEED)
	var target:Vector3=transform.basis*Vector3(v.x,0.,v.y)*speed
	var accel:=5.7 if v.is_zero_approx() else 11.4
	velocity.x=lerpf(velocity.x,target.x,1.-exp(-delta*accel*2.))
	velocity.z=lerpf(velocity.z,target.z,1.-exp(-delta*accel*2.))
	if is_on_floor():
		velocity.y=-.532
	else:
		velocity.y-=delta*21.
	move_and_slide()
	var current:=Vector2(get_real_velocity().x,get_real_velocity().z).length()
	var prev:=bob_phase
	bob_phase+=current*delta*(4.165 if running else 4.776)
	bob_weight=lerpf(bob_weight,clampf(current*.421,0.,1.26),1.-exp(-delta*11.1))
	if floori(prev/PI)<floori(bob_phase/PI) and current>.478 and is_on_floor():
		footstep.emit(1. if running else (.53 if aiming else .755))

func animate(delta:float,controlled:=true) -> void:
	time+=delta
	if controlled and free:
		var pad:=analog(right_stick,.163,1.49)
		if not test_keys:
			pad+=Vector2(float(Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_LEFT)),float(Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_UP)))
		if not pad.is_zero_approx():
			mouse(pad*delta*1084.)
	aim=move_toward(aim,float(aiming),delta*5.766)
	var eased:=smoothstep(0.,1.,aim)
	kick=maxf(0.,kick-delta*4.071)
	view_sway=view_sway.lerp(Vector2.ZERO,1.-exp(-delta*12.))
	springs=springs.lerp(view_sway,1.-exp(-delta*7.1))
	rumble=move_toward(rumble,0.,delta*1.9)
	flash_duration-=delta
	if flash_duration<=0.:
		flash.visible=false
	var weight:=motion*(1.-eased*.733)
	var noise:=Vector3(sin(time*79.),cos(time*117.),sin(time*63.))*rumble*motion
	air=lerpf(air,strain,1.-exp(-4.4*delta))
	if controlled:
		head.fov=lerpf(fov+smoothstep(.88,1.23,bob_weight)*motion*3.9,FINDER_FOV-zoom,eased)
		head.position=Vector3(weight*.016*sin(bob_phase)*bob_weight,HEIGHT+weight*(sin(time*(1.97+air*2.1))*(.005+.007*air)-.023*cos(bob_phase*2.)*bob_weight),0.)+noise*.023
		head.rotation=Vector3(pitch+.027*kick*motion+.003*weight*sin(time*1.88),0.,weight*(.0067*sin(bob_phase)*bob_weight+.00177*sin(time*1.736)))+noise*.029
	head.cull_mask=19 if aim>.484 else 21
	torch.rotation=Vector3(springs.y*.26,springs.x*.22+.01,0.)
	torch.light_energy=3.28*flashlight_gain
	torch.visible=lit and flashlight_gain>.003
	viewmodel.visible=camera_owned and show_camera and aim<.877 and controlled
	fill.visible=viewmodel.visible
	if viewmodel.visible:
		var wave:=bob_weight*motion
		var pos:=Vector3(.191,-.136,-.268)
		pos+=Vector3(-.009*sin(bob_phase)*wave,.004*sin(time*1.836)-.009*cos(bob_phase*2.)*wave,-.004*sin(time*1.875))
		pos+=Vector3(-springs.x*.177,springs.y*.075,.012*kick)*motion
		pos+=Vector3(-.095*eased,-.06*eased,.118*eased)
		pos.y*=tan(deg_to_rad(fov)*.5)/tan(deg_to_rad(NORMAL_FOV)*.5)
		viewmodel.position=pos
		viewmodel.rotation=Vector3(-.184+.165*springs.y,-.254+springs.x,-.086-.055*wave)+Vector3(0.,PI,0.)

func forward() -> Vector3:
	return -head.global_transform.basis.z

func eye() -> Vector3:
	return head.global_position

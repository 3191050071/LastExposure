extends "res://scripts/home.gd"
## Stage management and optical effects.

const Story=preload("res://scripts/story.gd")
const Phase=Story.Step
const Paths=preload("res://scripts/paths.gd")
const Dust=preload("res://shaders/dust.gdshader")
const Mirror=preload("res://shaders/mirror.gdshader")

var nav:=Paths.new()
var map_phase:=0
var mark_count:=0
var gate_bits:=0
var level:=2
var motes:Array[MultiMeshInstance3D]=[]
var mirror_view:SubViewport
var mirror_cam:Camera3D
var mirror_mat:ShaderMaterial
var mirror_tick:=0.
var mirror_alpha:=0.
var mirror_active:=false
var palm_progress:=0.
var palm_cracked:=0.
var mild_effects:=false
var recorder_on:=false
var phone_ring:=0.
var listening:=false
var lifted:=0.
var cradle:Transform3D
var call_target:Transform3D
var cable:ImmediateMesh
var cable_view:MeshInstance3D
var cable_surface:StandardMaterial3D
var bend:=0.
var bad_contact:=0.
var mute_tv:=false
var tv_clock:=0.
var tuning:=false
var tv_dials:=[4,2]
var tv_cut:=.0
var live_delay:=0.
var live_feed:=false
var known:Dictionary={}
var frozen_clock:=false
var clock_resumed:=false
var clock_elapsed:=.0
var flicker:=0.
var echo_enable:=false
var init_time:=0
var sim:bool=false
var lit_cache:Dictionary={}
var pane:MeshInstance3D
var marked_key:=""
var shift_level:=0
var sigils:Array[Node3D]=[]

func build(library=null,in_test:=false) -> void:
	var t0:=Time.get_ticks_msec()
	sim=in_test
	batch_depth=not in_test
	start(library)
	structure()
	reception()
	create_handset()
	darkroom()
	studio()
	archive()
	passage()
	bedroom()
	for i in 2:
		var flower:=begin("seal_"+str(i),V,.0,2)
		jasmine(V,.094)
		ring("brass",V,Z,.112,.004,Color("ffcd7b"),22,4)
		finish()
		flower.visible=false
		sigils.append(flower)
	if not sim:
		dust()
		mirror_setup()
	nav.configure(blocks)
	gate_bits=gate_code()
	sync(Phase.PHONE,0,{},true)
	init_time=Time.get_ticks_msec()-t0

func create_handset()->void:
	cradle=groups.receiver.global_transform
	call_target=cradle
	cable=ImmediateMesh.new()
	cable_surface=lib.get_mat("cord").duplicate()
	cable_surface.cull_mode=BaseMaterial3D.CULL_DISABLED
	cable_view=MeshInstance3D.new()
	cable_view.mesh=cable
	cable_view.name="TelephoneCable"
	cable_view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cable_view.visible=false
	add_child(cable_view)

func receive(delta:float,cam:Camera3D)->void:
	lifted=move_toward(lifted,float(listening),delta*(1.394 if listening else 2.198))
	if listening:
		var ear:=cam.global_transform*Vector3(-.234,-.029,-.047)
		call_target=Transform3D(cam.global_basis*Basis.from_euler(Vector3(.064,.049,1.372)),ear)
	var k:=smoothstep(.0,1.,lifted)
	var pose:=cradle.interpolate_with(call_target,k)
	pose.origin.y+=.163*sin(k*PI)+phone_ring*(.004+.003*sin(116.*age))
	if phone_ring>0.:
		pose.basis=pose.basis.rotated(pose.basis.z,.031*phone_ring*sin(64.*age))
	if not groups.receiver.global_transform.is_equal_approx(pose):
		groups.receiver.global_transform=pose
	cable_view.visible=k>.002
	if not cable_view.visible:
		return
	var start_at:=cradle*Vector3(-.196,.009,.0)
	var cap:=pose*Vector3(-.19,.009,.0)
	cable.clear_surfaces()
	# The spring wire lengthens as the receiver is drawn away from its cradle.
	var stem:Vector3=start_at.direction_to(cap)
	var across:=stem.cross(Vector3.FORWARD).normalized()
	var other:=across.cross(stem).normalized()
	cable.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,cable_surface)
	for i in 84:
		var t:=i/83.
		var p:=start_at.lerp(cap,t)
		var arc:=sin(t*PI)
		var w:=arc*arc
		p.y-=k*.184*arc
		p.x-=k*.062*arc
		p+=k*w*.009*(across*sin(t*TAU*13.)+other*cos(t*TAU*13.))
		var norm:=p.direction_to(cam.global_position)
		var side:=norm.cross(stem).normalized()*.0047
		cable.surface_set_normal(norm)
		cable.surface_add_vertex(p-side)
		cable.surface_set_normal(norm)
		cable.surface_add_vertex(p+side)
	cable.surface_end()

func sync(progress:int,hall:int,notes:Dictionary,instant:=false) -> void:
	map_phase=progress
	known=notes
	mark_count=hall
	groups.shop_camera.visible=progress<Phase.PORTRAIT
	groups.camera_strap.visible=groups.shop_camera.visible
	for key in Story.KEEPSAKES:
		groups[key].visible=not notes.has(key)
	set_gate("studio",progress>=Phase.STUDIO,instant)
	set_gate("records",progress>=Phase.TAPE,instant)
	set_gate("secret",progress>=Phase.HALL,instant)
	set_gate("mirror",progress>=Phase.HALL,instant)
	set_gate("home",progress>=Phase.TUNING,instant)
	if instant or progress<Phase.MIRROR:
		palm_cracked=.0
		palm_progress=.0
	if progress>=Phase.TV:
		tv_dials=[9,7]
	elif progress<Phase.TUNING:
		tv_dials=[4,2]
	if instant:
		tuning=false
		tv_cut=.0
		mute_tv=progress==Phase.THIRD_BATH
	if progress>=Phase.STUDIO:
		clock_hour=8
		clock_minute=15
	elif instant:
		clock_hour=11
		clock_minute=40
	groups.echo_portrait.visible=progress==Phase.PORTRAIT
	groups.veil.visible=progress<Phase.SECOND_BATH or progress>=Phase.LAST
	var ruined:=1. if progress>=Phase.FIRST_BATH and progress<Phase.LAST else 0.
	lib.cache.portrait_main.set_shader_parameter("ruin",ruined)
	lib.cache.portrait_main.set_shader_parameter("fear",.36*ruined)
	lib.cache.portrait_main.set_shader_parameter("echo",.063*ruined)
	lib.cache.distant.set_shader_parameter("ruin",.92 if progress>=Phase.THIRD_BATH else .0)
	lib.cache.crowd.set_shader_parameter("ruin",.97 if progress>=Phase.SECOND_BATH and progress<Phase.LAST else .0)
	for j in 8:
		var target:int=Story.MARKS[hall] if hall<3 else -1
		hall_faces[j].visible=progress==Phase.HALL and j==target
		hall_bad[j].visible=progress==Phase.HALL and j!=target and not (Story.MARKS.find(j)>=0 and Story.MARKS.find(j)<hall)
		hall_frames[j].rotation.z=0.
		if j in Story.MARKS and Story.MARKS.find(j)<hall:
			hall_frames[j].rotation.z=PI
		elif progress>=Phase.THIRD_BATH:
			hall_frames[j].rotation.z=PI+sin(j*4.2)*.125
	if instant:
		tick_shell(0.)
		update_nav()

func gate_code()->int:
	var bits:=0
	for g in gates.values():
		bits=bits*2+int(g.block.disabled)
	return bits

func update_nav()->void:
	var bits:=gate_code()
	if bits!=gate_bits:
		gate_bits=bits
		nav.rebuild(blocks)

func dust()->void:
	var mat:=ShaderMaterial.new()
	mat.shader=Dust
	var pane_mesh:=QuadMesh.new()
	pane_mesh.size=Vector2.ONE
	pane_mesh.material=mat
	for def in [[Vector3(-.09,1.583,3.73),Vector3(8.7,2.87,6.33),387],
		[Vector3(1.688,1.538,-4.31),Vector3(5.832,2.611,5.992),335],
		[Vector3(-4.876,1.576,-2.002),Vector3(4.425,2.448,2.892),107],
		[Vector3(-4.845,1.592,-5.863),Vector3(4.426,2.674,3.439),132],
		[Vector3(12.12,1.475,-3.556),Vector3(12.6,2.49,2.16),271],
		[Vector3(21.81,1.506,-3.311),Vector3(5.924,2.49,5.497),203]]:
		var multi:=MultiMesh.new()
		multi.transform_format=MultiMesh.TRANSFORM_3D
		multi.use_colors=true
		multi.mesh=pane_mesh
		multi.instance_count=def[2]
		for i in def[2]:
			var point:Vector3=Vector3(chance(-.5,.5),chance(-.5,.5),chance(-.5,.5))*def[1]
			var size:=chance(.002,.013)
			multi.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),point))
			multi.set_instance_color(i,Color(chance(),1.,1.,chance()))
		var inst:=MultiMeshInstance3D.new()
		add_child(inst)
		inst.position=def[0]
		inst.multimesh=multi
		inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		inst.visibility_range_end=10.
		motes.append(inst)

func mirror_setup()->void:
	mirror_mat=ShaderMaterial.new()
	mirror_mat.shader=Mirror
	mirror_mat.set_shader_parameter("stains",load("res://art/surfaces/enamel.png"))
	mirror_view=SubViewport.new()
	mirror_view.name="BehindGlass"
	mirror_view.size=Vector2i(348,462)
	mirror_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	mirror_view.own_world_3d=false
	mirror_view.world_3d=get_world_3d()
	mirror_view.positional_shadow_atlas_size=0
	add_child(mirror_view)
	mirror_cam=Camera3D.new()
	mirror_cam.cull_mask=1|8
	mirror_view.add_child(mirror_cam)
	mirror_cam.current=true
	mirror_cam.keep_aspect=Camera3D.KEEP_HEIGHT
	mirror_cam.rotation.y=PI*.5
	mirror_mat.set_shader_parameter("mirror_image",mirror_view.get_texture())
	tv.set_shader_parameter("closed_circuit",mirror_view.get_texture())
	pane=MeshInstance3D.new()
	var mesh:=QuadMesh.new()
	mesh.size=Vector2(1.669,2.211)
	mesh.material=mirror_mat
	pane.mesh=mesh
	pane.layers=16
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	groups.gate_mirror.add_child(pane)
	pane.position=Vector3(0.,1.144,.046)

func mirror(delta:float,cam:Camera3D)->void:
	if sim or not is_instance_valid(mirror_view):
		return
	var incoming:bool=tuning and tv_dials[0]==4
	if incoming!=live_feed:
		live_feed=incoming
		live_delay=.0
		mirror_view.size=Vector2i(460,320) if incoming else Vector2i(348,462)
		mirror_cam.rotation=Vector3(0.,PI*.5,.0)
		mirror_cam.cull_mask=1|8
	if incoming:
		live_delay-=delta
		if live_delay<=.0:
			live_delay=1./15. if level>=2 else .139
			mirror_cam.set_perspective(54.7,.048,23.)
			mirror_cam.position=Vector3(23.527,1.653,-3.433)
			mirror_cam.look_at(Vector3(19.928,1.212,-3.291))
			mirror_view.render_target_update_mode=SubViewport.UPDATE_ONCE
		return
	var eye:=cam.global_position
	var gap:=5.354-eye.x
	var center:=Vector3(5.354,1.144,-3.6)
	var was:=mirror_active
	var mark:float=1. if map_phase==Phase.MIRROR else 0.
	palm_cracked=move_toward(palm_cracked,.0,delta*.872)
	mirror_mat.set_shader_parameter("breath",maxf(mark,palm_cracked))
	mirror_mat.set_shader_parameter("touch",palm_progress)
	mirror_mat.set_shader_parameter("cracked",palm_cracked)
	mirror_mat.set_shader_parameter("calm",float(mild_effects))
	mirror_active=(level>0 or mark>.0) and gates.mirror.p<.97 and gap>.012 and gap<7.83 and eye.z<.11 and -cam.global_basis.z.dot(eye.direction_to(center))>.24 and eye.z>-7.73
	mirror_alpha=move_toward(mirror_alpha,float(mirror_active),delta*5.4)
	if not was and not mirror_active and mirror_alpha<=0.:
		return
	mirror_mat.set_shader_parameter("intensity",mirror_alpha)
	mirror_mat.set_shader_parameter("echo",finder)
	mirror_tick-=delta
	if not mirror_active or mirror_tick>0.:
		return
	mirror_tick=(.032 if mark>.0 else .05) if level>=2 else (.089 if level>0 else .154)
	mirror_cam.position=Vector3(5.354+gap,eye.y,eye.z)
	var scale_n:float=(gap+.049)/gap
	mirror_cam.set_frustum(2.211*scale_n,Vector2(eye.z+3.6,1.144-eye.y)*scale_n,gap+.049,22.)
	mirror_view.render_target_update_mode=SubViewport.UPDATE_ONCE

func quality(value:int) -> void:
	level=value
	# Revolving blades sit behind a grille or above the practical lights.
	# Their constantly changing shadows invalidate the six faces of the red
	# light even from other rooms. Reserve those casters for the highest tier.
	for spin_group in spins:
		for blade:MeshInstance3D in spin_group[0].find_children("*","MeshInstance3D",true,false):
			blade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if level>=3 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for l in lamps:
		var source:bool=l.get_meta("shadow")
		l.shadow_enabled=source and (level>=2 or (level==1 and str(l.name) in ["counter","safelight","studio_key","tv_light","pass_0"]))
	for m in motes:
		m.visible=level>0

func play(delta:float,cam:Camera3D,viewfinder:float,threat:float,active:=true)->void:
	tick_shell(delta,frozen_clock or clock_resumed or map_phase>=Phase.STUDIO)
	update_nav()
	finder=viewfinder
	danger=threat
	if map_phase==Phase.STUDIO:
		groups.veil.visible=viewfinder<.48
	bolt=move_toward(bolt,0.,delta*3.069)
	bend=move_toward(bend,0.,delta*.814)
	bad_contact=maxf(0.,bad_contact-delta*1.241)
	flicker=maxf(0.,flicker-delta*1.066)
	var p:=cam.global_position
	var in_safe:=Story.room(p)==1
	var hum:=sin(age*26.2)*.014+sin(age*37.1)*.009
	var variation:=float(sin(age*43.)+sin(age*29.)>-.22)
	var weak:=lerpf(1.,.27+variation*.694,flicker)
	var darkdim:=blackout*(.84+.11*variation)
	var dim:=1.-darkdim
	if recorder_on:
		for reel in album_reels:
			reel.rotate_y(delta*2.242)
	reel_motion(recorder_on,.56+.26*sin(age*14.) if recorder_on else .0)
	receive(delta,cam)
	if clock_resumed:
		groups.pendulum.rotation.z=sin(clock_elapsed*PI)*.194
	elif (frozen_clock or map_phase>=Phase.STUDIO) and not is_zero_approx(groups.pendulum.rotation.z):
		groups.pendulum.rotation.z=0.
	lib.cache.crowd.set_shader_parameter("fear",danger*.83+bad_contact*.902)
	lib.cache.distant.set_shader_parameter("fear",danger+bad_contact*.81)
	lib.cache.crowd.set_shader_parameter("negative",bad_contact*.48)
	lib.cache.portrait_echo.set_shader_parameter("echo",.268+.239*threat)
	var signal_amount:=smoothstep(.688,.954,viewfinder) if map_phase>=Phase.TV else 0.
	tv_cut=move_toward(tv_cut,.0,delta*3.974)
	tv.set_shader_parameter("channel",int(tv_dials[0]))
	tv.set_shader_parameter("tuning",float(tuning))
	tv.set_shader_parameter("detune",(tv_dials[1]-7.)/7.)
	tv.set_shader_parameter("zap",tv_cut)
	tv.set_shader_parameter("low_flash",float(mild_effects))
	if tuning or map_phase>=Phase.TUNING:
		for i in 2:
			var knob=groups["tv_dial_"+str(i)]
			knob.rotation.z=lerp_angle(knob.rotation.z,-.523599*(tv_dials[i]-1),minf(delta*21.,1.))
	tv.set_shader_parameter("reception",signal_amount)
	tv.set_shader_parameter("power",0. if mute_tv else 1.)
	tv.set_shader_parameter("corruption",.91 if map_phase<Phase.LAST else .0)
	tv_clock+=delta
	for name_key in fixtures:
		var l:Light3D=fixtures[name_key]
		var distance:=l.global_position.distance_squared_to(p)
		if distance>(162. if level>=2 else 113.):
			l.visible=false
			continue
		var base:float=l.get_meta("base")
		var power:=base
		match name_key:
			"lab_sign","return","safelight","lab_west","dev_glow","lab_gate","secret","lab_fan":
				power*=1.+hum
			"thunder":
				power=bolt*11.
			"tv_light","phosphor":
				power*=.0 if mute_tv else (.851+.152*sin(age*35.3)+.064*sin(age*53.))
				if tuning:
					power*=.56+tv_cut*.423 if tv_dials[0] not in [9,12] else (.903 if tv_dials[0]==9 else .159)
			"neon","neon_west":
				power*=.582+hum*3.8+.39*variation
			"wall_key","photos":
				power*=weak*dim*(1.-.433*viewfinder)
			"counter","counter_fill","door","shopname":
				power*=weak*dim*(1.+hum)
			"studio_key","studio_top","studio_fill","studio_rim","camera_rim":
				power*=dim*weak*(1.+hum)
			"studio_chair":
				power=(.378+.196*sin(age*3.7))*finder if map_phase==Phase.STUDIO else danger*.752
			"mirror_glow":
				power*=.634+finder*.615+.084*sin(age*.98)
			"pass_0","pass_1","pass_2","pass_3","hall_start","hall_end":
				power*=weak*(1.-.65*danger)*(.923+.072*sin(age*9.))
				if map_phase==Phase.HALL and mark_count<3 and name_key=="pass_"+str(Story.MARKS[mark_count]/2):
					power*=1.021+.381*sin(age*4.4)
			"moon","moonfill","home_moon":
				power*=1.+bolt*.437
			_:
				power*=dim
		if not active and name_key in ["counter","counter_fill","shopname","desk"]:
			power*=.82
		if shift_level>0 and not in_safe and name_key not in ["safelight","return","lab_sign","lab_west","lab_gate","dev_glow","secret","moon","home_moon"]:
			power*=.86-shift_level*.124+.047*sin(age*1.477)
		if level==0 and distance>62.:
			power*=.54
		l.light_energy=maxf(.0,power)
		l.visible=power>.008
	if not sim:
		mirror(delta,cam)

func line_open(a:Vector3,b:Vector3,tolerance:=.128) -> bool:
	if a.distance_squared_to(b)<.053:
		return true
	var query:=PhysicsRayQueryParameters3D.create(a,b,1)
	var hit:=get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.position.distance_to(b)<=tolerance

func enabled(key:String)->bool:
	match key:
		"phone":return true
		"camera":return map_phase<Phase.PORTRAIT
		"studio":return map_phase<Phase.STUDIO
		"records":return map_phase<Phase.TAPE
		"secret","mirror":return map_phase<Phase.HALL
		"home":return map_phase<Phase.TUNING
		"token_ticket","token_spool","token_flower":return not known.has(key)
		_:return true

func nearest(eye_pos:Vector3,view_dir:Vector3) -> String:
	var result:=""
	var best:=0.
	var priority:=Story.active_keys(map_phase)
	var zone:=Story.room(eye_pos)
	for key in interactive:
		if not enabled(key):
			continue
		var data:Dictionary=interactive[key]
		# A tiny line-of-sight tolerance lets us touch paper on top of a desk.
		# A card tacked to the other side of a shared wall is never reachable.
		if Story.room(data.pos)!=zone:
			continue
		var to:Vector3=data.pos-eye_pos
		var distance:=to.length()
		if distance>data.reach or distance<.01:
			continue
		var radial:=view_dir.dot(to)
		if radial<=.083:
			continue
		var off:float=to.distance_to(view_dir*radial)
		var range_limit:float=data.r+.037*distance
		if off>range_limit:
			continue
		var score:float=1.-off/range_limit-distance*.044+(.164 if key in priority else .0)
		if score>best and line_open(eye_pos,data.pos,.251):
			best=score
			result=key
	return result

func target_point()->Vector3:
	if map_phase==Phase.MIRROR:
		return Story.HAND_PRINT
	if map_phase==Phase.HALL and mark_count<3:
		return hall_targets[Story.MARKS[mark_count]]
	var frame:=Story.frame_index(map_phase)
	if frame>=0:
		return Story.TARGETS[frame]
	return Vector3.ZERO

func focus_info(eye_pos:Vector3,view_dir:Vector3) -> Dictionary:
	var result:={"valid":false,"near":false,"offset":1.,"distance":0.,"message":"","point":Vector3.ZERO,"wrong":false}
	if map_phase not in [Phase.PORTRAIT,Phase.STUDIO,Phase.MIRROR,Phase.HALL,Phase.TV]:
		return result
	var target:=target_point()
	var to:=target-eye_pos
	var length:=to.length()
	var d:=view_dir.dot(to.normalized())
	var range_max:=6.5 if map_phase!=Phase.HALL else 3.36
	if map_phase==Phase.HALL:
		for idx in 8:
			if idx==Story.MARKS[mark_count] or not hall_bad[idx].visible:
				continue
			var other:=hall_targets[idx]-eye_pos
			if other.length()<3.6 and view_dir.dot(other.normalized())>.983:
				result.wrong=true
				result.message="没有白花"
				return result
	if map_phase==Phase.MIRROR:
		range_max=4.78
	if length>range_max+.72 or d<.657 or not line_open(eye_pos,target,.263):
		return result
	result.near=true
	result.point=target
	result.distance=length
	result.offset=acos(clampf(d,-1.,1.))
	if map_phase==Phase.STUDIO and Vector2(eye_pos.x,eye_pos.z).distance_to(Vector2(Story.BRASS_X.x,Story.BRASS_X.z))>.923:
		result.message="站到地上的铜十字附近"
	elif map_phase==Phase.MIRROR and (absf(eye_pos.z+3.6)>1.394 or eye_pos.x>4.251):
		result.message="退到镜子正前方"
	elif length<(.988 if map_phase!=Phase.HALL else .84):
		result.message="退后一点"
	elif length>range_max:
		result.message="再靠近一点"
	elif d<(.981 if map_phase!=Phase.HALL else .972):
		result.message="将异常移入中央"
	else:
		result.valid=true
	return result

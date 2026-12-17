extends "res://scripts/film37/props.gd"
## Seated first-person exposure. Two nested physical masks with a ragged seam
## replace the normal head only during the shot. The dish is a separate set.
const SPLIT=preload("res://shaders/retouch.gdshader")
const FLAT=preload("res://shaders/airbrush.gdshader")
const SKIP=preload("res://shaders/hidden_sheet.gdshader")
const SEAT=Vector3(2.376,1.187,-5.329)
const DOWN=Vector3(1.46,-15.,-1.077)
const CLICK=4.294
const PLATE=4.49
const READ=6.12
const BONE_TINT=Color("bdb5a2")
const Kits=preload("res://scripts/film37/mount.gd")
const Brush=preload("res://scripts/film37/retouch_brush.gd")
var brush
var grip_hand
var from_side:=1.
var facing:=.0
var left_mask:ShaderMaterial
var inner_mask:ShaderMaterial
var wet_print:ShaderMaterial
var invisible:ShaderMaterial
var edge:Node3D
var contents:Node3D
var puppet
var original:MeshInstance3D
var surface_id:=-1
var turn:=Vector2.ZERO
var hand_x:=.0
var hand_y:=.0
var initiated:=false
var elapsed:=.0
var take:=0
var rush:=.0
var played:=false
var crease:AudioStreamPlayer
var spotting:AudioStreamPlayer

func make(g)->void:
	puppet=g.entity.main
	original=puppet.head.get_node("Geometry")
	surface_id=original.mesh.surface_find_by_name(puppet.mask_id)
	assert(surface_id>=0)
	invisible=ShaderMaterial.new()
	invisible.shader=SKIP
	setting(g.room.lib)
	brush=Brush.new()
	contents.get_node("Washing").add_child(brush)
	brush.make(g.room.lib)
	grip_hand=Brush.new()
	add_child(grip_hand)
	grip_hand.make_grip(g.room.lib)
	crease=g.sound.player_2d("Effects")
	crease.stream=g.sound.get_clip("r37_crease")
	spotting=g.sound.player_2d("Effects")
	spotting.stream=g.sound.get_clip("r37_spotting")
	end_shot()

func setting(library_ref)->void:
	start(library_ref)
	name="LastSitting"
	left_mask=material(true)
	inner_mask=material(false)
	lib.cache["face37"]=left_mask
	lib.cache["sitter37"]=inner_mask
	wet_print=ShaderMaterial.new()
	wet_print.shader=FLAT
	wet_print.set_shader_parameter("photo",lib.tex("ning"))
	wet_print.set_shader_parameter("paper",load("res://art/surfaces/paper.png"))
	lib.cache["wet37"]=wet_print
	if Kits.use_model(self,"masks"):
		edge=groups.Envelope
		contents=groups.Fixer
		return
	edge=begin("Envelope")
	sheet(true)
	sheet(false)
	finish()
	build_dish()
	lamp("red",SEAT+Vector3(-.472,.462,.864),Color("e14f26"),.419,1.183,false)
	lamp("cold",SEAT+Vector3(.391,.034,.073),Color("95d7cd"),.394,1.754,false)

func material(as_top:bool)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=SPLIT
	m.set_shader_parameter("photograph",lib.tex("mother" if as_top else "ning"))
	m.set_shader_parameter("fiber",load("res://art/surfaces/paper.png"))
	m.set_shader_parameter("outer",as_top)
	return m

func sheet(outer:bool)->void:
	var columns:=44
	var rows:=61
	for side in [0,1]:
		var last:=PackedVector3Array()
		for j in rows+1:
			var v:=float(j)/rows
			var row:=PackedVector3Array()
			for k in columns+1:
				var mid:=.5+((.043 if side==0 else -.043) if outer else .0)
				var du:float=(mid if side==0 else 1.-mid)/columns
				var u:float=k*du+(.0 if side==0 else mid)
				var x:float=(u-.5)*(.317 if outer else .294)
				var y:float=(.531-v)*(.405 if outer else .373)
				var z:float=(.194 if outer else .156)-.064*pow(absf(u-.5)*2.,1.72)
				z+=.022*exp(-pow((v-.518)*10.,2.)-pow(x*54.,2.))
				z-=.019*exp(-pow((v-.391)*21.,2.)-pow((absf(x)-.062)*49.,2.))
				z+=.018*pow(v,4.8)*sin(u*9.+.146)+.002*sin(21.*v+x*34.)
				var p:=Vector3(x,y,z)
				row.append(p)
				if j and k:
					# The outer sheets overlap along the jagged torn margin.
					quad("face37" if outer else "sitter37",last[k-1],last[k],p,row[k-1],WHITE if side else Color.BLACK,Rect2(u-du,v-1./rows,du,1./rows))
			last=row

func build_dish()->void:
	contents=begin("Fixer",DOWN,.067)
	brick("walnut",.0,-.066,.0,2.49,.067,1.263,Color("3c221e"))
	var jade:=Color("3a453d")
	roundbox("enamel",Vector3(.0,-.026,.0),Vector3(.565,.018,.674),.021,jade)
	for side:float in [-1.,1.]:
		roundbox("enamel",Vector3(.277*side,.0,.0),Vector3(.016,.072,.67),.007,jade)
		roundbox("enamel",Vector3(.0,.0,.331*side),Vector3(.556,.072,.016),.007,jade)
		for i in 7:
			brick("enamel",side*.194,-.014,(i-3)*.067,.162,.007,.012,jade)
	brick("glass",.0,-.009,.0,.539,.006,.642,Color("33261f"))
	var w:=.178
	var d:=.234
	begin("Washing",V,-.124)
	quad("wet37",Vector3(-w,0.,-d),Vector3(w,0.,-d),Vector3(w,.0,d),Vector3(-w,.0,d))
	finish()
	for j in 53:
		var p:=Vector3(chance(.189,.258)*(-1 if j%2 else 1),-.001, chance(-.3,.3))
		var sz:=chance(.001,.008)
		ring("chrome",p,Y,sz,sz*.11,Color("64534a"),10,4)
	lamp("tray",Vector3(.24,.386,-.341),Color("fb4526"),.938,1.529,false)
	lamp("tray_key",Vector3(-.361,.543,.126),Color("d3cdbb"),.493,1.187,false)
	finish()

func catch(g)->void:
	show()
	initiated=true
	g.death_from=g.player.head.global_transform
	# A lunging head can already be beyond the player's shoulder at the
	# collision frame. Use the feet for direction and leave room for the face.
	var offset:Vector3=(puppet.global_position-g.player.global_position).slide(Y)
	var direction:Vector3=offset.normalized() if offset.length()>.046 else -puppet.global_basis.z
	if offset.length()<.875:
		puppet.global_position=g.player.global_position+direction*.875
		puppet.rotation.y=atan2(-direction.x,-direction.z)
	facing=-g.death_from.basis.z.dot(direction)
	from_side=1. if g.death_from.basis.x.dot(direction)>=.0 else -1.
	g.player.set_aim(false,true)
	g.player.lit=false
	g.player.animate(.0,false)
	g.player.viewmodel.hide()
	g.guide_time=.0
	g.screen_mode("death","retry_now")
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.sound.voice.stop()
	crease.volume_db=-5.7 if not g.opts.reduced else -11.
	crease.play()
	spotting.volume_db=-9.93 if not g.opts.reduced else -13.8
	g.shock=.13 if g.opts.reduced else .68
	g.glare=.26
	g.player.rumble=1.
	take+=1
	turn=Vector2.ZERO
	hand_x=.0
	hand_y=.0
	played=false
	rush=.0
	elapsed=.0
	edge.hide()
	contents.hide()
	grip_hand.hide()
	puppet.visible=true

func end_shot()->void:
	if is_instance_valid(crease):crease.stop()
	if is_instance_valid(spotting):spotting.stop()
	if surface_id>=0:original.set_surface_override_material(surface_id,null)
	initiated=false
	edge.hide()
	contents.hide()
	hide()

func steer(d:Vector2)->void:
	if elapsed<.236 or elapsed>3.21:return
	hand_x=clampf(hand_x+d.x,-.518,.518)
	hand_y=clampf(hand_y+d.y,-.266,.321)

func can_retry()->bool:
	return elapsed>READ or (take>1 and elapsed>.593)

func move_arm(idx:int,target:Vector3,axis:Basis,grip:float)->void:
	var arm:Node3D=puppet.sleeves[idx]
	var elbow:Node3D=puppet.elbows[idx]
	var hand:Node3D=puppet.palms[idx]
	var side:float=-1. if idx==0 else 1.
	var start_point:=arm.global_position
	var first:=elbow.position.length()
	var second:=hand.position.length()
	var forward:=start_point.direction_to(target)
	var scale_d:=clampf(start_point.distance_to(target),.136,first+second-.005)
	var l:=clampf((first*first+scale_d*scale_d-second*second)/(2.*scale_d),.001,first)
	var height:=sqrt(maxf(.0,first*first-l*l))
	var hint:=axis*Vector3(side*.77,-.86,-.057)
	var joint:=start_point+forward*l+hint.slide(forward).normalized()*height
	var goal:=start_point+forward*scale_d
	var one:Basis=Basis(Quaternion(elbow.position.normalized(),start_point.direction_to(joint)))
	arm.global_basis=one
	var two:=Basis(Quaternion(hand.position.normalized(),joint.direction_to(goal)))
	elbow.global_basis=two
	hand.global_basis=axis*Basis(Vector3.FORWARD,(-.512-grip*.43)*side)*Basis(Vector3.RIGHT,-1.047-grip*.387)

func advance(g,dt:float)->void:
	var last:=elapsed
	elapsed+=dt
	var t:=elapsed
	var cam:Camera3D=g.player.head
	var reduced:bool=g.opts.reduced
	if last<READ and t>=READ and not g.testing:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if t<READ+2.:g.scene_refresh=3
	if last<.242 and t>=.242:
		g.sound.say("r37_pose")
	if last<CLICK and t>=CLICK:
		g.sound.fx("r37_release0",-7.36,.728)
		g.flash=.16 if reduced else .712
		g.shock=.061 if reduced else .351
	if t>=PLATE:
		if not played:
			played=true
			puppet.hide()
			edge.hide()
			contents.show()
			g.sound.fx("liquid",-11.84,1.244)
			spotting.play(t-PLATE)
		if last<4.951 and t>=4.951:g.sound.say("r37_perfect")
		var age:=t-PLATE
		g.stock.set_shader_parameter("fade",.0)
		var dev:=smoothstep(.0,1.513,age)
		cam.global_position=DOWN+Vector3(.227*dev,.573+.137*dev,.165)
		cam.look_at(DOWN+Vector3(.227*dev,.0,.0),Vector3.FORWARD)
		cam.fov=45.
		cam.rotation.z+=.041
		contents.get_node("Washing").position.y=.001+.002*sin(age*2.91)
		wet_print.set_shader_parameter("seconds",age)
		brush.draw_stroke(age,wet_print)
		return
	if t<.294:
		var focus:Vector3=puppet.head.global_position+puppet.head.global_basis.z*.125
		var wanted:Vector3=focus+puppet.global_basis.z*.484
		var start:=Transform3D(Basis.looking_at(wanted.direction_to(focus),Y),wanted)
		# Don't rotate a fleeing player 180 degrees before the blink.
		var weight:=smoothstep(.036,.207,t)*smoothstep(.0,.623,facing)
		cam.global_transform=g.death_from.interpolate_with(start,weight if not reduced else .0)
		if not reduced:grip_hand.cover(cam,from_side,t)
		return
	if not edge.visible:
		grip_hand.hide()
		g.room.show()
		original.set_surface_override_material(surface_id,invisible)
		edge.show()
		g.sound.fx("creak",-13.,.731)
	var approaching:=smoothstep(1.23,3.11,t)
	var snap:=smoothstep(3.785,3.977,t)
	var spread:=smoothstep(2.786,4.79,t)+.164*snap
	var reach:=smoothstep(1.79,3.32,t)
	var twitch:float=g.opts.shake*(.0 if reduced else 1.)
	var jerk:=.12*twitch*sin(36.3*t)*sin(snap*PI)
	var wide:=1.089 if reduced else 1.
	rush=snap
	puppet.position=Vector3(SEAT.x-.035,.011,SEAT.z+wide*(1.542-.553*approaching-.244*snap))
	puppet.rotation=Vector3(.0,PI,.0)
	puppet.pose(dt,.0,reach)
	puppet.body.position.y=.854-.222*approaching-.081*snap
	puppet.body.rotation=Vector3(.141+.074*approaching,.0,.017*sin(t*3.2))
	puppet.neck.rotation=Vector3(.021+.164*approaching,.049*sin(2.45*t),.0)
	puppet.head.rotation=Vector3(.07-.359*approaching,.032*sin(4.76*t)+jerk,-.295+.148*sin(t*1.72)+.14*approaching+.163*snap)
	edge.global_transform=puppet.head.global_transform
	var focus:Vector3=puppet.head.global_position+puppet.head.global_basis.z*.167
	var grip:=smoothstep(2.443,3.933,t)
	for i in 2:
		var side:float=-1 if i==0 else 1
		var hand_pos:=SEAT+Vector3(-side*(.52-.332*grip),-.457+.337*reach,.454-.185*grip)
		move_arm(i,hand_pos,puppet.global_basis,grip)
	left_mask.set_shader_parameter("separation",spread)
	left_mask.set_shader_parameter("flare",.41*smoothstep(4.291,4.378,t))
	inner_mask.set_shader_parameter("grin",smoothstep(3.665,3.943,t))
	left_mask.set_shader_parameter("gaze",turn*Vector2(-.061,.057))
	left_mask.set_shader_parameter("blink",smoothstep(2.347,2.46,t))
	inner_mask.set_shader_parameter("blink",1.-smoothstep(3.839,3.923,t))
	inner_mask.set_shader_parameter("flare",.51*smoothstep(4.287,4.359,t))
	turn=turn.lerp(Vector2(hand_x,hand_y)*(1.-reach),1.-exp(-dt*8.4))
	var from:=SEAT+Vector3(.009*twitch*sin(t*7.21),.054*approaching,-.021*approaching)
	var to:=focus+Vector3(.0,-.121*(1.-approaching),.0)
	cam.global_position=from
	cam.look_at(to)
	cam.rotate_object_local(Y,-turn.x)
	cam.rotate_object_local(X,-turn.y)
	cam.rotate_object_local(Z,.017*twitch*sin(18.*t)*reach+jerk*.399)
	cam.fov=65.-9.*approaching+6.*snap
	fixtures.cold.light_energy=.11+.069*approaching+.13*snap
	fixtures.red.light_energy=.089+.157*approaching+.14*snap
	g.entity.fear=.51+.36*reach

extends "res://scripts/props.gd"
## Three in-engine closing shots. Their camera movement never changes the
## player's saved position or the switches in the previous chapter.
const Family=preload("res://scripts/family.gd")
const CARD_AT=8.59
const READY_AT=11.73
const WIND=Vector3(-1.932,1.514,.396)
const LENS=Vector3(.521,1.516,-2.581)
var g
var cam:Camera3D
var chapter:=-1
var window_frame:Node3D
var reflections:Node3D
var family
var silver:ShaderMaterial
var practical:OmniLight3D
var bounce:OmniLight3D
var strikes:Dictionary={}
var blend:=.0

func setup(game)->void:
	g=game
	cam=g.player.head
	name="CurtainCall"
	start(g.room.lib)
	practical=practical_at(Color("ffe5b1"),4.561)
	bounce=practical_at(Color("ffc680"),3.26)

func practical_at(hue:Color,reach:float)->OmniLight3D:
	var l:=OmniLight3D.new()
	l.light_color=hue
	l.omni_attenuation=1.347
	l.omni_range=reach
	l.light_volumetric_fog_energy=.893
	l.light_size=.163
	l.visible=false
	add_child(l)
	return l

func display_window()->void:
	if window_frame:return
	silver=lib.printed("ning")
	silver.set_shader_parameter("self_lit",.219)
	silver.set_shader_parameter("fade",.633)
	lib.cache["new_portrait"]=silver
	window_frame=begin("NewPortrait",g.street.ROAD_ORIGIN+WIND+Y*.236)
	var p:=-Y*.236
	box("walnut",p,Vector3(.384,.487,.041),DARK)
	trim("brass",p+Z*.021,.37,.474,.012,.011,WARM)
	plane("paper",p+Z*.023,X*.343,Y*.44,WARM)
	plane("new_portrait",p+Z*.026+Y*.013,X*.303,Y*.37,WHITE,Rect2(.251,.004,.456,.853))
	for k in 11:
		var start_x:float=-.087+.019*cos(k*1.924)
		var finish_x:float=.087+.017*sin(k*13.226)
		var y:float=-.199+sin(k*8.31)*.014
		beam("black",Vector3(start_x,y,.029),Vector3(finish_x,y+.016+.011*sin(k*.861),.029),.006,.004)
	for k in 16:
		var pos:=Vector3(-.067+.139*randf_pos(k),-.206,.029)
		tube("black",pos,pos+Vector3(.004,-.009-.043*randf_pos(k+3),.0),.00077,WHITE,4)
	reflections=begin("TwoPinholes",Vector3(.016,-.194,.0322))
	for s:float in [-1.,1.]:
		ell("dot",X*.039*s,Vector3(.0029,.0031,.0008),WHITE,14,6)
		disc("lamp",X*(.039*s-.00041)+Z*.001+Y*.00046,Z,.00087,WHITE,9)
	finish()
	disc("brass",Z*.028,Z,.009,WARM,10)
	poster("pickup",p-Y*.206+Z*.027,.099,.038)
	finish()

func randf_pos(i:int)->float:
	return fposmod(sin(i*762.347)*143.471,1.)

func reset()->void:
	lib.cache.optics.set_shader_parameter("close_iris",.0)
	lib.cache.exposed_plate.set_shader_parameter("revealed",.0)
	if chapter>=0 and g!=null:
		g.room.clock_resumed=false
		g.room.clock_elapsed=.0
		g.room.clock_minute=15
	chapter=-1
	strikes.clear()
	blend=.0
	practical.visible=false
	bounce.visible=false
	if family!=null:family.visible=false
	if window_frame:window_frame.visible=false
	if reflections:reflections.visible=false

func prepare_family()->void:
	if g.headless or family!=null:return
	family=Family.new()
	family.visible=false
	add_child(family)
	family.build(lib)

func start_scene(index:int)->void:
	reset()
	chapter=index
	g.player.set_aim(false,true)
	g.player.lit=false
	g.player.animate(.0,false)
	g.sound.voice.stop()
	g.entity.halt()
	g.pieces.reset()
	g.transition=.0
	if index==0:
		var ghost=g.entity.main
		ghost.visible=true
		ghost.position=Vector3(1.69,.015,-4.625)
		ghost.scale=Vector3.ONE
		ghost.rotation.y=.08
		ghost.stagger=.0
		ghost.load_weight=.0
		ghost.blink=.0
		g.sound.fx("shutter",-9.946)
		g.sound.say("v_whisper8")
		g.shock=.623
		g.flash=.66
	elif index==1:
		g.sound.fx("lever",-9.313,.673)
		g.sound.fx("release",-12.04)
		g.flash=.537
	else:
		g.sound.fx("shutter",-9.441)
		g.flash=.826
		prepare_family()
	step(.0,.0)

func event(key:String)->bool:
	if strikes.has(key):
		return false
	strikes[key]=true
	return true

func shot(eye:Vector3,look:Vector3,angle:float,roll:=.0)->void:
	cam.global_position=eye
	cam.look_at(look)
	cam.fov=angle
	if not g.opts.reduced:
		cam.rotate_object_local(Z,roll)

func step(dt:float,t:float)->void:
	if t>=CARD_AT+1.7:return
	match chapter:
		0:replacement(dt,t)
		1:daylight(t)
		2:reunion(t)

func replacement(dt:float,t:float)->void:
	blend=smoothstep(1.682,2.047,t)*(1.-smoothstep(2.262,2.937,t))
	if t<2.137:
		var attack:=smoothstep(.617,1.721,t)
		var ghost=g.entity.main
		ghost.pose(dt,.021,attack)
		ghost.position.z=-4.841+attack*1.724
		var eye:=Vector3(1.713,1.497,-1.817).lerp(Vector3(1.72,1.491,-2.416),attack)
		if g.opts.reduced:eye.z+=.66*attack
		shot(eye,ghost.head.global_position,lerpf(49.43,39.,attack),-.147*attack)
		g.shock=.04+.297*attack
		if t>1.596 and event("snap"):
			g.sound.fx("scare",-11.946,.702)
			g.blackout=.754
			g.shock=.961
		return
	if event("outside"):
		g.street.arrive(g.street.Step.KEY)
		display_window()
		window_frame.visible=true
		g.blackout=.0
		practical.position=g.street.ROAD_ORIGIN+WIND+Vector3(-.613,.216,.897)
		practical.light_color=Color("b3dae0")
		practical.light_energy=.419
		practical.visible=true
	var s:=smoothstep(2.12,8.721,t)
	var eye:=Vector3(-3.536,1.742,3.632).lerp(Vector3(-1.916,1.519,1.182),s)
	var look:=Vector3(-2.224,1.637,.38).lerp(WIND,s)
	g.street.dawn=.261-.147*s
	g.street.shadow_person=smoothstep(3.71,5.416,t)*(1.-smoothstep(6.11,6.43,t))
	shot(g.street.ROAD_ORIGIN+eye,g.street.ROAD_ORIGIN+look,lerpf(55.,39.,s),-.018*s)
	window_frame.rotation.z=.047*sin(t*3.88)
	if t>5.818 and event("knock"):g.sound.fx("knock",-10.76,.646)
	if t>6.113:
		window_frame.rotation.z+=.166*sin((t-6.113)*13.64)*exp(-(t-6.113)*1.847)
	var p:=smoothstep(6.915,7.071,t)
	reflections.visible=p>.013
	var lid:=smoothstep(.025,.129,absf(t-7.547))
	reflections.scale=Vector3(1.,maxf(.001,p*lid),1.)
	if t>7.047 and event("ding"):
		g.sound.fx("bell",-10.103,.764)
		if not g.opts.reduced:g.street.surge=.77

func daylight(t:float)->void:
	blend=smoothstep(1.713,1.973,t)*(1.-smoothstep(2.173,2.661,t))
	blend+=smoothstep(5.232,5.663,t)*(1.-smoothstep(5.782,6.643,t))
	if t<2.079:
		var s:=smoothstep(.0,1.951,t)
		shot(Vector3(.568-s*.253,1.714-s*.142,-1.197),Vector3(.19,1.513,-1.861),53.-7.74*s,.077-.131*s)
		g.room.lib.cache.exposed_plate.set_shader_parameter("revealed",.28*smoothstep(.0,.412,t)+.72*smoothstep(.908,1.887,t))
		practical.position=Vector3(-.193,1.864,-1.411)
		practical.light_color=Color("ffcc97")
		practical.light_energy=.167+s*.324
		practical.visible=true
		g.room.bolt=s
		if t>1.404 and event("open"):
			g.sound.fx("burn",-17.485,.693)
			g.flash=.943
	elif t<5.711:
		var s:=smoothstep(2.096,5.637,t)
		var center:Vector3=g.room.interactive.clock.pos
		shot(center+Vector3(-.091-.963*s,.052-.532*s,1.125+1.127*s),center+Y*(.064-.203*s),42.31+3.79*s)
		practical.visible=true
		practical.light_color=Color("ffe2ac")
		practical.position=Vector3(3.213,2.296,1.739)
		practical.light_energy=s*.853
		g.room.clock_elapsed=maxf(.0,t-3.26)
		if t>=3.257:
			g.room.clock_resumed=true
			g.room.clock_minute=16
			if event("hour"):g.sound.fx("clockbell",-11.257,1.019)
			if t>4.257 and event("tick"):g.sound.fx("tick",-10.9)
			if t>5.257 and event("tock"):g.sound.fx("tock",-10.9)
	else:
		if event("morning"):
			practical.visible=false
			g.street.arrive(g.street.Step.KEY)
			g.street.groups.Parasol.visible=false
			g.street.drizzle=.0
			g.street.dawn=1.
			g.street.gate_raise=.343
			g.sound.fx("wet0",-16.171,.936)
		var s:=smoothstep(5.713,9.364,t)
		if t>6.533 and event("one"):g.sound.fx("wet3",-17.77,.997)
		if t>7.397 and event("two"):g.sound.fx("wet1",-21.212,.894)
		shot(g.street.ROAD_ORIGIN+Vector3(-4.816-1.816*s,1.398+.365*s,5.151+s*.666),g.street.ROAD_ORIGIN+Vector3(-.371,1.766+.674*s,.066),62.89)

func reunion(t:float)->void:
	blend=smoothstep(1.674,2.207,t)*(1.-smoothstep(2.292,3.036,t))
	if t<2.242:
		var s:=smoothstep(.0,2.22,t)
		shot(LENS+Vector3(.877-.457*s,.177-.171*s,-.914+.23*s),LENS+Vector3(-.061,.014,.0),39.-2.44*s,.016)
		lib.cache.optics.set_shader_parameter("close_iris",smoothstep(1.394,1.666,t))
		practical.position=Vector3(.034,1.823,-3.194)
		practical.light_color=Color("ffcf8a")
		practical.light_energy=.271+s*.427
		practical.visible=true
		if t>1.613 and event("sunrise"):
			g.sound.fx("found",-12.98,1.24)
			g.flash=.64
		return
	if event("family"):
		g.room.groups.veil.visible=false
		if family!=null:family.visible=true
		practical.position=Vector3(1.514,2.103,-3.772)
		practical.light_color=Color("ffdaa3")
		practical.visible=true
		bounce.position=Vector3(1.797,2.234,-6.438)
		bounce.light_color=Color("ffd8a2")
		bounce.visible=true
	var a:=maxf(.0,t-2.242)
	var widen:=smoothstep(.0,5.414,a)
	var light:=smoothstep(.0,4.74,a)
	practical.light_energy=4.73+light*3.827
	bounce.light_energy=.128+.64*light
	var eye:=Vector3(1.96,1.72,-6.796).lerp(Vector3(1.556,1.476,-7.136),widen)
	var aim:=Vector3(1.615,1.382,-5.196).lerp(Vector3(1.711,1.24,-5.06),widen)
	shot(eye,aim,50.34+6.712*widen,-.024*(1.-widen))
	if family!=null:family.reach(a)
	if t>4.067 and event("fabric"):g.sound.fx("curtain",-21.87,1.146)
	if t>5.087 and event("count"):g.sound.say("v_whisper3")
	if t>7.986 and event("last"):
		g.sound.fx("shutter",-9.919,1.02)
		g.flash=.836
		practical.light_energy=36.
	blend+=smoothstep(8.027,8.866,t)

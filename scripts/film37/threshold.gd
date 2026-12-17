extends "res://scripts/props.gd"
## The cloth can move independently of the open door. These two encounters
## never change a collision shape, a photograph, or the pursuit simulation.
const DOOR=Vector3(-3.7,.0,.0)
const THREAD=Color("dcac86")
const SHOE=Color("491b18")
const IDS={"index37":"under37","passage37":"step37"}
const NOTES={
	"under37":"一双鞋。鞋尖都没过门槛。",
	"step37":"我停了。她多走了一步。"}
var event:=""
var curtain:Array[Transform3D]=[]
var voice:AudioStreamPlayer3D
var age:=.0
var opened:=false
var spoken:=false
var steps:Array[Vector3]=[]
var stride:=.0
var landing:=.0
var heel:=0
var pace:=.28
var scene_point:=Vector3.INF
var swing:=.0
var near_lamp:=0

func build(g)->void:
	name="OnTheOtherSide"
	start(g.room.lib)
	voice=g.sound.player_3d("Dialogue")
	voice.position=DOOR+Vector3(.05,1.61,.316)
	voice.unit_size=2.9
	voice.max_distance=9.
	voice.volume_db=-7.9
	voice.stream=g.sound.get_clip("r37_tracewash")
	g.player.footstep.connect(on_foot.bind(g))
	begin("Waiting",DOOR)
	for i in 2:
		var s:=i*2.-1.
		begin("Heel"+str(i),Vector3(s*.104,.006,.3),PI-.092*s)
		stocking(s)
		finish()
	lamp("hem",Vector3(.198,.232,-.205),Color("ffc693"),.368,.986,false)
	lamp("edge",Vector3(-.013,.24,.515),Color("8cbeb6"),.457,1.131,false)
	finish()
	var water:=ShaderMaterial.new()
	water.shader=preload("res://shaders/wet_sole.gdshader")
	lib.cache.wet_sole=water
	for j in 3:
		begin("Mark"+str(j))
		var paper:=Rect2(0.,.0,1.,1.) if j%2 else Rect2(1.,.0,-1.,1.)
		plane("wet_sole",V,X*.23,-Z*.374,WHITE,paper)
		finish().get_node("Geometry").cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp("track",V,Color("b9dfdb"),.0,1.983,false)
	hide()

func stocking(side:float)->void:
	shadow(Vector3(.0,-.004,.036),.26,.46,.92)
	tube("linen",Y*.07,Y*.317,.036,Color("e1c3ac"),17,.056)
	tube("linen",Y*.313,Y*.67,.056,Color("cda595"),17,.067)
	for k in 4:
		ring("linen",Y*(.111+k*.011),Y,.039+k*.001,.0033,Color("e3cead"),16,5)
	tube("silk",Y*.369,Y*.694,.112,Color("86221d"),24,.127)
	ring("silk",Y*.375,Y,.11,.005,Color("c58a55"),22,5)
	ell("rubber",Vector3(.0,.018,.036),Vector3(.064,.017,.142),BLACK,18,8)
	ell("silk",Vector3(.0,.056,.046),Vector3(.061,.048,.131),SHOE,22,11)
	ell("linen",Vector3(.0,.084,.038),Vector3(.039,.03,.056),Color("dfc7af"),12,6)
	tube("silk",Vector3(-.053,.077,.063),Vector3(.053,.077,.063),.012,SHOE,8)
	ell("brass",Vector3(side*.051,.079,.064),Vector3(.008,.012,.013),WARM,8,5)
	# Five embroidered petals, the short one on the outer edge.
	var tip:=Vector3(.0,.084,.13)
	for k in 5:
		var a:=TAU*k/5.
		var to:=tip+Vector3(cos(a)*side,sin(a)*.437,-sin(a))*(.013 if k==0 else .026)
		tube("linen",tip,to,.0047,THREAD,7,.0058)
	ell("brass",tip+Y*.002,Vector3.ONE*.006,PATINA,9,5)
	for j in 11:
		var a:=float(j-5)*.206
		var start_p:=Vector3(.06*sin(a),.039,.046+.122*cos(a))
		tube("linen",start_p,start_p+Vector3(.006*cos(a),.004,-.009*sin(a)),.0012,THREAD,5)

func reset(g,finish_line:=false)->void:
	if not curtain.is_empty():
		g.room.groups.lab_l.transform=curtain[0]
		g.room.groups.lab_r.transform=curtain[1]
		curtain.clear()
	if not finish_line:
		voice.stop()
		voice.stream_paused=false
	hide()
	groups.Waiting.hide()
	for k in 3:groups["Mark"+str(k)].hide()
	fixtures.track.light_energy=.0
	event=""
	steps.clear()
	age=.0
	landing=.0
	stride=.0
	heel=0
	pace=.28
	opened=false
	spoken=false
	scene_point=Vector3.INF
	swing=.0

func arm(r)->void:
	reset(r.g)
	event=IDS.get(r.stage,"")
	# An uncollected print can still be taken after loading the checkpoint.
	if event=="" or r.journal.has(event):
		event=""
		return
	if event=="under37":
		curtain=[r.g.room.groups.lab_l.transform,r.g.room.groups.lab_r.transform]
	show()

func fabric(g,weight:float,gap:float)->void:
	if curtain.is_empty():return
	for i in 2:
		var leaf:Node3D=g.room.groups.lab_l if i==0 else g.room.groups.lab_r
		leaf.transform=curtain[i]
		var rise:float=gap*(.414+.009*sin(age*3.2+i))
		leaf.scale=Vector3(lerpf(leaf.scale.x,1.022,weight),1.-rise/2.35,1.)
		leaf.position.y+=rise

func by_the_door(r,dt:float)->void:
	var g=r.g
	var p:Vector3=g.player.position
	if p.z>-.671:
		if age>.0 or p.z>-.02:reset(g,true)
		return
	if g.current_zone!=1 or g.elapsed_step<.28:return
	if age==.0 and (g.sound.voice.playing or g.hint_time>.0 or g.notice_time>.0):return
	if age==.0:g.sound.at("curtain",DOOR+Y*1.37,-10.,.723,4.)
	age+=dt
	if age>10.9 or p.z>-.986:opened=true
	if opened:swing=move_toward(swing,1.,dt*1.27)
	if swing>=1.:
		reset(g,true)
		return
	# Close the seam before lifting the hem. Lower it before parting the cloth.
	var weight:=smoothstep(.0,.601,age)*(1.-smoothstep(.49,1.,swing))
	var gap:=smoothstep(.593,1.052,age)*(1.-smoothstep(.0,.489,swing))
	fabric(g,weight,gap)
	groups.Waiting.visible=weight>.985
	if not groups.Waiting.visible:
		scene_point=Vector3.INF
		return
	for i in 2:
		var t:=smoothstep(.67+i*.41,1.13+i*.41,age)
		var heel_node:Node3D=groups["Heel"+str(i)]
		heel_node.position.z=.226+.347*(1.-t)+.033*i+.273*smoothstep(.0,.461,swing)
		heel_node.position.y=.003+.056*sin(t*PI)
		heel_node.rotation.x=.253*sin(t*PI)
		heel_node.rotation.y=PI-.095*(i*2.-1.)-.187*smoothstep(3.864,4.26,age)*i
		if t>=1. and heel==i:
			g.sound.at("wet"+str(i),heel_node.global_position,-12.,.732,3.93)
			heel+=1
	if age>1.64 and not spoken and not opened:
		spoken=true
		r.facts.heard_under37=true
		if g.opts.speech:voice.play()
		g.sound.describe("「"+r.Dialog.LINES.tracewash[1]+"」",2.84)
		r.save(false)
	if spoken and not r.journal.has(event):
		scene_point=DOOR+Vector3(.0,.098,.122)

func on_foot(loud:float,g)->void:
	if event!="step37" or g.mode!="play" or spoken:return
	var player_pos:Vector3=g.player.position
	if player_pos.x<6.45 or player_pos.x>17.53:return
	if not steps.is_empty():pace=clampf(age-stride,.182,.44)
	stride=age
	steps.append(player_pos)
	if steps.size()>6:steps.pop_front()
	if steps.size()<3:return
	heel+=1
	var from:Vector3=steps[steps.size()-3]
	g.sound.at("wet"+str(heel%5),from,-18.7+linear_to_db(loud),.746+.032*(heel%2),3.4)
	if heel==2 and g.notice_time<=.0:g.sound.describe("〔 脚步里夹着水声 〕",1.41)

func follow(r,dt:float)->void:
	var g=r.g
	age+=dt
	if spoken:
		landing+=dt
		return
	if steps.size()<5 or age-stride<pace+.088:return
	if Vector2(g.player.velocity.x,g.player.velocity.z).length()>.35:return
	if g.hint_time>.0 or g.notice_time>.0 or g.sound.voice.playing:return
	spoken=true
	r.facts.heard_step37=true
	for i in 3:
		var at:=steps[steps.size()-5+i]
		var ahead:=steps[steps.size()-4+i]-at
		var track:Node3D=groups["Mark"+str(i)]
		track.rotation.y=atan2(ahead.x,ahead.z)+(.137 if i%2 else -.137)
		track.position=Vector3(at.x,.009+i*.001,at.z)+track.basis.x*(.091 if i%2 else -.091)
		track.show()
	scene_point=groups.Mark1.position
	fixtures.track.position=scene_point+Vector3(-.45,.65,.55)
	fixtures.track.light_energy=.49
	near_lamp=clampi(roundi((scene_point.x-8.057)/2.74),0,3)
	g.sound.at("wet2",groups.Mark2.position,-8.99,.647,4.2)
	g.sound.describe("〔 你已经停下。身后又踩了一步 〕",3.817)
	r.save(false)

func step(r,dt:float)->void:
	if event=="":return
	if event=="under37":by_the_door(r,dt)
	elif event=="step37":follow(r,dt)

func lights(g)->void:
	if voice.playing or voice.stream_paused:
		if not g.opts.speech:
			voice.stop()
			voice.stream_paused=false
		else:voice.stream_paused=g.mode!="play"
	if event!="step37" or not spoken or landing>1.781:return
	var weight:float=(.267 if g.opts.reduced else .66)*smoothstep(.0,.331,landing)*(1.-smoothstep(.627,1.781,landing))
	var bulb:Light3D=g.room.hall_lights[near_lamp]
	bulb.light_energy=bulb.get_meta("base")*(1.-weight)

func take(r)->void:
	r.prints[event]=r.prints.get(r.stage,"")
	r.prints.erase(r.stage)
	r.add(event)
	scene_point=Vector3.INF
	if event=="under37":opened=true
	r.g.say_notice(NOTES[event],3.22)
	r.save()

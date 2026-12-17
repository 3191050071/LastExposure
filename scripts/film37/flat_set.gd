extends "res://scripts/film37/sitting_room.gd"

const FloorPlan=preload("res://scripts/film37/floorplan.gd")
const Mounts=preload("res://scripts/film37/mount.gd")
const Person=preload("res://scripts/film37/relative.gd")
const CURTAIN=["tv","bowl","letters","news","fish"]
var plan=FloorPlan.new()
var relatives:Array[Node3D]=[]
var elapsed:=.0
var prepared:=false
var chunk:=0
var detail:=-1
var door_gap:=.0
var drips:=.0
var ink_on_water:=.0
var knock_age:=2.
var knock_strength:=.0
var flake:=.0
var shown:Dictionary={}
var attention:=PackedFloat32Array([0.,0.,0.])
var progress:=.0
var freeze_at:=.0
const PLACES=[Vector3(5.342,.0,2.287),Vector3(3.865,.098,.792),SOFA]

func construct(library,quality:int)->void:
	while not prepared:generate_part(library,quality)

func generate_part(library,quality:int)->void:
	if prepared:return
	match chunk:
		0:
			position=ROOT
			name="Home1996"
			batch_depth=true
			start(library)
			bind_surfaces()
			if Mounts.use_model(self,"home"):chunk=8
			else:foundation()
		1:back_rooms()
		2:three_doors()
		3:dining()
		4:counter()
		5:sofa_and_frame()
		6:receiver()
		7:sitting_room()
		8:bedroom()
		9,10,11:
			var i:=chunk-9
			var body=Person.new()
			add_child(body)
			body.position=CHAIRS[i]
			body.rotation.y=-TAU_4 if i==2 else .0
			body.create_person(lib,i)
			relatives.append(body)
		12:
			for label in material_keys:lib.cache.erase(label)
			lights()
			set_quality(quality)
			plan.build(ROOT,[BOUNDS],blocks)
			prepared=true
			reset_room()
	chunk+=1

func reset_room()->void:
	elapsed=.0
	freeze_at=.0
	progress=.0
	flake=.0
	drips=.0
	ink_on_water=.0
	knock_age=2.
	knock_strength=.0
	attention.fill(.0)
	for key in CURTAIN:shown[key]=.0
	groups.Basin.position=BOWL-Y*.038
	groups.Plug.position=Vector3(-.807,.647,.204)
	groups.Nursery.position.x=2.435
	groups.Door0.hide()
	groups.Door2.hide()
	groups.FatherFrame.show()
	groups.Tapper.hide()
	open_room(false,true)

func open_room(opened:bool,instant:=false)->void:
	if instant:
		door_gap=float(opened)
		groups.Nursery.position.x=2.435+door_gap*1.563
	if hatch.disabled==opened:return
	hatch.disabled=opened
	plan.build(ROOT,[BOUNDS],blocks)

func lights()->void:
	begin("EarlyEvening")
	var amber:=Color("ffc27a")
	var warm:=Color("ffd699")
	var painted:=Color("f59d54")
	for spec in [["dining",-3.414,2.221,1.962,amber,3.419,6.537],["ceiling",2.9,2.47,1.332,warm,2.161,6.961],["cook",-4.335,2.396,-2.721,warm,2.647,5.817],["bedroom",3.174,2.494,-3.789,amber,2.831,5.43]]:
		var p:=Vector3(spec[1],spec[2],spec[3])
		lamp(spec[0],p,spec[4],spec[5],spec[6],true,p-Y*1.82,57.)
	lamp("table",Vector3(-3.117,1.983,1.672),amber,1.516,5.946)
	lamp("night",Vector3(-6.436,2.211,1.324),NIGHT,2.163,5.361)
	lamp("sea",Vector3(-4.121,1.931,-5.927),NIGHT,2.391,5.72)
	lamp("water37",Vector3(-2.364,2.261,-5.938),warm,2.36,2.893,true,FAUCET,51.)
	lamp("pan37",Vector3(-6.491,1.801,-4.396),painted,.71,3.293)
	lamp("fireside",Vector3(-4.086,1.891,-2.518),amber,1.279,4.992)
	lamp("low37",Vector3(3.871,2.108,-6.008),NIGHT,2.523,5.487)
	lamp("letters37",Vector3(3.627,1.208,-4.19),warm,.489,1.953)
	lamp("bed37",Vector3(5.479,2.441,-3.913),painted,.615,4.639)
	lamp("violet",Vector3(6.352,2.227,4.219),NIGHT,2.716,6.695)
	lamp("family37",Vector3(4.116,1.446,-.881),amber,1.278,4.691)
	lamp("hidden37",Vector3(6.29,1.752,2.411),amber,1.681,3.474)
	lamp("tap37",Vector3(6.371,1.53,1.57),warm,.0,1.844)
	lamp("tv37",Vector3(1.587,1.269,1.291),Color("79ddd9"),.562,3.814)
	lamp("couch",Vector3(3.069,1.59,1.52),Color("a4ddd5"),.437,2.897)
	lamp("passage",Vector3(.413,2.071,5.614),painted,1.383,4.611)
	lamp("nursery",Vector3(2.498,2.251,-.724),Color("e7a059"),1.158,3.641)
	lamp("pale",Vector3(-.464,2.634,2.996),Color("93b8c5"),.747,10.961)
	for i in 3:lamp("step"+str(i),Vector3(DOORS[i],1.947,5.591),Color("d78251"),.0,4.866)
	lamp("frameflash",WATCH+Y*.261,Color("fff5d8"),.0,12.61)
	finish()

func set_quality(quality:int)->void:
	detail=quality
	for l in lamps:
		l.shadow_enabled=l.get_meta("shadow") and (quality>=2 or (quality==1 and l.name in ["cook","dining","bedroom"]))
		l.light_specular=.22 if quality==0 else .486

func alter(name_id:String,amount:float)->void:
	match name_id:
		"fish":
			var turn:=clampf(amount*1.147,.0,1.)
			var fish:Node3D=groups.PrintFish
			fish.position.y=FISH_LIFT+.112*sin(turn*PI)
			fish.rotation.x=-turn*TAU_4
			fish.scale.y=1.-.992*smoothstep(.114,.916,turn)
			fish.scale.z=1.-.992*smoothstep(.68,.986,turn)
			fish.visible=turn<.997
		"bowl":
			groups.Basin.position=BOWL+Y*(.197*sin(PI*amount)-.038)+Vector3(.596*amount,.0,.147*amount)
		"tv":
			groups.Plug.position=Vector3(-.807,.647,.204)+Vector3(.134,.086,.092)*amount
			groups.Plug.rotation.z=-1.477*amount
		"letters":
			var page:Node3D=groups.NameBook
			page.position=CLASS+Vector3(.069*amount,.075*sin(amount*PI),.131*amount)
			page.rotation.y=.317*amount
			page.rotation.x=sin(amount*PI)*.392

func knock(heavy:bool)->void:
	knock_age=.0
	knock_strength=1. if heavy else .0

func press_glass(dt:float,acquired:bool,assist:bool)->float:
	var hand:Node3D=groups.Tapper
	var index:Node3D=groups.Finger
	hand.visible=acquired
	knock_age=minf(2.,knock_age+dt)
	var contact:=1.-smoothstep(.046,.163+.073*knock_strength,knock_age) if acquired else .0
	hand.position=PALM-Z*.004*(1.-contact)
	index.rotation=Vector3(lerpf(-.274,.078,contact),.0,lerpf(-.398,.0,contact))
	var pad:Vector3=hand.transform*(index.transform*TIP)
	pane.set_shader_parameter("mark",Vector2(.5+pad.x/.36,.5-pad.y/.458))
	pane.set_shader_parameter("contact",contact)
	pane.set_shader_parameter("weight",knock_strength*(.369 if assist else 1.))
	pane.set_shader_parameter("age",knock_age if acquired else 2.)
	return contact

func tick_room(dt:float,look_at_point:Vector3,flags:Dictionary,situation:String,watch:float,sight:Array,instant:=false,assist:=false,burst:=.0,hand_dt:=-1.)->void:
	elapsed+=dt
	var gone:=situation=="escape37"
	var acquired:=situation in ["seat37","watch37","knock37","escape37"]
	var posed:=situation in ["watch37","knock37"]
	var delta:=10. if instant else dt
	if gone:freeze_at+=delta
	var tension:=smoothstep(.613,2.751,freeze_at) if gone else .0
	flake=move_toward(flake,tension,delta*.37)
	if not gone:progress=elapsed
	open_room(situation not in ["wash37","call37"],instant)
	door_gap=move_toward(door_gap,float(hatch.disabled),delta*1.614)
	groups.Nursery.position.x=2.435+smoothstep(.0,1.,door_gap)*1.563
	groups.Stream.visible=drips>.0
	groups.Stream.scale.y=maxf(.02,smoothstep(.0,.134,1.53-drips))
	water.set_shader_parameter("phase",elapsed)
	water.set_shader_parameter("running",smoothstep(.0,.24,drips)*smoothstep(.0,.264,1.53-drips))
	ink_on_water=maxf(.0,ink_on_water-dt)
	water.set_shader_parameter("ink",smoothstep(.0,.74,4.68-ink_on_water)*smoothstep(.0,2.921,ink_on_water))
	drips=maxf(.0,drips-dt)
	groups.Mounted.visible=posed
	groups.MountedLamp.visible=posed and (situation=="knock37" or fposmod(watch,.715)<.277)
	groups.Door0.visible=gone
	groups.Door2.visible=gone
	groups.FatherFrame.visible=not gone
	var pressed:=press_glass(dt if hand_dt<.0 else hand_dt,acquired,assist)
	groups.pendulum.rotation.z=.281*sin(progress*3.14)
	for key in CURTAIN:
		var goal:=1. if flags.get("tried_"+key,false) else .0
		if gone and key=="fish":goal=1.
		shown[key]=move_toward(shown[key],goal,delta*1.473)
		alter(key,smoothstep(.0,1.,shown[key]))
	lining.set_shader_parameter("phase",elapsed)
	lining.set_shader_parameter("lifted",flake)
	city.set_shader_parameter("dark",flake)
	city.set_shader_parameter("phase",progress)
	tv.set_shader_parameter("phase",progress)
	tv.set_shader_parameter("dark",flake)
	for i in 3:
		var watch_point:=ROOT+WATCH if posed else look_at_point
		var target:float=maxf(float(acquired),sight[i])
		var person=relatives[i]
		person.position=PLACES[i] if gone else CHAIRS[i]
		person.rotation.y=([-1.72,-1.31,-TAU_4][i] if gone else (-TAU_4 if i==2 else .0))
		if gone:target=smoothstep(.167,.67,freeze_at)
		if i==0:person.groups.Spoon.visible=not gone
		if i==1:person.groups.Pencil.visible=not gone
		if posed and i==1 and flags.get("retry_watch",false) and watch>0. and watch<2.:
			watch_point=look_at_point
		attention[i]=move_toward(attention[i],target,delta*(1.477 if not gone else 2.936))
		relatives[i].pose(progress,watch_point,smoothstep(.0,1.,attention[i]),maxf(.216*float(acquired),flake),smoothstep(.0,1.,shown.news))
		relatives[i].scale.z=1.-.799*smoothstep(2.269,4.219,freeze_at)
		fixtures["step"+str(i)].light_energy=1.628*flake
	for lamp_node in lamps:
		var id:=String(lamp_node.name)
		var base:float=lamp_node.get_meta("base")
		if base<=.0:continue
		var chill:float=.39 if id in ["pale","ceiling","cook","hidden37","couch"] else .061
		lamp_node.light_energy=base*lerpf(1.,chill,flake)
	if not gone:
		var pulse:=.5+.5*cos(progress*3.262)
		fixtures.tv37.light_energy=.438+(.073 if assist else .222)*pulse
		fixtures.tap37.light_energy=(.397+(.057 if assist else .172)*pressed if acquired else .0)
	else:
		fixtures.tap37.light_energy=.0
	fixtures.frameflash.light_energy=burst*(2. if assist else 7.114)

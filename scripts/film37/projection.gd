extends RefCounted
## The three masks are baked from the same meshes as the physical chair, camera
## and intruder. Only the muslin receives them. The bulbs still light the room.
const SCREEN=preload("res://shaders/projection37.gdshader")
const DATUM=[2,-2,1]
const LABEL=["左椅","座机","右椅"]
const BULBS=["studio_key","studio_top","studio_rim"]
const PINS=Vector3(-1.34,.0,1.34)
const WITNESS=Vector3(1.728,.008,-5.508)
const TARGET=WITNESS+Vector3.UP*1.28
var slide:=[0,0,0]
var live:=[true,true,true]
var channel:=0
var rise:=.0
var change:=.0
var material:ShaderMaterial
var muslin:MeshInstance3D
var idx:=-1

func prepare(room)->void:
	if material==null:
		muslin=room.groups.PortraitStudio.get_node("Geometry")
		idx=muslin.mesh.surface_find_by_name("@lake")
		assert(idx>=0)
		material=ShaderMaterial.new()
		material.shader=SCREEN
		var images={"picture":"lake","seat":"r37_seat","stand":"r37_stand","figure":"r37_shape"}
		for id in images:
			material.set_shader_parameter(id,room.lib.tex(images[id]))

func mount(room)->void:
	prepare(room)
	muslin.set_surface_override_material(idx,material)

func unmount()->void:
	if is_instance_valid(muslin):
		muslin.set_surface_override_material(idx,null)

func reset()->void:
	slide=[0,0,0]
	live=[true,true,true]
	channel=0
	rise=0.
	change=0.

func matches(i:int)->bool:
	return slide[i]==DATUM[i]

func count()->int:
	var fitted:=0
	for i in 3:
		fitted+=int(matches(i))
	return fitted

func ready()->bool:
	return count()==3 and not true in live

func touch(game,i:int,delta:int)->void:
	if ready():return
	channel=posmod(i,3)
	var l:Light3D=game.room.fixtures[BULBS[channel]]
	var fitted:=matches(channel)
	change=.22
	if delta==0:
		live[channel]=not live[channel]
		game.sound.at("lever",l.global_position,-10.,1.12 if live[channel] else .73)
		if not true in live:
			game.sound.fx("creak",-13.,.52)
		return
	live[channel]=true
	slide[channel]=clampi(slide[channel]+delta,-3,3)
	game.sound.fx("lockstep",-15.,1.05+slide[channel]*.075)
	if matches(channel) and not fitted:
		game.sound.at("focus",l.global_position,-10.,.89+.16*channel)

func view(game)->void:
	var cam:Camera3D=game.player.head
	cam.global_position=Vector3(1.707,1.66,-2.55)
	cam.look_at(Vector3(1.7,1.03,-7.21))
	cam.fov=48.
	game.player.viewmodel.visible=false
	game.player.fill.visible=false
	game.player.torch.visible=false

func update(game,dt:float,work:bool,locked:bool)->void:
	if material==null:return
	change=move_toward(change,0.,dt)
	if locked:rise=1.
	elif ready():rise=minf(1.,rise+dt*.667)
	var fit:=Vector3.ZERO
	var power:=Vector3.ZERO
	var centers:=PINS
	var room=game.room
	var pulse:=sin(game.elapsed*3.32)
	for i in 3:
		var l:Light3D=room.fixtures[BULBS[i]]
		fit[i]=float(matches(i))
		power[i]=float(live[i])
		centers[i]+=(slide[i]-DATUM[i])*.274
		if channel==i and work and not game.opts.reduced:
			power[i]*=1.+change*.31*sin(change*34.)
		l.light_energy=l.get_meta("base")*(.104+.745*power[i])
	room.fixtures.studio_fill.light_energy=.214
	room.fixtures.studio_chair.light_energy=(.51+.108*pulse if not true in live else .017)+game.player.aim*.638
	material.set_shader_parameter("centers",centers)
	material.set_shader_parameter("power",power)
	material.set_shader_parameter("fitted",fit)
	material.set_shader_parameter("cursor",float(channel) if work else -1.)
	material.set_shader_parameter("rise",smoothstep(.03,.95,rise))
	material.set_shader_parameter("pulse",pulse)

func snapshot()->Array:
	return slide+live+[channel]

func restore(data:Array)->void:
	if data.size()!=7:return
	for i in 3:
		slide[i]=clampi(int(data[i]),-3,3)
		live[i]=bool(data[i+3])
	channel=clampi(int(data[6]),0,2)

extends Node3D
## A small shared pool of prints, glass splinters, and torn negative strips.
## Each piece carries a full 3D pose and a separate velocity and spin.
const Fragments=preload("res://shaders/offcuts.gdshader")
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const PAPER=0
const GLASS=1
const FILM=2
const LIMIT=104
const WALL_AT=Vector3(5.214,1.774,3.803)
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
class Cut extends RefCounted:
	var point:Vector3
	var velocity:Vector3
	var tilt:Basis
	var size:Vector3
	var spin:Vector3
	var ground:float
	var life:float
	var age:=.0
	var style:Color
	var sleeping:=false
	var bounce:=0

var g
var nodes:Array[MultiMeshInstance3D]=[]
var bins:Array=[[],[],[]]
var random:=RandomNumberGenerator.new()
var rattle:=.0
var fired:=0
var wave:=false
var old_look:=.0
var snag:=.0
var focusing:=.0
var asleep:=true
var last_ang:=PackedFloat32Array()
var visited_wall:=false
var clean_frames:Array[Transform3D]=[]
var all_done:=false

func setup(game)->void:
	g=game
	name="ScrapBox"
	random.seed=170996
	for tower in g.room.watching:
		clean_frames.append(tower.transform)
		last_ang.append(.0)
	if g.headless:return
	for i in 3:
		var instance:=MultiMeshInstance3D.new()
		instance.name=["Prints","SilveredGlass","DamagedFilm"][i]
		add_child(instance)
		var pool:=MultiMesh.new()
		pool.transform_format=MultiMesh.TRANSFORM_3D
		pool.use_custom_data=true
		var quad:=QuadMesh.new()
		quad.size=Vector2.ONE
		quad.subdivide_depth=4 if i!=GLASS else 0
		var surface:=ShaderMaterial.new()
		surface.shader=Fragments
		surface.set_shader_parameter("sheet",g.room.lib.tex("portraits"))
		surface.set_shader_parameter("material_kind",i)
		quad.material=surface
		pool.mesh=quad
		pool.instance_count=LIMIT
		pool.visible_instance_count=0
		instance.multimesh=pool
		instance.visible=false
		instance.custom_aabb=AABB(Vector3(-8.,-.3,-8.),Vector3(34.,4.6,16.))
		instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		nodes.append(instance)

func reset()->void:
	rattle=.0
	wave=false
	all_done=false
	fired=0
	old_look=.0
	focusing=.0
	snag=.0
	visited_wall=false
	for i in bins.size():
		bins[i].clear()
		if nodes.size()>i:
			nodes[i].visible=false
			nodes[i].multimesh.visible_instance_count=0
	for i in clean_frames.size():
		g.room.watching[i].transform=clean_frames[i]
		last_ang[i]=.0
	for panel in g.room.hinges:
		panel.transform=panel.get_meta("base")
	asleep=true

func begin_wave(immediate:=false)->void:
	wave=true
	visited_wall=true
	rattle=5. if immediate else .0
	focusing=1. if immediate else .0
	fired=4 if immediate else 0
	all_done=false
	if not immediate:
		g.sound.at("creak",WALL_AT,-13.536,.738,4.853)

func fling(kind:int,where:Vector3,velocity:Vector3,dims:Vector2,life:float,ground:=.016)->void:
	if g.headless or bins[kind].size()>=LIMIT:
		return
	var bit:=Cut.new()
	bit.point=where
	bit.velocity=velocity
	bit.spin=Vector3(noise(5.98),noise(6.376),noise(4.93))
	bit.tilt=Basis.from_euler(Vector3(noise(.84),noise(PI),noise(1.9)))
	bit.size=Vector3(dims.x,dims.y,dims.y)
	bit.ground=ground+random.randf_range(.002,.012)
	bit.life=life
	bit.style=Color(random.randf(),random.randf(),random.randf(),random.randf())
	bins[kind].append(bit)
	asleep=false

func noise(rad:float)->float:
	return random.randf_range(-rad,rad)

func spray(at:Vector3,power:float,wide:bool)->void:
	if g.headless:return
	var count:=54 if wide else 13
	if g.opts.reduced:count=6 if wide else 3
	if g.opts.quality==0:count=roundi(count*.621)
	var eye:Vector3=g.player.eye()
	for j in count:
		var shift:=Vector3(noise(.22),noise(.597) if wide else noise(.137),noise(.178))
		var p:=at+shift
		var burst:=Vector3(noise(1.),random.randf_range(.31,1.74),noise(1.))
		if eye.distance_to(p)<1.55:
			burst+=eye.direction_to(p)*.652
		var w:=random.randf_range(.033,.085)
		var kind:=FILM if j%3!=0 else PAPER
		fling(kind,p,burst*power,Vector2(w,w*random.randf_range(2.38,4.397)) if kind==FILM else Vector2(w*1.832,w*2.063),random.randf_range(1.619,4.683))
	if wide:
		g.sound.at("paper2",at,-11.623,.57,3.62)

func mirror()->void:
	if g.headless:return
	var count:=75 if g.opts.quality>0 else 38
	if g.opts.reduced:count=14
	for i in count:
		var loc:=Vector3(5.281,1.222+noise(1.),-3.604+noise(.721))
		var d:=Story.HAND_PRINT.distance_to(loc)
		var v:=Vector3(-random.randf_range(.672,2.73),random.randf_range(-.117,1.714),noise(1.117))
		v*=1./(.77+d*.712)
		var r:=random.randf_range(.033,.116)
		fling(GLASS,loc,v,Vector2(r,r*random.randf_range(.92,2.775)),random.randf_range(2.2,7.24))
	snag=.477

func scatter(column:int)->void:
	var hinge:Node3D=g.room.hinges[column]
	var at:=hinge.global_position
	g.sound.at("lever",at,-14.437,.731+.103*column,3.4)
	if column%2==1:
		g.sound.at("paper1",at,-14.25,.663+.048*column,4.166)
	if g.opts.reduced or g.headless:return
	for i in (3 if g.opts.quality==0 else 7):
		var p:=at+Vector3(-.187,noise(.285),noise(.27))
		var v:=Vector3(random.randf_range(-1.87,-.529),random.randf_range(.073,1.541),noise(1.131))
		var sz:=random.randf_range(.086,.166)
		fling(PAPER,p,v,Vector2(sz,sz*1.197),random.randf_range(5.67,12.53))

func react(dt:float)->void:
	var camera:Vector3=g.player.eye()
	var front:bool=g.current_zone==0
	if wave:
		rattle+=dt
		var reversing:bool=g.phase!=P.FIRST_BATH
		# Keep the message on the wall until the print has reached the lab.
		if not reversing:
			var movement:=smoothstep(.326,1.491,rattle)
			focusing=movement
			for j in 4:
				var h:Node3D=g.room.hinges[j]
				var base:Transform3D=h.get_meta("base")
				var t:=rattle-.354-j*.222
				if t>.161 and fired<=j:
					if j==0:
						g.sound.describe("〔 相框一个接一个地翻了过去 〕",2.562)
					scatter(j)
					fired=j+1
				var k:=smoothstep(.0,.464 if not g.opts.reduced else .786,t)
				var rebound:=sin(t*39.)*exp(-maxf(.0,t-.377)*7.)*.077*smoothstep(.367,.464,t)
				var side:float=1. if j%2==0 else -1.
				var a:=side*(k*PI+(.0 if g.opts.reduced else rebound))
				var transform_h:=base
				transform_h.origin.z+=absf(sin(a))*.312+.084*k
				transform_h.basis*=Basis(Y,a)
				h.transform=transform_h
			if rattle>2.481:
				wave=false
				all_done=true
		else:
			wave=false
	if visited_wall and g.phase!=P.FIRST_BATH and (all_done or fired>0):
		for h in g.room.hinges:
			h.transform=h.get_meta("base")
		all_done=false
		fired=0
		focusing=.0
	var live:bool=not g.night.active and g.phase>P.FIRST_BATH and g.phase<P.LAST
	var want:=float(front and live and camera.x>-.937)*.839
	if g.phase==P.FIRST_BATH:want=focusing
	if not front and old_look<=.001 and not live and not visited_wall:return
	old_look=move_toward(old_look,want,dt*1.216)
	if not visited_wall and old_look<.002:return
	var r:=old_look*(.357 if g.opts.reduced else 1.)
	for i in clean_frames.size():
		var base:=clean_frames[i]
		var view_to:=base.basis.inverse()*(camera-base.origin)
		var wanted:=clampf(atan2(view_to.x,maxf(.338,view_to.z)),-.811,.811)*r
		if not front:wanted=.0
		var a:=lerpf(last_ang[i],wanted,1.-exp(-dt*(3.741+i*.247)))
		if absf(a)<.0008:a=.0
		if is_equal_approx(a,last_ang[i]):continue
		last_ang[i]=a
		var xf:=base
		xf.origin+=base.basis.z*absf(sin(a))*.307
		xf.basis*=Basis(Y,a)
		g.room.watching[i].transform=xf

func tick(dt:float)->void:
	if g.headless:return
	if not g.night.active:
		react(dt)
	if snag>.0:
		snag-=dt
		if snag<=.0:
			g.sound.at("keys",Vector3(4.71,.061,-3.59),-18.439,1.559,2.417)
	if asleep:return
	var count:=0
	for i in 3:
		var bin:Array=bins[i]
		var target:MultiMesh=nodes[i].multimesh
		if bin.is_empty():
			nodes[i].visible=false
			continue
		for j in range(bin.size()-1,-1,-1):
			var bit:Cut=bin[j]
			bit.age+=dt
			if bit.age>bit.life:
				bin.remove_at(j)
		for j in bin.size():
			var bit:Cut=bin[j]
			if not bit.sleeping:
				motion(bit,dt,i)
			var shape:=1.-smoothstep(bit.life-.431,bit.life,bit.age)
			if bit.point.distance_squared_to(g.player.eye())<.19:shape*=.021
			var xf:=Transform3D(bit.tilt.scaled_local(bit.size*maxf(.001,shape)),bit.point)
			target.set_instance_transform(j,xf)
			target.set_instance_custom_data(j,bit.style)
		target.visible_instance_count=bin.size()
		nodes[i].visible=not bin.is_empty()
		count+=bin.size()
	asleep=count==0

func motion(bit:Cut,dt:float,kind:int)->void:
	var glass:=kind==GLASS
	var drag:=.297 if glass else 1.423
	bit.velocity.y-=dt*(10.06 if glass else 4.817)
	if not glass:
		var wind:=bit.age*7.69+bit.style.g*13.542
		bit.velocity+=dt*Vector3(sin(wind+bit.style.r),cos(wind*2.)*.36,cos(wind))*.814
		drag+=absf(bit.velocity.normalized().dot(bit.tilt.z))*.876
	bit.velocity*=exp(-dt*drag)
	bit.point+=bit.velocity*dt
	bit.tilt=(bit.tilt*Basis.from_euler(bit.spin*dt)).orthonormalized()
	if bit.point.y<=bit.ground:
		bit.point.y=bit.ground
		bit.bounce+=1
		if bit.bounce>=3 or bit.velocity.y>-.817:
			bit.sleeping=true
			bit.tilt=Basis(Y,bit.style.b*TAU)*Basis(X,-PI*.5)
		else:
			bit.velocity.y*=-.267 if glass else -.135
			bit.velocity.x*=.689
			bit.velocity.z*=.682
			bit.spin*=.51

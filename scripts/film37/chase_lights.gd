extends RefCounted
## A single backlight projects the articulated figure ahead of her. The
## visible bulbs and their cast light go out in the order she reaches them.
var projector:SpotLight3D
var route:SpotLight3D
var active:=false
var studio:=false
var elapsed:=.0
var passed:=[false,false,false,false]
var power:=[1.,1.,1.,1.]
var snaps:=0

func make(g)->void:
	if is_instance_valid(projector):return
	projector=SpotLight3D.new()
	projector.name="ThroughTheNegative"
	g.room.add_child(projector)
	projector.spot_range=10.74
	projector.spot_attenuation=.682
	projector.spot_angle=31.
	projector.spot_angle_attenuation=1.38
	projector.light_specular=.241
	projector.light_volumetric_fog_energy=.21
	projector.light_cull_mask=1
	projector.shadow_enabled=true
	projector.shadow_normal_bias=1.067
	projector.shadow_bias=.168
	projector.shadow_blur=1.21
	projector.hide()
	# Light that escapes through the lab opening reaches the first turn.
	route=SpotLight3D.new()
	route.name="SafelightSpill"
	g.room.add_child(route)
	route.light_color=Color("ff3d21")
	route.position=Vector3(-3.669,2.424,.165)
	route.look_at(Vector3(-1.788,.12,1.113))
	route.spot_range=5.87
	route.spot_angle=45.
	route.spot_attenuation=.88
	route.light_volumetric_fog_energy=.38
	route.light_specular=.453
	route.hide()

func begin(g,from_studio:bool)->void:
	make(g)
	studio=from_studio
	active=true
	passed.fill(false)
	power.fill(1.)
	snaps=0
	elapsed=.0
	projector.light_color=Color("ffc179") if studio else Color("9fc9cb")
	projector.spot_angle=24. if studio else 19.
	projector.spot_attenuation=.51 if studio else .37
	if not studio:
		for i in 4:
			var bulb:StandardMaterial3D=g.room.hall_bulbs[i]
			bulb.emission_enabled=true
			bulb.emission=Color("ffe4b8") if i%2==0 else Color("b7dfe1")
			bulb.emission_energy_multiplier=3.76 if i%2==0 else 1.73

func end(g)->void:
	if not active:return
	active=false
	projector.hide()
	route.hide()
	if not studio:
		for bulb in g.room.hall_bulbs:
			bulb.albedo_color=bulb.get_meta("idle")
			bulb.emission=bulb.get_meta("emitter")
			bulb.emission_enabled=bulb.get_meta("output")>.0
			bulb.emission_energy_multiplier=bulb.get_meta("output") if bulb.emission_enabled else 1.

func passage(g,dt:float)->void:
	var enemy_x:float=g.entity.main.position.x
	for i in 4:
		var light:Light3D=g.room.hall_lights[i]
		if enemy_x<light.position.x+.423 and not passed[i]:
			passed[i]=true
			snaps+=1
			if g.player.position.distance_to(light.position)<10.:
				g.sound.at("lockstep",light.position,-16.27,.731+.113*i,4.15)
		power[i]=move_toward(power[i],.0 if passed[i] else 1.,dt*(1.21 if g.opts.reduced else 3.927))
		var glow:float=smoothstep(.0,1.,power[i])
		var minimum:=.407 if g.opts.reduced else .129
		var ahead:float=enemy_x-light.position.x
		var wash:=1.-.568*smoothstep(.45,2.31,ahead)*(1.-smoothstep(6.25,9.1,ahead))
		light.light_energy=light.get_meta("base")*lerpf(minimum,1.024,glow)*wash
		var bulb:StandardMaterial3D=g.room.hall_bulbs[i]
		bulb.emission_energy_multiplier=(3.76 if i%2==0 else 1.73)*glow*glow
		bulb.albedo_color=Color("3e3733").lerp(bulb.get_meta("idle"),glow)
	var lights:Dictionary=g.room.fixtures
	lights.hall_end.light_energy=lights.hall_end.get_meta("base")*(.14+.86*power[3])
	lights.hall_start.light_energy=lights.hall_start.get_meta("base")*1.44
	lights.records_lamp.light_energy=lights.records_lamp.get_meta("base")*1.857
	lights.secret.light_energy=lights.secret.get_meta("base")*2.379

func tick(g,dt:float)->void:
	if not active or not g.entity.active():return
	var actor=g.entity.main
	elapsed+=dt
	if not studio:passage(g,dt)
	var p:Vector3=actor.global_position
	var visible:float=(1.-smoothstep(-2.48,-.51,p.z)) if studio else smoothstep(5.86,8.114,p.x)
	visible*=smoothstep(.354,.848,elapsed)
	if not actor.visible:visible=.0
	projector.visible=visible>.001
	if projector.visible:
		if studio:
			# Throw the moving hand onto plaster, to the left of the opening.
			projector.global_position=Vector3(-.506,1.86,-6.91)
			projector.look_at(Vector3(3.93,1.424,-.04))
		else:
			projector.global_position=p+Vector3(1.287,2.477,.0)
			projector.look_at(p+Vector3(-4.381,.026,.0))
		projector.light_energy=visible*(5.271 if studio else 13.463)
	var fill:=smoothstep(.0,1.12,elapsed)
	route.visible=g.player.position.distance_squared_to(route.position)<98.
	route.light_energy=fill*3.89
	var lights:Dictionary=g.room.fixtures
	for id in ["lab_sign","return","lab_gate"]:
		lights[id].light_energy=lights[id].get_meta("base")*(1.+1.13*fill)
	lights.safelight.light_energy=lights.safelight.get_meta("base")*(1.47+.313*fill)
	var spill:float=.231 if not studio else .427-.19*g.entity.fear
	for key in ["studio_top","studio_fill","neon_west","shopname","photos"]:
		lights[key].light_energy=lights[key].get_meta("base")*spill
	if studio:
		lights.studio_key.light_energy=lights.studio_key.get_meta("base")*lerpf(.45,.178,visible)
		lights.studio_rim.light_energy=lights.studio_rim.get_meta("base")*.82
		lights.camera_rim.light_energy=lights.camera_rim.get_meta("base")*.58

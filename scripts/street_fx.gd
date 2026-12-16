extends "res://scripts/street_model.gd"
var age:=.0
var reflection_delay:=.0
var dawn:=.0
var bolt:=.0
var surge:=.0
var shadow_person:=.0
var gate_raise:=.0
var level:=-1
var motor:=.0

func outdoor(rig,entering:bool)->void:
	var env:Environment=rig.env
	env.background_color=Color("305667") if entering else Color("0b1113")
	env.ambient_light_color=Color("84a5b0") if entering else Color("94b2b9")
	env.fog_light_color=Color("437283") if entering else Color("7a9b9e")
	env.volumetric_fog_albedo=Color("90b6c4") if entering else Color("afb4a9")
	env.glow_intensity=.904 if entering else .63
	env.volumetric_fog_length=29. if entering else 21.
	env.volumetric_fog_ambient_inject=.117 if entering else .03
	env.tonemap_exposure=1.241 if entering else 1.16
	if not entering:
		rig.options(rig.quality,get_viewport().scaling_3d_scale)
		if water_view:
			water_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	visible=entering

func draw_lane(dt:float,cam:Camera3D,rig,calm:=false)->void:
	age+=dt
	var env:Environment=rig.env
	env.background_color=Color("223844").lerp(Color("cdb397"),dawn)
	env.fog_light_color=Color("5a8da0").lerp(Color("ffe0b3"),dawn)
	env.fog_light_energy=.57+bolt*.717+dawn*.43
	env.fog_density=.031 if rig.quality>1 else .037
	env.volumetric_fog_density=.043+bolt*.018
	env.volumetric_fog_ambient_inject=.117
	env.ambient_light_energy=.551+bolt*.617+dawn*.713
	env.ambient_light_color=Color("8aaeb9").lerp(Color("ebca9c"),dawn)
	if rig.quality!=level:
		level=rig.quality
		paving.set_shader_parameter("simple",level==0)
		for l in lamps:
			l.shadow_enabled=level>=1 and l.get_meta("shadow") and (level>=2 or str(l.name) in ["bike_light","front_gate","streetlamp0"])
		if rain_node:
			rain_node.multimesh.visible_instance_count=[1992,3200,4856,5500][level]
	if weather:
		weather.set_shader_parameter("age",age)
		weather.set_shader_parameter("wind",.573+.272*sin(age*.54))
		weather.set_shader_parameter("bolt",bolt)
		weather.set_shader_parameter("intensity",(1.-dawn)*(.59 if calm else 1.))
	paving.set_shader_parameter("age",age)
	paving.set_shader_parameter("dawn",dawn)
	paving.set_shader_parameter("shower",1.-dawn)
	shopglass.set_shader_parameter("age",age)
	shopglass.set_shader_parameter("dawn",dawn)
	shopglass.set_shader_parameter("silhouette",shadow_person)
	shopglass.set_shader_parameter("glow",.718+.45*shadow_person+.24*sin(age*1.4))
	var blink:=fposmod(age+.98,7.77)
	var bad:=.183 if not calm and ((blink>4.886 and blink<4.946) or (blink>5.066 and blink<5.17)) else 1.
	bad*=1.-surge*.91
	var bulb:=bad*(.936+.042*sin(age*45.7)+.019*cos(88.1*age))
	lib.cache["@alley_neon"].set_shader_parameter("self_lit",3.788*bulb)
	lib.cache.key_glint.emission_energy_multiplier=2.781+2.223*sin(5.63*age)
	for j in hanging_lights.size():
		hanging_lights[j].rotation.z=.117*sin(age*1.687+j*4.)+.054*sin(age*2.73+j)
	fixtures.sheetflash.light_energy=bolt*34.
	fixtures.dawn.light_energy=dawn*41.
	for key in ["box_studio","back_studio","entrance","display","front_gate"]:
		var l:Light3D=fixtures[key]
		l.light_energy=l.get_meta("base")*bulb
	groups.street_shutter.position.y=gate_raise*2.677
	if sim:
		return
	reflection_delay-=dt
	var source:Vector2i=get_viewport().size
	var desired:=Vector2i(Vector2(source)*minf(1.,float([294,408,634,924][level])/source.x))
	desired.x=maxi(64,desired.x)
	desired.y=maxi(42,desired.y)
	if water_view.size!=desired:
		water_view.size=desired
		reflection_delay=0.
	if reflection_delay<=.0:
		reflection_delay=[.117,.049,.025,.0][level]
		var flip:=Vector3(1.,-1.,1.)
		var b:Basis=cam.global_basis
		surface_cam.global_transform=Transform3D(Basis(b.x*flip,-b.y*flip,b.z*flip),cam.global_position*flip)
		surface_cam.fov=cam.fov
		water_view.render_target_update_mode=SubViewport.UPDATE_ONCE

extends "res://tests/family_negatives.gd"
## The photograph the smile was cut from. Jianguo is holding the camera,
## not in the frame. Keep the smile inside the second registration window.
const Sitting=preload("res://scripts/film37/original.gd")

func go()->void:
	opts=Array(OS.get_cmdline_user_args())
	g=Main.new()
	g.testing=true
	g.sandbox="archive_art"
	root.add_child(g)
	g.frozen=true
	g.clean_transients()
	g.ui.hide()
	g.opts.quality=3
	g.opts.resolution=1.
	g.apply_settings()
	g.title_mode=false
	g.screen_mode("play")
	cam=g.player.head
	cam.cull_mask=1
	g.player.viewmodel.hide()
	g.player.fill.hide()
	var stage:=Sitting.new()
	g.view.add_child(stage)
	g.room.show()
	g.room.sync(g.P.TAPE,0,{},true)
	stage.build(g.room)
	stage.capture("missing")
	camera(Vector3(1.355,1.386,-3.431),Vector3(1.372,1.283,-5.351),24.5)
	g.room.play(.06,cam,.0,.0,true)
	g.room.groups.veil.hide()
	stage.groups.Markers.hide()
	var mother=stage.family[0]
	var ning=stage.family[1]
	mother.rotation.y=.25
	mother.seat(.662,Vector3(-.021,.013,-.077),Vector3(-.048,.006,-.027),.0)
	mother.face_light(.0,.641,.035)
	ning.position=Vector3(1.55,.013,-5.313)
	ning.rotation.y=-.177
	ning.scale=Vector3.ONE*.947
	ning.seat(.774,Vector3(-.019,.047,.068),Vector3(-.013,.15,.089),.0,.0,1.)
	ning.face_light(.0,.596,.052)
	ning.hold(0,mother.head.to_global(Vector3(.069,.232,.079)),Vector3(-.065,-1.094,.016))
	mother.hold(1,ning.near_shoulder(0)-Vector3(.0,.269,-.068),Vector3(.135,.781,.232))
	var toy=preload("res://scripts/film37/yard_props.gd").new()
	stage.add_child(toy)
	toy.start(g.room.lib)
	toy.begin("PaperFlower")
	toy.pinwheel()
	toy.finish()
	toy.groups.Spinner.rotation.z=-.303
	toy.position=Vector3(1.741,1.236,-5.146)
	toy.rotation.y=-.244
	toy.scale=Vector3.ONE*.293
	var handle:Vector3=toy.to_global(Vector3(.112,-.648,-.04))
	ning.hold(1,handle+Vector3(.041,.003,-.016),Vector3(.281,-1.368,-1.562))
	ning.hands[1].hide()
	grip(stage,handle)
	var grade:=ColorRect.new()
	var layer:=CanvasLayer.new()
	g.view.add_child(layer)
	layer.add_child(grade)
	grade.size=g.view.size
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://shaders/trial_print.gdshader")
	mat.set_shader_parameter("shake",.0)
	grade.material=mat
	await photograph("summer")
	g.leave()

func grip(stage,at:Vector3)->void:
	var skin:=Color("ce9670")
	stage.begin("Fingers",at,Vector3(.0,-.128,.179))
	stage.ell("skin37",Vector3(.019,.0,-.013),Vector3(.04,.036,.023),skin,18,11)
	for i in 4:
		var y:=.024-.017*i
		var width:float=.029-.004*absf(i-1.3)
		var line:=[Vector3(.009,y,-.019),Vector3(-width,y,-.016),Vector3(-.024,y-.003,.012),Vector3(.002,y-.003,.017)]
		for k in 3:
			stage.ell("skin37",line[k+1],Vector3.ONE*.0083,skin,10,6)
			stage.tube("skin37",line[k],line[k+1],.0091,skin,10,.008)
	var knuckle:=Vector3(.029,.024,.012)
	stage.tube("skin37",Vector3(.041,.0,-.019),knuckle,.015,skin,12,.012)
	stage.ell("skin37",knuckle,Vector3.ONE*.013,skin)
	stage.tube("skin37",knuckle,Vector3(-.002,.008,.027),.013,skin,12,.009)
	stage.finish()

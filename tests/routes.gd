extends SceneTree
const World=preload("res://scripts/world.gd")
const Player=preload("res://scripts/player.gd")
const Story=preload("res://scripts/story.gd")
const P=Story.Step

var scene
var who
var failures:=0
var checks:=0

func _initialize()->void:
	run.call_deferred()

func validate(yes:bool,message:String)->void:
	checks+=1
	if not yes:
		failures+=1
		push_error("FAILED  "+message)

func run()->void:
	scene=World.new()
	root.add_child(scene)
	scene.build(null,true)
	who=Player.new()
	root.add_child(who)
	who.setup(scene.lib)
	await physics_frame
	await physics_frame
	print("Build ",scene.init_time," ms  •  ",scene.stat_verts," vertices   ",scene.interactive.size()," foci")
	var points:={
		"start":Player.START,"counter":Vector3(-1.796,.012,4.33),"portrait":Vector3(2.882,.012,3.273),
		"lab":Vector3(-4.281,.012,-2.107),"clock":Vector3(4.023,.012,1.695),
		"studio":Vector3(1.712,.012,-2.557),"lock":Vector3(-.741,.012,-5.312),
		"tape":Vector3(-4.591,.012,-5.963),"mirror":Vector3(3.712,.012,-3.56),
		"hall":Vector3(9.144,.012,-3.607),"tv":Vector3(21.425,.012,-3.517),
		"bed":Vector3(20.526,.012,-2.576),"pillow":Vector3(20.46,.012,-2.521),
		"cabinet":Vector3(-.377,.012,-1.318),"shopcam":Vector3(.814,.012,-1.246),
		"final":Vector3(1.741,.012,-5.156)
	}
	for test in [[P.PHONE,"counter",true],[P.CAMERA,"portrait",true],[P.PORTRAIT,"lab",true],[P.FIRST_BATH,"studio",false],
		[P.CLOCK,"clock",true],[P.STUDIO,"studio",true],[P.SECOND_BATH,"lab",true],[P.LOCK,"lock",true],
		[P.LOCK,"tape",false],[P.TAPE,"tape",true],[P.HALL,"hall",true],[P.HALL,"tv",false],[P.TV,"tv",true],
		[P.THIRD_BATH,"bed",true],[P.LAST,"cabinet",true],[P.LAST,"shopcam",true],[P.TIMER,"final",true]]:
		scene.sync(test[0],0,{},true)
		var route:PackedVector3Array=scene.nav.path(points.start,points[test[1]])
		validate((not route.is_empty())==test[2],"route "+test[1])
		if test[2]:
			validate(route[-1].distance_to(points[test[1]])<.196,"clear target "+test[1])
		print("  ",test[1],"  ",route.size()," hops")
	for test in [[P.PHONE,"phone","counter"],[P.CAMERA,"camera","counter"],[P.PORTRAIT,"portrait","portrait"],
		[P.FIRST_BATH,"trays","lab"],[P.CLOCK,"clock","clock"],[P.LOCK,"records","lock"],
		[P.TAPE,"recorder","tape"],[P.LAST,"large_camera","shopcam"],[P.LAST,"token_flower","pillow"],
		[P.LAST,"token_spool","cabinet"]]:
		scene.sync(test[0],0,{},true)
		await physics_frame
		var eye:Vector3=points[test[2]]+Vector3.UP*1.588
		var target:Vector3=scene.interactive[test[1]].pos
		var hit=scene.nearest(eye,eye.direction_to(target))
		validate(hit==test[1],"look at "+test[1]+" found "+hit+" dist "+str(eye.distance_to(target)))
	for test in [[P.PORTRAIT,"portrait"],[P.STUDIO,"studio"],[P.TV,"tv"]]:
		scene.sync(test[0],0,{},true)
		await physics_frame
		var eye:Vector3=points[test[1]]+Vector3.UP*1.588
		var found=scene.focus_info(eye,eye.direction_to(scene.target_point()))
		validate(found.valid,"photo "+test[1]+" "+str(found))
	for n in 3:
		scene.sync(P.HALL,n,{},true)
		await physics_frame
		var goal:Vector3=scene.target_point()
		var eye:=Vector3(goal.x,1.59,-3.56)
		var found=scene.focus_info(eye,eye.direction_to(goal))
		validate(found.valid,"hall photo "+str(n)+" "+str(found))
	scene.sync(P.THIRD_BATH,3,{},true)
	await physics_frame
	for pair in [["tv","lab"],["studio","lab"],["shopcam","final"]]:
		var path:PackedVector3Array=scene.nav.path(points[pair[0]],points[pair[1]])
		print("  ",pair," ",path)
		validate(not path.is_empty(),str(pair))
	print(checks," assertions   ",failures," failures")
	quit(1 if failures else 0)

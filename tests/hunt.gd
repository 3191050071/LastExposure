extends SceneTree
const World=preload("res://scripts/world.gd")
const Player=preload("res://scripts/player.gd")
const Stalker=preload("res://scripts/stalker.gd")
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const DT:=1./60.
var world
var player
var ghost
var fails:=0
var checks:=0
var falls:=0
var max_drift:=0.
var escaped_count:=0
var caught_count:=0

func _initialize()->void:
	go.call_deferred()

func validate(yes:bool,txt:String)->void:
	checks+=1
	if not yes:
		fails+=1
		push_error("FAILED "+txt)

func wait_frames(count:int)->void:
	for j in count:
		await physics_frame
		player.walk(DT)
		player.animate(DT)
		ghost.tick(DT)

func warp(at:Vector3)->void:
	player.place(at+Vector3.UP*.021,at+Vector3.FORWARD*3.+Vector3.UP*1.586)
	player.test_move=Vector2.ZERO
	player.test_run=false
	await physics_frame

func play_step(value:int)->void:
	world.sync(value,3 if value>P.HALL else 0,{},true)
	ghost.sync(value,false)
	await physics_frame

func travel(target:Vector3,running:=true)->void:
	var route:PackedVector3Array=world.nav.path(player.position,target)
	var t:=0
	var stuck:=0
	var d:=100.
	if route.is_empty():
		validate(false,"no route to "+str(target))
		return
	player.test_run=running
	while not route.is_empty() and t<1100 and stuck<45:
		var next:=route[0]
		next.y=player.position.y
		var diff:Vector3=next-player.position
		var length:=diff.length()
		if length<.076:
			route.remove_at(0)
			d=100.
			continue
		if length>d-.001:
			stuck+=1
		else:
			stuck=0
		d=length
		if player.position.y<-.2:
			falls+=1
			break
		player.rotation.y=0.
		player.yaw=0.
		player.test_move=Vector2(diff.x,diff.z).normalized()*clampf(length*4.1,.116,1.)
		await wait_frames(1)
		t+=1
		if ghost.state==Stalker.Mode.CAUGHT:
			break
	player.test_move=Vector2.ZERO
	await wait_frames(12)
	print("walk to ",target," at ",player.position,"  ",snappedf(t*DT,.01)," s   stalker ",ghost.state)
	validate(player.position.distance_to(target)<.328,"unreachable "+str(target)+" player "+str(player.position)+" next "+str(route))

func go()->void:
	world=World.new()
	root.add_child(world)
	world.build(null,true)
	player=Player.new()
	root.add_child(player)
	player.setup(world.lib)
	player.camera_owned=true
	player.free=true
	player.test_keys=true
	ghost=Stalker.new()
	root.add_child(ghost)
	ghost.setup(world,player)
	ghost.escaped.connect(func():escaped_count+=1)
	ghost.caught.connect(func():caught_count+=1)
	await play_step(P.PORTRAIT)
	await wait_frames(4)
	await travel(Vector3(-1.136,0.,4.272),false)
	await travel(Vector3(-2.686,0.,4.272),false)
	await travel(Vector3(2.672,0.,3.866),false)
	await travel(Vector3(-4.251,0.,-2.108))
	await play_step(P.CLOCK)
	await travel(Vector3(4.179,0.,1.67))
	await play_step(P.STUDIO)
	await travel(Story.BRASS_X)
	await play_step(P.SECOND_BATH)
	await wait_frames(60)
	player.face(ghost.main.position+Vector3.UP*1.33)
	await wait_frames(2)
	validate(ghost.can_stun(),"can aim defensive flash")
	validate(ghost.repel(),"flash stalls the first pursuit")
	validate(not ghost.repel(),"no repeated stun")
	await travel(Vector3(-4.251,0.,-2.108))
	validate(escaped_count==1,"escaped the first time")
	await play_step(P.LOCK)
	await travel(Vector3(-.824,0.,-5.366))
	await play_step(P.TAPE)
	await travel(Vector3(-4.276,0.,-5.843))
	await play_step(P.HALL)
	await travel(Vector3(3.452,0.,-3.498))
	await travel(Vector3(16.351,0.,-3.685))
	await play_step(P.TV)
	await travel(Vector3(21.373,0.,-3.584))
	await travel(Vector3(20.573,0.,-2.516))
	await travel(Vector3(21.772,0.,-5.21))
	await travel(Vector3(21.201,0.,-3.553))
	await play_step(P.THIRD_BATH)
	await travel(Vector3(-4.251,0.,-2.108))
	validate(escaped_count==2,"second escape")
	await play_step(P.LAST)
	await travel(Vector3(.877,0.,-1.108))
	await travel(Vector3(1.721,0.,-5.095))
	validate(falls==0,"fell through stage")
	# No intervention means a catch, including if the hero hides behind a corner.
	for combo in [[P.SECOND_BATH,Vector3(-.077,0.,2.527)],[P.THIRD_BATH,Vector3(-4.674,0.,1.35)]]:
		await warp(combo[1])
		await play_step(combo[0])
		var start:=caught_count
		for i in 1200:
			await wait_frames(1)
			if caught_count>start:
				break
		validate(caught_count>start,"pathfind and catch hidden player "+str(combo[1])+" stuck "+str(ghost.main.position))
		print("catch ",ghost.main.position," after ",snappedf(ghost.clock,.01)," s")
	print(checks," checks, ",fails," errors")
	quit(1 if fails>0 else 0)

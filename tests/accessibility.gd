extends SceneTree
## Sample the reachable, unblocked area from which the player can actually use
## each hotspot. Run after changing furniture, collision or interaction radii.
const World=preload("res://scripts/world.gd")
const Player=preload("res://scripts/player.gd")
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const STATES={
	"phone":P.PHONE,"camera":P.CAMERA,"clock":P.CLOCK,"trays":P.FIRST_BATH,
	"large_camera":P.LAST,"portrait":P.PORTRAIT,"studio":P.CLOCK,
	"records":P.LOCK,"recorder":P.TAPE,"mirror":P.STUDIO,"secret":P.LOCK,
	"index0":P.LOCK,"index1":P.LOCK,"index2":P.LOCK,"home":P.HALL,"tv":P.TV
}
var scene
var failures:=0
var probes:=0

func _initialize()->void:
	run.call_deferred()

func run()->void:
	scene=World.new()
	root.add_child(scene)
	scene.build(null,true)
	await physics_frame
	for key in scene.interactive:
		var phase:int=STATES.get(key,P.LAST)
		scene.sync(phase,3 if phase>=P.TV else 0,{},true)
		await physics_frame
		var h:Dictionary=scene.interactive[key]
		var p:Vector3=h.pos
		var hits:=0
		var ideal:=Vector3.ZERO
		var best:=INF
		for j in range(-13,14):
			for i in range(-13,14):
				var foot:=Vector3(p.x+i*.15625,.01,p.z+j*.15625)
				var eye:=foot+Vector3.UP*Player.HEIGHT
				if eye.distance_to(p)>h.reach or absf(eye.direction_to(p).y)>.977:
					continue
				var u:=Vector2(foot.x,foot.z)
				if not scene.nav.visible(u,u) or not scene.nav.clear(Vector2i(((u-scene.nav.LO)/scene.nav.UNIT).round())):
					continue
				var dir:=eye.direction_to(p)
				probes+=1
				if scene.nearest(eye,dir)!=key:
					continue
				var value:=absf(1.29-eye.distance_to(p))+absf(foot.x-p.x)*.01
				if value<best:
					if scene.nav.path(Player.START,foot).is_empty():
						continue
					best=value
					ideal=foot
				hits+=1
		var ok:=hits>10 and best<INF
		print("%s %18s %4d spots   %.2f m²    ideal "%["ok" if ok else "FAIL",key,hits,float(hits)*.15625*.15625],ideal," target ",p)
		if not ok:
			failures+=1
	print(scene.interactive.size()," interactions, ",probes," samples, ",failures," failures.")
	quit(1 if failures else 0)

extends SceneTree
## Stand at each real map endpoint and test the camera or interaction ray.
const Game=preload("res://scripts/game.gd")
const Story=Game.Story
const P=Story.Step
var g
var checks:=0
var fails:=0

func _initialize()->void:
	go.call_deferred()

func expect(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		fails+=1
		push_error("ITINERARY %d/%d "%[g.phase,g.flowers]+label)

func snap(id:String)->void:
	if g.headless:return
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.save_png("res://captures/nav_"+id+".png")

func go()->void:
	g=Game.new()
	g.testing=true
	g.sandbox="itinerary" if DisplayServer.get_name()=="headless" else "itinerary_render"
	root.add_child(g)
	g.title_mode=false
	g.opts.assist=false
	g.transition=.0
	g.screen_mode("play")
	for step in P.TIMER+1:
		for n in (3 if step==P.HALL else 1):
			g.phase=step
			g.flowers=n if step<=P.HALL else 3
			g.room.sync(step,g.flowers,{},true)
			g.entity.sync(step)
			var a:Array=g.anchor()
			g.player.place(a[0],a[1])
			g.current_zone=Story.room(a[0])
			g.directions.clear()
			g.open_album(3)
			await physics_frame
			await process_frame
			var d=g.directions
			d.trace()
			expect(d.drawing==g.entity.active(),"automatic chase")
			if not d.drawing:g.prompt_hint()
			expect(d.drawing,"manual")
			var requests:int=d.choices
			d.trace()
			expect(d.choices==requests,"cache")
			expect(d.route.size()>=2,"path")
			if d.route.size()<2:continue
			var foot:Vector3=d.route[-1]+.011*Vector3.UP
			var eye:=foot+Vector3.UP*Game.Player.HEIGHT
			expect(foot.distance_to(d.destination)<.34,"reached "+str(foot))
			if step in [P.PORTRAIT,P.STUDIO,P.HALL,P.TV,P.MIRROR]:
				var data:Dictionary=g.room.focus_info(eye,eye.direction_to(g.room.target_point()))
				expect(data.valid,"finder "+str(data.message))
			elif step==P.TIMER:
				g.player.place(foot,Story.TARGETS[1])
				expect(g.in_place(),"between chairs")
			else:
				var key:String=Story.active_keys(step)[0]
				var looked:String=g.room.nearest(eye,eye.direction_to(g.room.interactive[key].pos))
				expect(looked==key,"expected "+key+" got "+looked)
			if step==P.THIRD_BATH:await snap("escape")
			if step==P.LAST:await snap("collect")
			if step==P.HALL and n==0:await snap("hall")
			g.execute("trace")
			expect(not d.drawing and d.route.is_empty(),"turn off")
			g.back()
	g.opts.assist=true
	g.directions.clear()
	g.open_album(3)
	expect(g.directions.drawing,"assist")
	g.back()
	g.opts.assist=false
	g.directions.clear()
	g.hint_time=.0
	g.prompt_hint()
	g.prompt_hint()
	g.open_album(3)
	expect(g.directions.drawing,"second hint")
	print("ITINERARY ",checks," checks / ",fails," failures")
	g.leave(1 if fails else 0)

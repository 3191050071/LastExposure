extends SceneTree
const Game=preload("res://scripts/game.gd")
const Lane=preload("res://scripts/street_fx.gd")
var g
var road
var args:PackedStringArray

func _initialize()->void:
	go.call_deferred()

func go()->void:
	args=OS.get_cmdline_user_args()
	g=Game.new()
	g.testing=true
	g.sandbox="lanescape"
	root.add_child(g)
	g.frozen=true
	g.title_mode=false
	g.room.visible=false
	g.ui.visible=false
	g.transition=.0
	g.opts.quality=0 if "lite" in args else 2
	g.apply_settings()
	for key in g.room.groups:
		g.room.groups[key].visible=false
	var start:=Time.get_ticks_msec()
	road=Lane.new()
	g.view.add_child(road)
	road.create(g.room.lib,false)
	road.outdoor(g.rig,true)
	print("STREET GEOMETRY ",road.stat_verts," vertices / ",road.stat_draws," draws / ",Time.get_ticks_msec()-start," ms")
	g.screen_mode("play")
	g.player.camera_owned=false
	var cam:=g.player.head as Camera3D
	for shot in [
		["start",road.ALLEY_START+Vector3.UP*1.587,road.ALLEY_VIEW,65.],
		["wide",Vector3(-6.82,1.699,5.142),Vector3(-.182,1.846,1.012),63.],
		["gate",Vector3(.522,1.587,5.933),Vector3(.34,1.941,.442),59.],
		["glass",Vector3(-2.19,1.57,3.679),Vector3(-1.971,1.468,.349),61.],
		["door",Vector3(2.96,1.588,2.45),road.DOOR_CENTER,67.],
		["repair",Vector3(3.181,1.587,3.482),Vector3(6.87,1.258,.481),65.],
		["key",Vector3(7.04,1.589,2.57),Vector3(7.32,.859,1.123),57.],
		["back",Vector3(9.48,1.607,1.892),Vector3(-.011,1.857,3.145),61.],
		["other",Vector3(-4.993,1.583,2.107),Vector3(2.12,1.761,7.893),65.],
		["rain",Vector3(-7.022,.391,4.435),Vector3(-1.425,2.14,1.316),58.],
		["dawn",Vector3(-6.542,1.543,5.982),Vector3(-.12,1.883,.133),63.]]:
		if shot[0] not in args and "all" not in args:
			continue
		road.shadow_person=1. if shot[0]=="glass" else .0
		road.dawn=1. if shot[0]=="dawn" else .0
		cam.global_position=road.ROAD_ORIGIN+shot[1]
		cam.look_at(road.ROAD_ORIGIN+shot[2])
		cam.fov=shot[3]
		for j in 23:
			g.elapsed+=1./60.
			g.film_tick(1./60.)
			road.draw_lane(1./60.,cam,g.rig)
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://captures/lane_"+shot[0]+".png")
		print(shot[0]," calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	g.leave()

extends SceneTree
const Game=preload("res://scripts/game.gd")
const P=Game.P
const S=Game.Story
var g
var targets:PackedStringArray
var fail:=0

func _initialize()->void:
	go.call_deferred()

func wait_for(seconds:float)->void:
	var to:float=g.elapsed+seconds
	while g.elapsed<to:
		await process_frame

func snap(id:String,extra:=0.)->void:
	if extra>0.:
		await wait_for(extra)
	if "all" in targets or id in targets or id.split("_")[0] in targets:
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		img.save_png("res://captures/v_"+id+".png")
		print(id,"  ",g.mode," ",g.focus_data.get("message","")," focus ",snappedf(g.focus_level,.01))

func init(s:int,pos:Vector3,look:Vector3)->void:
	g.clean_transients()
	g.phase=s
	g.flowers=3 if s>P.HALL else 0
	g.exposures=[]
	for threshold in [P.FIRST_BATH,P.SECOND_BATH,P.THIRD_BATH]:
		if s>=threshold:
			g.exposures.append("")
	g.notes={}
	g.room.sync(s,g.flowers,g.notes,true)
	g.entity.sync(s)
	g.player.camera_owned=s>=P.PORTRAIT
	g.player.place(pos+Vector3.UP*.019,look)
	g.player.set_aim(false,true)
	g.current_zone=S.room(pos)
	g.screen_mode("play")
	g.transition=0.
	await wait_for(.214)

func wants(starts:String)->bool:
	if "all" in targets:
		return true
	for arg in targets:
		if arg.begins_with(starts):
			return true
	return false

func go()->void:
	targets=OS.get_cmdline_user_args()
	g=Game.new()
	g.testing=true
	g.sandbox="specials"
	root.add_child(g)
	g.new_session()
	g.enter_shop()
	if wants("negative"):
		await init(P.PORTRAIT,g.FIRST_FLOOR,S.TARGETS[0])
		await snap("negative_normal",.44)
		g.aim(true)
		await snap("negative_finder",.639)
		g.player.lit=true
		await snap("negative_torch",.309)
		g.shutter()
		g.photo_id=0
		g.screen_mode("photo","back")
		await snap("negative_card",.7)
	if wants("phone"):
		await init(P.PHONE,Vector3(-1.18,.0,4.363),g.room.interactive.phone.pos)
		await snap("phone",.114)
		g.activate("phone")
		await snap("phone_lift",.366)
		await snap("phone_ear",.911)
		g.next_line(true)
		await snap("phone_rest",.624)
	if wants("mirror"):
		await init(P.MIRROR,Vector3(2.176,.0,-3.596),S.HAND_PRINT)
		await snap("mirror",.373)
		g.aim(true)
		await snap("mirror_1",.891)
		await snap("mirror_2",1.137)
		await snap("mirror_3",.712)
		g.shutter()
		await snap("mirror_open",.622)
		await snap("mirror_after",1.672)
		await init(P.MIRROR,Vector3(3.415,.0,-2.735),S.HAND_PRINT)
		g.aim(true)
		await snap("mirror_side",2.71)
		g.opts.quality=0
		g.apply_settings()
		await snap("mirror_low",.447)
		g.opts.quality=2
		g.apply_settings()
	if wants("tv"):
		await init(P.TUNING,Vector3(22.21,0.,-3.549),S.TARGETS[2])
		g.activate("tv")
		await snap("tv_feed",.761)
		await snap("tv_feed2",1.758)
		g.turn_wheel(2,0)
		await snap("tv_test",.447)
		g.turn_wheel(3,0)
		await snap("tv_bad",.586)
		g.turn_wheel(5,1)
		await snap("tv_ok",.857)
		g.submit_lock()
		await snap("tv_reveal",1.017)
	g.leave(fail)

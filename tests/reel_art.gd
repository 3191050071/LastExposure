extends SceneTree
## Offline negatives for the double enlarger and optical masks for the painted sky.
## .\tools\preview.ps1 -Script reel_art -Shots print -Size 1280x960
const Game=preload("res://scripts/game.gd")
const Kit=preload("res://scripts/studio.gd")
var g
var export_art:=false

func _initialize()->void:
	go.call_deferred()

func expose(key:String,frames:=10,mask:=false)->void:
	for tick in frames:
		await RenderingServer.frame_post_draw
	var image:Image=g.view.get_texture().get_image()
	if mask:
		var side:=image.get_height()
		image=image.get_region(Rect2i((image.get_width()-side)/2,0,side,side))
		image.resize(512,512,Image.INTERPOLATE_LANCZOS)
		image.convert(Image.FORMAT_L8)
	else:
		image.convert(Image.FORMAT_RGB8)
	image.save_png("res://captures/"+key+".png")
	if export_art:
		assert(image.save_png("res://art/prints/"+key+".png")==OK)
	print("PRINT ",key," ",image.get_size())

func go()->void:
	export_art="print" in OS.get_cmdline_user_args()
	g=Game.new()
	g.testing=true
	g.sandbox="reel_art"
	root.add_child(g)
	g.frozen=true
	g.clean_transients()
	g.ui.visible=false
	g.opts.quality=2
	g.opts.resolution=1.
	g.apply_settings()
	g.title_mode=false
	g.room.sync(g.P.TAPE,0,{},true)
	g.screen_mode("play")
	var cam:Camera3D=g.player.head
	cam.global_position=Vector3(-3.20,1.425,-2.669)
	cam.look_at(Vector3(-2.927,1.024,-3.336))
	cam.fov=32.
	var mount=preload("res://scripts/film37/props.gd").new()
	g.view.add_child(mount)
	mount.start(g.room.lib)
	mount.pins()
	mount.release_unit()
	var part:Node3D=mount.groups.timer
	var key:=SpotLight3D.new()
	g.room.add_child(key)
	key.position=Vector3(-2.635,1.766,-2.9)
	key.light_energy=3.03
	key.light_color=Color("ffdda4")
	key.spot_angle=40.
	key.shadow_enabled=true
	key.look_at(part.global_position)
	g.room.play(.001,cam,.0,.0,false)
	for l in g.room.lamps:
		l.light_energy*=.145
	await expose("r37_timer",24)
	part.visible=false
	await expose("r37_desk",18)
	var plain:=Environment.new()
	plain.background_mode=Environment.BG_COLOR
	plain.background_color=Color.BLACK
	cam.environment=plain
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=2.47
	cam.cull_mask=1
	cam.global_position=Vector3(37.,1.145,4.1)
	cam.global_rotation=Vector3.ZERO
	var white:=StandardMaterial3D.new()
	white.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	white.cull_mode=BaseMaterial3D.CULL_DISABLED
	var seat=Kit.new()
	g.view.add_child(seat)
	seat.start(g.room.lib)
	seat.begin("Chair")
	seat.chair(Vector3.ZERO)
	seat.finish()
	var model=Kit.new()
	g.view.add_child(model)
	model.start(g.room.lib)
	model.begin("Stand")
	model.stand_camera(Vector3.ZERO,.5)
	model.finish()
	for subject in [seat,model,g.entity.witness]:
		subject.position=Vector3(37.,0.,0.)
		subject.visible=true
		subject.rotation.y=.26
		for child:MeshInstance3D in subject.find_children("*","MeshInstance3D",true,false):
			child.material_override=white
		await expose("r37_"+("seat" if subject==seat else ("stand" if subject==model else "shape")),5,true)
		subject.visible=false
	g.title_mode=true
	g.leave()

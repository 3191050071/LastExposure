extends Node3D
## A latent second exposure. Its lens and the protagonist are never drawn by
## the player's view. One additional render, only on the three story shots.
const Actor=preload("res://scripts/photographer.gd")
const Figure=preload("res://scripts/figure.gd")
const Film=preload("res://shaders/residue.gdshader")
const Story=preload("res://scripts/story.gd")
const LABELS=["相纸粘在了一起。","我记得肩膀上凉了一下。","她一直贴着我的耳朵。"]
const WRITING=[
	"按下快门以后，隔了半秒，身后也响了一声。\n\n照片里这个背影，穿着我今天出门时的衣服。",
	"我数了一遍。\n\n右手按快门，左手托镜头。\n\n那扶着我肩膀的，是谁的手？",
	"我把相机放下来，屏幕里还是雪花。\n\n她说，往边上挪一点吧。\n这回给我也留个位置。"]
var g
var lens:Camera3D
var still:SubViewport
var coating:ShaderMaterial
var actor:Node3D
var subject
var visitor
var flash:OmniLight3D
var made:=false
var busy:=false
var echo_at:=.0
var last_place:=Vector3.ZERO
var selected:Texture2D
var staged:Texture2D
var latest:=-1
var wet:MeshInstance3D
var emulsion:StandardMaterial3D
var showing:=false

func setup(game)->void:
	g=game
	name="OtherSide"
	if g.headless:return
	# Reveal the topmost print in the physical tray under the red lamp, too.
	var mount:Node3D=g.room.groups.wet_paper
	wet=MeshInstance3D.new()
	var plane:=QuadMesh.new()
	plane.size=Vector2(.404,.2693)
	emulsion=StandardMaterial3D.new()
	emulsion.roughness=.381
	emulsion.metallic=.067
	emulsion.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	plane.material=emulsion
	wet.mesh=plane
	wet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wet.rotation.x=-PI*.5
	wet.position=Vector3.UP*.002
	mount.add_child(wet)
	wet.visible=false

func build()->void:
	if made:return
	made=true
	actor=Node3D.new()
	add_child(actor)
	actor.name="RightBehindYou"
	subject=Actor.new()
	actor.add_child(subject)
	subject.setup(g.room.lib)
	visitor=Figure.new()
	actor.add_child(visitor)
	visitor.build(g.room.lib,32)
	visitor.plate.set_shader_parameter("print_light",.427)
	flash=OmniLight3D.new()
	actor.add_child(flash)
	flash.light_color=Color("e5eee9")
	flash.light_cull_mask=32
	flash.omni_range=3.49
	flash.omni_attenuation=1.081
	flash.light_volumetric_fog_energy=.0
	flash.shadow_enabled=false
	actor.visible=false
	still=SubViewport.new()
	still.name="LatentImage"
	still.size=Vector2i(1080,720)
	still.gui_disable_input=true
	still.positional_shadow_atlas_size=0
	still.render_target_update_mode=SubViewport.UPDATE_DISABLED
	if RenderingServer.get_current_rendering_method()!="gl_compatibility":
		still.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	add_child(still)
	lens=Camera3D.new()
	still.add_child(lens)
	lens.current=true
	lens.cull_mask=1|32
	lens.far=28.
	var coat:=ColorRect.new()
	coat.size=still.size
	still.add_child(coat)
	coating=ShaderMaterial.new()
	coating.shader=Film
	coat.material=coating

func reset()->void:
	echo_at=.0
	latest=-1
	showing=false
	staged=null
	selected=null
	if wet!=null:
		wet.visible=false
		emulsion.albedo_texture=null

func mount_print()->void:
	reset()
	if g.headless or g.title_mode or g.night.active or g.callback.active:
		return
	var count:int=g.exposures.size()-int(Story.bath(g.phase))
	if count<=0 or Story.bath(g.phase):return
	latest=count-1
	var key:String=g.store.other_name(g.exposures[latest])
	staged=g.store.photo(key)
	if staged==null:
		latest=-1
		return
	emulsion.albedo_texture=staged
	wet.visible=true

func open(index:int)->void:
	showing=false
	selected=null
	if index<g.exposures.size():
		selected=g.store.photo(g.store.other_name(g.exposures[index]))

func flip()->void:
	if g.mode!="photo" or selected==null:
		return
	showing=not showing
	g.mode_time=.0
	g.sound.paper()
	if showing and not g.from_album and g.once("double_"+str(g.photo_id)):
		g.sound.fx("breath2",-14.54,.751)
		g.sound.fx("tock",-15.716,.437)
	g.ui.queue_redraw()

func play(dt:float)->void:
	if echo_at>.0:
		echo_at-=dt
		if echo_at<=.0:
			g.sound.at("shutter",last_place,-14.19,.644,4.273)
			g.sound.describe("〔 身后，又响了一声快门 〕",2.831)
			g.room.flicker=.316 if not g.opts.reduced else .0

func place(index:int)->void:
	# Search both sides and several radii, preserving a clear ray to the
	# character. This handles oblique photographs next to solid furniture.
	var pivot:=Vector3(.0,1.437,.0)
	var shift:Vector3=[Vector3(.657,1.94,2.251),Vector3(-.518,1.77,1.282),Vector3(.126,1.531,.966)][index]
	var loc:=shift
	var clear:=false
	for distance:float in [1.,.84,.688,.531,.413]:
		for turned:float in [.0,.481,-.481,.856,-.856,1.214,-1.214]:
			var candidate:=pivot+((shift-pivot)*distance).rotated(Vector3.UP,turned)
			var eye:=actor.to_global(candidate)
			if g.room.line_open(actor.to_global(pivot),eye,.015) and g.room.line_open(actor.to_global(pivot+Vector3.UP*.159),eye,.013):
				loc=candidate
				clear=true
				break
		if clear:break
	lens.global_position=actor.to_global(loc)
	last_place=lens.global_position
	var distance:=pivot.distance_to(loc)
	lens.near=clampf(distance*.607,.061,maxf(.09,distance-.482))
	lens.fov=clampf([42.1,43.7,46.8][index]+(shift.distance_to(pivot)-distance)*14.,36.,67.)
	var target:Vector3=[Vector3(.251,1.269,-.56),Vector3(-.133,1.457,-.08),Vector3(-.129,1.524,.0)][index]
	lens.look_at(actor.to_global(target))
	lens.rotate_object_local(Vector3.BACK,[.037,-.052,.086][index])
	flash.position=loc*.62+Vector3(-.164,.793,.0)
	flash.light_energy=[1.014,.643,.416][index]

func expose(index:int,file:String)->void:
	if g.headless or busy or file.is_empty():
		return
	build()
	latest=-1
	staged=null
	wet.visible=false
	emulsion.albedo_texture=null
	busy=true
	actor.global_transform=g.player.global_transform
	actor.visible=true
	subject.configure(index,g.player.pitch,g.notes.has("token_flower"))
	visitor.visible=index==2
	if index==2:
		visitor.position=Vector3(-.292,.0,-.012)
		visitor.rotation.y=.22
		visitor.scale=Vector3.ONE*.915
		visitor.pose(.0,.0,.0,true)
		visitor.head.rotation.z=-.41
		visitor.head.rotation.x=.043
	place(index)
	echo_at=.569
	coating.set_shader_parameter("serial",float(index))
	still.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	actor.visible=false
	var frame:=still.get_texture().get_image()
	if frame!=null and not frame.is_empty():
		g.store.add_other(file,frame)
	busy=false

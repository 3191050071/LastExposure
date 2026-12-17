extends Node3D
## Runtime composition. Only the world passes through the film shader. Captures
## deliberately read the 3D viewport before exposing the film and drawing the HUD.
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const Store=preload("res://scripts/store.gd")
const World=preload("res://scripts/world.gd")
const Player=preload("res://scripts/player.gd")
const Entity=preload("res://scripts/stalker.gd")
const Rig=preload("res://scripts/lighting.gd")
const Sound=preload("res://scripts/audio.gd")
const Overlay=preload("res://scripts/interface.gd")
const Shift=preload("res://scripts/night.gd")
const Street=preload("res://scripts/street.gd")
const Interlude=preload("res://scripts/callback.gd")
const HiddenPlates=preload("res://scripts/echoes.gd")
const SecondLens=preload("res://scripts/inverse.gd")
const FallingPrints=preload("res://scripts/offcuts.gd")
const Finale=preload("res://scripts/finale.gd")
const Listening=preload("res://scripts/listening.gd")
const Enlarger=preload("res://scripts/enlarger.gd")
const Itinerary=preload("res://scripts/itinerary.gd")
const STOCK=preload("res://shaders/stock.gdshader")
const SHUTTER_DELAY=2.32
const IVORY=Color("f4eacf")
const AMBER=Color("e3be80")
const ALERT=Color("ff855e")
const COOL=Color("afe3cb")
const SCREENS=["title","settings","gallery","help","credits","pause","confirm","photo","album","info","zoom","end_choice","puzzle","ending","death","night_intro","night_order","night_map","night_end","street_map","street_note","memory_intro","memory_book","memory_end","contacts","deck","proof","work"]

var store=Store.new()
var room=World.new()
var player=Player.new()
var entity=Entity.new()
var sound=Sound.new()
var rig=Rig.new()
var ui=Overlay.new()
var night=Shift.new()
var street=Street.new()
var callback=Interlude.new()
var echoes=HiddenPlates.new()
var other=SecondLens.new()
var pieces=FallingPrints.new()
var outro=Finale.new()
var deck=Listening.new()
var press=Enlarger.new()
var directions=Itinerary.new()
var view:SubViewport
var screen:TextureRect
var stock:ShaderMaterial
var opts:Dictionary={}
var mode:="boot"
var ready_for_input:=false
var testing:=false
var sandbox:=""
var smoke:=false
var headless:=false
var low_spec:=false
var title_mode:=true
var elapsed:=0.
var playtime:=0.
var mode_time:=0.
var phase:=P.PHONE
var flowers:=0
var notes:Dictionary={}
var exposures:Array=[]
var snapshots:Array=[]
var visited:Dictionary={}
var one_shots:Dictionary={}
var current_zone:=0
var saved_sanctuary:=false
var changes:=0.
var elapsed_step:=0.
var autosave:=0.
var transition:=0.
var flash:=0.
var shut:=0.
var shock:=0.
var glare:=0.
var blackout:=0.
var title_disturbance:=0.
var rng:=RandomNumberGenerator.new()
var lightning_at:=0.
var bad_weather:=0.
var intro_total:=9.47
var intro_angle:=Vector3.ZERO
var line_target:=Transform3D()
var line_from:=Transform3D()
var lines:Array=[]
var line_index:=0
var line_elapsed:=0.
var reel:=false
var fade_line:=.0
var from_album:=false
var focused_once:=false
var interaction:=""
var focus_data:Dictionary={}
var focus_level:=0.
var cooldown:=0.
var countdown:=0.
var preview_time:=0.
var preview_tex:Texture2D
var preview_label:="随拍"
var zone_time:=0.
var notice_time:=0.
var notice:=""
var notice_color:=IVORY
var new_goal:=0.
var save_time:=0.
var hint_time:=0.
var hint_level:=0
var guide_time:=0.
var guide:=""
var page:=0
var info_key:=""
var photo_id:=0
var snapshot_id:=0
var settings_tab:=0
var settings_return:="title"
var confirm_key:=""
var confirm_return:="title"
var drag_bar:=""
var axis_lock:=false
var aim_lock:=false
var snap_lock:=false
var pad_active:=false
var last_pad:=-1
var wheel_id:=0
var dial:Array=[]
var puzzle_error:=0.
var show_answer:=false
var bath_wet:=0.
var bath_hold:=false
var develop_value:=0.
var bath_error:=""
var bath_recover:=0.
var bath_source:=""
var ending:=-1
var replay:=false
var death_from:=Transform3D()
var resized_to:=Vector2i.ZERO
var last_quality:=-1
var last_scale:=-1.
var prev_fullscreen:=false
var moon_timer:=0.
var stop_requested:=false
var clicks:=0
var scene_refresh:=0
var fps_preference:=0

func setup_stage()->void:
	var load_tick:=Time.get_ticks_msec()
	rng.randomize()
	fps_preference=Engine.max_fps
	var args:=OS.get_cmdline_user_args()
	headless=DisplayServer.get_name()=="headless"
	smoke="--verify" in args
	testing=testing or smoke or headless
	low_spec="--safe" in args
	if smoke:
		sandbox="installation_check"
	if testing and sandbox=="":
		sandbox="development"
	store.setup(sandbox)
	opts=store.prefs
	if low_spec:
		store.temporary_options={"quality":opts.quality,"resolution":opts.resolution,"fullscreen":opts.fullscreen}
		opts.quality=0
		opts.resolution=.75
		opts.fullscreen=false
	if not headless:
		get_window().min_size=Vector2i(800,450)
		get_window().title="留影  ·  Last Exposure"
	get_tree().auto_accept_quit=false
	view=SubViewport.new()
	view.name="DarkBox"
	view.own_world_3d=true
	view.audio_listener_enable_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.transparent_bg=false
	view.positional_shadow_atlas_size=4096
	view.gui_disable_input=true
	add_child(view)
	resize_film()
	get_viewport().size_changed.connect(resize_film)
	view.add_child(rig)
	rig.setup()
	room.name="YongAn"
	view.add_child(room)
	room.build(null,headless)
	player.name="Ning"
	view.add_child(player)
	player.setup(room.lib)
	player.test_keys=testing
	entity.name="Exposures"
	view.add_child(entity)
	entity.setup(room,player)
	view.add_child(echoes)
	echoes.setup(self)
	view.add_child(other)
	other.setup(self)
	view.add_child(pieces)
	pieces.setup(self)
	view.add_child(outro)
	outro.setup(self)
	sound.name="Soundstage"
	view.add_child(sound)
	sound.setup()
	deck.setup(self)
	press.setup(self)
	directions.setup(self)
	player.footstep.connect(func(loud):sound.foot(player.position,loud,street.active))
	player.light_clicked.connect(func(on):sound.fx("torch",-14.5,1.076 if on else .918))
	entity.step.connect(sound.ghost_step)
	entity.scream.connect(sound.scream)
	entity.stunned.connect(blinded)
	entity.seen.connect(glimpse)
	screen=TextureRect.new()
	screen.name="Emulsion"
	screen.texture=view.get_texture()
	screen.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	screen.stretch_mode=TextureRect.STRETCH_SCALE
	screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stock=ShaderMaterial.new()
	stock.shader=STOCK
	screen.material=stock
	ui.name="Interface"
	add_child(ui)
	ui.setup(self)
	ui.make_bath()
	night.setup(self)
	view.add_child(street)
	street.setup(self)
	callback.setup(self)
	# Construct the heavier rigs behind the boot splash. At runtime they only
	# need to be placed or revealed, even on the first photo of a new game.
	if not headless:
		street.create(room.lib)
		other.build()
		echoes.construct(room.lib)
		outro.prepare_family()
		print("SCENE_PREPARED ",Time.get_ticks_msec()-load_tick," ms")
	apply_settings()
	ready_for_input=true
	print("LAST EXPOSURE | ",Engine.get_version_info().string," | ",RenderingServer.get_current_rendering_method()," | ",view.size," | world ",room.init_time," ms")

func resize_film()->void:
	if view==null:
		return
	var pixels:Vector2i=get_window().size
	if headless:
		pixels=Vector2i(960,540)
	if pixels.x<10 or pixels.y<10:
		return
	var scale_factor:float=minf(1.,minf(3840./pixels.x,2160./pixels.y))
	var dim:Vector2i=Vector2i(Vector2(pixels)*scale_factor)
	if view.size!=dim:
		view.size=dim
		scene_refresh=5
	resized_to=dim
	if ready_for_input:
		ui.update_size()
		ui.queue_redraw()

func apply_settings()->void:
	store.restrict()
	scene_refresh=4
	sound.configure(opts)
	player.sensitivity=opts.sensitivity
	player.motion=opts.shake
	player.inverse=opts.invert
	player.assist=opts.assist
	player.show_camera=opts.camera
	player.fov=opts.fov
	entity.assist=opts.assist
	room.mild_effects=opts.reduced
	if prev_fullscreen!=opts.fullscreen and not testing:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if opts.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
		prev_fullscreen=opts.fullscreen
		resize_film.call_deferred()
	if last_quality!=opts.quality or not is_equal_approx(last_scale,opts.resolution):
		last_quality=opts.quality
		last_scale=opts.resolution
		view.positional_shadow_atlas_size=[1024,2048,4096,8192][opts.quality]
		player.torch.shadow_enabled=opts.quality>0
		room.quality(opts.quality)
		rig.options(opts.quality,opts.resolution)
	stock.set_shader_parameter("lamp_gain",opts.brightness)
	stock.set_shader_parameter("economy",opts.quality==0)
	stock.set_shader_parameter("reduced",opts.reduced)
	stock.set_shader_parameter("noise_level",.589 if opts.reduced else .94)
	stock.set_shader_parameter("optics",.527 if opts.reduced else .91)

func dialogue_paused()->bool:
	return mode in ["pause","settings","help","confirm"]

func screen_mode(next:String,first:="")->void:
	var before:=mode
	mode=next
	mode_time=0.
	scene_refresh=4
	if not testing:
		if mode in ["pause","settings","help","confirm","album","info","zoom","photo","gallery","credits","night_map","night_order","night_intro","night_end","end_choice","street_map","street_note","memory_intro","memory_book","memory_end","contacts","deck","proof"]:
			Engine.max_fps=mini(60,fps_preference) if fps_preference>0 else 60
		else:
			Engine.max_fps=fps_preference
	drag_bar=""
	player.free=mode=="play"
	if before=="play" and mode!="play":
		player.velocity=Vector3.ZERO
		player.bob_weight=0.
	if mode=="play" and opts.hold and player.aiming:
		player.set_aim(false)
	if not testing:
		var mouse_mode:=Input.MOUSE_MODE_VISIBLE
		if mode=="play":
			mouse_mode=Input.MOUSE_MODE_CAPTURED
		elif mode in ["dialogue","intro","entry"]:
			mouse_mode=Input.MOUSE_MODE_HIDDEN
		if Input.mouse_mode!=mouse_mode:
			Input.mouse_mode=mouse_mode
	ui.reset_focus(first)
	ui.queue_redraw()
	sound.pause_dialogue(dialogue_paused())

func say_notice(text:String,seconds:=2.647,ink:=IVORY)->void:
	notice=text
	notice_time=seconds
	notice_color=ink

func teach(text:String,seconds:=7.2)->void:
	guide=text
	guide_time=seconds

func blinded()->void:
	pieces.spray(entity.main.head.global_position,1.171,false)
	sound.fx("burn",-10.32)
	sound.describe("〔 脚步暂时停住了 〕")
	say_notice("趁现在，跑！",1.472,COOL)
	room.bad_contact=.67
	shock=.351

func glimpse()->void:
	sound.at("creak",entity.far_at+Vector3.UP*1.176,-11.96,.688,3.481)
	room.flicker=.367
	shock=.226

func finder_rect()->Rect2:
	return Rect2(233.,72.,1134.,756.)

func capture(critical:bool,temporary:=false)->String:
	var img:Image
	if headless:
		img=Image.create(144,96,false,Image.FORMAT_RGB8)
		img.fill(Color("446565"))
	else:
		img=view.get_texture().get_image()
		if img==null or img.is_empty():
			return ""
		var rect:=finder_rect()
		var ratio:Vector2=rect.size/ui.visible_area.size
		var dims:=Vector2i(Vector2(img.get_size())*ratio)
		var box:=Rect2i((img.get_size()-dims)/2,dims)
		if dims.x>0 and dims.y>0:
			img=img.get_region(box)
	return store.add_photo(img,critical,temporary)

func film_tick(dt:float)->void:
	transition=move_toward(transition,0.,dt*1.718)
	flash=move_toward(flash,0.,dt*4.09)
	shock=move_toward(shock,0.,dt*1.688)
	shut=move_toward(shut,0.,dt*7.521)
	glare=move_toward(glare,0.,dt*1.489)
	blackout=move_toward(blackout,.0,dt*.761)
	var f:float=entity.fear
	var negative:=player.aim as float
	if mode=="death":
		f=1.-smoothstep(1.07,1.73,mode_time)
		negative=0.
	rig.blackout=clampf(blackout+f*.27,.0,1.)
	rig.negative=negative
	rig.adapt(elapsed)
	room.blackout=rig.blackout
	stock.set_shader_parameter("elapsed",elapsed)
	stock.set_shader_parameter("aim",negative)
	stock.set_shader_parameter("fear",f)
	stock.set_shader_parameter("shock",maxf(shock,maxf(title_disturbance*.69,room.bad_contact*.56)))
	stock.set_shader_parameter("red",maxf(glare,.13 if mode=="develop" else 0.))
	stock.set_shader_parameter("darkness",.6*blackout)
	stock.set_shader_parameter("cover",1. if title_mode and mode!="deck" else 0.)
	stock.set_shader_parameter("shut",shut)
	stock.set_shader_parameter("flash",flash)
	stock.set_shader_parameter("aspect",float(view.size.x)/view.size.y)
	stock.set_shader_parameter("fade",smoothstep(.897,1.59,mode_time) if mode=="death" else .0)

func cover_camera()->void:
	var t:=elapsed*.217
	var drift:float=.442 if opts.reduced else .957
	var factor:float=drift*opts.shake
	var head:Camera3D=player.head
	# The portrait is in a real frame on the east wall. Compose it to the right.
	var eye:=Vector3(2.67+.141*sin(t)*factor,1.586+.047*sin(t*1.43)*factor,4.824+.09*sin(t*.689)*factor)
	var aim_at:=Vector3(5.143,1.679,2.621+.069*cos(t*.89)*factor)
	head.global_position=eye
	head.look_at(aim_at)
	head.fov=38.175
	var sec:=fposmod(elapsed,24.8)
	title_disturbance=smoothstep(17.47,17.52,sec)*(1.-smoothstep(17.71,18.17,sec))
	if opts.reduced:
		title_disturbance=0.
	room.lib.cache.portrait_main.set_shader_parameter("ruin",title_disturbance*.96)
	room.lib.cache.portrait_main.set_shader_parameter("fear",title_disturbance*.837)
	room.lib.cache.portrait_main.set_shader_parameter("echo",title_disturbance*.21)

func intro_camera()->void:
	street.intro()

func goal_text()->String:
	if callback.active:
		return callback.goal()
	if street.active:
		return street.objective()
	if night.active:
		return night.goal()
	return Story.goal(phase,flowers)

func chapter_text()->String:
	if callback.active:
		return "回拨"
	if street.active:
		return "北桥巷"
	return "午夜加洗" if night.active else Story.TITLE[phase]

func token_count()->int:
	var count:=0
	for id in Story.KEEPSAKES:
		count+=int(notes.has(id))
	return count

func in_place()->bool:
	var p:Vector3=player.position
	return absf(p.x-1.72)<.631 and p.z<=-4.457 and p.z>=-5.898

func develop_band()->Vector2:
	var i:int=night.number if night.active else maxi(Story.frame_index(phase),0)
	var c:float=[.697,.575,.749][i]
	var half:float=[.118,.092,.077][i]
	if opts.assist:
		half+=.085
	return Vector2(c-half,c+half)

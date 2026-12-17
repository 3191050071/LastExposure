extends RefCounted
## Create an optional local print without adding UI to the in-game camera image.
const Model=preload("res://scripts/print_sheet.gd")
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const SUBFOLDER="prints/proofs/"
var g
var last_mode:=""
var last_time:=.0
var focus:=""
var printer:SubViewport
var photos:Array=[]
var edition:=3
var caption:=""
var single:=false
var saved:=""
var error:=""
var ready:=false
var busy:=false
var run:=0

func setup(game)->void:
	g=game

func can_print()->bool:
	if g.headless:return false
	match g.mode:
		"zoom":return g.snapshot_id>=0 and g.snapshot_id<g.snapshots.size()
		"album":return g.page==0 and g.phase>=P.CLOCK and not g.exposures.is_empty()
		"ending":return not g.replay and g.mode_time>g.Finale.READY_AT
	return false

func reset()->void:
	run+=1
	if is_instance_valid(printer):
		printer.queue_free()
	printer=null
	photos.clear()
	busy=false
	ready=false
	saved=""
	error=""

func preview()->void:
	if not can_print():return
	reset()
	last_mode=g.mode
	last_time=g.mode_time
	focus=g.ui.chosen
	single=last_mode=="zoom"
	edition=g.ending if last_mode=="ending" else 3
	var any:=false
	if single:
		var row:Dictionary=g.snapshots[g.snapshot_id]
		caption=row.zone+"　/　"+g.ui.time_stamp(row.at)
		var image:Texture2D=g.store.photo(row.file)
		photos.append(image)
		any=image!=null
	else:
		photos.resize(6)
		for i in mini(g.exposures.size(),3):
			if Story.bath(g.phase) and Story.frame_index(g.phase)==i:
				continue
			photos[i]=g.store.photo(g.exposures[i])
			photos[i+3]=g.store.photo(g.store.other_name(g.exposures[i]))
			any=any or photos[i]!=null or photos[i+3]!=null
	g.sound.paper()
	g.screen_mode("proof","stamp_page" if any else "back")
	if not any:
		error="找不到原片，暂时无法加印。"
		return
	expose(Model)

func on_screen()->bool:
	return g.mode=="proof"

func expose(model:GDScript)->void:
	printer=SubViewport.new()
	printer.name="Enlarger"
	printer.size=Model.PAPER_SIZE
	printer.disable_3d=true
	printer.gui_disable_input=true
	printer.transparent_bg=false
	printer.render_target_update_mode=SubViewport.UPDATE_ONCE
	g.add_child(printer)
	var paper=model.new()
	printer.add_child(paper)
	paper.prepare(g,self)
	var ticket:=run
	await RenderingServer.frame_post_draw
	if ticket!=run or not on_screen() or not is_instance_valid(printer):return
	ready=true

func prefix()->String:
	return "shot" if single else "roll"

func printed()->void:
	g.sound.fx("shutter",-15.716,.772)
	g.ui.reset_focus("back")

func save()->void:
	if not ready or busy or not saved.is_empty() or not on_screen():return
	busy=true
	error=""
	var ticket:=run
	await RenderingServer.frame_post_draw
	if ticket!=run or not on_screen() or not is_instance_valid(printer):return
	var image:Image=printer.get_texture().get_image()
	var dir:String=g.store.root+SUBFOLDER
	if not image or image.is_empty() or image.get_size()!=Model.PAPER_SIZE:
		error="相纸成像失败，请重新打开。"
	elif DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))!=OK:
		error="无法创建相纸目录。"
	else:
		var name:="YA_%s_%d"%[prefix(),int(Time.get_unix_time_from_system())]
		var n:=0
		var path:=dir+name+".jpg"
		while FileAccess.file_exists(path):
			n+=1
			path=dir+name+"_%02d.jpg"%n
		if image.save_jpg(path,.972)==OK:
			saved=path
			printed()
		else:
			error="加印失败，请检查写入权限和磁盘空间。"
	busy=false

func folder()->void:
	if saved.is_empty() or not FileAccess.file_exists(saved) or g.testing:return
	if OS.shell_open(ProjectSettings.globalize_path(g.store.root+SUBFOLDER))!=OK:
		error="请手动打开相纸目录。"

func back()->void:
	if g.mode!="proof":return
	reset()
	g.sound.paper()
	g.screen_mode(last_mode,focus)
	g.mode_time=last_time

extends "res://scripts/store.gd"
## Keep the original album/checkpoint independent. The workshops are disposable
## practice rolls and never unlock a story chapter.
const Guide=preload("res://scripts/film37/guide.gd")
const STAGES=["lamps","shadow","pair","brass","done"]
const TRIAL="trial37"
const STORY="story37"
const FORK="fork37"
const VISIT="revisit37"
const RETURN_STAGES=["negative37","refuse37","proof00","join37"]
const MEDALS="collection37"

# A capture belongs to the lab after its preview texture has been created.
# The worker owns its image exclusively and never touches a node or slot.
class PrintJob:
	var task:=-1
	var success:=false
	func develop(image:Image,path:String,critical:bool)->void:
		var pending:=path+".part"
		if image.save_jpg(pending,.937 if critical else .861)==OK:
			success=DirAccess.rename_absolute(pending,path)==OK
		if not success and FileAccess.file_exists(pending):DirAccess.remove_absolute(pending)

var in_lab:=false
var exposure:PrintJob
var deferred_slot:=""
var deferred_content:Dictionary={}
var notify_saved:=false

func store_print(file:String,image:Image,critical:bool)->void:
	if not in_lab:
		super.store_print(file,image,critical)
		return
	finish_pending(true)
	exposure=PrintJob.new()
	var path:=ProjectSettings.globalize_path(root+"prints/"+file)
	exposure.task=WorkerThreadPool.add_task(exposure.develop.bind(image,path,critical),false,"Print JPEG")

# Only publish a checkpoint that depends on a photograph after its write.
# Snapshot the state at the shutter, before the player can move in a chase.
func record(id:String,data:Dictionary,feedback:bool,draft:=false)->void:
	assert(deferred_slot.is_empty() or deferred_slot==id)
	deferred_slot=id
	deferred_content=data
	notify_saved=notify_saved or feedback
	# Several ticks of the same dial may arrive in a single input batch.
	# Commit its last position at the next frame or earlier on explicit save.
	if exposure==null and not draft:finish_pending()

func finish_pending(force:=false)->void:
	if exposure!=null:
		if not force and not WorkerThreadPool.is_task_completed(exposure.task):return
		WorkerThreadPool.wait_for_task_completion(exposure.task)
		if exposure.success:recovered_write("photos")
		else:
			warn("照片仅存于本次游戏，请检查存档目录","photos")
			notify_saved=true
		exposure=null
	if not deferred_slot.is_empty():
		var id:=deferred_slot
		deferred_slot=""
		if not write_dict(id,deferred_content):notify_saved=true
		deferred_content={}

func read_dict(id:String)->Dictionary:
	if id==deferred_slot:finish_pending(true)
	return super.read_dict(id)

func write_dict(id:String,content:Dictionary)->bool:
	if id==deferred_slot:finish_pending(true)
	return super.write_dict(id,content)

func numbers(items:Variant,n:int,cap:float)->bool:
	if not items is Array or items.size()!=n:return false
	for item in items:
		if not number(item) or absf(item)>cap:return false
	return true

func readable(id:String,data:Variant)->bool:
	if id==MEDALS:
		return data is Dictionary and data.get("version")==1 and number(data.get("mask")) and data.mask>=0 and data.mask<=7
	if id==FORK:
		return readable(STORY,data) and data.stage=="negative37"
	if id==VISIT:
		return readable(STORY,data) and data.stage in RETURN_STAGES
	if id not in [TRIAL,STORY]:return super.readable(id,data)
	if not data is Dictionary or data.get("version")!=1:return false
	if id==STORY:
		if not data.get("stage") is String or not Guide.STEPS.has(data.stage):return false
		if not data.get("work","") is String:return false
		if not data.get("facts") is Dictionary:return false
		for key in data.facts:
			var fact=data.facts[key]
			if not fact is bool and not number(fact):return false
		if data.stage=="crop":
			for field in ["cropx","cropy","enlarge"]:
				if not number(data.facts.get(field)):return false
		if data.stage=="power" and int(data.facts.get("breakers",0)) not in [0,1,2,3]:return false
	elif data.get("stage") not in STAGES:return false
	if not number(data.get("seconds")) or data.seconds<0:return false
	if not data.get("lit") is bool or not data.get("journal") is Dictionary:return false
	for key in data.journal:
		if not data.journal[key] is bool:return false
	if not numbers(data.get("place"),5,90.) or data.place[1]<-.51 or data.place[1]>4.:return false
	if not numbers(data.get("plate"),3,180.):return false
	var lamps=data.get("lamps")
	if not lamps is Array or lamps.size()!=7 or not number(lamps[6]):return false
	for i in 3:
		if not number(lamps[i]) or absf(lamps[i])>3 or not lamps[3+i] is bool:return false
	if not data.get("prints") is Dictionary:return false
	for key in data.prints:
		if not print_name(data.prints[key]):return false
	return true

func collected()->int:
	return int(read_dict(MEDALS).get("mask",0))

func collect(index:int,edition:Dictionary={})->bool:
	if index<0 or index>2:return false
	var earlier:=read_dict(MEDALS)
	var copies:Dictionary={}
	if earlier.get("editions") is Dictionary:
		for key in ["0","1","2"]:
			if earlier.editions.get(key) is Dictionary:copies[key]=earlier.editions[key]
	if not edition.is_empty():copies[str(index)]=edition
	var mask:int=int(earlier.get("mask",0))|(1<<index)
	return write_dict(MEDALS,{"version":1,"mask":mask,"editions":copies})

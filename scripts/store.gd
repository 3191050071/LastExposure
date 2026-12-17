extends RefCounted
## Two generations of checkpoint data. Never replace the last readable checkpoint
## until the new one can be decoded. Pictures are kept beside it, outside the PCK.

const DEFAULTS={
	"master":.81,"score":.73,"effects":.9,"voices":1.,"speech":true,
	"sensitivity":1.,"brightness":1.,"shake":.64,"fov":65.,
	"fullscreen":false,"quality":2,"resolution":1.0,"reduced":false,
	"captions":true,"assist":false,"invert":false,"camera":true,
	"hold":false,"guides":true
}
const HISTORY=12
const Story=preload("res://scripts/story.gd")
const SAVE_VERSION=2
var root:="user://"
var prefs:Dictionary={}
var temporary_options:Dictionary={}
var checkpoint:Dictionary={}
var endings:Array=[]
var contacts:Dictionary={}
var scores:={"normal":0,"assist":0}
var interlude:={"step":0,"photos":[],"finished":false}
var dirty:=false
var can_write:=true
var failures:Dictionary={}
var recovered:Dictionary={}
var cache:Dictionary={}
var last_io_error:=""
var serial:=0

func setup(sandbox:="")->void:
	root="user://"
	endings=[]
	contacts.clear()
	scores={"normal":0,"assist":0}
	interlude={"step":0,"photos":[],"finished":false}
	failures.clear()
	recovered.clear()
	temporary_options.clear()
	cache.clear()
	can_write=true
	last_io_error=""
	if sandbox!="" and (OS.has_feature("editor") or sandbox=="installation_check" or DisplayServer.get_name()=="headless"):
		root="user://tests/"+sandbox.validate_filename()+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root+"prints"))
	prefs=DEFAULTS.duplicate(true)
	var data:=read_dict("preferences")
	var options=data.get("options",{})
	if options is Dictionary:
		for k in DEFAULTS:
			if not options.has(k):
				continue
			if typeof(DEFAULTS[k])==TYPE_BOOL and options[k] is bool:
				prefs[k]=options[k]
			elif typeof(DEFAULTS[k])==TYPE_FLOAT and number(options[k]):
				prefs[k]=float(options[k])
			elif typeof(DEFAULTS[k])==TYPE_INT and number(options[k]):
				prefs[k]=int(options[k])
	restrict()
	var seen=data.get("endings",[])
	if seen is Array:
		for n in seen:
			if number(n) and n==int(n) and int(n) in [0,1,2] and not int(n) in endings:
				endings.append(int(n))
	var records=data.get("scores",{})
	if records is Dictionary:
		for key in scores:
			var value=records.get(key,0)
			if number(value):
				scores[key]=clampi(int(value),0,9999)
	var saved_contacts=data.get("contacts")
	if saved_contacts is Dictionary:
		for id in ["0","1","2","3"]:
			if print_name(saved_contacts.get(id)):
				contacts[id]=saved_contacts[id]
	var short=data.get("callback")
	if short is Dictionary:
		if short.get("finished") is bool:
			interlude.finished=short.finished
		var album=short.get("album")
		if interlude.finished and album is Array and album.size()==2 and album.all(print_name):
			interlude.album=album.duplicate()
		var step=short.get("step")
		var prints=short.get("photos")
		if number(step) and int(step)==step and step>=0 and step<=3 and prints is Array and prints.size()==mini(2,int(step)) and prints.all(print_name):
			interlude.step=int(step)
			interlude.photos=prints.duplicate()
	checkpoint=read_dict("last")
	if not valid(checkpoint):
		checkpoint={}
	serial=int(checkpoint.get("serial",0))

func restrict()->void:
	for k in ["master","score","effects","voices","shake"]:
		prefs[k]=clampf(prefs[k],.0,1.)
	prefs.quality=clampi(prefs.quality,0,3)
	prefs.sensitivity=clampf(prefs.sensitivity,.2,2.8)
	prefs.fov=clampf(prefs.fov,53.,83.)
	prefs.resolution=clampf(prefs.resolution,.55,1.)
	prefs.brightness=clampf(prefs.brightness,.7,1.48)

static func number(value:Variant)->bool:
	return (value is float or value is int) and is_finite(value) and absf(value)<1.e15

static func print_name(value:Variant)->bool:
	if not value is String:
		return false
	# An empty name is an explicit placeholder when there was no framebuffer.
	if value.is_empty():
		return true
	return value.begins_with("print_") and value.ends_with(".jpg") and value.length()<100 and value.is_valid_filename()

func valid(d:Dictionary)->bool:
	if not number(d.get("version")) or d.version!=SAVE_VERSION:
		return false
	if not d.get("notes") is Dictionary or not d.get("exposures") is Array or not d.get("snapshots") is Array:
		return false
	for key in ["phase","flowers","seconds","serial"]:
		var value=d.get(key)
		if not number(value) or value<0.:
			return false
	var s:=int(d.phase)
	var outside=d.get("street",0)
	if not number(outside) or outside!=int(outside) or outside<0 or outside>3 or (outside>0 and s!=Story.Step.PHONE):
		return false
	if d.phase!=s or s>Story.Step.LAST or d.flowers>3 or int(d.flowers)!=d.flowers or int(d.serial)!=d.serial:
		return false
	if s<Story.Step.HALL and d.flowers!=0 or s==Story.Step.HALL and d.flowers>=3 or s>Story.Step.HALL and d.flowers!=3:
		return false
	var expected:=int(s>=Story.Step.FIRST_BATH)+int(s>=Story.Step.SECOND_BATH)+int(s>=Story.Step.THIRD_BATH)
	if d.exposures.size()!=expected or d.snapshots.size()>HISTORY:
		return false
	for file in d.exposures:
		if not print_name(file):
			return false
	for item in d.snapshots:
		if not item is Dictionary or not print_name(item.get("file")) or not item.get("zone") is String:
			return false
		if not number(item.get("at")) or item.at<0. or item.zone.length()>40:
			return false
	for key in ["events","visited"]:
		if not d.get(key,{}) is Dictionary:
			return false
	for key in ["torch","safe"]:
		if not d.get(key,false) is bool:
			return false
	if d.get("safe",false) and not Story.bath(s):
		return false
	if not d.get("here",[]) is Array or d.get("here",[]).size() not in [0,4]:
		return false
	for coordinate in d.get("here",[]):
		if not number(coordinate):
			return false
	return true

func has_save()->bool:
	return valid(checkpoint)

func readable(id:String,data:Variant)->bool:
	if not data is Dictionary:
		return false
	if id=="last":
		return valid(data)
	return number(data.get("version")) and data.version==1 and data.get("options") is Dictionary and data.get("endings",[]) is Array and data.get("scores",{}) is Dictionary

func read_dict(id:String)->Dictionary:
	for suffix in [".json",".prev"]:
		var path:String=root+id+suffix
		if not FileAccess.file_exists(path):
			continue
		var parser:=JSON.new()
		if parser.parse(FileAccess.get_file_as_string(path))!=OK:
			continue
		var value=parser.data
		if readable(id,value):
			if suffix==".prev":
				recovered[id]=true
			return value
	return {}

func warn(message:String,id:="last") -> bool:
	last_io_error=message
	failures[id]=message
	can_write=false
	push_warning("Save data: "+message)
	return false

func recovered_write(id:String)->void:
	failures.erase(id)
	can_write=failures.is_empty()
	last_io_error="" if can_write else failures.values()[0]

func write_dict(id:String,content:Dictionary)->bool:
	var directory:=DirAccess.open(root)
	if not directory:
		return warn("无法访问存档目录",id)
	var slot:=id+".json"
	var next:=id+".new"
	var backup:=id+".prev"
	var f:=FileAccess.open(root+next,FileAccess.WRITE)
	if not f:
		return warn("无法创建存档",id)
	f.store_string(JSON.stringify(content,"\t",true,true))
	f.flush()
	f.close()
	var json:=JSON.new()
	if json.parse(FileAccess.get_file_as_string(root+next))!=OK or not readable(id,json.data):
		return warn("存档校验失败",id)
	if directory.file_exists(slot):
		var current:=JSON.new()
		if current.parse(FileAccess.get_file_as_string(root+slot))==OK and readable(id,current.data):
			if directory.file_exists(backup) and directory.remove(backup)!=OK:
				return warn("备份未能轮替",id)
			if directory.rename(slot,backup)!=OK:
				return warn("存档备份失败",id)
		elif directory.remove(slot)!=OK:
			return warn("无法替换损坏的存档",id)
	if directory.rename(next,slot)!=OK:
		if not directory.file_exists(slot) and directory.file_exists(backup):
			directory.rename(backup,slot)
		return warn("存档写入失败",id)
	recovered_write(id)
	recovered.erase(id)
	return true

func save_options()->bool:
	restrict()
	# The compatibility launcher only changes rendering for this session.
	var permanent:=prefs.duplicate(true)
	permanent.merge(temporary_options,true)
	dirty=not write_dict("preferences",{"version":1,"options":permanent,"endings":endings,"scores":scores,"callback":interlude,"contacts":contacts})
	return not dirty

func unlock(id:int)->void:
	if not id in endings:
		endings.append(id)
	save_options()

func save_game(payload:Dictionary)->bool:
	payload.version=SAVE_VERSION
	payload.serial=serial
	if not valid(payload):
		return warn("存档格式错误")
	if not write_dict("last",payload):
		return false
	checkpoint=payload.duplicate(true)
	return true

func add_photo(image:Image,critical:bool,temporary:=false)->String:
	if image==null or image.is_empty():
		return ""
	if temporary:
		var id:="job_"+str(Time.get_ticks_usec())
		if image.get_width()>960:
			image.resize(960,640,Image.INTERPOLATE_BILINEAR)
		cache[id]=ImageTexture.create_from_image(image)
		return id
	var file:=""
	var now:=int(Time.get_unix_time_from_system())
	while file.is_empty() or FileAccess.file_exists(root+"prints/"+file) or cache.has(file) or FileAccess.file_exists(root+"prints/"+other_name(file)):
		serial+=1
		file="print_%010d_%05d.jpg"%[now,serial]
	return save_print(file,image,critical)

## Each accidental double has the same base filename as its original negative.
## Missing second prints (including older saves) never invalidate the story.
static func other_name(file:String)->String:
	if file=="" or not print_name(file):
		return ""
	var key:=file.trim_suffix(".jpg")+"_other.jpg"
	return key if print_name(key) else ""

func add_other(file:String,image:Image)->String:
	var key:=other_name(file)
	if key=="" or image==null or image.is_empty() or cache.has(key) or FileAccess.file_exists(root+"prints/"+key):
		return ""
	return save_print(key,image,true)

func save_print(file:String,image:Image,critical:bool)->String:
	# The 1080p finder is 1360 pixels wide. Preserve those pixels instead of
	# filtering away 6% of the image exactly when a chase begins.
	if image.get_width()>1440:
		image.resize(1440,roundi(1440.*image.get_height()/image.get_width()),Image.INTERPOLATE_BILINEAR)
	if image.get_format()!=Image.FORMAT_RGB8:
		image.convert(Image.FORMAT_RGB8)
	cache[file]=ImageTexture.create_from_image(image)
	store_print(file,image,critical)
	return file

func store_print(file:String,image:Image,critical:bool)->void:
	var err:=image.save_jpg(root+"prints/"+file,.937 if critical else .861)
	if err!=OK:
		warn("照片仅存于本次游戏，请检查存档目录","photos")
	else:
		recovered_write("photos")

func photo(file:String)->Texture2D:
	if cache.has(file):
		return cache[file]
	if file.is_empty() or not print_name(file) or not FileAccess.file_exists(root+"prints/"+file):
		return null
	var image_file:=FileAccess.open(root+"prints/"+file,FileAccess.READ)
	if image_file==null or image_file.get_length()<4 or image_file.get_length()>16*1024*1024:
		return null
	var bytes:=image_file.get_buffer(image_file.get_length())
	if bytes[0]!=0xff or bytes[1]!=0xd8 or bytes[-2]!=0xff or bytes[-1]!=0xd9:
		return null
	var img:=Image.new()
	if img.load_jpg_from_buffer(bytes)!=OK or img.is_empty():
		return null
	cache[file]=ImageTexture.create_from_image(img)
	return cache[file]

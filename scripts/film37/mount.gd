extends RefCounted
## The meshes are local to each scene. Restore their named controls and
## bind runtime materials before exposing the scene to the camera.
const BASE="res://art/sets37/"
const FORMAT=1
static var procedural:bool="raw37" in OS.get_cmdline_user_args()
static var queued:Dictionary={}
static var hits:Dictionary={}
static var photos:Dictionary={}
const NEXT={
	"power":["r37_jasmine","r37_empty"],
	"clip":["r37_back","r37_extra"],
	"crop":["r37_corner","r37_party","r37_floor"],
	"birthday":["r37_ward","r37_bed","r37_desk_ward"],
	"candles":["r37_seat","r37_stand","r37_shape","ning"],
	"bed":["r37_approach0"],
	"fragments":["r37_timer","r37_desk","r37_approach1","r37_summer"],
	"index37":["r37_summer"],
	"splice":["r37_summer"],
	"reels":["r37_approach2"],
	"passage37":["r37_dinner","r37_home_sink"],
	"wash37":["r37_dinner","r37_home_sink","r37_basin"],
	"verify37":["r37_emptyroom","r37_corrected","r37_zero"],
	"seat37":["r37_home_photo"],
	"knock37":["r37_lane","r37_official","r37_corner","r37_jasmine"],
	"film37":["r37_emptyroom","r37_corrected","r37_zero","r37_lane","r37_official","r37_corner","r37_jasmine","r37_summer"]
}

static func anticipate(stage:String,library)->void:
	match stage:
		"power","ring","shoes":warm("studio2")
		"crop","double":warm("candles")
		"birthday","candles":warm("ward")
		"ward","bed","exchange":
			for id in ["masks","grip","brush"]:warm(id)
		"reverse","release37":warm("cold")
		"bell37","decoy","evade":
			warm("home")
			for i in 3:warm("home"+str(i))
		"verify37","seat37","knock37":
			warm("enlarger")
			for i in 3:warm("studio"+str(i))
	for id in NEXT.get(stage,[]):
		if photos.has(id) or library.textures.has(id):continue
		var file:="res://art/prints/%s.png"%id
		if ResourceLoader.exists(file) and ResourceLoader.load_threaded_request(file,"Texture2D")==OK:
			photos[id]=file

static func cache_photos(library)->void:
	if photos.is_empty():return
	for id in photos.keys():
		var file:String=photos[id]
		if ResourceLoader.load_threaded_get_status(file)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:continue
		photos.erase(id)
		var result:=ResourceLoader.load_threaded_get(file)
		if result is Texture2D:library.textures[id]=result

static func drain()->void:
	for id in queued.keys():fetch(id)
	for file in photos.values():ResourceLoader.load_threaded_get(file)
	photos.clear()

static func path(id:String)->String:
	return BASE+id+".scn"

static func warm(id:String)->void:
	if procedural or queued.has(id) or hits.has(id):return
	var file:=path(id)
	if ResourceLoader.exists(file) and ResourceLoader.load_threaded_request(file,"PackedScene")==OK:
		queued[id]=true

static func fetch(id:String)->PackedScene:
	if procedural:return null
	var file:=path(id)
	if queued.has(id):
		queued.erase(id)
		return ResourceLoader.load_threaded_get(file) as PackedScene
	if ResourceLoader.exists(file):return load(file) as PackedScene
	return null

static func use_model(builder,id:String,face:Material=null)->bool:
	var scene:=fetch(id)
	if not scene:return false
	var core:=scene.instantiate()
	if not core.has_meta("rig") or core.get_meta("rig").get("format")!=FORMAT:
		core.free()
		return false
	var rig:Dictionary=core.get_meta("rig")
	for obj:MeshInstance3D in core.find_children("*","MeshInstance3D",true,false):
		var geo:=obj.mesh as ArrayMesh
		if not geo or obj.name=="Depth":continue
		for i in geo.get_surface_count():
			var tag:=geo.surface_get_name(i)
			if tag.is_empty():continue
			var surface:Material=face if tag=="-face-" else builder.lib.get_mat(tag)
			obj.set_surface_override_material(i,surface)
	for k in rig.groups:
		builder.groups[k]=core.get_node(rig.groups[k])
	for k in rig.marks:
		var mark:Dictionary=rig.marks[k].duplicate()
		mark.group=core.get_node(mark.group)
		builder.interactive[k]=mark
	for box in rig.boxes:
		builder.blocks.append({"node":core.get_node(box[0]),"rect":box[1]})
	for k in rig.lights:
		var lamp:=core.get_node(rig.lights[k]) as Light3D
		builder.fixtures[k]=lamp
		builder.lamps.append(lamp)
	if rig.has("hatch"):builder.hatch=core.get_node(rig.hatch)
	if rig.has("floors"):builder.floors.assign(rig.floors)
	builder.stat_verts+=rig.verts
	builder.stat_draws+=rig.draws
	builder.rng.state=rig.seed_value
	core.remove_meta("rig")
	builder.add_child(core)
	hits[id]=true
	return true

extends RefCounted
## The meshes are local to each scene. Restore their named controls and
## bind runtime materials before exposing the scene to the camera.
const BASE="res://art/sets37/"
const FORMAT=1
static var procedural:bool="raw37" in OS.get_cmdline_user_args()
static var queued:Dictionary={}
static var hits:Dictionary={}

static func anticipate(stage:String)->void:
	match stage:
		"birthday","candles":warm("ward")
		"reverse","release37":warm("cold")
		"bell37","decoy","evade":
			warm("home")
			for i in 3:warm("home"+str(i))
		"verify37","seat37","knock37":
			for i in 3:warm("studio"+str(i))

static func drain()->void:
	for id in queued.keys():fetch(id)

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

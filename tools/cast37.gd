extends SceneTree
## godot --headless --path . --script res://tools/cast37.gd
## Offline pass. The generated scenes contain geometry, shapes, lamps and
## attachment points, without the logic or per-playthrough materials.
const Mounts=preload("res://scripts/film37/mount.gd")
const Library=preload("res://scripts/materials.gd")
const Home=preload("res://scripts/film37/flat_set.gd")
const Depot=preload("res://scripts/film37/vault_set.gd")
const Ward=preload("res://scripts/film37/ward.gd")
const Relative=preload("res://scripts/film37/relative.gd")
const Sitter=preload("res://scripts/film37/sitter.gd")
const Brush=preload("res://scripts/film37/retouch_brush.gd")
const STILL_LIFE={
	"courtyard":preload("res://scripts/film37/yard_set.gd"),
	"showcase":preload("res://scripts/film37/showcase.gd"),
	"candles":preload("res://scripts/film37/birthday.gd"),
	"enlarger":preload("res://scripts/film37/last_props.gd"),
	"masks":preload("res://scripts/film37/retouch.gd")}
var lib=Library.new()
var total:=0
var failed:=0
var incoming:=0
var indexed:=0

func _initialize()->void:
	Mounts.procedural=true
	go.call_deferred()

func go()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Mounts.BASE))
	var home=Home.new()
	root.add_child(home)
	for i in 9:home.generate_part(lib,2)
	commit(home,"home")
	var cold=Depot.new()
	root.add_child(cold)
	for i in 14:cold.generate_part(lib,2)
	commit(cold,"cold")
	var ward=Ward.new()
	root.add_child(ward)
	ward.scenery(lib)
	commit(ward,"ward")
	for i in 3:
		var actor=Relative.new()
		root.add_child(actor)
		actor.create_person(lib,i)
		commit(actor,"home"+str(i))
		var sitter=Sitter.new()
		root.add_child(sitter)
		sitter.dress(lib,i)
		commit(sitter,"studio"+str(i))
	for key in STILL_LIFE:
		var still=STILL_LIFE[key].new()
		root.add_child(still)
		still.setting(lib)
		commit(still,key)
	for key in ["grip","brush"]:
		var hand=Brush.new()
		root.add_child(hand)
		if key=="grip":hand.make_grip(lib)
		else:hand.make(lib)
		commit(hand,key)
	print("CAST_37 ",total," sets, ",incoming," -> ",indexed," vertices, ",failed," failures")
	quit(0 if failed==0 else 1)

func geometry(source:ArrayMesh)->ArrayMesh:
	var mesh:=ArrayMesh.new()
	for i in source.get_surface_count():
		var label:=source.surface_get_name(i)
		var surface:=SurfaceTool.new()
		surface.create_from(source,i)
		incoming+=source.surface_get_array_len(i)
		surface.index()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surface.commit_to_arrays())
		indexed+=mesh.surface_get_array_len(i)
		if label.begins_with("family37_"):label="-face-"
		mesh.surface_set_name(i,label)
		if label.is_empty():mesh.surface_set_material(i,source.surface_get_material(i))
	return mesh

func commit(builder,id:String)->void:
	if not OS.get_cmdline_user_args().is_empty() and id not in OS.get_cmdline_user_args():
		builder.free()
		return
	var data:={"format":Mounts.FORMAT,"marks":{},"groups":{},"lights":{},"boxes":[],"verts":builder.stat_verts,"draws":builder.stat_draws,"seed_value":builder.rng.state}
	var next:=0
	# Runtime automatic names are not stable across runs. Give every node
	# that needs one an explicit name before measuring relative paths.
	for obj in builder.find_children("*","",true,false):
		if String(obj.name).begins_with("@"):
			obj.name="Item"+str(next)
			next+=1
		if obj is MeshInstance3D and obj.mesh is ArrayMesh:
			obj.mesh=geometry(obj.mesh)
	for key in builder.groups:data.groups[key]=builder.get_path_to(builder.groups[key])
	for key in builder.fixtures:data.lights[key]=builder.get_path_to(builder.fixtures[key])
	for key in builder.interactive:
		var p:Dictionary=builder.interactive[key].duplicate()
		p.group=builder.get_path_to(p.group)
		data.marks[key]=p
	for box in builder.blocks:data.boxes.append([builder.get_path_to(box.node),box.rect])
	if id=="home":data.hatch=builder.get_path_to(builder.hatch)
	if id=="cold":data.floors=builder.floors.duplicate()
	var asset:=Node3D.new()
	asset.name="Cast_"+id
	asset.set_meta("rig",data)
	for child in builder.get_children():
		child.reparent(asset,false)
	for obj in asset.find_children("*","",true,false):
		obj.owner=asset
	var scene:=PackedScene.new()
	var file:=Mounts.path(id)
	if scene.pack(asset)!=OK or ResourceSaver.save(scene,file,ResourceSaver.FLAG_COMPRESS)!=OK:
		failed+=1
		printerr("FAILED ",id)
	else:
		total+=1
		print("CAST ",id," ",FileAccess.open(file,FileAccess.READ).get_length()/1024," KiB, ",data.groups.size()," groups, ",data.boxes.size()," boxes, ",data.marks.size()," interactions")
	asset.free()
	builder.free()

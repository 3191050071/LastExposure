extends SceneTree
## Compare authored and packed rigs in the same engine and process.
const M=preload("res://scripts/film37/mount.gd")
const Lib=preload("res://scripts/materials.gd")
const SetList=[
	preload("res://scripts/film37/ward.gd"),
	preload("res://scripts/film37/vault_set.gd"),
	preload("res://scripts/film37/flat_set.gd"),
	preload("res://scripts/film37/sitter.gd"),
	preload("res://scripts/film37/birthday.gd"),
	preload("res://scripts/film37/last_props.gd"),
	preload("res://scripts/film37/retouch.gd"),
	preload("res://scripts/film37/retouch_brush.gd"),
	preload("res://scripts/film37/showcase.gd")]
var library=Lib.new()
var errors:=0
var checks:=0
var scale:=0

func _initialize()->void:
	go.call_deferred()

func verify(condition:bool,what:String)->void:
	checks+=1
	if condition:return
	errors+=1
	if errors<8:printerr("FAILED ",what)

func make(i:int,generated:bool)->Node3D:
	M.procedural=generated
	var set_number:=i-2
	if i<6:set_number=mini(i,3)
	elif i>9:set_number-=1
	var s=SetList[set_number].new()
	root.add_child(s)
	var t:=Time.get_ticks_usec()
	match i:
		0:s.scenery(library)
		1:
			while s.chunk<14:s.generate_part(library,1)
		2:
			s.construct(library,2)
			s.tick_room(.71,s.ROOT+s.VIEW,{"tried_bowl":true,"tried_tv":true},"verify37",0.,[.2,.5,.9],true)
		6,7,8,11:s.setting(library)
		9:s.make_grip(library)
		10:s.make(library)
		_:
			s.dress(library,i-3)
			s.seat(.732,Vector3(.22,.11,-.02),Vector3(-.31,.07,.1),.63,.23,.1)
			s.limbs(0,Vector3(-.367,1.239,.325),Vector3(.036,.72,.3))
	scale=Time.get_ticks_usec()-t
	return s

func compare(a,b)->void:
	verify(a.stat_verts==b.stat_verts and a.stat_draws==b.stat_draws,"Geometry accounting")
	verify(a.interactive.size()==b.interactive.size(),"Interaction count")
	verify(a.groups.size()==b.groups.size(),"Rig control count")
	verify(a.blocks.size()==b.blocks.size(),"Collider count")
	verify(a.fixtures.size()==b.fixtures.size(),"Light count")
	for k in a.interactive:
		verify(k in b.interactive and a.interactive[k].pos.is_equal_approx(b.interactive[k].pos)
			and a.interactive[k].r==b.interactive[k].r and a.interactive[k].reach==b.interactive[k].reach,"Hotspot "+k)
	for k in a.groups:
		verify(k in b.groups and a.groups[k].global_transform.is_equal_approx(b.groups[k].global_transform)
			and a.groups[k].visible==b.groups[k].visible,"Rig "+k)
	for k in a.fixtures:
		verify(k in b.fixtures and a.fixtures[k].global_position.is_equal_approx(b.fixtures[k].global_position)
			and is_equal_approx(a.fixtures[k].light_energy,b.fixtures[k].light_energy),"Light "+k)
	for j in mini(a.blocks.size(),b.blocks.size()):
		var p:Dictionary=a.blocks[j]
		var q:Dictionary=b.blocks[j]
		verify(p.rect.is_equal_approx(q.rect) and p.node.global_transform.is_equal_approx(q.node.global_transform)
			and p.node.shape.size.is_equal_approx(q.node.shape.size) and p.node.disabled==q.node.disabled,"Collision "+str(j))
	var raw:Array=a.find_children("*","MeshInstance3D",true,false)
	var models:Array=b.find_children("*","MeshInstance3D",true,false)
	verify(raw.size()==models.size(),"Mesh count")
	for j in mini(raw.size(),models.size()):
		var x=raw[j]
		var y=models[j]
		verify(x.global_transform.is_equal_approx(y.global_transform) and x.layers==y.layers
			and x.mesh.get_surface_count()==y.mesh.get_surface_count()
			and x.mesh.get_aabb().is_equal_approx(y.mesh.get_aabb()),"Mesh "+str(j))
		for k in x.mesh.get_surface_count():
			var first=x.mesh.surface_get_array_len(k)
			var second=maxi(y.mesh.surface_get_array_len(k),y.mesh.surface_get_array_index_len(k))
			verify(first==second,"Triangles "+str(j)+" / "+str(k))
			var source=x.get_active_material(k)
			var copy=y.get_active_material(k)
			verify((source==null and copy==null) or (source!=null and copy!=null and source.get_class()==copy.get_class()),"Material "+str(j))

func go()->void:
	var models:=["ward","cold","home","studio0","studio1","studio2","candles","enlarger","masks","grip","brush","showcase"]
	for i in models.size():
		var id:String=models[i]
		var a=make(i,true)
		var first:=scale
		M.procedural=false
		M.warm(id)
		if id=="home":
			for j in 3:M.warm("home"+str(j))
		var b=make(i,false)
		print("RIG ",id," %.2f ms generated  %.2f ms loaded"%[first*.001,scale*.001])
		compare(a,b)
		if i==1:verify(a.floors==b.floors,"Map shelves")
		if i==2:
			verify(a.plan.obstacles==b.plan.obstacles,"Paths and doors")
			for index in 3:
				compare(a.relatives[index],b.relatives[index])
				verify(a.relatives[index].face_mat!=b.relatives[index].face_mat,"Per-actor skin material")
		a.free()
		b.free()
	verify(M.hits.size()==models.size()+3,"All compiled sets, including the three seated relatives")
	verify(M.queued.is_empty(),"No outstanding loads")
	print("CAST_CHECK ",checks," checks, ",errors," failures")
	quit(1 if errors else 0)

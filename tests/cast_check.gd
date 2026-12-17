extends SceneTree
## Compare authored and packed rigs in the same engine and process.
const M=preload("res://scripts/film37/mount.gd")
const Lib=preload("res://scripts/materials.gd")
const Sitter=preload("res://scripts/film37/sitter.gd")
const Brush=preload("res://scripts/film37/retouch_brush.gd")
const MODELS={
	"ward":preload("res://scripts/film37/ward.gd"),
	"cold":preload("res://scripts/film37/vault_set.gd"),
	"home":preload("res://scripts/film37/flat_set.gd"),
	"studio0":Sitter,"studio1":Sitter,"studio2":Sitter,
	"candles":preload("res://scripts/film37/birthday.gd"),
	"enlarger":preload("res://scripts/film37/last_props.gd"),
	"masks":preload("res://scripts/film37/retouch.gd"),
	"grip":Brush,"brush":Brush,
	"showcase":preload("res://scripts/film37/showcase.gd"),
	"courtyard":preload("res://scripts/film37/yard_set.gd")}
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

func make(id:String,generated:bool)->Node3D:
	M.procedural=generated
	var s=MODELS[id].new()
	root.add_child(s)
	var t:=Time.get_ticks_usec()
	match id:
		"ward":s.scenery(library)
		"cold":
			while s.chunk<14:s.generate_part(library,1)
		"home":
			s.construct(library,2)
			s.tick_room(.71,s.ROOT+s.VIEW,{"tried_bowl":true,"tried_tv":true},"verify37",0.,[.2,.5,.9],true)
		"grip":s.make_grip(library)
		"brush":s.make(library)
		"studio0","studio1","studio2":
			s.dress(library,int(id.right(1)))
			s.seat(.732,Vector3(.22,.11,-.02),Vector3(-.31,.07,.1),.63,.23,.1)
			s.limbs(0,Vector3(-.367,1.239,.325),Vector3(.036,.72,.3))
		_:s.setting(library)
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
	for id in MODELS:
		var a=make(id,true)
		var first:=scale
		M.procedural=false
		M.warm(id)
		if id=="home":
			for j in 3:M.warm("home"+str(j))
		var b=make(id,false)
		print("RIG ",id," %.2f ms generated  %.2f ms loaded"%[first*.001,scale*.001])
		compare(a,b)
		if id=="cold":verify(a.floors==b.floors,"Map shelves")
		if id=="courtyard":verify(a.plan.obstacles==b.plan.obstacles,"Laundry basins and walkway")
		if id=="home":
			verify(a.plan.obstacles==b.plan.obstacles,"Paths and doors")
			for index in 3:
				compare(a.relatives[index],b.relatives[index])
				verify(a.relatives[index].face_mat!=b.relatives[index].face_mat,"Per-actor skin material")
		a.free()
		b.free()
	verify(M.hits.size()==MODELS.size()+3,"All compiled sets, including the three seated relatives")
	verify(M.queued.is_empty(),"No outstanding loads")
	print("CAST_CHECK ",checks," checks, ",errors," failures")
	quit(1 if errors else 0)

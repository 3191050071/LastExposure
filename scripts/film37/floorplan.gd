extends RefCounted
## One obstacle representation for detective maps, steering and safe reloads.
## Locations use global coordinates. The authored room outlines are local.
const UNIT=.139
var path_grid:=AStarGrid2D.new()
var floors:Array=[]
var obstacles:Array[Rect2]=[]
var min_corner:Vector2
var revision:=0
var floor_y:=.01

static func xz(p:Vector3)->Vector2:return Vector2(p.x,p.z)

func build(root:Vector3,rooms:Array,blocks:Array,margin:=.258)->void:
	floors=[]
	obstacles.clear()
	revision+=1
	floor_y=root.y+.01
	var bounds:=Rect2()
	for i in rooms.size():
		var outline:Rect2=rooms[i]
		outline.position+=xz(root)
		floors.append(outline)
		bounds=outline if i==0 else bounds.merge(outline)
	min_corner=bounds.position
	var dims:=Vector2i((bounds.size/UNIT).ceil())
	# A final partial row or column must have its cell centres on the floor.
	# Joined rooms already mask any cells outside their individual outlines.
	if floors.size()==1:dims=Vector2i((bounds.size/UNIT).round()).max(Vector2i.ONE)
	path_grid.region=Rect2i(Vector2i.ZERO,dims)
	path_grid.cell_size=Vector2.ONE*UNIT
	path_grid.offset=min_corner+Vector2.ONE*.5*UNIT
	path_grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	path_grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	path_grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	path_grid.update()
	path_grid.fill_solid_region(path_grid.region,false)
	if floors.size()>1:
		for y in dims.y:
			for x in dims.x:
				var id:=Vector2i(x,y)
				if not inside(path_grid.get_point_position(id)):path_grid.set_point_solid(id,true)
	for block in blocks:
		if block.node.disabled:continue
		var rect:Rect2=block.rect
		obstacles.append(rect)
		rect=rect.grow(margin)
		var low:=Vector2i(((rect.position-path_grid.offset)/UNIT).ceil())
		var high:=Vector2i(((rect.end-path_grid.offset)/UNIT).floor())
		var span:=Rect2i(low,high-low+Vector2i.ONE).intersection(path_grid.region)
		if span.has_area():path_grid.fill_solid_region(span,true)

func inside(p:Vector2)->bool:
	for area in floors:
		if area.has_point(p):return true
	return false

func clear(p:Vector3,distance:=.161)->bool:
	if absf(p.y-floor_y)>.34 or not inside(xz(p)):return false
	for block in obstacles:
		if block.grow(distance).has_point(xz(p)):return false
	return true

func closest(p:Vector3)->Vector2i:
	var at:=Vector2i(((xz(p)-path_grid.offset)/UNIT).round())
	for radius in range(0,15):
		var nearest:=INF
		var best:=at
		for x in range(-radius,radius+1):
			for y in range(-radius,radius+1):
				if maxi(absi(x),absi(y))!=radius:continue
				var candidate:=at+Vector2i(x,y)
				if not path_grid.is_in_boundsv(candidate) or path_grid.is_point_solid(candidate):continue
				var d:=xz(p).distance_squared_to(path_grid.get_point_position(candidate))
				if d<nearest:
					nearest=d
					best=candidate
		if nearest<INF:return best
	return Vector2i(-1,-1)

func path(start:Vector3,goal:Vector3)->PackedVector3Array:
	var a:=closest(start)
	var b:=closest(goal)
	var route:=PackedVector3Array()
	if a.x==-1 or b.x==-1:return route
	var all_ids:=path_grid.get_id_path(a,b)
	var n:=all_ids.size()
	for i in range(1,n):
		if i<n-1 and all_ids[i]-all_ids[i-1]==all_ids[i+1]-all_ids[i]:continue
		var next:=path_grid.get_point_position(all_ids[i])
		route.append(Vector3(next.x,floor_y,next.y))
	if n>0 and clear(goal,.251):route.append(goal)
	return route

extends RefCounted
## Same floor polygons as the level. The search is also used to validate every chapter.

const UNIT:=.125
const LO:=Vector2(-8.,-8.)
const AREA:=Rect2i(0,0,268,128)
var grid:=AStarGrid2D.new()
var boxes:Array[Rect2]=[]
var spots:=PackedVector2Array()
var revision:=0
var inflated:=.228

func configure(obstacles:Array,margin:=.228) -> void:
	inflated=margin
	grid.region=AREA
	grid.cell_size=Vector2.ONE*UNIT
	grid.offset=LO
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	rebuild(obstacles)

func rebuild(obstacles:Array) -> void:
	revision+=1
	grid.fill_solid_region(AREA,false)
	boxes.clear()
	for b in obstacles:
		if b.node.disabled:
			continue
		var rect:Rect2=b.rect.grow(inflated)
		boxes.append(rect)
		var lo:=Vector2i(((rect.position-LO)/UNIT).ceil())
		var hi:=Vector2i(((rect.end-LO)/UNIT).floor())
		var area:=Rect2i(lo,hi-lo+Vector2i.ONE).intersection(AREA)
		if area.has_area():
			grid.fill_solid_region(area,true)
	# Only the connected, floored set is traversable.
	var safe:=[Rect2(-5.4,0.,10.8,7.6),Rect2(-7.6,-7.8,13.,7.8),Rect2(5.4,-4.9,13.2,2.6),Rect2(18.6,-7.,6.4,7.1)]
	if spots.is_empty():
		for j in AREA.size.y:
			for i in AREA.size.x:
				var pos:=LO+Vector2(i,j)*UNIT
				if not (safe[0].has_point(pos) or safe[1].has_point(pos) or safe[2].has_point(pos) or safe[3].has_point(pos)):
					spots.append(Vector2(i,j))
	for pos in spots:
		grid.set_point_solid(Vector2i(pos),true)

func closest(p:Vector3)->Vector2i:
	var q:=Vector2i(((Vector2(p.x,p.z)-LO)/UNIT).round())
	if clear(q):
		return q
	for d in range(1,16):
		var best:=9999.
		var found:=q
		for x in range(-d,d+1):
			for y in range(-d,d+1):
				if maxi(absi(x),absi(y))!=d:
					continue
				var a:=q+Vector2i(x,y)
				var dist:=Vector2(x,y).length_squared()
				if dist<best and clear(a):
					found=a
					best=dist
		if best<9000.:
			return found
	return q

func clear(point:Vector2i) -> bool:
	return grid.is_in_boundsv(point) and not grid.is_point_solid(point)

func path(start:Vector3,goal:Vector3)->PackedVector3Array:
	var result:=PackedVector3Array()
	var first:=closest(start)
	var last:=closest(goal)
	if not clear(first) or not clear(last):
		return result
	var route:=grid.get_point_path(first,last)
	if route.is_empty():
		return result
	var i:=0
	while i<route.size()-1:
		var j:=route.size()-1
		while j>i+1 and not visible(route[i],route[j]):
			j-=1
		result.append(Vector3(route[j].x,0.,route[j].y))
		i=j
	if result.is_empty():
		var a:=route[-1]
		result.append(Vector3(a.x,0.,a.y))
	return result

func visible(a:Vector2,b:Vector2)->bool:
	return clear_segment(a,b,boxes)

static func clear_segment(a:Vector2,b:Vector2,blockers:Array[Rect2],padding:=.0)->bool:
	var center:=(a+b)*.5
	var half:=(b-a)*.5
	var ext:=half.abs()
	for rect in blockers:
		var r:=rect.size*.5
		var t:=center-rect.position-r
		if padding>0.:r+=Vector2.ONE*padding
		if absf(t.x)>r.x+ext.x or absf(t.y)>r.y+ext.y:
			continue
		if absf(t.cross(half))>r.x*ext.y+r.y*ext.x:
			continue
		return false
	return true

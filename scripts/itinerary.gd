extends RefCounted
## Pencil route on the indoor map. The target ring may be on furniture.
## The final footprint must instead be somewhere the camera can be used.
const Story=preload("res://scripts/story.gd")
const P=Story.Step
const MARKS={
	P.PHONE:Vector3(-1.131,.011,4.364),
	P.CAMERA:Vector3(-2.68,.011,4.37),
	P.PORTRAIT:Vector3(2.672,.011,3.866),
	P.CLOCK:Vector3(4.128,.011,1.568),
	P.STUDIO:Story.BRASS_X,
	P.LOCK:Vector3(-.601,.011,-5.339),
	P.TAPE:Vector3(-4.691,.011,-5.736),
	P.MIRROR:Vector3(2.778,.011,-3.598),
	P.TUNING:Vector3(22.36,.011,-3.658),
	P.TV:Vector3(21.201,.011,-3.553),
	P.LAST:Vector3(.877,.011,-1.108),
	P.TIMER:Vector3(1.708,.011,-5.161)
}
var g
var drawing:=false
var manual:=-1
var route:=PackedVector3Array()
var distance:=.0
var destination:=Vector3.ZERO
var key:=""
var choices:=0

func setup(game)->void:
	g=game

func clear()->void:
	drawing=false
	key=""
	manual=-1
	route.clear()
	distance=.0

func mark()->Vector3:
	if Story.bath(g.phase):return g.RED_LIGHT
	if g.phase==P.HALL:
		var goal:Vector3=g.room.target_point()
		return Vector3(goal.x,.011,-3.592)
	return MARKS[g.phase]

func request()->void:
	if not g.night.active and not g.street.active:
		manual=1
		key=""

func toggle()->void:
	if g.night.active:return
	manual=int(not drawing)
	key=""
	trace()
	g.sound.paper()

func trace()->void:
	if g.night.active or g.street.active:
		drawing=false
		return
	var rev:int=g.room.nav.revision
	var player:Vector3=g.player.position
	var danger:bool=g.entity.active()
	var show:bool=(danger or g.opts.assist) if manual<0 else manual==1
	var id:="%d.%d.%d.%d.%d.%d"%[g.phase,g.flowers,rev,int(show),roundi(player.x*100.),roundi(player.z*100.)]
	if key==id:return
	key=id
	choices+=1
	drawing=show
	route.clear()
	distance=.0
	if not drawing:return
	destination=mark()
	var p:=Vector3(player.x,.0,player.z)
	var path:PackedVector3Array=g.room.nav.path(p,destination)
	if path.is_empty():return
	route.append(p)
	for q in path:
		distance+=p.distance_to(q)
		route.append(q)
		p=q

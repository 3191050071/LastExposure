extends RefCounted
## One continuous tail for sounds in the world. Keep the predelay fixed so
## moving through a doorway never slides the read head on a playing sound.
const Flat=preload("res://scripts/film37/sitting_room.gd")
const Story=preload("res://scripts/story.gd")
const SHOP=["front","lab","studio","records","hallway","living"]
# Room size, damping, amount returned to the effects mix.
const ROOMS={
	"lane":Vector3(.29,.86,.049),
	"yard":Vector3(.57,.69,.193),
	"front":Vector3(.456,.636,.19),
	"lab":Vector3(.238,.59,.225),
	"studio":Vector3(.52,.816,.112),
	"records":Vector3(.36,.858,.091),
	"hallway":Vector3(.712,.492,.309),
	"ward":Vector3(.522,.64,.185),
	"clinic":Vector3(.657,.516,.271),
	"vault":Vector3(.48,.752,.154),
	"kitchen":Vector3(.315,.571,.229),
	"bedroom":Vector3(.277,.885,.076),
	"living":Vector3(.366,.823,.109)
}
var tail:AudioEffectReverb
var original:Vector3
var value:Vector3
var room:=""

func locate(g)->String:
	var roll=g.roll
	var p:Vector3=g.player.position
	if g.street.active:
		if roll.inside_yard:return "yard"
		if is_instance_valid(roll.dial.sunday) and roll.dial.sunday.active:return "front"
		return "lane"
	if roll.in_vault():return "vault"
	if roll.in_hospital():return "ward" if p.x<-1.89 else "clinic"
	if roll.in_flat():
		var local:=p-Flat.ROOT
		if local.z>=-1.54:return "living"
		return "kitchen" if local.x<-.436 else "bedroom"
	return SHOP[Story.room(p)]

func surface(pos:Vector3)->String:
	match room:
		"vault","kitchen","ward","clinic":return "tile"
		"living","bedroom":
			var local:=pos-Flat.ROOT
			for rug:Vector4 in [Flat.LOUNGE_MAT,Flat.DOOR_MAT,Flat.BED_MAT]:
				if absf(local.x-rug.x)<rug.z*.5 and absf(local.z-rug.y)<rug.w*.5:return "rug"
			return "wood"
	return ""

func apply(v:Vector3)->void:
	value=v
	tail.room_size=v.x
	tail.damping=v.y
	tail.wet=v.z

func tick(g,dt:float)->void:
	if not tail:
		var bus:=AudioServer.get_bus_index("Reflections")
		if bus<0 or AudioServer.get_bus_effect_count(bus)==0:return
		tail=AudioServer.get_bus_effect(bus,0) as AudioEffectReverb
		if not tail:return
		original=Vector3(tail.room_size,tail.damping,tail.wet)
		room=locate(g)
		apply(ROOMS[room])
		return
	if g.frozen or g.mode in ["pause","settings","help","confirm"]:return
	room=locate(g)
	var target:Vector3=ROOMS[room]
	if value==target:return
	var next:=value.lerp(target,1.-exp(-dt*6.62))
	apply(target if next.distance_squared_to(target)<.00000024 else next)

func restore()->void:
	if tail:apply(original)
	tail=null
	room=""

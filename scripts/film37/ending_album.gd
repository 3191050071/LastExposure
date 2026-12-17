extends RefCounted
## Each ending owns a single keepsake. It references the original prints,
## never the current campaign slot or a newer playthrough's decision point.
const IMAGES=["r37_official","r37_emptyroom","r37_zero"]
const IDS=["screen37_0","screen37_1","screen37_2"]
var entries:Dictionary={}
var watching:=false
var personal:=false
var was_visit:=false
var from_gallery:=false

func count(mask:int)->int:
	return (mask&1)+((mask>>1)&1)+((mask>>2)&1)

func souvenir(r)->Dictionary:
	var record:Dictionary={"seconds":r.g.playtime,"review":r.review.snapshot(),"journal":r.journal.duplicate(),
		"prints":r.prints.duplicate(),"revisit":r.revisiting(),"facts":{}}
	r.taps.snapshot(record.facts)
	return record

func projection(copy:Dictionary)->Dictionary:
	# A film needs the actors and the room, but never a live puzzle or spawn.
	var data:Dictionary={"version":1,"stage":"negative37","work":"","lit":false,
		"lamps":[0,0,0,false,false,false,0],"plate":[0,0,0],"place":[0,0,0,0,0]}
	for key in ["seconds","journal","facts","prints","review"]:
		data[key]=copy.get(key,.0 if key=="seconds" else {})
	return data

func open(r,focus:=-1,gallery:=false)->void:
	var book:Dictionary=r.g.store.read_dict(r.Storage.MEDALS)
	r.medals=int(book.get("mask",0))
	if r.medals==0:return
	from_gallery=gallery
	entries.clear()
	var first:="back"
	for i in 3:
		if not unlocked(r,i):continue
		if first=="back" or focus==i:first=IDS[i]
		if not book.get("editions") is Dictionary:continue
		var take=book.editions.get(str(i))
		if not take is Dictionary or not take.get("revisit") is bool:continue
		if not take.has_all(["seconds","journal","facts","prints","review"]) or not take.review is Dictionary:continue
		if not r.g.store.readable(r.Storage.VISIT,projection(take)):continue
		entries[i]=take
	r.panel("archive37",first)

func unlocked(r,index:int)->bool:
	return index>=0 and index<3 and (r.medals&(1<<index))!=0

func select(r,id:String)->void:
	if id=="back":
		var gallery:=from_gallery
		close()
		if gallery:
			r.work=""
			r.g.screen_mode("gallery","gallery37")
		else:
			r.load_menu()
			r.g.ui.reset_focus("album37")
		return
	var index:=IDS.find(id)
	if not unlocked(r,index):return
	var take:Dictionary=entries.get(index,{})
	personal=not take.is_empty()
	was_visit=take.get("revisit",false)
	watching=true
	var data:=projection(take)
	data.erase("place")
	r.start("negative37",data,false,true)
	r.play_film(index,true)

func leave(r)->void:
	var selected:int=r.end_index
	var gallery:=from_gallery
	r.g.title()
	open(r,selected,gallery)

func close()->void:
	watching=false
	personal=false
	was_visit=false
	from_gallery=false
	entries.clear()

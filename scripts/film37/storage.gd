extends "res://scripts/store.gd"
## Keep the original album/checkpoint independent. The workshops are disposable
## practice rolls and never unlock a story chapter.
const Guide=preload("res://scripts/film37/guide.gd")
const STAGES=["lamps","shadow","pair","brass","done"]
const TRIAL="trial37"
const STORY="story37"
const FORK="fork37"
const MEDALS="collection37"

func numbers(items:Variant,n:int,cap:float)->bool:
	if not items is Array or items.size()!=n:return false
	for item in items:
		if not number(item) or absf(item)>cap:return false
	return true

func readable(id:String,data:Variant)->bool:
	if id==MEDALS:
		return data is Dictionary and data.get("version")==1 and number(data.get("mask")) and data.mask>=0 and data.mask<=7
	if id==FORK:
		return readable(STORY,data) and data.stage=="negative37"
	if id not in [TRIAL,STORY]:return super.readable(id,data)
	if not data is Dictionary or data.get("version")!=1:return false
	if id==STORY:
		if not data.get("stage") is String or not Guide.STEPS.has(data.stage):return false
		if not data.get("work","") is String:return false
		if not data.get("facts") is Dictionary:return false
		for key in data.facts:
			var fact=data.facts[key]
			if not fact is bool and not number(fact):return false
		if data.stage=="crop":
			for field in ["cropx","cropy","enlarge"]:
				if not number(data.facts.get(field)):return false
		if data.stage=="power" and int(data.facts.get("breakers",0)) not in [0,1,2,3]:return false
	elif data.get("stage") not in STAGES:return false
	if not number(data.get("seconds")) or data.seconds<0:return false
	if not data.get("lit") is bool or not data.get("journal") is Dictionary:return false
	for key in data.journal:
		if not data.journal[key] is bool:return false
	if not numbers(data.get("place"),5,90.) or data.place[1]<-.51 or data.place[1]>4.:return false
	if not numbers(data.get("plate"),3,180.):return false
	var lamps=data.get("lamps")
	if not lamps is Array or lamps.size()!=7 or not number(lamps[6]):return false
	for i in 3:
		if not number(lamps[i]) or absf(lamps[i])>3 or not lamps[3+i] is bool:return false
	if not data.get("prints") is Dictionary:return false
	for key in data.prints:
		if not print_name(data.prints[key]):return false
	return true

func collected()->int:
	return int(read_dict(MEDALS).get("mask",0))

func collect(index:int)->bool:
	if index<0 or index>2:return false
	return write_dict(MEDALS,{"version":1,"mask":collected()|(1<<index)})

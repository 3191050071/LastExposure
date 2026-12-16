extends "res://scripts/store.gd"
## Keep the original album/checkpoint independent. The workshops are disposable
## practice rolls and never unlock a story chapter.
const STAGES=["lamps","shadow","pair","brass","done"]
const TRIAL="trial37"
const STORY="story37"

func numbers(items:Variant,n:int,cap:float)->bool:
	if not items is Array or items.size()!=n:return false
	for item in items:
		if not number(item) or absf(item)>cap:return false
	return true

func readable(id:String,data:Variant)->bool:
	if id not in [TRIAL,STORY]:return super.readable(id,data)
	if not data is Dictionary or data.get("version")!=1:return false
	if data.get("stage") not in STAGES or not number(data.get("seconds")) or data.seconds<0:return false
	if not data.get("lit") is bool or not data.get("journal") is Dictionary:return false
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

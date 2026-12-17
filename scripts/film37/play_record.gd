extends RefCounted
## Small counters within the existing single-player save. No input history,
## filenames, identifiers, clock dates, play coordinates or external service.
const Guide=preload("res://scripts/film37/guide.gd")
const LABELS=["未查看","目标","线索","做法"]
const SKIP=["roll","show37","cardend","slipprint","rewind37"]
const DESKS=["rope37","kiosk37","fuse","crop","double","arrange","switchboard","lamps","cuts","wheels","splice","reels","pair","rhythm","tail","proofs","basket","zero","bind"]
const LENGTH=6
const LIMIT=2678400.
var steps:Dictionary={}
var earlier:=.0
var opened:=false
var copied:=false
var unavailable:=false
var return_to:=""

func show(g)->void:
	opened=true
	copied=false
	unavailable=false
	return_to=g.ui.action_id()
	g.ui.reset_focus("review_back")
	g.sound.paper()

func close(g)->void:
	opened=false
	g.ui.reset_focus(return_to if not return_to.is_empty() else ("resume" if g.mode=="pause" else "take37"))
	g.sound.paper()

func counter(stage:String)->Array:
	if not steps.has(stage):steps[stage]=[.0,0,0]
	return steps[stage]

func recorded(stage:String)->bool:
	var chapter:=Guide.chapter(stage)
	return chapter>=0 and chapter<LENGTH

func track(r,dt:float)->bool:
	# Called by the game's play clock, after excluding intro, pause and death.
	if not recorded(r.stage) or opened:return false
	if r.g.mode=="work" and r.work in SKIP:return false
	var sample:=counter(r.stage)
	sample[0]=minf(LIMIT,sample[0]+dt)
	return true

func clue(stage:String,depth:int)->void:
	if depth<1 or depth>3 or not recorded(stage):return
	var sample:=counter(stage)
	sample[1]=maxi(sample[1],depth)

func caught(stage:String)->void:
	if not recorded(stage):return
	var sample:=counter(stage)
	sample[2]=mini(9999,sample[2]+1)

func snapshot()->Dictionary:
	return {"steps":steps.duplicate(true),"earlier":earlier}

func bounded(item:Variant,maximum:float)->bool:
	return (item is int or item is float) and is_finite(item) and item>=0 and item<=maximum

func restore(data:Dictionary)->void:
	opened=false
	steps={}
	var legacy=data.get("seconds",.0)
	earlier=legacy if bounded(legacy,LIMIT) else .0
	var info=data.get("review")
	if not info is Dictionary or not info.get("steps") is Dictionary:return
	if not bounded(info.get("earlier"),LIMIT):return
	for stage in Guide.STEPS:
		if not recorded(stage):continue
		var value=info.steps.get(stage)
		if not value is Array or value.size()!=3:continue
		if not bounded(value[0],LIMIT) or not bounded(value[1],3) or not bounded(value[2],9999):continue
		steps[stage]=[float(value[0]),int(value[1]),int(value[2])]
	if not steps.is_empty():earlier=info.earlier

func summary()->Array:
	var rows:=[]
	for i in LENGTH:
		rows.append({"active":false,"seconds":.0,"depth":0,"falls":0,"longest":"","peak":.0})
	for key in Guide.STEPS:
		if not recorded(key) or not steps.has(key):continue
		var row:Dictionary=rows[Guide.chapter(key)]
		var sample:Array=steps[key]
		row.active=true
		row.seconds+=sample[0]
		row.depth=maxi(row.depth,sample[1])
		row.falls+=sample[2]
		if sample[0]>row.peak:
			row.peak=sample[0]
			row.longest=key
	return rows

func total()->float:
	var t:=earlier
	for sample in steps.values():t+=sample[0]
	return t

func clock(t:float)->String:
	var sec:=floori(t+.000001)
	if sec>=3600:return "%d:%02d:%02d"%[sec/3600,sec/60%60,sec%60]
	return "%02d:%02d"%[sec/60,sec%60]

func caption(r)->String:
	var label:="重访 · " if r.revisiting() else ""
	if r.album.watching:label="重访回放 · " if r.album.was_visit else "回放 · "
	if r.work=="cardend":return label+"结局 · "+r.TITLES37[r.end_index]
	return label+r.chapter()

func content(r)->String:
	var lines:=PackedStringArray(["《留影 · 第三十七张底片》　"+caption(r),
		"调查 "+clock(total())+"　手册 %d 条　照片 %d 张"%[r.journal.size(),r.prints.size()]])
	var rows:=summary()
	for i in LENGTH:
		var row:Dictionary=rows[i]
		if not row.active:continue
		var info:String=Guide.TITLES[i]+"　"+clock(row.seconds)+"　提示 "+LABELS[row.depth]+"　被抓 %d 次"%row.falls
		if not row.longest.is_empty():info+="　停留最久 "+Guide.STEPS[row.longest][1]+"（"+clock(row.peak)+"）"
		lines.append(info)
	if earlier>.0:lines.append("其中 "+clock(earlier)+" 来自旧存档，无法分章。")
	lines.append("时长含探索、对白、手册和重试。提示为本章查看的最深一级。")
	return "\n".join(lines)

func copy(r)->void:
	if not opened:return
	# Only this explicit action can put the visible text on the clipboard.
	if not r.g.testing and not DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		unavailable=true
		return
	if not r.g.testing:DisplayServer.clipboard_set(content(r))
	copied=true
	r.g.sound.paper()

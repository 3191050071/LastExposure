extends "res://scripts/audio.gd"
## Feed a small number of requests to the resource loader, ahead of play.
## Only the main thread publishes clips or touches the audio players.
const Dialog=preload("res://scripts/film37/lines.gd")
const Guide=preload("res://scripts/film37/guide.gd")
const COMMON_WAV="paper0 focus cycle keys paper1 paper2 button lever torch lockstep select ui raise lower lift wrong pickup hangup ring tick bell creak tock knock curtain found unlock dip pulse timer slam tape_on static_burst release"
const EFFECTS=[
	["wet0 wet1 wet2 wet3 wet4","rollgate disconnected thunder"],
	["tile0 tile1 tile2 tile3 tile4","burn"],
	["r37_match r37_shear0 r37_shear1 r37_hem0 r37_hem1 r37_snip r37_inhale wood0 wood1 wood2 wood3 wood4 breath0 breath1 breath2 drag0 drag1 drag2",
	"r37_musicbox r37_clinic r37_break r37_crease r37_spotting blackout scare moan0 moan1 moan2"],
	["r37_brass","r37_tap r37_silver glass clockbell"],
	["","r37_launch r37_evening r37_broken r37_wood0 r37_wood1 r37_water r37_door0 r37_door1 r37_ceramic"],
	["","r37_escape r37_frame0 r37_frame1 r37_bleach r37_sepia r37_piano r37_launch r37_door1"]
]
const CAMERA_WAV="r37_release0 r37_release1 r37_release2 r37_wind r37_ready r37_charge r37_bounce"
const MAX_ACTIVE=3
var waiting:Dictionary={}
var loading:Dictionary={}
var planned:=-1
var completed:=0
var pursuit=preload("res://scripts/film37/pursuit_sound.gd").new()
var acoustics=preload("res://scripts/film37/acoustics.gd").new()

func step_bus()->String:
	return "Reflections" if acoustics.tail else super.step_bus()

func underfoot(pos:Vector3,outside:bool)->String:
	var special:String=acoustics.surface(pos)
	return special if not special.is_empty() else super.underfoot(pos,outside)

func ghost_step(pos:Vector3)->void:
	if pursuit.running:pursuit.foot(pos)
	else:super.ghost_step(pos)

func scream(pos:Vector3)->void:
	if pursuit.running:pursuit.snap(pos)
	else:super.scream(pos)

func aim_mix(key:String,db:float)->void:
	super.aim_mix(key,pursuit.score(key,db) if pursuit.running else db)

func stop_all()->void:
	pursuit.end()
	super.stop_all()

func schedule(key:String,ext:=".ogg")->void:
	if not streams.has(key) and not loading.has(key):
		waiting[key]="res://assets/audio/"+key+ext

func dialogue_chapter(id:String)->int:
	if id.begins_with("dawn"):return 5
	if id.begins_with("flat") or id=="tracefoot":return 4
	if id.begins_with("arc") or id.begins_with("trace") or id in ["questions","answer","stop","hello","slow","wait"]:return 3
	if id.begins_with("birthday") or id in ["hospital","growth","spot","touch","pose","perfect"]:return 2
	if id.begins_with("lane") or id in ["mail","mail2","glass","key"]:return 0
	return 1

func chapter_bank(ch:int)->void:
	if ch<0 or ch>=EFFECTS.size():return
	for key in Dialog.LINES:
		if dialogue_chapter(key)==ch:schedule("r37_"+key)
	for key in EFFECTS[ch][0].split(" ",false):schedule(key,".wav")
	for key in EFFECTS[ch][1].split(" ",false):schedule(key)
	if ch==0:
		for i in 12:schedule("r37_dial"+str(i),".wav")
		schedule("r37_busy",".wav")
		schedule("r37_wrongline",".wav")
	if ch==3:
		for direction in 2:
			for speed in 3:
				for channel in 2:schedule("r37_reel%d%d%d"%[direction,speed,channel])

func plan_for(stage:String)->void:
	var ch:=clampi(Guide.chapter(stage),0,5)
	if ch==planned:return
	planned=ch
	waiting.clear()
	if ch==0:
		schedule("r37_mail")
		schedule("r37_mail2")
	for key in CAMERA_WAV.split(" "):schedule(key,".wav")
	for key in COMMON_WAV.split(" "):schedule(key,".wav")
	chapter_bank(ch)
	chapter_bank(ch+1)
	# Continuing in the middle of the story can bypass the first chase.
	if ch in [3,4]:chapter_bank(2)
	if ch>1:chapter_bank(1)

func accept(key:String):
	var path:String=loading[key]
	loading.erase(key)
	var clip=ResourceLoader.load_threaded_get(path)
	if clip is AudioStream:
		streams[key]=clip
		completed+=1
		return clip
	return super.get_clip(key)

func get_clip(key:String):
	if streams.has(key):return streams[key]
	if loading.has(key):return accept(key)
	waiting.erase(key)
	return super.get_clip(key)

func pump()->void:
	if not loading.is_empty():
		for key in loading.keys():
			if ResourceLoader.load_threaded_get_status(loading[key])!=ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				accept(key)
	if loading.size()>=MAX_ACTIVE or waiting.is_empty():return
	# Submit at most one new request per frame, even on a cold disk.
	var key:String=waiting.keys()[0]
	var path:String=waiting[key]
	waiting.erase(key)
	if ResourceLoader.load_threaded_request(path,"AudioStream")==OK:loading[key]=path

func finish_requests()->void:
	waiting.clear()
	for key in loading.keys():accept(key)

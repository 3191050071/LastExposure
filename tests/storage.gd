extends SceneTree
## Checkpoint corruption and recovery tests. Only touches the isolated test slot.
const Save=preload("res://scripts/store.gd")
const P=Save.Story.Step
const SLOT:="file_recovery"
var tested:=0
var failures:=0
var store=Save.new()

func check(ok:bool,reason:String)->void:
	tested+=1
	if not ok:
		failures+=1
		push_error("Storage: "+reason)

func write(name:String,data:String)->void:
	var f:=FileAccess.open(store.root+name,FileAccess.WRITE)
	check(f!=null,"open "+name)
	if f:
		f.store_string(data)
		f.close()

func before(phase:int=P.PHONE)->Dictionary:
	return {"phase":phase,"flowers":0,"notes":{},"seconds":12.27,"safe":false,
		"snapshots":[],"exposures":[],"visited":{"0":true},"events":{"go":true},
		"torch":true,"here":[1.124,2.67,1.662,-.18],"serial":0,"version":Save.SAVE_VERSION}

func fresh()->RefCounted:
	var copy=Save.new()
	copy.setup(SLOT)
	return copy

func _initialize()->void:
	store.setup(SLOT)
	if store.root!="user://tests/"+SLOT+"/":
		push_error("Storage test requires an editor or headless build.")
		quit(1)
		return
	write("last.json","null")
	write("last.prev","{")
	write("preferences.json","[")
	write("preferences.prev","[]")
	store=fresh()
	check(not store.has_save() and store.prefs==Save.DEFAULTS,"both slots broken")
	check(store.endings.is_empty(),"fresh endings")
	check(store.save_game(before()),"first write")
	check(store.save_game(before(P.CAMERA)),"second write")
	store.prefs.quality=1
	store.prefs.brightness=1.321
	store.prefs.speech=false
	store.prefs.sensitivity=2.331
	store.scores.normal=2214
	store.unlock(2)
	store.unlock(2)
	store.unlock(0)
	check(store.can_write,"write options")
	var next=fresh()
	check(next.checkpoint.phase==P.CAMERA,"read current")
	check(near_equal(next.checkpoint.seconds,12.27),"clock precision")
	check(next.endings==[2,0] and next.scores.normal==2214,"endings and score")
	check(next.prefs.quality==1 and near_equal(next.prefs.brightness,1.321) and next.prefs.speech==false,"float / int / boolean persistence")
	for field in ["version","serial","phase","flowers","seconds","exposures","snapshots","here","safe","torch","events","notes","visited"]:
		for wrong in [null,"unexpected string",{"old":true},[1.,2.],false,INF,-44]:
			var sample:=before()
			sample[field]=wrong
			if (field in ["safe","torch"] and wrong is bool) or (field in ["events","notes","visited"] and wrong is Dictionary):
				continue
			check(not next.valid(sample),"reject "+field+"="+str(wrong))
	for value in [99,4.1,-1.5,NAN,INF,1.e16]:
		var sample:=before()
		sample.phase=value
		check(not next.valid(sample),"odd phase "+str(value))
	for stage in range(P.LAST+1):
		var data:=before(stage)
		data.flowers=3 if stage>P.HALL else 0
		var expected:=int(stage>=P.FIRST_BATH)+int(stage>=P.SECOND_BATH)+int(stage>=P.THIRD_BATH)
		for j in expected:
			data.exposures.append("print_0000000001_%05d.jpg"%j)
		check(next.valid(data),"valid "+str(stage))
		data.exposures.append("../missing.jpg")
		check(not next.valid(data),"invalid exposure count "+str(stage))
	for bad in ["../photo.jpg","print_/bad.jpg","print_test\\bad.jpg","print_test.txt","user://../bad.jpg",":","print_*?.jpg"]:
		check(not next.print_name(bad) and next.photo(bad)==null,"reject "+bad)
	write("last.json",'{"version":2,"phase":11,"flowers":1}')
	write("preferences.json",'{"version":1,"options":false}')
	next=fresh()
	check(next.checkpoint.phase==P.PHONE,"fall back to previous checkpoint")
	check(next.recovered.has("last") and next.recovered.has("preferences"),"remember recovery")
	check(next.endings==[2] and next.prefs.quality==1,"fall back to previous settings")
	var hash_prev:=FileAccess.get_sha256(store.root+"last.prev")
	check(next.save_game(before(P.PORTRAIT)),"repair broken slot")
	check(hash_prev==FileAccess.get_sha256(store.root+"last.prev"),"keep previous until new one validates")
	write("last.new",'{"phase":')
	check(fresh().checkpoint.phase==P.PORTRAIT,"ignore partial temporary")
	write("last.json","broken")
	check(fresh().checkpoint.phase==P.PHONE,"corrupt after repair still recoverable")
	write("preferences.json",JSON.stringify({"version":1,"options":{"quality":18,"sensitivity":-42,"fov":"high","shake":false,"speech":0},
		"endings":[1.,1.25,1,"one",3,null,0],"scores":{"normal":-33,"assist":51000}}))
	next=fresh()
	check(next.prefs.quality==3 and near_equal(next.prefs.sensitivity,.2),"clamp numeric limits")
	check(next.prefs.speech and near_equal(next.prefs.shake,.64) and near_equal(next.prefs.fov,65.),"reset invalid option types")
	check(next.endings==[1,0] and next.scores=={"normal":0,"assist":9999},"sanitize endings and scores")
	var image:=Image.create(450,300,false,Image.FORMAT_RGBA8)
	image.fill(Color("74d2af"))
	var original:String=next.add_photo(image,true)
	var reference:=FileAccess.get_sha256(next.root+"prints/"+original)
	check(original!="" and reference.length()==64,"photograph saved")
	next.serial-=1
	var alternate:String=next.add_photo(image,false)
	check(original!=alternate and reference==FileAccess.get_sha256(next.root+"prints/"+original),"duplicate clock and serial cannot overwrite")
	var double_name:String=next.add_other(original,image)
	check(double_name==next.other_name(original) and double_name!="" and next.photo(double_name)!=null,"matched print stored")
	check(next.add_other(original,image)=="" and next.add_other("../bad.jpg",image)=="","repeated or unsafe second photograph skipped")
	check(fresh().photo(double_name)!=null,"second print independent of active cache")
	var memory:String=next.add_photo(image,false,true)
	check(not FileAccess.file_exists(next.root+"prints/"+memory) and next.photo(memory)!=null,"temporary job")
	var disk=fresh()
	check(disk.photo(original)!=null and disk.photo(original).get_size()==Vector2(450,300),"read JPEG")
	for broken in [null,3.7,-1,9,"step",true,{"0":true},[]]:
		write("preferences.json",JSON.stringify({"version":1,"options":{},"endings":[1],"contacts":{"0":original,"1":broken,"2":"../path","4":alternate},
			"callback":{"step":broken,"photos":[original,alternate],"finished":broken,"album":[original,"print_/..jpg"]}}))
		var test=fresh()
		check(test.contacts=={"0":original},"only valid contact names survive "+str(broken))
		check(test.interlude.step==0 and test.interlude.photos.is_empty() and not test.interlude.has("album"),"ignore bad interlude "+str(broken))
		check(test.endings==[1],"bad short film never removes ending")
	for stage in 4:
		write("preferences.json",JSON.stringify({"version":1,"options":{},"endings":[1],"contacts":{"1":original,"2":alternate},
			"callback":{"step":stage,"photos":[original,alternate].slice(0,mini(stage,2)),"finished":true,"album":[original,alternate]}}))
		var test=fresh()
		check(test.interlude.step==stage and test.interlude.photos.size()==mini(stage,2),"valid interlude "+str(stage))
		check(test.interlude.finished and test.interlude.album.size()==2,"complete print album")
		check(test.contacts=={"1":original,"2":alternate},"two contacts loaded")
	write("preferences.json",JSON.stringify({"version":1,"options":{},"callback":{"step":2,"photos":[original],"finished":false,"album":[original,alternate]}}))
	disk=fresh()
	check(disk.interlude.step==0 and disk.interlude.photos.is_empty() and not disk.interlude.has("album"),"partial interlude never restores incomplete roll")
	check(disk.photo("print_not_there.jpg")==null,"missing JPEG loads fallback")
	write("prints/print_bad.jpg","unfinished")
	check(disk.photo("print_bad.jpg")==null,"invalid JPEG loads fallback")
	var negative:=before(P.FIRST_BATH)
	negative.exposures=["print_bad.jpg"]
	check(disk.save_game(negative) and fresh().checkpoint.phase==P.FIRST_BATH,"damaged JPEG does not remove chapter")
	for size in [Vector2i(1360,907),Vector2i(1815,1210),Vector2i(2721,1814)]:
		var test_frame:=Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
		test_frame.fill(Color("7e1b23"))
		var key:String=disk.add_photo(test_frame,true)
		var expected:Vector2i=size if size.x<=1440 else Vector2i(1440,960)
		var reloaded:Texture2D=fresh().photo(key)
		check(reloaded!=null and Vector2i(reloaded.get_size())==expected,"sensor size on disk "+str(size))
		check(Vector2i(disk.photo(key).get_size())==expected,"sensor size in memory "+str(size))
	# A low-spec launch must never leak temporary display settings onto disk.
	var previous=fresh()
	previous.prefs.quality=3
	previous.prefs.resolution=.9
	previous.prefs.fullscreen=true
	check(previous.save_options(),"permanent display profile")
	var safe=fresh()
	safe.temporary_options={"quality":safe.prefs.quality,"resolution":safe.prefs.resolution,"fullscreen":safe.prefs.fullscreen}
	safe.prefs.quality=0
	safe.prefs.resolution=.75
	safe.prefs.fullscreen=false
	safe.prefs.reduced=true
	safe.prefs.voices=.37
	check(safe.save_options(),"save while running compatible renderer")
	check(safe.prefs.quality==0 and near_equal(safe.prefs.resolution,.75) and not safe.prefs.fullscreen,"keep low-spec settings in memory")
	var later=fresh()
	check(later.prefs.quality==3 and near_equal(later.prefs.resolution,.9) and later.prefs.fullscreen,"restore display preferences")
	check(later.prefs.reduced and near_equal(later.prefs.voices,.37),"persist accessibility options")
	print("STORAGE ",tested," checks / ",failures," failures")
	quit(1 if failures else 0)

func near_equal(a:float,b:float)->bool:
	return absf(a-b)<.00001

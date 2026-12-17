extends "res://tests/walk37.gd"
## Run in a real window with the audio driver set to Dummy, using the same
## movement/interaction route as the fixed-rate physics checks. No frame cap.
var samples:Dictionary={}
var slow:Array=[]
var stamp:=0
var previous:=""
var start_us:=0
var measured:=false

# Track inclusive timings only when requested. In particular, input handling
# includes any synchronous file I/O that it triggered.
class Probe:
	var calls:Dictionary={}
	var costs:=PackedStringArray()
	func note(id:String,start:int,label:="")->void:
		var us:=Time.get_ticks_usec()-start
		if not calls.has(id):calls[id]=[]
		calls[id].append(us)
		if us>=1300:costs.append("%s %s %.1f"%[id,label,us*.001])

class TimedSlots extends "res://scripts/film37/storage.gd":
	var meter
	func write_dict(id:String,content:Dictionary)->bool:
		var begin:=Time.get_ticks_usec()
		var ok:=super.write_dict(id,content)
		meter.note("save",begin,id)
		return ok
	func read_dict(id:String)->Dictionary:
		var begin:=Time.get_ticks_usec()
		var result:=super.read_dict(id)
		meter.note("read",begin,id)
		return result
	func add_photo(image:Image,critical:bool,temporary:=false)->String:
		var begin:=Time.get_ticks_usec()
		var result:=super.add_photo(image,critical,temporary)
		meter.note("photo",begin)
		return result

class TimedAudio extends "res://scripts/film37/sound_reel.gd":
	var meter
	func pump()->void:
		if loading.is_empty() and waiting.is_empty():return
		var begin:=Time.get_ticks_usec()
		super.pump()
		meter.note("preload",begin)
	func get_clip(key:String):
		if streams.has(key):return super.get_clip(key)
		var begin:=Time.get_ticks_usec()
		var clip=super.get_clip(key)
		meter.note("load",begin,key)
		return clip

class TimedGame extends "res://scripts/film37/entry.gd":
	var meter=Probe.new()
	func _input(event:InputEvent)->void:
		var begin:=Time.get_ticks_usec()
		super._input(event)
		if not event is InputEventMouseMotion:meter.note("input",begin)
	func _process(dt:float)->void:
		var begin:=Time.get_ticks_usec()
		super._process(dt)
		meter.note("process",begin)
	func capture(critical:bool,temporary:=false)->String:
		var begin:=Time.get_ticks_usec()
		var result:=super.capture(critical,temporary)
		meter.note("capture",begin)
		return result

func make_game():
	measured="measure" in options
	if not measured:return super.make_game()
	var game:=TimedGame.new()
	game.store=TimedSlots.new()
	game.store.meter=game.meter
	game.sound.free()
	game.sound=TimedAudio.new()
	game.sound.meter=game.meter
	return game

func frame()->void:
	if g.stop_requested:return
	var now:=Time.get_ticks_usec()
	var scene:String=r.stage
	var state:String=g.mode if g.mode!="work" else "panel/"+r.work
	if state=="play":
		if g.entity.active():state="chase"
		elif r.in_hospital():state="hospital"
		elif r.in_vault():state="film store"
		elif r.in_flat():state="flat"
		elif g.street.active:state="street"
		else:state="shop"
	if stamp>0:
		var dt:=now-stamp
		var group:String=state
		if state in ["panel/show37","panel/transfer"]:group="cinematic"
		elif state.begins_with("panel/"):group="desk"
		for band in ["all",group]:
			if not samples.has(band):samples[band]=[]
			samples[band].append(dt)
		if dt>=33333:
			slow.append([dt,(now-start_us)*1e-6,scene,state])
		if measured and dt>16000:
			print("SLOW %.1f %s %s   %s"%[dt*.001,scene,state,", ".join(g.meter.costs)])
		if previous!=scene:print("PASS ",scene,"  %.1f s"%((now-start_us)*1e-6))
	previous=scene
	if measured:g.meter.costs.clear()
	stamp=now

func report(band:String,measurements:Array)->void:
	var n:=measurements.size()
	measurements.sort()
	var total:=0
	var heavy:=0
	for t in measurements:
		total+=t
		heavy+=int(t>=33333)
	print("PROFILE %-12s %6d frames  %6.1f fps   median %5.2f ms   p95 %5.2f ms    p99 %5.2f ms  >33 ms %4d   peak %6.2f ms"%[band,n,1e6*n/total,measurements[n/2]*.001,measurements[int(.95*n)]*.001,measurements[int(.99*n)]*.001,heavy,measurements[-1]*.001])

func setup_game()->void:
	await super.setup_game()
	start_us=Time.get_ticks_usec()
	if measured:
		g.meter.calls.clear()
		g.meter.costs.clear()
	RenderingServer.frame_post_draw.connect(frame)

func go()->void:
	await super.go()
	RenderingServer.frame_post_draw.disconnect(frame)
	if measured:
		for name_ in g.meter.calls:
			var values:Array=g.meter.calls[name_]
			values.sort()
			var total:=0
			for us in values:total+=us
			print("COST %-9s %6d calls  total %6.1f ms  median %.2f ms  p95 %.2f ms  max %.2f ms"%[name_,values.size(),total*.001,values[values.size()/2]*.001,values[int(.95*values.size())]*.001,values[-1]*.001])
	for state in samples:report(state,samples[state])
	slow.sort_custom(func(a,b):return a[0]>b[0])
	for spike in slow.slice(0,11):
		print("SPIKE %.1f ms  @ %.2f  %s / %s"%[spike[0]*.001,spike[1],spike[2],spike[3]])
	print("PROFILE_37_END ",errors," failures")

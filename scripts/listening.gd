extends RefCounted
## The same machine is used in the archive and the print collection.
## Each track gets its own nonlooping playback. Never change the EFX stems in situ.
const TRACKS=["theme","afterimage","chase","homecoming","overtime","callback","side_b"]
const TITLES=["留影","底片上的人","空椅","全家福","午夜加洗","回拨","玻璃上的人"]
const ENGLISH=["Last Exposure","Afterimage","The Empty Chair","Homecoming","Night Shift","The Last Coin","Side B"]
const ASIDE=[
	"布包琴槌敲出四个音。隔着一面照片墙，弦声慢了半拍。",
	"把钢琴尾音倒放，和琴弓擦过弦的声音接在一起。",
	"四个音被压到低处。快门张开，脚步声穿过两扇门。",
	"同一段旋律，换了结尾。听听八音盒停在哪个音上。",
	"三步一停，两步一停。留意拍子里快门回弹的声音。",
	"两股电话音渐渐退去，钢琴从雨里把四个音接回来。"
]
const TRANSCRIPT=[
	[.0,1.38,"〔 磁带转动，远处在下雨 〕"],
	[1.426,5.774,"九月十六号。夜里十一点半。"],
	[6.04,11.896,"宁宁，刚才有个姑娘，拿着你的取件联来取照片。"],
	[12.31,15.11,"她说，她也叫周宁。"],
	[16.302,20.439,"我拿出你小学的毕业照，让她指给我看。"],
	[21.216,24.06,"你猜，她指的是哪儿？"],
	[24.252,27.086,"〔 右边传来三次敲门声 〕"],
	[27.49,31.169,"教室最后一排，那扇窗户。"],
	[31.634,34.741,"玻璃上有个小小的倒影。"],
	[35.57,39.6,"〔 脚步声在录音机旁停下 〕"],
	[39.725,43.918,"爸，你还在给谁留口信啊？"],
	[45.347,48.187,"我都回来十年了。"],
	[48.735,51.824,"〔 快门响了 〕"]
]
const START=128.
const END=931.
const SECRET=6
var g
var machine:AudioStreamPlayer
var index:=0
var active:=false
var halted:=false
var dragging:=false
var seek_on_resume:=false
var finished:=false
var duration:=0.
var position:=0.
var level:=Vector2.ZERO
var lengths:=PackedFloat32Array()
var bus:=0
var lamp:OmniLight3D

func setup(game)->void:
	g=game
	machine=g.sound.player_2d("Score")
	machine.name="OpenReel"
	machine.finished.connect(advance)
	lamp=OmniLight3D.new()
	lamp.position=Vector3(-4.053,1.539,-6.599)
	lamp.light_color=Color("c6f7eb")
	lamp.light_energy=.286
	lamp.omni_range=1.771
	lamp.light_size=.102
	lamp.omni_attenuation=1.33
	lamp.light_specular=.4
	lamp.light_volumetric_fog_energy=.257
	lamp.visible=false
	g.room.add_child(lamp)

func count()->int:
	return SECRET+int(g.store.contacts.size()==4)

func open()->void:
	g.sound.stop_all()
	g.title_disturbance=.0
	g.room.recorder_on=false
	active=true
	lamp.visible=true
	if lengths.is_empty():
		for key in TRACKS:
			var stream:AudioStream=g.sound.get_clip(key)
			lengths.append(stream.get_length())
	g.screen_mode("deck","toggle")
	pick(0)
	g.transition=.723
	update(.0)

func close()->void:
	if not active:return
	active=false
	cancel_drag()
	lamp.visible=false
	machine.stop()
	machine.stream_paused=false
	machine.stream=null
	g.room.groups.deck_reverse.visible=false
	g.room.reel_motion(false,.0)
	g.room.groups.deck_key_4.position.y=.056
	for reel in g.room.album_reels:
		reel.rotation.y=.0
	level=Vector2.ZERO
	halted=false
	finished=false

func pick(id:int)->void:
	if not active or id>=count() or id<0:return
	cancel_drag()
	g.sound.fx("tape_on",-19.18,.941)
	index=id
	halted=false
	finished=false
	seek_on_resume=false
	var src:AudioStreamOggVorbis=g.sound.get_clip(TRACKS[id])
	var clip:=src.duplicate() as AudioStreamOggVorbis
	clip.loop=false
	machine.stop()
	machine.stream=clip
	var reverse:=index==SECRET
	g.room.groups.deck_reverse.visible=reverse
	machine.bus="Dialogue" if reverse else "Score"
	bus=AudioServer.get_bus_index(machine.bus)
	machine.volume_db=(-3.287 if g.opts.speech else -80.) if reverse else -3.673
	duration=lengths[index]
	position=.0
	level=Vector2.ZERO
	machine.stream_paused=false
	machine.play()

func advance()->void:
	if not active or dragging or g.stop_requested:return
	if index<SECRET:
		# Don't interrupt a playlist with the unlisted spoken message.
		pick((index+1)%SECRET)
	else:
		position=duration
		halted=true
		finished=true
		g.sound.fx("button",-20.25,.67)

func toggle()->void:
	if not active:return
	if finished:
		pick(index)
		return
	if dragging:cancel_drag()
	halted=not halted
	machine.stream_paused=halted
	if not halted and seek_on_resume:
		play_at_cursor()
	g.sound.fx("button",-19.699,.87 if halted else 1.13)

func change(k:int)->void:
	pick(posmod(index+k,count()))

func play_at_cursor()->void:
	seek_on_resume=false
	machine.stop()
	machine.stream_paused=false
	machine.play(position)

func action(id:String)->void:
	if id.begins_with("cut_"):
		var i:=int(id.right(1))
		if i==index:toggle()
		else:pick(i)
	elif id=="toggle":toggle()
	elif id=="skip_fwd":change(1)
	elif id=="skip_back":change(-1)

func jump(seconds:float)->void:
	if not active:return
	var dest:=clampf(seconds,.0,maxf(.0,duration-.12))
	position=dest
	finished=false
	if halted:
		seek_on_resume=true
	else:
		play_at_cursor()
	g.sound.fx("lockstep",-23.249,1.3)

func touch(where:Vector2)->void:
	if not active:return
	if not dragging:
		dragging=true
		machine.stream_paused=true
	position=clampf(inverse_lerp(START,END,where.x),.0,1.)*duration

func release()->void:
	if not dragging:return
	dragging=false
	jump(position)
	machine.stream_paused=halted

func cancel_drag()->void:
	dragging=false
	machine.stream_paused=halted

func focus(on:bool)->void:
	if not active:return
	if not on and dragging:release()
	machine.stream_paused=not on or halted

func caption()->String:
	if index!=SECRET:return ASIDE[index]
	for cue in TRANSCRIPT:
		if position>=cue[0] and position<=cue[1]:
			return cue[2]
	return ""

static func stamp_time(amount:float)->String:
	var whole:=floori(amount)
	return "%02d:%02d"%[floori(whole/60.),whole%60]

func update(dt:float)->void:
	if not active:return
	var playing:=not halted and not dragging
	if playing:
		position=clampf(machine.get_playback_position()+AudioServer.get_time_since_last_mix(),.0,duration)
	var peak:=Vector2.ZERO
	if playing and not AudioServer.is_bus_mute(bus):
		peak.x=clampf((AudioServer.get_bus_peak_volume_left_db(bus,0)+48.)/46.,.0,1.)
		peak.y=clampf((AudioServer.get_bus_peak_volume_right_db(bus,0)+48.)/46.,.0,1.)
	level=level.lerp(peak,1.-exp(-dt*(23.5 if peak.x>level.x else 6.167)))
	var progress:=clampf(position/maxf(.01,duration),.0,1.)
	for i in g.room.album_reels.size():
		# Changing radius of the tape gives the two hubs different angular speeds.
		var k:float=(1.-progress) if i==1 else progress
		var reel:Node3D=g.room.album_reels[i]
		if playing:reel.rotate_y(dt*1.669*sqrt(1.+k*3.84))
		if dragging:reel.rotation.y=position*(2.13 if i==0 else 1.911)
	g.room.reel_motion(playing,maxf(level.x,level.y),dragging)
	var horror:float=.0
	if index==SECRET:
		horror=smoothstep(24.,37.,position)*(1.-smoothstep(48.47,50.23,position))
	lamp.light_color=Color("c6f7eb").lerp(Color("ff492c"),horror)
	lamp.light_energy=.286+level.x*.076+horror*.33
	var cam:Camera3D=g.player.head
	var steady:float=.0 if g.opts.reduced else g.opts.shake
	var drift:=Vector3(.071*sin(g.mode_time*.167),.027*sin(g.mode_time*.482),.072*sin(g.mode_time*.253))*steady
	var eye:=Vector3(-4.165,1.731,-6.251)+drift
	var center:=Vector3(-4.306,.958,-6.896)
	cam.global_position=eye
	cam.look_at(center)
	var aspect:float=g.view.size.x/float(g.view.size.y)
	var angle:=45.22-2.615*horror*steady
	cam.fov=rad_to_deg(2.*atan(tan(deg_to_rad(angle*.5))*maxf(1.,(16./9.)/aspect))) 

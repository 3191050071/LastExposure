extends RefCounted
## The phone and the reels share real recorded audio. Never set the voice
## player's global volume or pitch to audition a clip.
const AudioMap=preload("res://scripts/film37/tape_peaks.gd")
const Lines=preload("res://scripts/film37/lines.gd")
const STEP=.2
const SPAN=AudioMap.WINDOW*STEP
const END=AudioMap.LENGTH-AudioMap.WINDOW
const TITLES=["盛夏的瓜","第一步","校门口"]
const CALLS=["宁宁？","怎么这么晚才回来呀？","妈妈等你好久了。"]
const SOUNDS=["挂钟在走","轻轻拍手","雨里的下课铃"]
const HELP=["等铃响，看最后一声「宁宁」。","等爸爸进门。找中间那段长句。","她在哄一个刚学会走路的孩子。"]
var part:=0
var reel:=0
var head:=0
var reviewed:=false
var playing:=""
var elapsed:=.0
var info:=""
var help_level:=0
var held:=0
var repeat_after:=.0
var dragging:=false

func pending(r)->bool:
	return r.journal.has("phone") and r.journal.has("tape37") and not r.journal.has("seams37")

func available(r)->bool:
	if r.section!=1 or r.g.entity.active() or r.vault_unsafe():return false
	if r.stage in ["flight","watch37","corridor37"]:return false
	return pending(r) or r.journal.has("seams37")

func open(r)->void:
	reviewed=r.journal.has("seams37")
	part=clampi(int(r.facts.get("join_part",0)),0,2)
	reel=clampi(int(r.facts.get("join_reel",0)),0,2)
	head=clampi(int(r.facts.get("join_head",0)),0,END)
	if reviewed:select_match(part)
	stop(r)
	help_level=0
	info=""
	r.panel("align37","try37")

func select_match(n:int)->void:
	part=posmod(n,3)
	reel=AudioMap.EDITS[part][0]
	head=AudioMap.EDITS[part][1]

func snapshot(r)->void:
	r.facts.join_part=part
	r.facts.join_reel=reel
	r.facts.join_head=head

func stop(r)->void:
	if not playing.is_empty():r.g.sound.voice.stop()
	playing=""
	elapsed=.0
	held=0
	dragging=false

func listen(r,kind:String)->void:
	var same:=playing==kind
	stop(r)
	if same:return
	playing=kind
	var offset:=.0
	var clip:String=AudioMap.REELS[reel]
	if kind=="call":
		clip="call1" if part==0 else "call2"
		if part==2:offset=SPAN
	elif kind=="selection":offset=STEP*head
	r.g.sound.say("r37_"+clip)
	if offset>0. and r.g.sound.voice.playing:r.g.sound.voice.seek(offset)

func tick(r,dt:float)->void:
	if held!=0:
		repeat_after-=dt
		if repeat_after<=0.:
			if head+held<0 or head+held>END:held=0
			else:shuttle(r,held,.093)
	if playing=="":return
	elapsed+=dt
	if elapsed>=(AudioMap.LENGTH*STEP if playing=="tape" else SPAN):stop(r)

func move_to(r,n:int)->void:
	stop(r)
	info=""
	head=clampi(n,0,END)
	r.g.sound.fx("lockstep",-17.,.838+head*.01)

func shuttle(r,direction:int,delay:=.392)->void:
	move_to(r,head+direction)
	held=direction
	repeat_after=delay

func drag_to(r,id:String)->void:
	if id.begins_with("notch_") and head!=int(id.substr(6)):
		move_to(r,int(id.substr(6)))
		dragging=true

func switch(r,n:int)->void:
	stop(r)
	reel=posmod(reel+n,3)
	info=""
	r.g.sound.fx("tape_on",-17.,1.08)

func explanation()->String:
	if info!="":return info
	if help_level==1:return HELP[part]
	if help_level==2:return "换到「%s」，把左边的红线移到 %.1f 秒。"%[TITLES[AudioMap.EDITS[part][0]],AudioMap.EDITS[part][1]*STEP]
	if reviewed:return "接缝都找齐了。再听听她当年是对谁说的。"
	return "找出电话里这句话的原声。对齐两行波形，留意背景声。"

func attempt(r)->void:
	stop(r)
	if reviewed:
		select_match(part+1)
		info=""
		help_level=0
		r.g.sound.paper()
		return
	var match_at:Array=AudioMap.EDITS[part]
	if match_at[0]!=reel or match_at[1]!=head:
		info="底下的杂音不同。换一盘带子试试。"
		if match_at[0]==reel:
			if absi(head-match_at[1])>2:info="是这一盘。再找找两端的停顿。"
			elif head<match_at[1]:info="接早了。再往右挪一点。"
			else:info="接晚了。再往左挪一点。"
		r.g.sound.fx("wrong",-16.,.818)
		return
	r.g.sound.fx("r37_shear0",-13.,.93)
	help_level=0
	if part<2:
		info=["那天她是在校门口找我。","那句话原来是对爸爸说的。"][part]
		part+=1
		snapshot(r)
		r.save(false)
		return
	r.add("seams37")
	select_match(0)
	snapshot(r)
	r.leaf=r.entries().find("seams37")
	r.speak(["arcborrow"],"",true)
	r.save(false)

func action(r,id:String)->void:
	match id:
		"back":
			stop(r)
			snapshot(r)
			r.reopen_book()
			r.save(false)
		"try37":attempt(r)
		"listen_call":listen(r,"call")
		"listen_tape":listen(r,"tape")
		"reset37":listen(r,"selection")
		"slide_left":move_to(r,head-1)
		"slide_right":move_to(r,head+1)
		"hint37":
			info=""
			help_level=(help_level+1)%3
			if help_level>0:r.review.clue(r.stage,help_level+1)
			r.g.sound.paper()
		_:
			if id.begins_with("notch_"):
				move_to(r,int(id.substr(6)))
				dragging=true
			elif id.begins_with("label_"):switch(r,int(id.right(1))-reel)

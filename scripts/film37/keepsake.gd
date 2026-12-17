extends "res://scripts/enlarger.gd"
## The left print comes from this run. The right one is an old photograph
## the player has seen. The choice is temporary and never touches the fork.
const Sheet=preload("res://scripts/film37/pickup_slip.gd")
const ENDINGS=[
	["r37_official","补位","爸，我坐好了。\n你怎么还在敲？"],
	["r37_emptyroom","见光","我把空椅子搬到窗下，\n晒了一上午。"],
	["r37_zero","全家福","爸，下次别跑。我替你按。"]]
const MEMORIES={
	"bridge37":["r37_lane","星期天","我没吭声。\n爸，你怎么知道是我？"],
	"panes37":["r37_yard","五号信箱","我到现在还得画九个格子，\n才记得住。"],
	"seams37":["r37_dinner","半个西瓜","原来那句回来晚了，\n妈说的是你。"],
	"arcsmile":["r37_summer","比个头","我再长高一点，\n就轮到我给你俩照了。"],
	"comb37":["r37_lane","绿上衣","衣架上少了一件衣服，\n我就以为她回来了。"],
	"watch":["r37_back","背影","照片里多出来的那个人，\n是我。"],
	"cake":["r37_party","十二岁","奶油先化了。\n那朵糖花我没舍得吃。"],
	"stitch":["r37_jasmine","红线","线头要留一点。\n妈说，还得拆下来洗呢。"],
	"cutout":["r37_empty","空椅","别把椅子收起来。\n我想在这儿坐一会儿。"],
	"answer37":["r37_home_photo","暗号","我随手敲了三下。\n爸，你果然多敲了一下。"]}
const NAMES={
	"clip":"妈妈的白花","apparition":"关灯以后","dryrun":"十秒试拍",
	"reverse37":"另一架相机","sill37":"门外的手印","under37":"帘子下面",
	"step37":"第三只鞋印","fish":"空盘子","news":"报纸背面","tv":"过桥",
	"bowl":"勺子","letters":"练习簿"}
var own:Array=[]
var past:Array=[]
var selected:=0
var memory:=0
var note:=""
var label:=""
var orders:Dictionary={}
var missing:=false
var stock:=false

func open(r)->void:
	setup(r.g)
	edition=r.end_index
	stock=false
	own=r.photo_keys()
	past=[ENDINGS[edition]]
	for id in MEMORIES:
		if not r.journal.has(id):continue
		var card:Array=MEMORIES[id].duplicate()
		if id=="answer37" and r.taps.ready():
			var beats:=PackedStringArray()
			for beat in r.taps.beats(0,r.taps.second):beats.append("重" if beat else "轻")
			card[2]="、".join(beats)+"。\n爸，你果然多敲了一下。"
		past.append(card)
	selected=0
	memory=0
	orders.clear()
	# Prefer a personal encounter when present, then the first exposure.
	for id in ["reverse37","sill37","step37","under37","clip"]:
		if id in own:
			selected=own.find(id)
			break
	r.panel("slipprint","stamp37")
	preview()

func on_screen()->bool:
	return g.mode=="work" and g.roll.work=="slipprint"

func prefix()->String:return "37_%d"%[edition+1]

func pair_key()->Vector2i:return Vector2i(selected,memory)

func printed()->void:
	orders[pair_key()]=saved
	g.sound.fx("r37_release1",-16.,.913)
	g.ui.reset_focus("back")

func preview()->void:
	reset()
	missing=false
	caption=past[memory][1]
	note=past[memory][2]
	var photo:Texture2D
	if own.is_empty() or stock:
		label="北桥巷旧照"
		photo=g.room.lib.tex("r37_lane")
	else:
		var id:String=own[selected]
		label=NAMES.get(id,"随拍 "+id.substr(4) if id.begins_with("shot") else "现场记录")
		photo=g.store.photo(g.roll.prints[id])
	if not photo:
		missing=true
		g.ui.reset_focus("stock37")
		error="这张原片不在底片袋里。可以换一张，也可以选店里的存底。"
		return
	photos=[photo,g.room.lib.tex(past[memory][0])]
	saved=orders.get(pair_key(),"")
	g.ui.reset_focus("back" if not saved.is_empty() else "stamp37")
	if not g.headless:expose(Sheet)

func choose(personal:bool,n:int)->void:
	if busy:return
	var count:int=own.size() if personal else past.size()
	if n==0 or (count<2 and not (personal and stock)):return
	if personal:
		selected=(0 if n>0 else count-1) if stock else posmod(selected+n,count)
		stock=false
	else:memory=posmod(memory+n,count)
	g.sound.paper()
	preview()

func answer(id:String)->void:
	match id:
		"back":
			reset()
			orders.clear()
			g.roll.panel("cardend","receipt37")
		"stamp37":save()
		"stock37":
			if not missing or busy:return
			stock=true
			selected=own.size()
			g.sound.paper()
			preview()
		"folder37":folder()
		"shot_prev":choose(true,-1)
		"shot_next":choose(true,1)
		"old_prev":choose(false,-1)
		"old_next":choose(false,1)

extends "res://scripts/ui_base.gd"
## A physical proof sheet for the player's negatives, rendered by Godot at print resolution.
const PAPER_SIZE=Vector2i(2400,1600)
const EDITIONS=["取件人　周宁","见光　退底","九六年全家福","冲印存样"]
const COPY=[
	"我走了以后，谁还在玻璃后面等我？",
	"那座钟总算走过了八点一刻。",
	"这一次，没有人留在镜头后面。",
	"底片洗好以后，请凭此联取件。"
]
const STOCK_INK=Color("282721")
const BLOOD=Color("96382a")
const FILM=Color("191919")
const NUMBER=Color("f5af67")
const COFFEE=Color("6c573c")
var edition:=3
var shots:Array=[]
var caption:=""
var single:=false
var elapsed:=.0
var marks:=0

func prepare(game,proof)->void:
	setup(game)
	single=proof.single
	edition=proof.edition
	shots=proof.photos.duplicate()
	caption=proof.caption
	elapsed=g.playtime
	marks=g.token_count()
	original=Transform2D.IDENTITY
	queue_redraw()

func _draw()->void:
	if g==null:return
	draw_set_transform_matrix(Transform2D.IDENTITY)
	paper(Rect2(Vector2.ZERO,Vector2(PAPER_SIZE)),Color("fff2d8"),false)
	stroke(35.,35.,2329.,1529.,palette(COFFEE,.68),2.3)
	stroke(44.,44.,2311.,1511.,palette(COFFEE,.46),1.1)
	for x in [85.,2314.]:
		for y in [82.,1518.]:
			rule(x-17.,y,x+17.,y,COFFEE,2.)
			rule(x,y-17.,x,y+17.,COFFEE,2.)
	if single:
		postcard()
	else:
		contact()

func row_of_frames(offset:int,y:float)->void:
	fill(99.,y+7.,2212.,560.,palette(INK,.307))
	fill(94.,y,2212.,560.,FILM)
	for a in [14.,516.]:
		for j in 44:
			var x:=114.+49.7*j
			var cut:=Rect2(x,y+a,31.,29.)
			draw_rect(cut,Color("dac9a7"))
			crop(PAPER,cut,palette(CREAM,.834))
			draw_rect(cut.grow(1.7),Color("574a3a"),false,2.43)
	for i in 3:
		var x:=123.+i*727.
		var area:=Rect2(x,y+56.,699.,443.)
		var img:Texture2D=shots[i+offset]
		if img!=null:
			crop(img,area,Color("fff4e1") if offset==0 else Color("ffe2c4"))
			crop(PAPER,area,Color(.81,.713,.574,.036))
		else:
			draw_rect(area,Color("252621"))
			aperture(area.get_center()-Vector2(.0,29.),34.,Color("887453"),.213)
			centered("未冲印",area.get_center().x,area.get_center().y+51.,26,Color("968363"),heading)
		# Dimensions match the original negative. Burn the type over a narrow mask.
		var band:=Rect2(area.position+Vector2(.0,394.),Vector2(area.size.x,49.))
		gradient(band,palette(FILM,.92),palette(FILM,.24),true)
		var id:="%02d%s"%[i+1,"A" if offset==0 else "B"]
		txt(id,x+19.,y+459.,24,NUMBER,MONO)
		var label:String=Story.PLATES[i].place if offset==0 else "第二次曝光　/　"+Story.PLATES[i].title
		txt(label,x+105.,y+452.,26,CREAM,heading)
		draw_rect(area,palette(BLACK,.883),false,3.)
		# Older mechanical film counters start the reverse with a filled triangle.
		draw_colored_polygon(PackedVector2Array([Vector2(x+669.,y+467.),Vector2(x+679.,y+482.),Vector2(x+659.,y+482.)]),NUMBER)

func contact()->void:
	letter("永安照相馆",136.,71.,82,14.,STOCK_INK,heading)
	letter("YONG AN   /   LAST EXPOSURE",148.,190.,23,4.06,COFFEE,MONO)
	rule(693.,97.,693.,213.,BLOOD,2.3)
	letter("底 片 存 档",757.,99.,41,5.,BLOOD,heading)
	txt("北桥巷十七号　　　06  年  09  月  17  日",765.,176.,27,STOCK_INK,SERIF)
	txt("卷号      Y A   /   0 9 1 7",2114.,102.,29,COFFEE,heading,RIGHT)
	txt("取件人　　周 宁",2111.,164.,35,STOCK_INK,HAND,RIGHT)
	rotate_page(Vector2(2201.,162.),-.084)
	stamp(Vector2(2159.,92.),"留影",87.,143.,BLOOD)
	restore()
	row_of_frames(0,264.)
	row_of_frames(3,849.)
	rule(139.,1456.,2258.,1456.,palette(STOCK_INK,.74),1.97)
	letter(EDITIONS[edition],144.,1473.,37,5.,BLOOD,heading)
	centered(COPY[edition],1177.,1500.,35,STOCK_INK,HAND)
	txt("旧物　%d / 3     ·     "%marks+time_stamp(elapsed),2259.,1480.,26,COFFEE,medium,RIGHT)

func postcard()->void:
	var area:=Rect2(157.,102.,1800.,1200.)
	draw_rect(area.grow(7.),Color("352f26"))
	crop(shots[0],area,Color("fff7e7"))
	crop(PAPER,area,Color(1.,.82,.69,.034))
	for x in [120.,1990.]:
		rule(x,116.,x,1284.,palette(COFFEE,.57),2.47)
	for i in 5:
		centered("永安照相馆"[i],2145.,375.+i*112.,82,INK,heading)
	rotate_page(Vector2(2148.,1101.),.057)
	stamp(Vector2(2098.,1020.),"加印",102.,173.,BLOOD)
	restore()
	rule(154.,1354.,2243.,1354.,palette(COFFEE,.63),2.)
	txt(caption,158.,1395.,58,STOCK_INK,HAND)
	txt("二〇〇六年九月十七日　 北桥巷",2229.,1384.,36,INK,SERIF,RIGHT)
	letter("LAST EXPOSURE     /     YONG AN     •     35 MM",2228.,1468.,25,5.,BLOOD,MONO,RIGHT)

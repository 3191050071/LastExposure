extends "res://scripts/film37/sidelane_ui.gd"
## Enlarged copy of the keypad on the street model. The image for the
## actual keycaps is cut from its faceplate so the wear lines still match.
const SEGMENT=Color("b4f1be")

func workshop()->void:
	if g.roll.work=="kiosk37":service_phone()
	else:super.workshop()

func service_phone()->void:
	var r=g.roll
	var d=r.dial
	cover(palette(BLACK,.784))
	var box:=Rect2(138.,75.,601.,703.)
	draw_rect(Rect2(box.position+Vector2(11.,14.),box.size).grow(7.),palette(BLACK,.625))
	draw_rect(box.grow(6.),Color("223d34"))
	crop(GRAIN,box,Color("789e90"))
	gradient(box,palette(Color("83ac8c"),.067),palette(BLACK,.455))
	draw_rect(box.grow(-9.),palette(BLACK,.43),false,2.)
	draw_rect(box.grow(-12.),palette(CREAM,.241),false,1.)
	for x:float in [170.,707.]:
		for y:float in [110.,743.]:
			draw_circle(Vector2(x,y),9.,Color("163331"))
			draw_circle(Vector2(x,y-2.),7.,Color("95988a"))
			rule(x-4.,y-5.,x+4.,y+2.,BLACK,2.)
	letter("北 桥 话 务 站",439.,103.,26,5.,CREAM,heading,MID)
	for side:float in [-1.,1.]:
		for j in 4:
			var x:=437.+side*176.
			rule(x-19.,114.+j*6.,x+19.,114.+j*6.,palette(BLACK,.631),3.)
	var slot:=Rect2(206.,161.,461.,73.)
	draw_rect(slot.grow(4.),Color("204034"))
	draw_rect(slot.grow(1.),Color("828a76"))
	gradient(slot,Color("0a120e"),Color("1b2824"))
	for i in 6:
		var pos:=Vector2(257.+i*71.,196.)
		var filled:bool=i<d.digits.length()
		if filled:
			var ink:=SIGNAL if d.response else SEGMENT
			centered(d.digits[i],pos.x,pos.y,43,ink,MONO)
		else:
			var live:bool=i==d.digits.length()
			rule(pos.x-14.,pos.y+17.,pos.x+14.,pos.y+17.,SEGMENT if live else palette(SEGMENT,.282),3.)
	var base:=Rect2(227.,257.,420.,438.)
	draw_rect(base.grow(7.),Color("1a2725"))
	draw_rect(base.grow(5.),Color("b5b5a6"))
	crop(GRAIN,base,Color("413f36"))
	var keys:=asset("kiosk_keys")
	for i in 12:
		var cell:=Vector2(i%3,i/3)
		var p:=base.position+cell*Vector2(140.,109.)
		var key:=Rect2(p+Vector2(13.,11.),Vector2(114.,88.))
		var over:=hit(d.BUTTON+str(i),Rect2(p,Vector2(140.,109.)))
		var down:bool=d.down==i and d.pressed>0.
		var cap:=key.grow(-3. if down else .0)
		draw_rect(Rect2(cap.position+Vector2(1.,5.),cap.size),BLACK)
		if down:cap.position.y+=4.
		var src:=Rect2(Vector2(9.,13.)+cell*Vector2(128.,112.),Vector2(110.,87.))
		draw_texture_rect_region(keys,cap,src,Color("ffc176") if down else (WHITE if over else Color("e5e0c9")))
		if over:corners(key.grow(5.),17.,GOLD)
	letter("本机号码",247.,716.,21,3.,CREAM,heading)
	letter("71 09 17",623.,712.,27,5.,CREAM,MONO,RIGHT)
	pocket_note()
	var message:="拨满六位自动接通"
	if d.pending>.0:message="接线中……"
	elif d.reminder>.0:message="本地号码有六位。"
	elif d.response==1:message="忙音。按数字重拨，或按 * 改号。"
	elif d.response==2:message="铃声从我手里的听筒传出来了。"
	elif r.journal.has("bridge37") and d.digits.is_empty():message="按 # 重拨照相馆的电话"
	if r.hint==1:message="把九扇窗当成按键，按妈妈画的顺序找数字。"
	elif r.hint==2:message="永安照相馆的号码是 71 24 86。"
	centered(message,1113.,734.,25,GOLD if r.hint else CREAM,HAND)
	var pad:bool=g.pad_active
	return_from_page("挂断")
	paper_key("十字键" if pad else "0 – 9","选键" if pad else "直接拨号",346.,813.)
	paper_key("A" if pad else "E","按下",665.,813.)
	paper_key("Y" if pad else "Backspace","退一位",903.,813.)
	badge_button("hint37",Rect2(1268.,802.,212.,57.),"X　提示" if pad else "H　提示",GOLD,21)

func pocket_note()->void:
	var notes:Dictionary=g.roll.journal
	if notes.has("panes37"):
		var view:=Rect2(821.,247.,563.,451.)
		rotate_page(view.get_center(),.018)
		photo_print(view,asset("r37_yard"),12.,19.)
		restore()
	else:
		var paper_at:=Rect2(838.,284.,512.,391.)
		rotate_page(paper_at.get_center(),.026)
		paper(paper_at,Color("f5e6c8"))
		letter("北 桥 巷",888.,358.,22,4.,OXIDE,heading)
		rule(890.,405.,1290.,405.,palette(INK,.41),2.)
		var where:="平安小食堂旁边有家印刷店。再往前走，是惠民洗染店。妈妈总带我进它的后院，教我背家里的电话号码。"
		if notes.has("slip37"):where="我记得床单后面是一栋小楼。去洗染店的院里，摇一摇晾衣绳，把三列窗户都看一遍。"
		elif notes.has("slots37"):where="楼上的窗户和信箱排得一样。院里的红摇轮旁边，夹着妈妈写给我的字条。"
		paragraph(where,892.,438.,405.,26,FIBRE,HAND,1.62)
		restore()
	if notes.has("slip37"):
		paper(Rect2(807.,91.,615.,168.),Color("eddeb9"))
		letter("永安照相馆",841.,109.,21,4.,DEEP_BLUE,HAND)
		letter("71",855.,152.,47,6.,OXIDE,HAND)
		lesson_strip(Vector2(1028.,160.),107.,.842)
	else:
		letter("公 用 电 话",1100.,117.,32,7.,CREAM,heading,MID)
		centered("曾经，我能一口气背出店里的号码。",1101.,204.,25,GOLD,HAND)

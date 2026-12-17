extends "res://scripts/deck_ui.gd"

func death_pad_nav()->bool:
	return not g.night.active and g.mode_time>1.6

func _draw()->void:
	if g==null or not g.ready_for_input:
		return
	begin_paint()
	wash.visible=g.mode=="develop"
	match g.mode:
		"title":title_screen()
		"settings":settings_screen()
		"pause":pause_screen()
		"help":help_screen()
		"confirm":confirm_screen()
		"gallery":gallery_screen()
		"deck":deck_screen()
		"proof":proof_screen()
		"credits":credits_screen()
		"play":play_screen()
		"intro":intro_screen()
		"entry":film_bars(75.)
		"street_map":street_guide()
		"street_note":notice_board()
		"dialogue":speech_screen()
		"death":death_screen()
		"develop":bath_screen()
		"puzzle":mechanical()
		"photo":print_screen()
		"info":record_screen()
		"album":album_screen()
		"contacts":contacts_page()
		"zoom":album_zoom()
		"end_choice":last_frame()
		"ending":ending_screen()
		"night_intro":shift_intro()
		"night_order":shift_ticket()
		"night_map":shift_map()
		"night_end":shift_results()
		"memory_intro":memory_intro()
		"memory_book":memory_guide()
		"memory_end":memory_result()
		_:cover(BLACK)
	if g.mode!="develop" and g.transition>0.:
		cover(palette(Color("060807"),g.transition))
	var pad_nav:bool=g.mode in ["title","confirm","gallery","night_intro","night_order","night_end","memory_intro","memory_end"]
	pad_nav=pad_nav or (g.mode=="ending" and g.mode_time>g.Finale.READY_AT)
	pad_nav=pad_nav or (g.mode=="death" and death_pad_nav())
	if g.pad_active and pad_nav:
		var x:=681. if g.mode=="title" else 1299.
		fill(x,844.,241.,43.,palette(BLACK,.737))
		keyhint("A","确定",x+13.,851.,CREAM)
		keyhint("B","退出" if g.mode=="title" else "返回",x+127.,851.,CREAM)
	if not keyboard and hot!="" and not regions.has(hot):
		hot=""

func street_guide()->void:
	cover(palette(BLACK,.843))
	letter("北桥巷　/　拆迁范围示意图",118.,84.,28,4.,GOLD,heading)
	txt("九月十七日　　夜",1472.,93.,22,PALE,SERIF,RIGHT)
	var card:=Rect2(122.,185.,1354.,548.)
	paper(card,Color("f7e5bf"))
	stroke(145.,205.,1307.,505.,palette(INK,.48),1.21)
	var center:=Vector2(799.,435.)
	var ratio:=43.37
	var origin:=Vector2(center.x,348.)
	var grid_scale:=Vector2(ratio,26.12)
	for row in [[-11.99,2.24,"五金店"],[-8.18,5.301,"北桥理发"],[.0,10.557,"永安照相馆"],[8.15,5.271,"周记车行"],[11.947,2.12,"音像店"]]:
		var rect:=Rect2(Vector2(center.x+(row[0]-row[1]*.5)*ratio,245.),Vector2(row[1]*ratio,86.))
		var goal:bool=row[2]==("周记车行" if g.street.step==g.street.Step.LOCKED else "永安照相馆")
		draw_rect(rect,palette(RUST if goal else INK,.161 if goal else .076))
		draw_rect(rect,RUST if goal else INK,false,1.56)
		centered(row[2],rect.get_center().x,rect.get_center().y,27 if goal else 20,RUST if goal else INK,heading)
	letter("北　桥　巷",782.,517.,21,12.,palette(INK,.484),SERIF,MID)
	for i in 2:
		var x:=center.x+(-12.429 if i==0 else 12.429)*ratio
		rule(x,339.,x,589.,RUST,5.36)
		for k in 11:
			rule(x-16.,355.+k*21.,x+16.,336.+k*21.,RUST,4.1)
		txt("封",x-9.,596.,19,RUST,heading)
	rule(239.,580.,1358.,580.,palette(INK,.46),1.17)
	var here:Vector3=g.player.position-g.street.ROAD_ORIGIN
	var me:=origin+Vector2(here.x,here.z)*grid_scale
	var n:Vector3=-g.player.global_basis.z
	var f:=Vector2(n.x,n.z).normalized()
	var side:=f.orthogonal()
	var to:Vector3=g.street.target()
	var spot:=origin+Vector2(to.x,to.z)*grid_scale
	var blue:=Color("12456a")
	draw_circle(spot,6.,RUST)
	draw_arc(spot,16.+1.73*sin(animation_time*3.329),.0,TAU,41,RUST,2.432,true)
	draw_circle(me,13.,Color("d7bf95"))
	draw_colored_polygon(PackedVector2Array([me+f*19.,me+side*11.-f*11.,me-f*6.,me-side*11.-f*11.]),blue)
	draw_circle(Vector2(216.,653.),7.,blue)
	txt("你的位置",236.,636.,22,INK,medium)
	draw_circle(Vector2(404.,653.),7.,RUST)
	txt("目的地",425.,636.,22,INK,medium)
	txt(g.street.objective(),1378.,632.,24,RUST,heading,RIGHT)
	back_line("收起")
	centered("车行在照相馆右边。路两头已经封了。",800.,816.,20,PALE,SANS)

func notice_board()->void:
	cover(palette(BLACK,.866))
	var card:=Rect2(306.,126.,449.,612.)
	rotate_page(card.get_center(),-.057)
	paper(card)
	crop(asset("alley_notice"),card.grow(-9.))
	restore()
	letter("北桥巷　 /　 17 号",862.,207.,22,4.,GOLD,heading)
	txt("搬迁通告",862.,266.,47,CREAM,heading)
	rule(864.,360.,1338.,360.,palette(PALE,.51))
	paragraph("爸把这一片的老住户都照过一遍。\n\n上个月他还在电话里说，店拆了也不怕，底片分过柜，想找谁都找得到。",866.,404.,472.,25,CREAM,HAND,1.672)
	back_line("收起")

func last_frame()->void:
	cover(palette(BLACK,.737))
	gradient(visible_area,palette(Color("1d1510"),.0),palette(BLACK,.76),true)
	letter("永安照相馆　　最后一张",147.,136.,22,4.,GOLD,heading)
	txt("谁来按快门？",137.,202.,61,CREAM,heading)
	rule(149.,323.,645.,323.,palette(GOLD,.651))
	paragraph("父亲的老相机里只剩一张底片。\n\n“宁宁，你站在那儿就好。”\n\n红绸一点一点地往下滑。",147.,371.,536.,26,CREAM,HAND,1.741)
	var total:int=g.token_count()
	txt("旧物　%d / 3"%total,148.,670.,21,GOLD,heading)
	for j in 3:
		var owned:bool=g.notes.has(Story.KEEPSAKES[j])
		var x:=149.+172.*j
		var label:String=Story.KEEP_NAMES[j] if owned else ["前厅","影棚","旧居"][j]
		txt(label,x,719.,20,CREAM if owned else PALE,medium)
		rule(x,759.,x+128.,759.,GOLD if owned else FRAME,1.6)
	var actions:=[
		["manual","替她按下快门","照她说的，站在镜头后面。"],
		["expose","打开片盒","让最后一张底片见光。"],
		["timer","装好发条，十秒延时","在快门响起前跑进布景。" if total==3 else "还缺旧物，先回去找一找。"]
	]
	for i in 3:
		var item:Array=actions[i]
		var r:=Rect2(805.,177.+182.*i,622.,146.)
		var unlocked:bool=i!=2 or total==3
		var selected:=hit(item[0],r,unlocked)
		draw_rect(r,palette(Color("281f17") if selected else DARK,.897))
		draw_rect(r,palette(GOLD if selected else FRAME,1. if selected else .7),false,1.37)
		if selected:
			fill(r.position.x,r.position.y,4.,r.size.y,SIGNAL)
		letter(item[1],r.position.x+41.,r.position.y+21.,30,2.,CREAM if unlocked else FRAME,heading)
		txt(item[2],r.position.x+43.,r.position.y+84.,20,GOLD if selected else PALE,medium)
		if not unlocked:
			letter("%d / 3"%total,r.end.x-38.,r.position.y+61.,20,1.,PALE,MONO,RIGHT)
		else:
			aperture(Vector2(r.end.x-57.,r.position.y+71.),15.,GOLD if selected else PALE,animation_time*.122)
	badge_button("back",Rect2(955.,739.,335.,77.),"B　再看看" if g.pad_active else "Esc　再看看",PALE,22)

func ending_screen()->void:
	var id:int=g.ending
	var t:float=g.mode_time
	var frame:float=t-g.Finale.CARD_AT+2.13
	var tone:Color=[Color("e39467"),Color("bfddd1"),Color("e4bd79")][id]
	if id==0:
		cover(palette(BLACK,g.outro.blend))
	elif t<g.Finale.CARD_AT+1.09:
		var color:=Color("ffe9c5") if id==2 else Color("e0e4d4")
		if g.opts.reduced:color=Color("342f2b")
		cover(palette(color,g.outro.blend*(1.-smoothstep(8.63,9.68,t))))
	if frame<2.13:
		film_bars(77.)
		var line:String=["“周宁。看这儿。”","咔哒。","“一，二，三。”"][id]
		var cue:=t-(4.996 if id==2 else .0)
		var dur:=2.956 if id==2 else 2.153
		var a:=smoothstep(.086,.426,cue)*(1.-smoothstep(dur-.536,dur,cue))
		centered(line,800.,860.,30,palette(CREAM,a),heading,2)
		if t>.816 and t<4.71:
			var skip:=smoothstep(.816,1.326,t)*(1.-smoothstep(3.902,4.71,t))
			txt("A　跳过" if g.pad_active else "E　跳过",1516.,845.,19,palette(PALE,skip*.83),medium,RIGHT)
		return
	var p:=smoothstep(2.13,3.63,frame)
	var base:Color=[Color("150a09"),Color("0c1818"),Color("191611")][id]
	cover(palette(base,.963*p))
	crop(PAPER,visible_area,Color(.41,.35,.277,.069*p))
	gradient(visible_area,palette(BLACK,.66*p),palette(BLACK,.03*p),true)
	if frame<2.77:
		return
	var photo_alpha:=smoothstep(2.77,4.7,frame)
	var r:=Rect2(107.,182.,715.,538.)
	var drift:=minf(1.,frame*.047)
	var scale:=.778+photo_alpha*.212+.029*drift
	if g.opts.reduced:
		scale=1.
	rotate_page(r.get_center(),[-.061,.056,-.036][id],scale)
	var picture:Texture2D=FAMILY
	if id==0:
		picture=asset("ning")
	elif id==1:
		picture=asset("lake")
	var grade:Color=[Color("9b9084"),Color("b2dcdb"),Color("f7e3c4")][id]
	photo_print(r,picture,20.,71.,grade)
	var inside:=Rect2(r.position+Vector2(20.,20.),Vector2(675.,427.))
	if id==0:
		var face_y:=inside.position.y+167.
		for i in 29:
			var y:=face_y+sin(i*21.6)*16.
			var x:=inside.position.x+174.+sin(i*61.)*48.
			var xe:=inside.end.x-171.+sin(i*8.)*62.
			rule(x,y,xe,y-11.+sin(i*17.)*21.,palette(BLACK,.733),4.+fposmod(i*61.382,5.))
		for j in 19:
			var x:=inside.position.x+210.+fposmod(j*71.72,253.)
			rule(x,face_y,x-1.,face_y+19.+fposmod(j*59.57,87.),palette(BLACK,.53),.63)
		txt("取件人　周宁",143.,640.,28,INK,HAND)
	elif id==1:
		gradient(inside,Color(1.,.97,.864,.63),Color(.86,.92,.94,.072))
		txt("退底　　不印",143.,640.,28,INK,HAND)
	else:
		txt("爸、妈，和我。",143.,640.,28,INK,HAND)
	txt("96   09   17" if id==2 else "06   09   17",785.,648.,17,RUST,MONO,RIGHT)
	draw_rect(r.grow(10.),palette(base,1.-photo_alpha))
	restore()
	var words:=smoothstep(3.17,4.51,frame)
	letter("结局　0%d   /   03"%(id+1),936.,167.,19,3.,palette(tone,words),heading)
	letter(Story.ENDINGS[id][0],927.,221.,65,11.,palette(CREAM,words),heading)
	rule(934.,344.,1467.,344.,palette(tone,.48*words))
	var ink:=smoothstep(3.85,5.39,frame)
	paragraph(Story.ENDINGS[id][1],935.,394.,563.,23,palette(CREAM,ink),SERIF,1.717)
	if t>g.Finale.READY_AT:
		if g.replay:
			soft_button("end_back","回到留影簿",Rect2(1073.,736.,275.,61.),true)
		else:
			centered("标题页开放「午夜加洗」　·　留影簿开放短篇「回拨」" if g.store.can_write else "写入失败，请检查存档目录",448.,810.,19,GOLD if g.store.can_write else SIGNAL,medium)
			soft_button("end_load","重返影棚",Rect2(930.,734.,233.,62.))
			soft_button("end_title","返回标题",Rect2(1217.,734.,233.,62.),true)
			if g.press.can_print():
				press_link(Rect2(929.,814.,294.,55.),"加印本卷")

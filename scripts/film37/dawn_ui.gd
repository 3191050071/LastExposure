extends "res://scripts/film37/last_ui.gd"
## The film ends with a print and the date on the back. No scare follows
## the family recording. All ending dialogue has a timed caption track.

func workshop()->void:
	match g.roll.work:
		"show37":cut37()
		"cardend":end_card37()
		_:super.workshop()

func title_screen()->void:
	super.title_screen()
	var r=g.roll
	if not r.morning:return
	letter("九月十八日     晨",1084.,144.,18,4.,WARM,HAND)
	var current:Array=r.spoken(r.title_age)
	if not current.is_empty():
		draw_rect(Rect2(682.,728.,834.,113.),palette(BLACK,.671))
		txt(current[0],718.,744.,17,GOLD,medium)
		paragraph(current[1],718.,780.,743.,21,CREAM,SERIF,1.328)

func cut37()->void:
	var r=g.roll
	var t:float=r.ending_time
	var duration:float=r.DURATION[r.end_index]
	var flash_ref:=.0
	var wipe:=.0
	match r.end_index:
		0:
			wipe=smoothstep(7.418,8.149,t)*(1.-smoothstep(8.25,8.907,t))
		1:
			flash_ref=smoothstep(5.183,8.831,t)*(1.-smoothstep(9.137,11.182,t))
			if g.opts.reduced:flash_ref*=.394
		2:
			wipe=smoothstep(5.292,6.383,t)*(1.-smoothstep(6.721,8.223,t))
	if flash_ref>.0:cover(palette(Color("fee5c2"),flash_ref))
	var alpha:=maxf(wipe,smoothstep(duration-2.513,duration-.567,t))
	if alpha>.0:cover(palette(BLACK,alpha))
	fill(visible_area.position.x,visible_area.position.y,visible_area.size.x,73.-visible_area.position.y,BLACK)
	fill(visible_area.position.x,815.,visible_area.size.x,visible_area.end.y-815.,BLACK)
	gradient(Rect2(visible_area.position.x,604.,visible_area.size.x,212.),palette(BLACK,.0),palette(BLACK,.93))
	var cue:Array=r.spoken(t)
	if not cue.is_empty():
		centered(cue[0],800.,716.,19,WARM,HAND,1)
		centered(cue[1],800.,767.,29,CREAM,SERIF,3)
	if t>1.456:
		badge_button("skip37",Rect2(1293.,834.,221.,44.),("B" if g.pad_active else "Esc")+"    略过演出",palette(PALE,.746),18)
	if t<4.91 or r.end_index==0 and t>8.17:
		var label:="九月十八日        清晨" if r.end_index==0 and t>8.17 else "永 安     /     05 : 17"
		letter(label,102.,843.,16,3.,PALE,HAND)

func end_card37()->void:
	var r=g.roll
	var index:int=r.end_index
	var warm:bool=index==2
	var label:String=r.TITLES37[index]
	var img:String=["r37_official","r37_emptyroom","r37_zero"][index]
	cover(Color("121916") if warm else Color("0a0d0d"))
	var colour:Color=[Color("4b271c"),Color("243d45"),Color("52412c")][index]
	gradient(visible_area,palette(BLACK,.07),palette(colour,.619),true)
	var photo:=Rect2(713.,161.,768.,569.)
	rotate_page(photo.get_center(),-.041 if warm else .046)
	photo_print(photo,asset(img),19.,54.,Color("ffecd5"))
	letter("永 安       /       "+("三月七日" if warm else "九月十八日"),762.,669.,21,3.,FIBRE,HAND)
	txt(["37","—","00"][index],1433.,663.,26,FIBRE,MONO,RIGHT)
	if warm:
		rule(1237.,683.,1321.,672.,palette(INK,.512))
		txt("别修了。",1239.,642.,21,INK,HAND)
	restore()
	letter("留 影    /    第 三 十 七 张 底 片",123.,131.,19,3.,GOLD)
	rule(123.,187.,563.,187.,palette(GOLD,.418))
	letter(label,117.,221.,67,11.,CREAM,heading)
	paragraph(r.ENDS37[index],124.,351.,478.,26,PALE,SERIF,1.714)
	var total:int=(r.medals&1)+((r.medals>>1)&1)+((r.medals>>2)&1)
	txt("已冲印   %d / 3"%total,124.,497.,19,GOLD if r.award_ok else SIGNAL,medium)
	for k in 3:
		var box:=Rect2(278.+k*84.,491.,66.,39.)
		var found:bool=(r.medals&(1<<k))!=0
		draw_rect(box.grow(2.),GOLD if k==index else FRAME,false,1.27)
		if found:crop(asset(["r37_official","r37_emptyroom","r37_zero"][k]),box)
		else:centered("·",box.get_center().x,box.get_center().y,20,PALE)
	if not r.award_ok:txt("记录未写入。剧情进度保留在分支之前。",122.,554.,19,SIGNAL,medium)
	soft_button("take37","回照相馆" if warm else "返回标题",Rect2(121.,603.,369.,64.),true,true,24)
	var ok:bool=not r.fork.is_empty()
	soft_button("fork37","回到第 37 张",Rect2(121.,688.,369.,58.),false,ok,22)
	badge_button("watchend",Rect2(123.,768.,367.,47.),"再看一次",GOLD,20)
	txt("LAST EXPOSURE       /       2006.09.18",1461.,817.,16,PALE,MONO,RIGHT)

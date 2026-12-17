extends "res://scripts/film37/last_ui.gd"
## The film ends with a print and the date on the back. No scare follows
## the family recording. All ending dialogue has a timed caption track.

func workshop()->void:
	match g.roll.work:
		"archive37":ending_album()
		"show37":cut37()
		"cardend":end_card37()
		"slipprint":receipt_preview()
		_:super.workshop()

func gallery_screen()->void:
	super.gallery_screen()
	var r=g.roll
	var kept:int=r.album.count(r.medals)
	if kept>0:
		var area:=Rect2(1125.,89.,367.,68.)
		var over:=soft_button("gallery37","新篇结局底片　 %d / 3"%kept,area,false,true,22)
		var ink:=INK if over else GOLD
		aperture(Vector2(1160.,123.),11.,ink,.134)
		rule(1455.,114.,1464.,123.,ink,2.3)
		rule(1464.,123.,1455.,132.,ink,2.3)
	else:txt("看过新篇结局后，也能从这里重放。",1491.,118.,21,PALE,medium,RIGHT)

func ending_album()->void:
	var r=g.roll
	var album=r.album
	var count:int=album.count(r.medals)
	cover(Color("0e1211"))
	gradient(visible_area,palette(Color("723c28"),.417),palette(Color("27302e"),.067),true)
	crop(GRAIN,visible_area,Color(.7,.65,.52,.06))
	letter("永安照相馆   /   留存联",103.,78.,20,4.,GOLD,medium)
	letter("结局底片",96.,124.,52,8.,CREAM,heading)
	txt("已冲印   %d  /  3"%count,1495.,161.,22,JADE,medium,RIGHT)
	rule(103.,223.,1496.,223.,palette(CREAM,.282))
	var film:=Rect2(101.,276.,1397.,344.)
	fill(99.,280.,1402.,349.,palette(BLACK,.84))
	draw_rect(film,Color("37271c"))
	crop(PAPER,film,Color(.34,.23,.12,.271))
	perf(film,Color("101311"),46)
	var selected:=-1
	for i in 3:
		var x:=126.+458.*i
		var visible_print:bool=album.unlocked(r,i)
		var panel:=Rect2(x,305.,431.,283.)
		var over:=hit(album.IDS[i],Rect2(x,297.,431.,429.),visible_print)
		if over:selected=i
		draw_rect(panel.grow(4.),Color("160f0b"))
		if visible_print:
			crop(asset(album.IMAGES[i]),panel,Color.WHITE if over else Color("ccc0a8"))
			crop(PAPER,panel,Color(.99,.69,.47,.068))
			var tag:=Rect2(x+13.,633.,405.,84.)
			rotate_page(tag.get_center(),[-.017,.016,-.013][i])
			paper(tag,Color("f7eacf") if over else Color("d4c8b1"))
			letter(r.TITLES37[i],tag.position.x+23.,650.,30,4.,INK,HAND)
			var take:Dictionary=album.entries.get(i,{})
			var note:="早期冲印"
			if not take.is_empty():note=r.review.clock(take.seconds)+"    "+str(take.prints.size())+" 张随拍"
			txt(note,tag.end.x-24.,661.,18,FIBRE,medium,RIGHT)
			restore()
			if over:
				draw_rect(panel.grow(3.),GOLD,false,2.)
				corners(panel.grow(11.),18.,CREAM,2.2)
		else:
			crop(PAPER,panel,Color("241a15"))
			aperture(panel.get_center(),25.,palette(GOLD,.303),.29*i)
			centered("未冲印",panel.get_center().x,673.,22,palette(PALE,.631),SERIF)
		txt("0%d"%[i+1],x+4.,587.,15,GOLD,MONO)
		txt("YONG AN   37",panel.end.x-4.,587.,14,palette(GOLD,.66),MONO,RIGHT)
	rule(103.,766.,1496.,766.,palette(CREAM,.282))
	back_line("返回")
	var tip:="只重放已经看到的结局。调查和重访的进度都会保留。"
	if selected>=0 and not album.entries.has(selected):tip="早期冲印只保留了结局，未记录当时的照片和用时。"
	txt(tip,398.,803.,21,PALE,medium)
	keyhint("A" if g.pad_active else "E","放映",1370.,803.,CREAM)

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
	elif r.end_index==0 and g.opts.captions and not r.last_knocks.is_empty() and t<r.FINAL_CALL+2.55:
		var notes:=PackedStringArray()
		for beat:int in r.last_knocks:notes.append("重" if beat else "轻")
		centered("〔 镜子里　·　"+"　".join(notes)+" 〕",800.,766.,24,CREAM,HAND,2)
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
	var img:String=r.album.IMAGES[index]
	cover(Color("121916") if warm else Color("0a0d0d"))
	var colour:Color=[Color("4b271c"),Color("243d45"),Color("52412c")][index]
	gradient(visible_area,palette(BLACK,.07),palette(colour,.619),true)
	var photo:=Rect2(713.,161.,768.,569.)
	rotate_page(photo.get_center(),-.041 if warm else .046)
	photo_print(photo,asset(img),19.,54.,Color("ffecd5"))
	letter("永 安       /       "+("三月七日" if warm else "九月十八日"),762.,669.,21,3.,FIBRE,HAND)
	txt(["37","—","00"][index],1433.,663.,26,FIBRE,MONO,RIGHT)
	if warm:
		rule(1237.,702.,1321.,697.,palette(INK,.512))
		txt("别修了。",1239.,666.,21,INK,HAND)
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
		if found:crop(asset(r.album.IMAGES[k]),box)
		else:centered("·",box.get_center().x,box.get_center().y,20,PALE)
	if not r.award_ok:txt("记录未写入。剧情进度保留在分支之前。",122.,554.,19,SIGNAL,medium)
	var leave:="回照相馆" if warm else "返回标题"
	if r.album.watching:leave="返回结局底片"
	soft_button("take37",leave,Rect2(121.,603.,369.,64.),true,true,24)
	if r.album.watching:
		txt("本次回放不改变进度。" if r.album.personal else "旧版记录没有当次照片和回顾。",122.,708.,20,PALE,medium)
	else:soft_button("fork37","回到第 37 张",Rect2(121.,688.,369.,58.),false,not r.fork.is_empty(),22)
	badge_button("watchend",Rect2(123.,768.,367.,47.),"再看一次",GOLD,20)
	badge_button("receipt37",Rect2(702.,775.,286.,62.),("X" if g.pad_active else "P")+"　加印取件联",GOLD,23)
	if g.review_available():badge_button("review37",Rect2(1196.,775.,286.,62.),("Y" if g.pad_active else "Tab")+"　本卷回顾",CREAM,22)

func receipt_row(area:Rect2,kind:String,keys:String,title:String,index:int,count:int)->void:
	var can_switch:=count>1
	var x:=area.position.x
	var y:=area.position.y
	var right:=area.end.x
	txt(title,x,y,23,CREAM,medium)
	if can_switch:keycap(keys,right-84.,y+2.,18,GOLD)
	var bar:=Rect2(x,y+49.,area.size.x,62.)
	draw_rect(bar,palette(FRAME,.53))
	if can_switch:
		soft_button(kind+"_prev","‹",Rect2(x,y+49.,58.,62.),false,true,32)
		soft_button(kind+"_next","›",Rect2(right-58.,y+49.,58.,62.),false,true,32)
	centered("%02d   /   %02d"%[index+1,maxi(1,count)],bar.get_center().x,bar.get_center().y,23,CREAM,MONO)

func receipt_preview()->void:
	var art=g.roll.receipt
	cover(Color("101411"))
	gradient(visible_area,palette(Color("694f31"),.37),palette(BLACK,.21),true)
	var area:=Rect2(76.,102.,1020.,680.)
	if art.ready and is_instance_valid(art.printer):
		draw_rect(Rect2(area.position+Vector2(9.,14.),area.size),palette(BLACK,.636))
		var tex:Texture2D=art.printer.get_texture()
		# Viewport textures have no mipmaps. Average four bilinear samples
		# across each display pixel so pen strokes survive a small window.
		var size_px:=tex.get_size()
		var pitch:=size_px/(area.size*fit)
		if pitch.x<=1.51:
			draw_texture_rect(tex,area,false)
		else:
			var sample:=0
			for x:float in [-.25,.25]:
				for y:float in [-.25,.25]:
					sample+=1
					var source:=Rect2(pitch*Vector2(x,y),size_px)
					draw_texture_rect_region(tex,area,source,palette(WHITE,1./sample))
	elif not art.error.is_empty():missing_photo(area)
	else:centered("正在显影",588.,445.,28,CREAM,HAND)
	letter("永安   /   取件联",1156.,110.,33,4.,CREAM,heading)
	txt("JPG    2400 × 1600",1159.,179.,19,GOLD,MONO)
	rule(1158.,239.,1505.,239.,palette(GOLD,.47))
	var source_label:="照相馆存底" if art.stock or art.own.is_empty() else "我的照片"
	receipt_row(Rect2(1158.,278.,346.,112.),"shot","← →" if g.pad_active else "A D",source_label,art.selected,art.own.size()+int(art.stock))
	receipt_row(Rect2(1158.,437.,346.,112.),"old","LB RB" if g.pad_active else "Q R","旧照　"+art.caption,art.memory,art.past.size())
	if not art.error.is_empty():
		paragraph(art.error,1158.,583.,349.,20,SIGNAL,medium)
	elif art.saved.is_empty():
		paragraph(art.note,1158.,577.,346.,23,CREAM,HAND,1.59)
	else:
		txt("已保存到本机",1158.,577.,21,GOLD,medium)
		txt(art.saved.get_file(),1158.,620.,17,CREAM,MONO)
	if art.missing:
		soft_button("stock37",("A" if g.pad_active else "E")+"　改用北桥巷旧照",Rect2(1158.,695.,347.,67.),true,true,22)
	elif art.saved.is_empty():
		var prompt:=("A" if g.pad_active else "E")+"　保存取件联"
		soft_button("stamp37","正在印制" if art.busy else prompt,Rect2(1158.,695.,347.,67.),true,art.ready and not art.busy,23)
	else:
		soft_button("folder37","查看文件夹",Rect2(1158.,695.,347.,67.),false,true,23)
	return_from_page("返回结局")

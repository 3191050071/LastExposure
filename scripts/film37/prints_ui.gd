extends "res://scripts/film37/frame.gd"
## Handwritten letter, perspective match, proof easel and a pocket notebook.
const Guide=preload("res://scripts/film37/guide.gd")
const LANE=preload("res://art/prints/r37_lane.png")
const GLASS=Color("98c5ba")
const CARD=Color("ecdcb6")
const OXIDE=Color("9b3822")
const FIBRE=Color("483e33")

func workshop()->void:
	match g.roll.work:
		"roll":reel_entry()
		"trials":workshop_menu()
		"replace":restart_prompt()
		"letter":envelope()
		"matched":old_street()
		"ticket":ticket()
		"fuse":electricity()
		"crop":cropping()
		"whole":proof("r37_jasmine","画框外面","右边那扇柜门里，有个人一手托着镜头，一手按下快门。","收好整张照片")
		"backphoto":proof("r37_back","背影","这是我。刚刚站在这里的我。相片下面，还粘着一张影棚的底片。","揭开底片")
		"double":double_print()
		"book":notebook()
		"sleeve37":print_sleeve()
		"inspect37":enlarged_photo()
		_:super.workshop()

func reel_entry()->void:
	var r=g.roll
	var saved:bool=not r.story_save.is_empty()
	cover(palette(BLACK,.856))
	gradient(visible_area,Color("111614"),palette(Color("1e1815"),.073),true)
	var fig:=Rect2(739.,125.,687.,532.)
	rotate_page(fig.get_center(),.07)
	photo_print(fig,LANE,15.,54.,Color("caaa87"))
	letter("北桥巷      一九九六",790.,610.,21,3.,INK,HAND)
	restore()
	fig=Rect2(851.,278.,613.,452.)
	rotate_page(fig.get_center(),-.084)
	photo_print(fig,asset("r37_empty"),16.,49.)
	txt("取件　　九月十七日",888.,686.,21,INK,HAND)
	stamp(Vector2(1342.,640.),"待取",49.,91.,RUST)
	restore()
	letter("LAST EXPOSURE      /      ROLL 37",114.,123.,18,3.,GOLD)
	letter("第三十七张底片",105.,187.,57,5.,CREAM,heading)
	paragraph("父亲失踪第七天，派出所在照相馆找到一封给我的信。爸爸叫我回来，取一张十年前的照片。",113.,325.,502.,27,PALE,SERIF,1.68)
	if saved:
		soft_button("read37","继续调查",Rect2(115.,495.,267.,62.),true)
		var point=Guide.chapter(r.story_save.stage)
		txt(Guide.TITLES[point],411.,510.,22,CREAM,heading)
		txt(r.review.clock(r.story_save.seconds),411.,541.,16,GOLD,MONO)
	soft_button("begin37","重新开始" if saved else "拆开来信",Rect2(115.,577. if saved else 501.,267.,62.),not saved)
	badge_button("trial_menu",Rect2(114.,666.,262.,57.),"独立试片　·　含谜底",GOLD,20)
	txt("新篇和经典篇各自保存进度。",114.,751.,18,PALE)
	back_line("返回标题")

func restart_prompt()->void:
	cover(palette(BLACK,.945))
	centered("要重新拆开这封信吗？",800.,302.,41,CREAM,heading)
	centered("本篇的调查进度将被替换。已解锁的结局会保留。",800.,408.,24,PALE)
	soft_button("back","保留进度",Rect2(492.,548.,280.,63.))
	soft_button("begin37","重新开始",Rect2(830.,548.,280.,63.),true)

func envelope()->void:
	cover(palette(BLACK,.812))
	gradient(visible_area,palette(Color("0c1614"),.896),palette(BLACK,.36),true)
	var sheet_rect:=Rect2(120.,156.,725.,575.)
	rotate_page(sheet_rect.get_center(),-.028)
	paper(sheet_rect,CARD)
	for j in 7:rule(172.,307.+j*51.,788.,307.+j*51.,palette(Color("6b7970"),.35),1.)
	letter("永 安 照 相 馆",171.,204.,20,7.,RUST,heading)
	paragraph("宁宁，\n　　信封里有一张老照片。\n　　钥匙还搁在以前的地方，\n就是你小时候够不着的地方。\n　　今年，回来取照片吧。",170.,264.,603.,32,FIBRE,HAND,1.6)
	txt("爸　　九月十日",509.,571.,32,INK,HAND)
	stamp(Vector2(734.,576.),"建国",46.,78.,palette(RUST,.73))
	restore()
	var p:=Rect2(781.,164.,669.,445.)
	rotate_page(p.get_center(),.07)
	photo_print(p,LANE,15.,54.,Color("ffeac9"))
	txt("周记车行　　1996",811.,563.,23,INK,HAND)
	restore()
	letter("2006.09.17    /    北桥巷",128.,72.,19,3.,GOLD,medium)
	paragraph("爸失踪七天了。派出所在他的店里找到这封信。明早，这条巷子就要拆了。",888.,670.,554.,24,CREAM,SERIF,1.58)
	soft_button("accept","出发",Rect2(1123.,792.,317.,58.),true)
	keyhint("A" if g.pad_active else "E","收起旧照",151.,802.,CREAM)

func ticket()->void:
	cover(palette(BLACK,.86))
	var p:=Rect2(280.,213.,1040.,469.)
	rotate_page(p.get_center(),-.025)
	paper(p,CARD)
	draw_rect(p.grow(-27.),OXIDE,false,2.)
	letter("永安照相馆　取件联",353.,276.,40,6.,INK,heading)
	letter("Nº   0037",1226.,286.,28,3.,RUST,MONO,RIGHT)
	rule(347.,361.,1254.,361.,RUST)
	letter("顾客　周宁　　　经手　周建国",354.,392.,27,4.,INK,HAND)
	letter("拍摄　1996 年 9 月 17 日",354.,476.,28,2.,FIBRE,HAND)
	letter("取件　2006 年 9 月 17 日",354.,556.,28,2.,FIBRE,HAND)
	stamp(Vector2(1093.,443.),"全家福",69.,158.,RUST)
	restore()
	soft_button("back","收好",Rect2(667.,750.,263.,58.),true)

func old_street()->void:
	cover(palette(BLACK,.816))
	var p:=Rect2(96.,126.,969.,626.)
	rotate_page(p.get_center(),-.026)
	photo_print(p,LANE,15.,62.)
	txt("车行的老招牌。那截红头绳，是我系的。",148.,703.,25,FIBRE,HAND)
	restore()
	letter("取件人   /   1996",1118.,265.,18,4.,GOLD,medium)
	paragraph("是我。\n那时的我，就算踮起脚尖也够不到……",1117.,327.,365.,31,CREAM,heading,1.63)
	soft_button("take","收起旧照",Rect2(1121.,582.,311.,61.),true)

func play_screen()->void:
	super.play_screen()
	if not g.roll.story():return
	var r=g.roll
	if r.comparison>.001 and g.street.active:
		var a:float=r.comparison
		var h:=visible_area.size.y
		var sheet:=Rect2(CENTER-Vector2(h*16./9.,h)*.5,Vector2(h*16./9.,h))
		var rect:=sheet.grow(-h*.106)
		var paper_offset:=Vector2(.0,(1.-smoothstep(.0,1.,a))*283.)
		rect.position+=paper_offset
		var uv:=Rect2((rect.position-paper_offset-sheet.position)/sheet.size,rect.size/sheet.size)
		var src:=Rect2(uv.position*LANE.get_size(),uv.size*LANE.get_size())
		draw_rect(rect.grow(11.),palette(CARD,.11*a))
		draw_texture_rect_region(LANE,rect,src,palette(Color("ffecda"),a*(.39+.55*r.wheel_match)))
		draw_rect(rect.grow(6.),palette(CREAM,.71*a),false,11.)
		corners(rect.grow(17.),34.,palette(GOLD,a),2.)
		var msg:String=r.photo_tip
		fill(482.,735.,636.,63.,palette(BLACK,.844*a))
		centered(msg,800.,765.,24,palette(JADE if r.reached else CREAM,a),medium)
		fill(482.,799.,636.*r.wheel_match,3.,JADE)
		centered("松开或再按 LT 收起" if g.pad_active else ("松开右键收起" if g.opts.hold else "再按右键收起"),800.,846.,19,CREAM,medium,2)
	elif r.badge>0 and r.update_time>.0 and not g.player.aiming:
		var y:=343. if g.preview_time>.0 and g.preview_tex!=null else 122.
		txt("手册已更新",1520.,y,18,palette(GOLD,minf(1.,r.update_time*1.4)),medium,RIGHT,-1.,3)

func intro_screen()->void:
	if not g.roll.story():super.intro_screen();return
	var t:float=g.mode_time
	cover(palette(BLACK,1.-smoothstep(.04,3.77,t)))
	film_bars(79.)
	letter("二〇〇六年　九月十七日",137.,161.,25,5.,palette(CREAM,smoothstep(.18,.94,t)),heading)
	letter("北桥巷　　十七号",139.,223.,19,7.,palette(GOLD,smoothstep(.62,1.51,t)),heading)
	centered("爸，明天一早他们就来拆房子了。你到底在哪儿？",800.,733.,27,palette(CREAM,smoothstep(.02,.5,t)*(1.-smoothstep(6.,7.,t))),heading,4)
	txt("A　跳过" if g.pad_active else "E　跳过",1466.,844.,20,PALE,medium,RIGHT)

func station_title(number:String,title:String,line:String,x:=1108.)->void:
	fill(x-61.,visible_area.position.y,visible_area.end.x-x+63.,visible_area.size.y,Color("0c100f"))
	letter(number,x,96.,17,3.,GOLD)
	letter(title,x-4.,148.,41,5.,CREAM,heading)
	paragraph(line,x,246.,379.,24,PALE,SERIF,1.65)
	if g.roll.warning_time>.0:
		paragraph(g.roll.warning,x,694.,375.,20,SIGNAL,medium,1.38)

func station_foot(controls:Array)->void:
	rail(786.)
	badge_button("back",Rect2(62.,813.,163.,49.),("B" if g.pad_active else "Esc")+"  离开",PALE,19)
	for i in controls.size():
		var spec:Array=controls[i]
		keyhint(spec[1] if g.pad_active else spec[0],spec[2],303.+i*(853./controls.size()),822.,CREAM)
	reset_hint(Vector2(1236.,815.))

func electricity()->void:
	var r=g.roll
	var b:=int(r.facts.get("breakers",0))
	var msg:="爸爸的字条上写着，先照亮客人和底片，最后才是我看账的地方。"
	if r.hint==1:msg="前厅是接待客人的地方。冲底片需要暗房的红灯。"
	elif r.hint==2:msg="先分别按亮前厅和暗房，再按柜台。顺序错了会跳闸，可以重新来过。"
	station_title("CIRCUIT    /    03","分路电闸",msg)
	for i in 3:
		var on:bool=b&(1<<i)!=0
		var x:=1108.
		var y:=421.+i*79.
		var rect:=Rect2(x,y,385.,66.)
		var over:=hit("circuit"+str(i),rect)
		draw_rect(rect,palette(JADE if on else CREAM,.134 if over else .047))
		draw_rect(rect,palette(JADE if on else GOLD,.72 if over else .25),false,1.2)
		if over:corners(rect,13.,GOLD)
		centered(["前厅","暗房","柜台"][i],x+79.,y+32.,24,CREAM,heading)
		txt("合闸" if on else "断开",x+237.,y+17.,22,JADE if on else PALE)
		draw_circle(Vector2(x+334.,y+33.),7.,JADE if on else FRAME)
	station_foot([["W S","↑ ↓","选线路"],["E","A","扳动"]])

func proof(key:String,title:String,description:String,cta:String)->void:
	cover(palette(BLACK,.929))
	var p:=Rect2(112.,131.,924.,659.)
	rotate_page(p.get_center(),-.031)
	photo_print(p,asset(key),17.,51.,Color("ffeece"))
	txt("永 安    /    1 3 5",147.,746.,19,FIBRE,HAND)
	restore()
	letter("CONTACT   PRINT",1119.,209.,18,3.,GOLD)
	letter(title,1117.,282.,38,3.,CREAM,heading)
	paragraph(description,1119.,397.,361.,25,PALE,SERIF,1.63)
	soft_button("take",cta,Rect2(1122.,646.,332.,62.),true)

func cropping()->void:
	var r=g.roll
	var f:Dictionary=r.facts
	var done:bool=f.get("developed",false)
	var scale_step:=clampi(int(f.get("enlarge",4)),0,5)
	var k:=1.+scale_step*.28
	var offset:=Vector2(clampi(int(f.get("cropx",3)),-6,6),clampi(int(f.get("cropy",0)),-4,4))
	var origin:=Vector2(536.,409.)
	var white:=Rect2(origin-Vector2(427.,287.),Vector2(854.,574.))
	var size:=Vector2(793.,529.)*k
	var image:=Rect2(origin-size*.5+offset*Vector2(111.,62.),size)
	var clip:=white.intersection(image)
	cover(Color("141916"))
	gradient(visible_area,palette(Color("7e2c17"),.42),palette(BLACK,.0),true)
	lightbox(origin,white.size+Vector2(74.,74.))
	draw_rect(white,Color("c1ac84"))
	draw_rect(image.grow(18.).intersection(white),Color("211a14"))
	if clip.has_area():
		var texture=asset("r37_jasmine")
		var source:=Rect2((clip.position-image.position)/size*texture.get_size(),clip.size/size*texture.get_size())
		draw_texture_rect_region(texture,clip,source,Color("ffe4c7") if done else Color("ff9b61"))
	for i in 20:
		for y in [image.position.y-13.,image.end.y+6.]:
			var p:=Vector2(image.position.x+13.+i*size.x/20.,y)
			if white.grow(-8.).has_point(p):fill(p.x,p.y,6.,5.,GOLD)
	if r.detail_phase>0.:
		var glow:=smoothstep(.0,.36,r.detail_phase)*(1.-smoothstep(.4,1.38,r.detail_phase))
		draw_rect(white,palette(CREAM,glow*(.21 if g.opts.reduced else .73)))
	corners(white,26.,WHITE,3.)
	letter("ORIGINAL     /     1 : %.2f"%k,116.,51.,17,2.,GOLD)
	var msg:="爸爸留下的裁框，刚好够印一张单人像。先照着他的方式印一遍。"
	if done:msg="她肩上有半只手。缩小倍率，再移动原底，直到黑色的四边都回到白框里。"
	if r.hint>0:msg="先开灯印一次。缩小倍率后左右移动照片，看看原先被剪掉的画面。" if r.hint==1 else "印完第一张，缩小四格，向左移三格，重新曝光。"
	station_title("ENLARGER    /    01","放大机",msg)
	if done:
		soft_button("wider","缩小",Rect2(1108.,428.,185.,49.),false,true,21)
		soft_button("closer","放大",Rect2(1308.,428.,185.,49.),false,true,21)
		for i in 4:
			soft_button(["panleft","panup","pandown","panright"][i],["←","↑","↓","→"][i],Rect2(1108.+i*99.,496.,87.,53.),false,true,21)
	soft_button("expose","再印一张" if done else "按原框印相",Rect2(1108.,601.,385.,64.),true,r.detail_phase<=.0,22)
	station_foot([["WASD","方向键","移动"],["Q R","LB RB","倍率"],["E","A","印相"]])

func double_print()->void:
	var r=g.roll
	var n:=clampi(int(r.facts.get("proofs",0)),0,3)
	cover(Color("160e0a"))
	var base:=Rect2(165.,78.,762.,521.)
	var tex:=asset("r37_extra" if n>=2 else "r37_empty")
	if n>=1:
		photo_print(base,tex,15.,35.,Color("ffeed2"))
		if n==2 and r.ui_timer<=.7:draw_rect(base,palette(WHITE,.14))
	else:
		paper(base,Color("bc9f77"))
		centered("相  纸",544.,318.,32,OXIDE,HAND)
	if r.detail_phase>0.:
		var k:=smoothstep(.0,.44,r.detail_phase)*(1.-smoothstep(.55,1.388,r.detail_phase))
		draw_rect(base,palette(Color("fff4cb"),k*(.14 if g.opts.reduced else .64)))
	if n==3:
		rotate_page(Vector2(347.,575.),-.109)
		photo_print(Rect2(91.,409.,454.,319.),asset("r37_empty"),11.,27.)
		txt("原底",108.,702.,17,INK,HAND)
		restore()
	else:
		var strip:=Rect2(109.,633.,872.,103.)
		draw_rect(strip,Color("473126"))
		for j in 45:
			for y in [637.,722.]:fill(118.+j*19.,y,10.,8.,Color("dbc495"))
		for j in 6:
			crop(asset("r37_empty"),Rect2(137.+j*139.,650.,128.,67.),Color("aa9b6b") if j!=3 else WHITE)
		corners(Rect2(549.,647.,136.,74.),11.,CREAM,2.)
	var lines:=["影棚的试照。在同一张原底上印两份，是爸爸以前教我排查坏相纸的办法。","两把空椅。别碰底片，只换一张相纸。","多了一个人。把底片抽出来，看看问题到底出在哪儿。","原底里空着的那把椅子，印出来却坐了人。试试去影棚看看。"]
	var line:String=lines[n]
	if r.hint>0:line="按下曝光键两次，然后抽走底片。注意左边的椅子。"
	station_title("DUPLICATE    /    02","同一张原底",line)
	letter("印相    %02d   /   02"%mini(n,2),1111.,508.,21,2.,GOLD,medium)
	soft_button("expose",["第一次曝光","换纸重印","抽走底片","记下异常"][n],Rect2(1108.,600.,383.,64.),true,r.detail_phase<=.0,22)
	station_foot([["E","A","继续"]])

func journal_photo(id:String,tab:int)->Texture2D:
	var key:String=("$"+id) if tab==2 else Guide.RECORDS[id][2]
	if tab!=2 and id=="lostmeal" and not g.roll.prints.has("fish"):key="$news"
	if tab!=2 and id=="washvoice" and g.roll.prints.has("under37"):key="$under37"
	if key.begins_with("$"):
		var file:String=g.roll.prints.get(key.substr(1),"")
		return g.store.photo(file)
	return asset(key)

func missing_photo(rect:Rect2)->void:
	draw_rect(rect,Color("342e25"))
	corners(rect.grow(-11.),26.,palette(GOLD,.81))
	centered("原片缺失",rect.get_center().x,rect.get_center().y-23.,27,CREAM,heading)
	centered("这张相片已不在底片袋里。",rect.get_center().x,rect.get_center().y+26.,19,PALE,HAND)

func paper_key(key:String,words:String,x:float,y:float)->void:
	var wide:=keycap(key,x,y,18,CREAM)
	txt(words,x+wide+13.,y,21,CREAM,medium)

func return_from_page(label:String)->void:
	if hit("back",Rect2(85.,798.,202.,63.)):corners(Rect2(85.,798.,202.,63.),10.,GOLD)
	paper_key("B" if g.pad_active else "Esc",label,106.,813.)

func notebook()->void:
	var r=g.roll
	var tab:int=r.section
	var records:Array=r.entries()
	var index:=clampi(r.leaf,0,maxi(0,records.size()-1))
	cover(palette(BLACK,.89))
	letter("调查手册",101.,74.,36,6.,CREAM,heading)
	var audio_tag:bool=r.splice_box.available(r)
	if r.sleeve.available(r) or audio_tag:
		var tag:=Rect2(321.,71.,201.,57.)
		var over:=hit("align37" if audio_tag else "sleeve37",tag,true,false)
		draw_rect(tag,palette(RUST,.88 if over else .45))
		paper_key("X","比对磁带" if audio_tag else "空椅夹页",343.,84.)
		var pending:bool=r.splice_box.pending(r) if audio_tag else r.sleeve.pending(r)
		if pending:
			var at:=Vector2(tag.end.x-12.,tag.position.y+3.)
			draw_colored_polygon(PackedVector2Array([at,at+Vector2(9.,-9.),at+Vector2(9.,8.)]),GOLD)
		if over:corners(tag,10.,GOLD)
	for i in 4:
		var rect:=Rect2(555.+i*237.,68.,207.,67.)
		var over:=hit("tab37_"+str(i),rect)
		if i==tab or over:
			draw_rect(rect,palette(RED,.19 if i==tab else .09))
			rule(rect.position.x,rect.end.y,rect.end.x,rect.end.y,GOLD,2.)
		centered(["现场记录","声音回放","我的照片","地图"][i],rect.get_center().x,rect.get_center().y,23,GOLD if i==tab else PALE,medium)
	if tab==3:
		if g.street.active:lane_map()
		else:album_map()
	else:
		paper(Rect2(112.,184.,1376.,560.),Color("ede0c3"))
		if records.is_empty():
			centered("拍下的画面会留在这里。",800.,454.,32,FIBRE,HAND)
		else:
			var key:String=records[index]
			var photo:=journal_photo(key,tab)
			var p:=Rect2(175.,242.,571.,418.)
			rotate_page(p.get_center(),-.031)
			photo_print(p,photo,13.,36.)
			if not photo:missing_photo(Rect2(188.,255.,545.,356.))
			txt("NO.  %02d   /   %02d"%[index+1,records.size()],197.,625.,18,FIBRE,MONO)
			restore()
			hit("photo37",p,true,false)
			var name_tag:String=Guide.RECORDS[key][0] if tab!=2 else ("随拍　"+key.substr(4) if key.begins_with("shot") else "拍摄记录")
			letter(name_tag,831.,251.,34,4.,INK,heading)
			rule(835.,328.,1414.,328.,palette(INK,.46))
			var desc:="相机里留下的现场。按 A 放大照片。" if g.pad_active else "相机里留下的现场。按 E 或点击照片检查画面。"
			if tab!=2:desc=Guide.RECORDS[key][1]
			paragraph(desc,837.,365.,566.,25,FIBRE,HAND,1.68)
			var replay:bool=tab==1
			soft_button(r.book_button(),"重听" if replay else "放大",Rect2(831.,580.,161.,57.),true,true,21)
			if tab==0 and not Guide.RECORDS[key][3].is_empty():
				soft_button("replay37","重听",Rect2(1005.,580.,107.,57.),false,true,20)
			soft_button("page_prev","上一页",Rect2(1126.,580.,134.,57.),false,true,20)
			soft_button("page_next","下一页",Rect2(1281.,580.,134.,57.),false,true,20)
			txt(g.goal_text(),836.,669.,20,OXIDE,medium)
	return_from_page("合上")
	paper_key("← →" if g.pad_active else "A D","分类",502.,813.)
	if tab!=3:
		paper_key("LB RB" if g.pad_active else "Q R","翻页",754.,813.)
		if not records.is_empty():paper_key("A" if g.pad_active else "E","重听" if tab==1 else "放大",1021.,813.)
	elif r.choosing_stop():
		paper_key("LB RB" if g.pad_active else "Q R","换目的地",747.,813.)
		paper_key("A" if g.pad_active else "E","切换指路",1064.,813.)
	else:paper_key("A" if g.pad_active else "E","切换指路",754.,813.)

func enlarged_photo()->void:
	cover(palette(BLACK,.948))
	var image:=journal_photo(g.roll.page_id,g.roll.section)
	if image:crop(image,Rect2(179.,62.,1242.,699.),WHITE,true)
	else:missing_photo(Rect2(293.,76.,1014.,676.))
	return_from_page("返回手册")

func print_sleeve()->void:
	var r=g.roll
	var roll_view=r.sleeve
	cover(Color("0a0e0e"))
	gradient(visible_area,palette(Color("604633"),.28),palette(BLACK,.04),true)
	var frame:=Rect2(82.,72.,1002.,722.)
	# Printed edges stay registered between all views. Only the loose copy
	# carries Ning's pencil ring around the foot of the chair.
	var inner:=Rect2(98.,88.,970.,970.*2./3.)
	paper(frame,Color("f6e9ce"))
	crop(asset(roll_view.texture_key()),inner,Color("fff4df"))
	crop(PAPER,inner,Color(1.,.79,.47,.045))
	draw_rect(inner,palette(INK,.68),false,1.4)
	if roll_view.selected==2:
		var mark:=inner.position+inner.size*Vector2(.259,.846)
		for k in 2:
			draw_arc(mark+Vector2(k*2.,-k*3.),29.+k*2.,-.72-k*.38,5.34+k*.22,45,palette(Color("d24c31"),.847-k*.267),1.91-k*.56,true)
	letter("永安照相馆    /    九月十七日",112.,748.,21,3.,INK,HAND)
	txt("Nº   0037",1052.,751.,19,FIBRE,MONO,RIGHT)
	letter("CONTACT    /    135",1142.,113.,17,2.,GOLD,MONO)
	letter("空椅",1139.,163.,40,6.,CREAM,heading)
	for i in 3:
		var area:=Rect2(1141.,273.+82.*i,364.,66.)
		var over:=hit("impression"+str(i),area)
		var here:bool=i==roll_view.selected
		draw_rect(area,palette(RUST,.55) if here else palette(CREAM,.05))
		if here or over:corners(area,12.,GOLD)
		txt(["01","02","—"][i],area.position.x+22.,area.position.y+19.,19,GOLD,MONO)
		txt(roll_view.LABELS[i],area.position.x+97.,area.position.y+15.,24,CREAM if here else PALE,medium)
	paragraph(roll_view.note(),1145.,574.,344.,25,CREAM,HAND,1.64)
	return_from_page("返回手册")
	paper_key("LB RB" if g.pad_active else "Q R","切换印相",595.,813.)
	paper_key("A" if g.pad_active else "E","下一张",901.,813.)

# Match the actual shop bays. One transform for the streetscape, direction
# arrow, approach points and sight lines despite the paper's unequal scales.
const LANE_ZERO=Vector2(833.,267.)
const LANE_SCALE=Vector2(49.,36.)
const LANE_STORES=[
	[-13.45,-11.21,"五金店"],[-11.21,-5.4,"北桥理发室"],
	[-5.4,5.4,"永安照相馆"],[5.4,11.,"周记自行车行"],[11.,12.18,"音像"],
	[-13.45,-12.2,"旅社"],[-12.2,-6.1,"南门百货"],[-6.1,.0,"惠民洗染店"],
	[.0,6.1,"红星印务"],[6.1,12.18,"平安小食堂"]]

func lane_xy(world:Vector3)->Vector2:
	return LANE_ZERO+g.roll.LanePlan.xz(world-g.street.ROAD_ORIGIN)*LANE_SCALE

func lane_fronts()->void:
	var r=g.roll
	var ink:=palette(DEEP_BLUE,.62)
	var curb:=palette(FIBRE,.435)
	for i in LANE_STORES.size():
		var row:Array=LANE_STORES[i]
		var x:float=LANE_ZERO.x+row[0]*LANE_SCALE.x
		var bay:=Rect2(x+2.,199. if i<5 else 558.,(row[1]-row[0])*LANE_SCALE.x-4.,74.)
		var tint:=i in [2,7,9]
		var sign_colour:=DEEP_BLUE if tint else FIBRE
		var over:=false
		if i in [7,9]:
			over=hit("bay_yard37" if i==7 else "bay_payphone",bay,true,false)
		draw_rect(bay,palette(sign_colour,.249 if over else (.123 if tint else .056)))
		draw_rect(bay,palette(sign_colour,.77),false,1.6,true)
		if over:corners(bay,11.,OXIDE,2.)
		var label:String=row[2]
		var middle:=bay.get_center()
		var size:=19 if bay.size.x<115. else 24
		if i==2:
			letter("永安照相馆",middle.x-28.,215.,29,7.,DEEP_BLUE,HAND,MID)
			var doorplate:=Rect2(middle.x+107.,219.,49.,32.)
			draw_rect(doorplate,ink,false,1.5)
			centered("17",doorplate.get_center().x,235.,20,DEEP_BLUE,MONO)
		elif i in [7,9]:
			centered(label,middle.x,582.,22,DEEP_BLUE,HAND)
			centered("晾衣院" if i==7 else "公用电话",middle.x,610.,19,OXIDE,HAND)
		else:centered(label,middle.x,middle.y,size,sign_colour,HAND)
	for y in [282.,548.]:
		rule(172.,y,1431.,y,curb,1.4)
		for i in 72:
			var x:=175.+i*17.5
			rule(x,y,x+4.,y+(-4. if y<300. else 4.),curb)
	for x in [167.,1438.]:
		for k in 20:
			var y:=292.+12.6*k
			rule(x-6.,y+6.,x+6.,y-6.,ink,2.3)
	for id in ["street_gate","yard37","payphone"]:
		var at:=lane_xy(r.point(id).pos)
		var y:=278. if id=="street_gate" else 552.
		rule(at.x-19.,y,at.x+19.,y,DEEP_BLUE,6.2)
		for end in [-19.,19.]:rule(at.x+end,y-4.,at.x+end,y+4.,DEEP_BLUE,2.4)
	for rect in r.alley.obstacles:
		var local:Rect2=rect
		local.position-=r.LanePlan.xz(g.street.ROAD_ORIGIN)
		local=local.intersection(r.PAVEMENT)
		if not local.has_area():continue
		var area:=Rect2(LANE_ZERO+local.position*LANE_SCALE,local.size*LANE_SCALE)
		draw_rect(area,palette(DEEP_BLUE,.217))
		draw_rect(area,ink,false,1.27)
	letter("北 桥 巷",801.,387.,38,11.,palette(FIBRE,.199),HAND,MID)

func lane_map()->void:
	var r=g.roll
	var here:=Vector2(345.,100.)
	draw_colored_polygon(PackedVector2Array([here+Vector2(13.,-11.),here+Vector2(2.,14.),here+Vector2(0.,2.),here+Vector2(-13.,-1.)]),GLASS)
	centered("你",379.,102.,20,CREAM,HAND)
	draw_arc(Vector2(432.,101.),10.,.0,TAU,28,SIGNAL,2.1,true)
	draw_circle(Vector2(432.,101.),3.7,SIGNAL)
	centered("目的地",487.,102.,20,CREAM,HAND)
	paper(Rect2(110.,181.,1381.,557.),Color("e7d7ba"))
	for i in 31:
		var x:=148.+i*43.
		rule(x,193.,x,724.,palette(DEEP_BLUE,.075))
	lane_fronts()
	var marker:=lane_xy(r.lane_marker())
	var me:=lane_xy(g.player.position)
	var f:Vector2=(r.LanePlan.xz(g.player.forward())*LANE_SCALE).normalized()
	var side:=f.orthogonal()
	if r.map_trace:
		var path:=PackedVector2Array([me])
		for point in r.pencilled:path.append(lane_xy(point))
		if path.size()>1:
			draw_polyline(path,palette(CARD,.889),6.,true)
			draw_polyline(path,DEEP_BLUE,3.,true)
			draw_arc(path[-1],7.,.0,TAU,27,DEEP_BLUE,2.,true)
			if path[-1].distance_to(marker)>9.:
				draw_dashed_line(path[-1],marker,OXIDE,2.,6.,true,true)
	draw_arc(marker,17.,.0,TAU,32,CARD,5.,true)
	draw_circle(marker,5.6,OXIDE)
	draw_arc(marker,17.,.0,TAU,32,OXIDE,2.7,true)
	var arrow:=PackedVector2Array([me+f*20.,me-side*12.-f*11.,me-f*3.,me+side*12.-f*11.])
	draw_colored_polygon(arrow,DEEP_BLUE)
	arrow.append(arrow[0])
	draw_polyline(arrow,CARD,1.5,true)
	var pin:int=r.stop_index
	for i in r.STOPS.size():
		var area:=Rect2(163.+i*157.,656.,144.,52.)
		var over:=hit("pin_"+r.STOPS[i],area,true,false)
		if pin==i or over:draw_rect(area,palette(DEEP_BLUE,.171 if pin==i else .089))
		if pin==i:rule(area.position.x,708.,area.end.x,708.,DEEP_BLUE,3.)
		if over:corners(area,8.,DEEP_BLUE,1.8)
		centered(["当前目标","晾衣院","公用电话"][i],area.get_center().x,682.,22,DEEP_BLUE if i==pin or over else FIBRE,HAND)
	soft_button("trace","收起路线" if r.map_trace else "画出路线",Rect2(664.,656.,182.,52.),true,true,21)
	var destination:String=[g.goal_text(),"对街惠民洗染店，推开绿门","平安小食堂门口，拿起听筒"][pin]
	txt(destination,1432.,668.,22,OXIDE,HAND,RIGHT)

const DEEP_BLUE=Color("27556b")

extends "res://scripts/contact_book.gd"

const TABS=["底片","手记","随拍","地图"]
const ROOMS=[
	[Rect2(-5.4,0.,10.8,7.6),0,Vector2(1.51,4.37)],
	[Rect2(-7.6,-4.,5.6,4.),0,Vector2(-6.17,-1.51)],
	[Rect2(-2.,-7.8,7.4,7.8),P.STUDIO,Vector2(1.52,-3.58)],
	[Rect2(-7.6,-7.8,5.6,3.8),P.TAPE,Vector2(-4.66,-5.69)],
	[Rect2(5.4,-4.9,13.2,2.6),P.HALL,Vector2(12.,-4.33)],
	[Rect2(18.6,-7.,6.4,7.1),P.TUNING,Vector2(21.39,-1.62)]
]
const DOORS=[
	[Vector2(-3.7,0.),1.5,0,false],[Vector2(1.82,0.),2.08,P.STUDIO,false],
	[Vector2(-2.,-5.325),1.51,P.TAPE,true],[Vector2(-6.229,-4.),1.38,P.HALL,false],
	[Vector2(5.4,-3.6),1.9,P.HALL,true],[Vector2(18.6,-3.6),1.58,P.TUNING,true]
]
const MAP_CENTER=Vector2(386.,455.)
const RATIO=30.66
const MAP_INK=Color("463e33")

func album_screen()->void:
	cover(palette(BLACK,.914))
	letter("永安照相馆　/　周宁",108.,56.,21,3.,GOLD,heading)
	txt("相册",104.,91.,43,CREAM,heading)
	for i in 4:
		var x:=680.+201.*i
		var r:=Rect2(x,83.,184.,67.)
		var select:=hit("tab_"+str(i),r)
		var active:bool=g.page==i
		if active:
			fill(x,84.,184.,64.,palette(RED,.16))
			fill(x,145.,184.,3.,SIGNAL)
		elif select:
			draw_rect(r,palette(CREAM,.043))
			corners(r,7.,palette(GOLD,.426))
		centered("%02d"%(i+1),x+46.,115.,16,GOLD if active else PALE,MONO)
		letter(TABS[i],x+78.,96.,25,4.,CREAM if active or select else PALE,heading)
	rule(106.,164.,1494.,164.,palette(PALE,.272))
	match g.page:
		0:album_negatives()
		1:album_notes()
		2:album_free()
		3:album_map()
	back_line("合上相册")
	centered("LB  /  RB　切换分页　　　Y　合上相册" if g.pad_active else "Q  /  R　切换分页　　　Tab　合上相册",801.,818.,19,PALE,medium)
	txt(time_stamp(g.playtime),1491.,804.,20,PALE,MONO,RIGHT)

func album_negatives()->void:
	for j in 3:
		var pos:=Vector2(127.+457.*j,219.)
		var r:=Rect2(pos,Vector2(423.,334.))
		var frame_taken:bool=g.exposures.size()>j
		var clean:bool=frame_taken and not (Story.frame_index(g.phase)==j and Story.bath(g.phase))
		var over:=hit("plate_"+str(j),r.grow(7.),clean)
		rotate_page(r.get_center(),[.017,-.028,.015][j],1.026 if over else 1.)
		if clean:
			photo_print(r,exposed(j),14.,48.)
		else:
			paper(r,Color("a28d70") if frame_taken else Color("696456"))
			var inside:=Rect2(pos+Vector2(14.,14.),Vector2(395.,258.))
			draw_rect(inside,Color("1a1716") if frame_taken else Color("131616"))
			crop(GRAIN,inside,Color(.49,.46,.42,.115))
			aperture(inside.get_center(),26.,GOLD if frame_taken else FRAME,0. if not frame_taken else animation_time*.28)
		var name_label:String=Story.PLATES[j].title if clean else ("尚未显影" if frame_taken else "未曝光")
		txt(name_label,pos.x+24.,pos.y+282.,25,INK,HAND)
		txt("0%d"%(j+1),r.end.x-24.,pos.y+288.,17,INK,MONO,RIGHT)
		restore()
		if over:
			corners(r.grow(14.),17.,GOLD)
	dark_panel(Rect2(125.,608.,1337.,140.))
	letter("当前目标",169.,638.,18,4.,GOLD,heading)
	txt(Story.goal(g.phase,g.flowers),168.,676.,23,CREAM,medium)
	if g.press.can_print():
		press_link(Rect2(1136.,646.,263.,64.),"加印本卷")
	else:
		txt("点击已洗照片，查看背面手迹",1419.,656.,19,PALE,SANS,RIGHT)

func album_notes()->void:
	var xs:=123.
	var y:=206.
	for i in 3:
		var key:String=Story.KEEPSAKES[i]
		var rect:=Rect2(xs+i*456.,y,423.,99.)
		var seen:bool=g.notes.has(key)
		var selected:=hit("note_"+key,rect,seen)
		draw_rect(rect,Color("292821") if seen else Color("151817"))
		draw_rect(rect,GOLD if selected else palette(FRAME,.64),false,1.13)
		letter("旧物   0%d"%(i+1),rect.position.x+26.,y+15.,16,1.,GOLD if seen else PALE,medium)
		txt(Story.KEEP_NAMES[i] if seen else ["窗边的纸片","影棚里的铜器","枕边的饰物"][i],rect.position.x+26.,y+42.,25,CREAM if seen else palette(PALE,.62),heading)
		if seen:
			stamp(Vector2(rect.end.x-69.,y+16.),"收存",38.,67.)
	var records:Array=[]
	for id in Story.NOTES:
		if id in Story.KEEPSAKES:
			continue
		if g.notes.has(id):
			records.append(id)
	for j in 2:
		if g.phase>[P.PHONE,P.TAPE][j]:
			records.append(["call","tape"][j])
	if records.is_empty():
		centered("在照相馆里读过的字条、听过的留言，都会记在这里。",800.,517.,22,PALE,SANS)
	else:
		for i in records.size():
			var k:String=records[i]
			var x:=126.+(i%2)*686.
			var yy:=335.+floori(i/2.)*65.
			var selected:=hit("note_"+k,Rect2(x,yy,647.,59.))
			if selected:
				fill(x,yy,647.,60.,palette(GOLD,.116))
				rule(x,yy+7.,x,yy+52.,SIGNAL,2.23)
			var text_line:String
			var group:String
			if k in ["tape","call"]:
				text_line="父亲的录音" if k=="tape" else "听筒里的声音"
				group="重听"
			else:
				text_line=Story.NOTES[k][1]
				group=Story.NOTES[k][0]
			txt("%02d"%(i+1),x+21.,yy+17.,17,PALE,MONO)
			txt(text_line,x+77.,yy+9.,23,CREAM,medium)
			txt(group,x+621.,yy+16.,17,GOLD if selected else PALE,SANS,RIGHT)
			rule(x,yy+61.,x+647.,yy+61.,palette(PALE,.187))

func album_free()->void:
	var total:int=g.snapshots.size()
	contact_button(Rect2(1187.,705.,276.,61.))
	if total==0:
		aperture(CENTER-Vector2(.0,86.),36.,FRAME,animation_time*.164)
		centered(bindings("举起相机，用左键拍下想留下的画面。"),800.,459.,25,CREAM,heading)
		centered("这里会展示最近的十二张随拍。",800.,527.,19,PALE,SANS)
		return
	for i in total:
		var item:Dictionary=g.snapshots[total-i-1]
		var r:=Rect2(163.+(i%6)*217.,217.+floori(i/6.)*244.,190.,201.)
		var yes:=hit("shot_"+str(total-i-1),r.grow(6.))
		rotate_page(r.get_center(),sin(i*11.17)*.036,1.04 if yes else 1.)
		photo_print(r,photo_texture(item.file),8.,43.)
		txt(item.zone,r.position.x+13.,r.end.y-41.,21,INK,HAND)
		txt(time_stamp(item.at),r.end.x-11.,r.end.y-34.,14,INK,MONO,RIGHT)
		restore()
		if yes:
			corners(r.grow(13.),14.,GOLD)
	centered("选中查看原片　·　保留最近十二张缩略图",800.,728.,19,PALE,medium)

func album_zoom()->void:
	cover(palette(BLACK,.94))
	var row:Dictionary=g.snapshots[g.snapshot_id]
	var r:=Rect2(278.,48.,1044.,772.)
	photo_print(r,photo_texture(row.file),19.,61.)
	txt(row.zone+"　　"+time_stamp(row.at),317.,758.,22,INK,HAND)
	txt("%02d  /  %02d"%[g.snapshot_id+1,g.snapshots.size()],1283.,761.,17,INK,MONO,RIGHT)
	if g.snapshots.size()>1:
		badge_button("previous",Rect2(66.,401.,183.,86.),"上一张")
		badge_button("next",Rect2(1351.,401.,183.,86.),"下一张")
	back_line("收起")
	centered("←　/　→　翻页",800.,859.,18,PALE,medium)
	if g.press.can_print():
		press_link(Rect2(1337.,767.,224.,72.),"加印单张")

func press_link(bounds:Rect2,caption:String)->void:
	badge_button("print_page",bounds,("X　" if g.pad_active else "P　")+caption,GOLD,20)

func proof_screen()->void:
	var art=g.press
	cover(palette(BLACK,.965))
	var src:=Rect2(68.,103.,1053.,702.)
	var d:float=.0 if g.opts.reduced else 1.-smoothstep(.0,.409,g.mode_time)
	src.position.y+=22.*d
	if art.ready and is_instance_valid(art.printer):
		rotate_page(src.get_center(),-.014-.026*d)
		fill(src.position.x+16.,src.position.y+16.,src.size.x,src.size.y,palette(BLACK,.6))
		draw_texture_rect(art.printer.get_texture(),src,false,Color(1.,1.,1.,1.-d))
		restore()
	else:
		paper(src,Color("a3957c"))
		centered("成像中" if art.error=="" else art.error,596.,442.,28,INK,HAND)
	letter("相纸预览",1187.,164.,35,7.,CREAM,heading)
	letter("2400 × 1600    /    JPG",1190.,239.,17,1.97,GOLD,MONO)
	rule(1191.,299.,1498.,299.,palette(GOLD,.441))
	var done:bool=art.saved!=""
	var desc:="只加印选中的一张随拍，\n保留拍摄地点与游戏时间。" if art.single else "上排是你拍的。\n下排是谁拍的？\n\n没洗过的底片会留空。"
	if done:desc="已保存到本机。\n\n"+art.saved.get_file()
	if art.error!="":desc=art.error
	paragraph(desc,1191.,344.,327.,20,CREAM,medium,1.613)
	if art.ready:
		var label:="打开相纸文件夹" if done else ("冲印中…" if art.busy else "保存到本机")
		soft_button("folder" if done else "stamp_page",label,Rect2(1189.,577.,317.,69.),true,not art.busy,22)
	badge_button("back",Rect2(1189.,666.,317.,68.),"B　返回" if g.pad_active else "Esc　返回",PALE,21)
	if g.pad_active:
		keyhint("A","确定",1194.,777.,GOLD)

func map_coord(p:Vector2)->Vector2:
	return MAP_CENTER+p*RATIO

func map_marker(v:Vector3)->Vector2:
	return map_coord(Vector2(v.x,v.z))

func pencil_path()->void:
	var line:PackedVector3Array=g.directions.route
	if line.size()<2:return
	var pencil:=Color("266076")
	var travel:=.0
	var distance:=g.directions.distance as float
	for i in range(1,line.size()):
		var a:=map_marker(line[i-1])
		var b:=map_marker(line[i])
		var length:=a.distance_to(b)
		if length<.11:continue
		var facing:=a.direction_to(b)
		var side:=facing.orthogonal()
		draw_line(a,b,palette(Color("fff1c8"),.81),4.8,true)
		draw_dashed_line(a,b,palette(pencil,.927),2.33,7.2,true,true)
		var first:=fposmod(38.-travel,73.)
		if first<11.:first+=73.
		while first<length-9.:
			var tip:=a+facing*first
			draw_line(tip,tip-facing*8.+side*4.5,pencil,2.2,true)
			draw_line(tip,tip-facing*8.-side*4.5,pencil,2.2,true)
			first+=73.
		travel+=length
	var end:=map_marker(line[-1])
	if distance>.49:
		draw_circle(end,6.4,Color("f5dca5"))
		draw_arc(end,5.7,.0,TAU,25,pencil,2.,true)
	if g.phase==P.LAST:
		for id in Story.KEEPSAKES:
			if g.notes.has(id):continue
			var p:=map_marker(g.room.interactive[id].pos)
			var gold:=Color("ac591a")
			var v:=Vector2.UP*9.7
			draw_circle(p,10.,Color("f7dfa8"))
			for j in 4:
				draw_line(p+v,p+v.orthogonal(),gold,2.2,true)
				v=v.orthogonal()
			draw_circle(p,2.41,gold)

func album_map()->void:
	var r:=Rect2(119.,188.,1361.,577.)
	paper(r)
	for i in 52:
		var x:=r.position.x+23.+i*25.8
		rule(x,195.,x,754.,palette(Color("3c7a7a"),.15))
	for i in 22:
		var y:=r.position.y+15.+i*25.8
		rule(130.,y,1466.,y,palette(Color("3c7a7a"),.15))
	for i in ROOMS.size():
		var definition:Array=ROOMS[i]
		if g.phase<definition[1]:
			continue
		var rec:Rect2=definition[0]
		var zone:=Rect2(map_coord(rec.position),rec.size*RATIO)
		draw_rect(zone,palette(Color("ffdfac") if g.current_zone==i else Color("e7dfc6"),.671))
		draw_rect(zone,MAP_INK,false,3.7)
		draw_rect(zone.grow(-5.),palette(MAP_INK,.48),false,1.18)
		var tag:=map_coord(definition[2])
		centered(Story.LOCATION[i],tag.x,tag.y,21 if i!=1 else 19,MAP_INK,HAND)
	for entry in DOORS:
		var p:=map_coord(entry[0])
		var n:=Vector2.DOWN if entry[3] else Vector2.RIGHT
		var d:Vector2=n*entry[1]*RATIO*.5
		if g.phase>=entry[2]:
			draw_line(p-d,p+d,Color("ebdabe"),14.)
			draw_line(p-d,p-d+n.orthogonal()*10.,INK,3.)
			draw_line(p+d,p+d+n.orthogonal()*10.,INK,3.)
		elif g.phase>=entry[2]-2:
			draw_line(p-d,p+d,RUST,6.7)
	# Brown hatch marks indicate solid furniture, a red ring points to the next clue.
	for item in [[Rect2(-4.2,2.69,3.82,.87),0],[Rect2(-6.88,-3.92,4.04,.62),0],[Rect2(.22,-6.49,3.66,1.16),P.STUDIO],[Rect2(-5.17,-7.54,2.52,.73),P.TAPE],[Rect2(19.5,-6.55,3.22,1.7),P.TUNING]]:
		if g.phase>=item[1]:
			var ob:Rect2=item[0]
			var drawn:=Rect2(map_coord(ob.position),ob.size*RATIO)
			draw_rect(drawn,palette(MAP_INK,.266))
			draw_rect(drawn,palette(MAP_INK,.656),false,1.)
	var target:String=Story.active_keys(g.phase)[0]
	var point:Vector3=g.room.interactive[target].pos
	var expanded:bool="roll" in g and g.roll.story()
	if not g.night.active and not expanded:
		g.directions.trace()
		if g.directions.drawing:pencil_path()
	if g.phase==P.HALL and (Story.room(g.player.position)==4 or g.directions.drawing):
		point=g.room.target_point()
	elif g.phase==P.STUDIO:
		point=Story.BRASS_X
	var goals:=[point]
	if expanded:
		goals=[g.roll.goal_point()]
		if g.roll.map_trace:
			var path:PackedVector3Array=g.room.nav.path(g.player.position,goals[0])
			var previous:Vector2=map_marker(g.player.position)
			for node in path:
				var next:Vector2=map_marker(node)
				draw_line(previous,next,Color("3e6273"),3.,true)
				previous=next
	if g.night.active:
		goals.clear()
		if g.night.ready():
			goals.append(g.TRAY_VIEW)
		elif g.night.hint:
			for id in g.night.current():
				if not id in g.night.picked:
					goals.append(g.night.targets[id])
	for goal_point in goals:
		var goal:=map_marker(goal_point)
		draw_arc(goal,12.8+sin(animation_time*4.)*1.47,0.,TAU,42,RUST,2.53,true)
		draw_circle(goal,4.,RUST)
	var me:=map_marker(g.player.position)
	var front:Vector3=-g.player.global_basis.z
	var n:=Vector2(front.x,front.z).normalized()
	var side:=n.orthogonal()
	var blue:=Color("064366")
	draw_circle(me,12.,Color("ebd7b3"),true,-1.,true)
	draw_colored_polygon(PackedVector2Array([me+n*18.,me+side*11.-n*11.,me-n*5.,me-side*11.-n*11.]),blue)
	rule(1195.,231.,1195.,707.,palette(INK,.44))
	letter("店内平面图",1326.,249.,24,2.,INK,heading,MID)
	centered("北",1326.,341.,20,INK,HAND)
	rule(1326.,370.,1326.,418.,INK,1.8)
	rule(1326.,370.,1317.,389.,INK,2.)
	rule(1326.,370.,1335.,389.,INK,2.)
	draw_circle(Vector2(1253.,488.),7.,blue)
	txt("你的位置",1281.,471.,20,INK,medium)
	draw_arc(Vector2(1253.,551.),9.6,.0,TAU,25,RUST,2.17,true)
	txt(("按 X 标出" if g.pad_active else "按 H 标出") if goals.is_empty() else "当前目标",1281.,535.,20,INK,medium)
	rule(1240.,610.,1266.,610.,RUST,4.)
	txt("尚未打开",1281.,594.,20,INK,medium)
	if expanded:
		var pressed:=hit("trace",Rect2(1216.,653.,236.,66.))
		var caption:String="收起路线" if g.roll.map_trace else "画出路线"
		centered(("A" if g.pad_active else "E")+"　"+caption,1336.,682.,20,RUST if pressed else INK,medium)
	elif g.night.active:
		centered("已开放区域",1325.,681.,18,RUST,HAND)
	else:
		var line_on:bool=g.directions.drawing
		var blue_pencil:=Color("164c61")
		var pressed:=hit("trace",Rect2(1216.,653.,236.,66.))
		draw_rect(Rect2(1222.,654.,227.,60.),palette(blue_pencil,.183 if pressed else .087))
		stroke(1222.,654.,227.,60.,palette(blue_pencil,.918 if pressed else .566),2.1 if pressed else 1.1)
		centered(("X" if g.pad_active else "H")+("　收起路线" if line_on else "　画出路线"),1336.,682.,20,blue_pencil,medium)
		if line_on:
			var detail:="蓝圈标出站位　　约 %.1f 米"%g.directions.distance
			if g.directions.route.is_empty():detail="等门打开后再查看路线"
			if g.phase==P.LAST and g.token_count()<3:detail="蓝圈是相机站位　　菱形是旧物"
			if not g.directions.route.is_empty() and g.directions.distance<.5:
				detail="已到站位附近"+("　　菱形是旧物" if g.phase==P.LAST and g.token_count()<3 else "")
			txt(detail,1146.,198.,19,blue_pencil,HAND,RIGHT)
	txt("永安照相馆　　1996. 09",167.,709.,19,RUST,HAND)
	txt(g.goal_text() if expanded else (g.night.goal() if g.night.active else Story.goal(g.phase,g.flowers)),1144.,704.,20,INK,medium,RIGHT)

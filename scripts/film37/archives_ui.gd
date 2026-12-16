extends "res://scripts/film37/second_ui.gd"
## The cuts, composite and audition tracks share the visual language of the
## registration bench. All pointer controls have a keyboard and gamepad route.
const REG_INK=Color("764534")
const REG_JADE=Color("286958")
const EXPOSED=Color("e2d2af")
const COLUMN_PITCH=292.

func workshop()->void:
	match g.roll.work:
		"cuts":strips_board()
		"wheels":archive_lock()
		"splice":source_board()
		"separated":underneath()
		"reels":reels_board()
		"card37":index_card()
		"proof37":timed_sitting()
		_:super.workshop()

func bed_of_light(title_text:String,subtitle:String)->void:
	cover(Color("0c100f"))
	gradient(visible_area,palette(Color("764331"),.26),palette(Color("172828"),.17),true)
	letter(title_text,93.,54.,31,5.,CREAM,heading)
	txt(subtitle,960.,65.,18,GOLD,MONO,RIGHT)

func symbol(id:int,center:Vector2,k:float,ink:Color)->void:
	if id==0:
		var points:=PackedVector2Array()
		for pair in [[-41,-26],[-14,-19],[-2,-6],[3,-11],[9,-11],[16,-6],[10,-4],[11,-1],[29,-9],[47,-6],[25,3],[9,7],[-1,13],[-3,24],[-14,40],[-11,18],[-26,31],[-12,7],[-26,-3]]:
			points.append(center+Vector2(pair[0],pair[1])*k)
		draw_colored_polygon(points,ink)
		draw_circle(center+Vector2(5.,-7.)*k,1.43*k,CARD)
	elif id==1:
		for j in 5:
			var d:=Vector2.UP.rotated(j*TAU/5.)
			var side:=d.orthogonal()
			var points:=PackedVector2Array()
			for i in 34:
				var a:=i*TAU/34.
				points.append(center+(d*(19.+21.*sin(a))+side*cos(a)*13.4)*k*(.812 if j==1 else 1.))
			draw_colored_polygon(points,ink)
		draw_circle(center,9.*k,CARD)
		draw_circle(center,5.*k,ink)
	elif id==2:
		var points:=PackedVector2Array()
		for pair in [[-43,-22],[-18,-8],[-1,-21],[18,-17],[33,-9],[44,1],[32,13],[8,18],[-16,9],[-34,21],[-43,24],[-35,2]]:
			points.append(center+Vector2(pair[0],pair[1])*k)
		draw_colored_polygon(points,ink)
		draw_circle(center+Vector2(24.,-3.)*k,5.6*k,CARD)
		draw_circle(center+Vector2(23.,-3.)*k,2.7*k,ink)
		draw_arc(center+Vector2(28.,-2.)*k,17.*k,2.201,4.07,19,palette(CARD,.75),2.,true)

func atlas(key:String,portion:Rect2,target:Rect2,ink:=Color.WHITE)->void:
	var tex:=asset(key)
	if tex==null:return
	var size:Vector2=tex.get_size()
	draw_texture_rect_region(tex,target,Rect2(portion.position*size,portion.size*size),ink)

func strips_board()->void:
	var r=g.roll
	var b=r.bench
	bed_of_light("水盘里的三张残片","PERFORATION     /    03")
	var light:=Rect2(91.,172.,894.,498.)
	lightbox(light.get_center(),light.size+Vector2(20.,20.))
	for i in 3:
		var part:int=b.order[i]
		var n:int=b.angles[part]
		var here:=Vector2(245.+i*COLUMN_PITCH,379.)
		var rect:=Rect2(here-Vector2.ONE*141.,Vector2.ONE*282.)
		var selected:bool=b.index==i
		var active:=hit("cut_"+str(i),rect)
		var col:Color=REG_JADE if part==i and n==0 else REG_INK
		rotate_page(here,n*PI*.5)
		draw_rect(rect,Color("271d17"))
		var frame:=Rect2(rect.position+Vector2(7.,26.),Vector2(268.,198.))
		atlas("r37_empty",Rect2(part/3.,.115,1./3.,.683),frame,Color("d8d6bb"))
		for k in 12:
			var x:=rect.position.x+10.+k*22.
			fill(x,rect.position.y+6.,12.,11.,EXPOSED)
			fill(x,rect.end.y-16.,12.,11.,EXPOSED)
		fill(frame.position.x,frame.end.y,268.,37.,Color("c9b594"))
		symbol(part,Vector2(here.x,frame.end.y+16.),.441,INK)
		draw_line(frame.end+Vector2(-97.,16.),frame.end+Vector2(-23.,16.),INK,1.77,true)
		draw_colored_polygon(PackedVector2Array([frame.end+Vector2(-23.,11.),frame.end+Vector2(-13.,16.),frame.end+Vector2(-23.,21.)]),INK)
		# The little white frame numbers are a second way to read the order.
		txt("135    "+str(part+21),frame.position.x+8.,frame.end.y+10.,15,INK,MONO)
		restore()
		if selected or active:corners(rect.grow(8.),23.,col,3.2)
		centered(("0%d"%[i+1]),here.x,207.,18,col,MONO)
		draw_circle(Vector2(here.x,567.),4.,col)
		if n==0:letter(b.SYMBOLS[part],here.x,593.,24,3.,col,heading,MID)
		else:centered("片边倒置",here.x,609.,20,col,HAND)
	var msg:="从左往右接好影棚布景。每条片边都留了过片方向和一枚小印记。"
	if r.hint==1:msg="选中一片后横向换位，上下转动。让椅脚都朝下，片号从小到大。"
	if r.hint==2:msg="把三幅画面转正，然后从左到右摆成 21、22、23。印记依次是燕子、茉莉和金鱼。"
	if b.first_error()<0:msg="幕布的桥和地上的花纹全接上了。记住下面的三个图案。"
	station_title("CONTACT   /   SHEET","拼合残片",msg)
	for i in 4:
		var rid:String=["slide_left","slide_right","angle_ccw","angle_cw"][i]
		soft_button(rid,["移到左边","移到右边","逆时针","顺时针"][i],Rect2(1107.+(i%2)*198.,416.+(i/2)*74.,183.,57.),false,true,20)
	soft_button("try37","查看片边",Rect2(1107.,595.,381.,65.),true)
	station_foot([["Q R","LB RB","换片"],["A D","← →","排位"],["W S","↑ ↓","转动"],["E","A","检查"]])

func wheel_control(num:int,at:Vector2,title_text:String,value:String,selected:bool,kind:String,wide:=196.)->void:
	var rect:=Rect2(at-Vector2(wide*.5,79.),Vector2(wide,158.))
	draw_rect(rect,Color("181916"))
	draw_rect(rect,JADE if selected else METAL,false,2.)
	for i in 10:
		if i in [4,5]:continue
		var st:=rect.position.y+8.+i*15.7
		rule(rect.position.x+6.,st,rect.position.x+16.,st,palette(SCRATCH,.58))
		rule(rect.end.x-16.,st,rect.end.x-6.,st,palette(SCRATCH,.58))
	if selected:corners(rect.grow(7.),16.,GOLD,2.)
	centered(title_text,at.x,at.y-171.,20,CREAM if selected else PALE,medium)
	centered(value,at.x,at.y,49 if kind=="rotor" else 31,CREAM,MONO if kind=="rotor" else medium)
	for s:int in [-1,1]:
		var icon:=at+Vector2(0.,s*116.)
		var region:=Rect2(icon-Vector2(wide*.5,25.),Vector2(wide,50.))
		var hover:=hit(kind+("_up_" if s<0 else "_dn_")+str(num),region)
		if hover:draw_rect(region,palette(CREAM,.083))
		draw_polyline(PackedVector2Array([icon+Vector2(-13.,-5.*s),icon+Vector2(.0,6.*s),icon+Vector2(13.,-5.*s)]),GOLD if hover or selected else PALE,2.3,true)

func archive_lock()->void:
	var r=g.roll
	var b=r.bench
	bed_of_light("永安档案室","CABINET    /    09X - A")
	var plate:=Rect2(105.,159.,861.,539.)
	draw_rect(plate.grow(9.),METAL)
	draw_rect(plate,BOARD)
	draw_texture_rect(GRAIN,plate,false,Color(1.,.81,.6,.143))
	for i in 3:
		var x:=265.+i*269.
		wheel_control(i,Vector2(x,435.),"第 %d 位"%[i+1],str(b.digits[i]),i==b.pin,"rotor")
	rule(161.,604.,914.,604.,palette(GOLD,.53))
	for i in 4:
		var x:float=plate.position.x+26. if i%2==0 else plate.end.x-26.
		var y:float=plate.position.y+25. if i<2 else plate.end.y-25.
		draw_circle(Vector2(x,y),9.,METAL)
		rule(x-5.,y-4.,x+5.,y+4.,BLACK,1.7)
	letter("以各柜号的个位为准",536.,628.,21,3.,EXPOSED,HAND,MID)
	var msg:="依照过片顺序读索引卡。三张卡分散在前厅与影棚。"
	if r.hint==1:msg="影棚入口两侧各有一张，前厅西墙还有一张。手册会记住看过的卡。"
	if r.hint==2:msg="燕子第九柜，茉莉第六柜，金鱼第二柜。将三个轮子分别调到 9、6、2。"
	station_title("ARCHIVE    /    03","底片索引",msg)
	for i in 3:
		var y:=398.+i*64.
		symbol(i,Vector2(1138.,y+12.),.478,GOLD)
		txt(b.SYMBOLS[i],1195.,y,22,CREAM,SERIF)
		txt("0"+str(b.SLOTS[i]) if ["index2","index0","index1"][i] in r.journal else "??",1472.,y,22,JADE,MONO,RIGHT)
	soft_button("try37","开　锁",Rect2(1107.,602.,381.,65.),true)
	station_foot([["A D","← →","换位"],["W S","↑ ↓","转轮"],["E","A","开锁"]])

func source_board()->void:
	var r=g.roll
	var b=r.bench
	var layer:int=b.current()
	bed_of_light("修片工作台","CUT    /    0%d   OF   04"%[layer+1])
	var bounds:=Rect2(98.,126.,902.,497.)
	draw_rect(bounds,Color("262920"))
	draw_texture_rect(PAPER,bounds,false,Color(1.,.88,.69,.083))
	var source_tex:=asset(b.SOURCES[b.source])
	var ratio:float=source_tex.get_width()/float(source_tex.get_height())
	var h:=448.
	var w:=minf(768.,h*ratio)
	var rect:=Rect2(bounds.get_center()-Vector2(w,h)*.5,Vector2(w,h))
	draw_rect(rect.grow(10.),CARD)
	draw_texture_rect(source_tex,rect,false)
	var uv:Rect2=b.region(b.loc)
	var mask_rect:=Rect2(rect.position+uv.position*rect.size,rect.size*uv.size)
	var cell_size:Vector2=b.STEP*rect.size
	for x in 7:
		for y in 5:
			var grid:=Vector2i(x-3,y-2)
			var tile_center:=rect.get_center()+Vector2(grid)*cell_size
			var over:=hit("tile_"+str(x+y*7),Rect2(tile_center-cell_size*.5,cell_size),not b.placing,false)
			if over:draw_rect(Rect2(tile_center-cell_size*.5,cell_size),palette(GOLD,.28))
			draw_circle(tile_center,1.46,palette(CREAM,.547))
	var done:bool=b.aligned_layer()
	var light:Color=JADE if done else GOLD
	var cut_key:String=b.SOURCES[b.MATCH[layer]]
	var clip:Rect2=b.region(b.FOCUS[layer])
	var t:float=smoothstep(.184,1.135,b.progress)
	var sample_tex:=asset(cut_key)
	var sample_size:Vector2=sample_tex.get_size()*clip.size
	var sample_width:float=minf(378.,187.*sample_size.x/sample_size.y)
	var compare:=Rect2(1299.-sample_width*.5,201.,sample_width,187.)
	var fragment:=Rect2(mask_rect.position.lerp(compare.position,t),mask_rect.size.lerp(compare.size,t))
	atlas(cut_key,clip,fragment,palette(WHITE,.48 if not done else .26+t*.66))
	draw_rect(fragment.grow(3.),palette(INK,.69),false,4.)
	corners(fragment.grow(3.),16.,light,2.71)
	draw_rect(fragment.grow(4.),light,false,1.1)
	for i in 6:
		var thumb:=Rect2(102.+i*153.,650.,132.,87.)
		var hover:=hit("sheet_"+str(i),thumb)
		if b.source==i or hover:draw_rect(thumb.grow(6.),GOLD,false,2.)
		crop(asset(b.SOURCES[i]),thumb,WHITE)
		draw_rect(Rect2(thumb.position+Vector2(.0,54.),Vector2(132.,33.)),palette(BLACK,.753))
		centered(b.TITLES[i],thumb.get_center().x,thumb.position.y+71.,18,CREAM,medium)
	var start:=1108.
	fill(1047.,visible_area.position.y,visible_area.end.x-1046.,visible_area.size.y,Color("101311"))
	letter("局部　 /　 "+b.WORDS[layer],start,87.,32,5.,CREAM,heading)
	txt("原片　"+b.YEARS[b.source]+" 年",start,149.,18,GOLD,medium)
	draw_rect(compare.grow(8.),CARD)
	atlas(cut_key,clip,compare,palette(WHITE,1.-t*.972))
	if t>.01:
		crop(asset("r37_empty"),compare,palette(WHITE,t))
	else:
		for j in 2:
			for z in 2:
				draw_circle(compare.position+Vector2(6.+j*(compare.size.x-12.),6.+z*(compare.size.y-12.)),3.,METAL)
	var msg:="看右边那块剪片。在六张相片里找到它，移动裁框，让细节重合。"
	if r.hint==1:msg=b.NOTES[layer]
	if r.hint==2:
		var correct:Vector2i=b.FOCUS[layer]+Vector2i(4,3)
		msg="选「%s」。把裁框移动到从左数第 %d 列，从上数第 %d 行。"%[b.TITLES[b.MATCH[layer]],correct.x,correct.y]
	if done:msg="对上了。把这一层揭开，看看她下面藏了什么。"
	if b.placing:msg=Guide.RECORDS[b.RECORDS[layer]][1]
	paragraph(msg,1109.,419.,391.,22,CREAM if done else PALE,SERIF,1.43)
	txt("%d / 7  ×  %d / 5"%[b.loc.x+4,b.loc.y+3],1108.,541.,19,light,MONO)
	txt("对位" if done else "重影",1492.,541.,19,light,medium,RIGHT)
	fill(1109.,582.,378.,3.,FRAME)
	fill(1109.,582.,378.*b.alignment_score(),3.,light)
	soft_button("try37","揭下一层" if not b.placing else "分离中",Rect2(1106.,612.,385.,63.),true,not b.placing)
	if r.warning_time>0.:paragraph(r.warning,1108.,696.,389.,20,SIGNAL,medium,1.36)
	station_foot([["Q R","LB RB","换原片"],["WASD","方向键","移裁框"],["E","A","分离"]])


func spool(p:Vector2,angel:float)->void:
	draw_circle(p,104.,Color("14130f"))
	draw_circle(p,96.,METAL)
	draw_arc(p,94.,0.,TAU,80,SCRATCH,3.,true)
	for i in 9:
		draw_arc(p,39.+i*6.1,0.,TAU,60,Color("402819"),1.7,true)
	for i in 3:
		var ang:=angel+TAU/3.*i
		var v:=Vector2.RIGHT.rotated(ang)
		var side:=v.orthogonal()
		draw_colored_polygon(PackedVector2Array([p+v*17.+side*18.,p+v*88.+side*12.,p+v*88.-side*12.,p+v*17.-side*18.]),Color("977b57"))
		draw_circle(p+v*68.,6.,BOARD)
	draw_circle(p,32.,Color("b59a71"))
	draw_circle(p,20.,Color("715538"))
	draw_circle(p,13.,Color("3d372c"))
	draw_line(p,p+Vector2.RIGHT.rotated(angel)*13.,GOLD,3.,true)

func reels_board()->void:
	var r=g.roll
	var b=r.bench
	bed_of_light("双盘录音机","MAGNETIC    /    ¼   INCH")
	var frame:=Rect2(91.,136.,900.,588.)
	draw_rect(frame.grow(7.),METAL)
	draw_rect(frame,BOARD)
	draw_texture_rect(GRAIN,frame,false,Color(.852,.802,.74,.17))
	draw_polyline(PackedVector2Array([Vector2(132.,252.),Vector2(222.,378.),Vector2(851.,378.),Vector2(952.,252.)]),BLACK,5.,true)
	spool(Vector2(236.,269.),b.ring)
	spool(Vector2(843.,269.),b.ring*.831)
	fill(369.,184.,342.,148.,Color("102324"))
	for j in 5:
		var x:=401.+j*70.
		rule(x,190.,x,323.,palette(JADE,.16))
	var trace:Array=b.Trace.ENV[b.tape_index()]
	var t:float=b.seconds/6.2
	for i in trace.size():
		var h:float=minf(53.,trace[i]*.74)
		var x:=379.+i*1.99
		rule(x,251.-h,x,251.+h,JADE if h>16. else Color("507969"),1.25)
	if b.spinning:
		var marker:float=380.+(1.-t if b.reels[2] else t)*322.
		rule(marker,189.,marker,325.,GOLD,2.)
	centered(["两次敲击","三次敲击","一次敲击"][b.reels[0]],539.,304.,18,CREAM,medium)
	fill(394.,350.,290.,45.,Color("574c3d"))
	badge_button("play37",Rect2(402.,351.,274.,39.),"重听这一段" if not b.spinning else "正在试听 …",GOLD,18)
	for i in 4:
		wheel_control(i,Vector2(211.+i*219.,575.),b.ROWS[i],b.SETTINGS[i][b.reels[i]],b.cur==i,"reel",163.)
	var msg:="纸条上有三个点，往左的箭头。右盘刻着 9.5。找回被覆盖的声音。"
	if r.hint==1:msg="波形开头的尖峰是敲击声。找出三声那一段。右边声道的录音被倒着录了进去。"
	if r.hint==2:msg="选择第Ⅱ段、右声道、反转和 9.5 厘米每秒，再按 E 辨认对话。"
	station_title("INTERVIEW   /   96","倒　带",msg)
	var memo:="胶带上的字　　●  ●  ●　←"
	txt(memo,1108.,412.,21,GOLD,HAND)
	rule(1109.,463.,1492.,463.,palette(GOLD,.41))
	paragraph(b.report(),1109.,493.,387.,21,JADE if b.TUNED==b.reels else PALE,medium,1.46)
	soft_button("try37","辨认对话",Rect2(1108.,599.,378.,61.),true)
	station_foot([["A D","← →","换旋钮"],["W S","↑ ↓","调节"],["E","A","确认"]])

func timed_sitting()->void:
	var r=g.roll
	var t:float=r.proof_elapsed
	var delta:int=maxi(0,ceili(10.-t))
	gradient(Rect2(visible_area.position.x,visible_area.position.y,visible_area.size.x,271.-visible_area.position.y),palette(BLACK,.86),palette(BLACK,.0))
	letter("延时试拍",85.,72.,31,6.,CREAM,heading)
	txt("镜头在左边。看她往哪边转。",86.,143.,22,PALE,medium,LEFT,-1.,2)
	var center:=Vector2(1424.,129.)
	draw_circle(center,68.,palette(BLACK,.58))
	draw_arc(center,68.,-.5*PI,-.5*PI+TAU*clampf(1.-t/10.,.0,1.),91,GOLD,3.,true)
	centered("%02d"%delta,center.x,center.y,44,GOLD,MONO)
	rail(796.)
	if t<9.6:
		keyhint("A" if g.pad_active else "E","快进到最后一秒",93.,833.)
	else:
		centered("〔 身后的快门响了 〕",800.,850.,22,CREAM,medium)

func index_card()->void:
	var id:String=g.roll.picked
	var row:Array=Guide.RECORDS[id]
	cover(palette(BLACK,.92))
	var center:=Vector2(542.,423.)
	rotate_page(center,-.048)
	crop(asset(row[2]),Rect2(254.,86.,577.,681.),WHITE,true)
	restore()
	letter("底片索引",956.,235.,45,7.,CREAM,heading)
	paragraph(row[1],959.,353.,437.,25,PALE,SERIF,1.68)
	soft_button("take","收进手册",Rect2(959.,591.,402.,63.),true)


func underneath()->void:
	var b=g.roll.bench
	var i:int=clampi(b.layer-1,0,3)
	var row:Array=Guide.RECORDS[b.RECORDS[i]]
	var progress:=smoothstep(.01,.96,g.roll.ui_timer)
	cover(Color("080e0d"))
	gradient(visible_area,palette(RUST,.137),palette(BLACK,.36),true)
	var target:=Rect2(93.,164.,908.,605.)
	rotate_page(target.get_center(),-.024)
	paper(target.grow(17.),CARD)
	crop(asset("r37_extra"),target,WHITE)
	var holes:=[Rect2(.294,.303,.083,.078),Rect2(.286,.356,.098,.099),Rect2(.264,.449,.144,.521),Rect2(.236,.277,.206,.694)]
	for k in i+1:
		var fraction:float=1. if k<i else progress
		var hole:Rect2=holes[k]
		hole.size.y*=fraction
		var piece:=Rect2(target.position+target.size*hole.position,target.size*hole.size)
		atlas("r37_empty",hole,piece)
		if k==i and progress<.99:draw_rect(piece,palette(GOLD,1.-progress),false,2.)
	if i==3:
		crop(asset("r37_empty"),target,palette(WHITE,progress))
	var flap:Rect2=holes[i]
	var fly:=Rect2(target.position+target.size*flap.position+Vector2(323.,-78.)*progress,target.size*flap.size)
	if progress<.998:
		draw_rect(fly.grow(2.),palette(CARD,1.-progress))
		atlas("r37_extra",flap,fly,palette(WHITE,1.-progress))
	restore()
	txt("0%d    /    04"%[i+1],86.,83.,20,GOLD,MONO)
	letter("从椅子上揭下来",241.,79.,23,4.,EXPOSED,heading)
	letter(row[0],1091.,166.,36,3.,CREAM,heading)
	var proof_rect:=Rect2(1096.,261.,389.,200.)
	var portion:Rect2=b.region(b.FOCUS[i])
	var size:Vector2=asset(b.SOURCES[b.MATCH[i]]).get_size()*portion.size
	var k:=minf(proof_rect.size.x/size.x,proof_rect.size.y/size.y)
	proof_rect=Rect2(proof_rect.get_center()-size*k*.5,size*k)
	draw_rect(proof_rect.grow(8.),CARD)
	atlas(b.SOURCES[b.MATCH[i]],portion,proof_rect)
	paragraph(row[1],1095.,509.,415.,23,PALE,HAND,1.51)
	soft_button("take","看最后一层" if i==3 else "继续分离",Rect2(1092.,681.,411.,61.),true)

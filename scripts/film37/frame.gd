extends "res://scripts/interface.gd"
## The original GUI uses a fixed 1600 × 900 design surface and paper assets.
## All controls below have a corresponding keyboard / controller action.
const PLATE_PIVOT=Vector2(554.,413.)
const PLATE_SIZE=Vector2(800.,600.)
const WARM=Color("ffd886")
const COLD=Color("82ced0")
const OIL=Color("111513")
const Manual=preload("res://scripts/film37/field_manual.gd")

func pause_screen()->void:
	var r=g.roll
	if not r.active:
		super.pause_screen()
		return
	cover(palette(BLACK,.733))
	gradient(visible_area,palette(DARK,.871),palette(DARK,.076),true)
	letter("YONG AN     /     37",152.,126.,18,3.,GOLD)
	letter("暂停",145.,172.,72,14.,CREAM,heading)
	pause_commands("重试当前节点")
	keyhint("B" if g.pad_active else "Esc","继续",154.,796.)
	var slip:=Rect2(665.,146.,799.,539.)
	paper(slip,Color("ecdfc4"))
	var clue:int=g.pause_hint
	var blue:=Color("254c56")
	rule(724.,234.,1405.,234.,palette(INK,.426),1.8)
	rule(725.,242.,1405.,242.,palette(INK,.188),1.)
	letter("第三十七张底片" if r.story() else "独立试片",727.,180.,22,5.,RUST,heading)
	letter("09  /  17",1394.,181.,22,3.,INK,MONO,RIGHT)
	letter(g.chapter_text(),724.,265.,43,4.,INK,heading)
	txt(bindings(g.goal_text()),729.,348.,27,blue,medium)
	rule(728.,402.,1399.,402.,palette(blue,.27),1.)
	if clue>0:
		txt("线索" if clue==1 else "做法",728.,439.,22,RUST,heading)
		paragraph(bindings(r.objective()[clue]),806.,435.,582.,24,INK,HAND,1.51)
	elif r.story():
		txt("手册",728.,438.,22,RUST,heading)
		txt("现场记录　%02d　　　照片　%02d"%[r.journal.size(),r.prints.size()],806.,439.,24,INK,HAND)
		paragraph(Manual.reminder(g),805.,492.,586.,22,palette(INK,.917),HAND,1.4)
	else:
		txt("试片时可以反复调整。返回标题后仍能继续试片。",729.,439.,23,INK,HAND)
	rule(728.,574.,1399.,574.,palette(blue,.27),1.)
	var elapsed:String=r.review.clock(g.playtime) if r.story() else time_stamp(g.playtime)
	txt("调查时间　"+elapsed,729.,608.,21,blue,medium)
	var btn:=Rect2(1152.,595.,249.,56.)
	var label:String=["查看线索","显示做法","收起提示"][clue]
	var over:=hit("pause_hint37",btn)
	draw_rect(btn,RUST if over else blue)
	keycap("X" if g.pad_active else "H",1202.,607.,19,CREAM)
	txt(label,1251.,607.,22,WHITE,medium)
	if over:corners(btn.grow(4.),9.,RUST)
	if r.story():badge_button("review37",Rect2(665.,712.,224.,56.),("Y" if g.pad_active else "Tab")+"   本卷回顾",CREAM,21)
	txt(Manual.progress(g),1464.,730.,21,GOLD if g.store.can_write else SIGNAL,medium,RIGHT)

func review_page()->void:
	var r=g.roll
	var sheet=r.review
	var chapter:int=sheet.Guide.chapter(r.stage)
	var rows:Array=sheet.summary()
	var blue:=Color("235362")
	var pale:=palette(INK,.609)
	cover(Color("121715"))
	gradient(visible_area,palette(Color("764426"),.413),palette(BLACK,.0),true)
	paper(Rect2(87.,66.,1426.,675.),Color("e8dabc"))
	letter("永安照相馆     /     本卷回顾",146.,99.,32,4.,INK,heading)
	letter("37   •   "+sheet.caption(r),1453.,111.,20,3.,RUST,medium,RIGHT)
	rule(146.,164.,1451.,164.,palette(INK,.72),1.8)
	letter("调查时长",148.,188.,20,2.,blue,heading)
	txt(sheet.clock(sheet.total()),277.,184.,26,blue,MONO)
	txt("手册　%d 条      ·      照片　%d 张"%[r.journal.size(),r.prints.size()],1451.,187.,21,blue,medium,RIGHT)
	var high:=1.
	for row in rows:high=maxf(high,row.seconds)
	fill(142.,246.,1316.,41.,palette(blue,.088))
	for data in [["章节",161.],["用时",421.],["提示",720.],["被抓",835.],["停留最久的目标",935.]]:
		txt(data[0],data[1],253.,19,blue,medium)
	for i in sheet.LENGTH:
		var entry:Dictionary=rows[i]
		var y:float=290.+59.*i
		rule(142.,y+58.,1458.,y+58.,palette(INK,.216))
		if not entry.active:
			txt("序章" if i==0 else "第 %d 章"%i,161.,y+14.,21,pale,medium)
			txt("未记录",424.,y+15.,19,pale,medium)
			continue
		if chapter==i:
			fill(127.,y+16.,4.,25.,RUST)
		txt(sheet.Guide.TITLES[i],161.,y+13.,22,RUST if chapter==i else INK,heading)
		txt(sheet.clock(entry.seconds),423.,y+14.,21,blue,MONO)
		fill(552.,y+26.,132.,5.,palette(blue,.157))
		fill(552.,y+26.,maxf(1.,132.*entry.seconds/high),5.,blue)
		txt(sheet.LABELS[entry.depth],719.,y+15.,20,RUST if entry.depth>=2 else INK,medium)
		txt(str(entry.falls),849.,y+14.,21,RUST if entry.falls>0 else pale,MONO)
		if entry.longest.is_empty():continue
		var goal:String=sheet.Guide.STEPS[entry.longest][1]
		var size:=20
		while size>15 and line_width(goal,medium,size)>390.:size-=1
		txt(goal,935.,y+16.,size,INK,medium)
		txt(sheet.clock(entry.peak),1441.,y+16.,19,blue,MONO,RIGHT)
	var note:="含探索、对白、手册和重试时间。提示显示各章查看的最深一级。"
	if sheet.earlier>.0:note+="　另有 "+sheet.clock(sheet.earlier)+" 来自旧存档，已计入总时长。"
	txt(note,148.,675.,20,pale,medium)
	badge_button("review_back",Rect2(87.,784.,195.,57.),("B" if g.pad_active else "Esc")+"   返回",CREAM,22)
	var status:="仅保存在本机。复制的文字会包含已到达的章节和目标。"
	if sheet.copied:status="已复制回顾文字，你可以选择要分享的内容。"
	if sheet.unavailable:status="当前平台不支持复制文字，可以在这里截图。"
	txt(status,1181.,799.,20,SIGNAL if sheet.unavailable else PALE,medium,RIGHT)
	soft_button("review_copy","复制文字",Rect2(1225.,781.,275.,62.),false,not sheet.unavailable,23)

func help_screen()->void:
	if not g.roll.active:
		super.help_screen()
		return
	section_heading("YONG AN     /     37","操作说明","GAMEPAD" if g.pad_active else "35 mm")
	help_rows(Manual.instructions(g))

func confirm_text(message:String)->String:
	return Manual.confirm(g,message)

func _draw()->void:
	if g==null or not g.ready_for_input:return
	if g.roll.review.opened and g.review_available():
		begin_paint()
		wash.visible=false
		review_page()
		return
	if g.mode!="work":
		super._draw()
		return
	begin_paint()
	wash.visible=false
	workshop()
	if g.transition>.0:cover(palette(BLACK,g.transition))
	if not keyboard and hot!="" and not regions.has(hot):hot=""

func workshop()->void:
	match g.roll.work:
		"roll":workshop_menu()
		"lamps":light_board()
		"pair":pair_board()
		"done":trial_done()

func workshop_menu()->void:
	section_heading("YONG AN     /     FRAME  37","第三十七张底片","WORK PRINT    /    00")
	var save:Dictionary=g.roll.trial_save
	var preview:=Rect2(812.,238.,631.,458.)
	rotate_page(preview.get_center(),.038)
	photo_print(preview,asset("r37_timer"),16.,45.)
	txt("暗房试灯记录　　九月十七日",846.,653.,21,INK,HAND)
	restore()
	rotate_page(Vector2(1302.,670.),-.065)
	stamp(Vector2(1311.,637.),"试片",54.,102.,RED)
	restore()
	letter("暗房开放日",107.,241.,19,5.,GOLD,heading)
	paragraph("三盏灯，两张底片。爸爸留下的十秒发条，还压在其中一张相片里。",104.,291.,573.,29,CREAM,SERIF,1.65)
	if not save.is_empty():
		soft_button("continue37","继续试片",Rect2(106,457,364,63),true)
		txt("已保存　"+time_stamp(save.seconds),495.,471.,21,PALE)
	soft_button("light37","甲　　影棚试灯",Rect2(106,533,364,63))
	soft_button("pair37","乙　　暗房叠印",Rect2(106,610,364,63))
	txt("重新试片会替换试片进度。经典篇的存档独立保留。",107.,716.,20,PALE)
	back_line("返回标题")

func trial_done()->void:
	cover(palette(BLACK,.917))
	photo_print(Rect2(195.,178.,683.,534.),asset("r37_desk"),17.,46.)
	txt("物归原处",225.,669.,23,INK,HAND)
	letter("10 s    /    SELF TIMER",949.,230.,18,3.,GOLD)
	letter("发条回来了",943.,284.,46,6.,CREAM,heading)
	paragraph("十秒。爸爸每次拧到底，都会跑回来，挤在我们两个中间。",946.,393.,470.,27,PALE,SERIF,1.72)
	soft_button("back","收好发条",Rect2(949.,600.,361.,63.),true)

func rail(y:float)->void:
	var left:=visible_area.position.x
	var w:=visible_area.size.x
	fill(left,y,w,visible_area.end.y-y,palette(Color("090e0d"),.969))
	rule(left,y,left+w,y,palette(GOLD,.47),1.5)
	for i in 65:
		var x:=34.+i*24.
		rule(x,y,x,y+(9. if i%5==0 else 4.),palette(GOLD,.56))

func reset_hint(at:Vector2)->void:
	badge_button("hint37",Rect2(at,Vector2(115.,46.)),("X" if g.pad_active else "H")+"  提示",GOLD,19)
	badge_button("reset37",Rect2(at+Vector2(122.,0.),Vector2(156.,46.)),("Y" if g.pad_active else "退格")+"  复位",PALE,19)

func light_board()->void:
	var board=g.roll.lamps
	var solved:bool=board.ready()
	var off:bool=not true in board.live
	var progress:int=board.count()
	var beat:float=.52+.28*sin(animation_time*2.7)
	var msg:="把影子顶端的金线对准圆钉"
	if progress==3:msg="位置记住了。现在，把灯逐一关掉。"
	elif off:msg="还有影子没有对准。打开灯再看一次。"
	if g.roll.hint==1:msg="左右选灯，上下移动影子。对齐时圆钉变青。"
	if g.roll.hint==2:msg="从左至右调至  +2、−2、+1，再关掉三盏灯。"
	if solved:msg="……那是谁？"
	gradient(Rect2(visible_area.position.x,visible_area.position.y,visible_area.size.x,155.-visible_area.position.y),palette(BLACK,.95),palette(BLACK,0.))
	letter("影 棚   /   试 灯",75.,40.,21,3.8,GOLD,heading)
	centered(msg,800.,59.,24,CREAM if not solved else SIGNAL,medium,3)
	txt("已对准　%d / 3"%progress,1522.,40.,22,JADE if progress==3 else PALE,medium,RIGHT,-1.,3)
	rail(639.)
	for i in 3:
		var x:=96.+i*487.
		var c:=x+214.
		var r:=Rect2(x,667.,428.,118.)
		var selected:bool=board.channel==i
		var enabled:bool=board.live[i]
		var hue:Color=[WARM,CREAM,COLD][i]
		var power:=hue if enabled else FRAME
		var color:=JADE if board.matches(i) else power
		var k:=str(i)
		var over:=hit("bulb"+k,Rect2(x+69.,665.,290.,125.),not solved)
		draw_rect(r,palette(hue,.108 if selected or over else .038))
		draw_rect(r,palette(hue,.64 if selected else .21),false,1.26)
		if selected:corners(r,14.,hue,2.21)
		draw_circle(Vector2(c-108.,697.),6.,power)
		if enabled:draw_circle(Vector2(c-108.,697.),12.,palette(power,.123+beat*.1))
		txt(board.LABEL[i],c-86.,679.,23,CREAM,heading)
		txt("开" if enabled else "关",c-14.,682.,21,power,medium)
		txt("%+d"%board.slide[i],c+66.,680.,25,color,MONO)
		var n:int=board.slide[i]
		rule(c-105.,749.,c+105.,749.,palette(CREAM,.27))
		for j in range(-3,4):
			var xx:=c+j*35.
			rule(xx,739.,xx,756. if j==0 else 751.,palette(CREAM,.45),1.45)
			if j==n:
				draw_circle(Vector2(xx,746.),9.,color)
				draw_circle(Vector2(xx,746.),4.,OIL)
		for z in 2:
			var pos:=Vector2(x+36.+z*356.,726.)
			var active:=hit(("left" if z==0 else "right")+k,Rect2(pos-Vector2(33.,55.),Vector2(66.,110.)),not solved,false)
			if active:draw_circle(pos,24.,palette(hue,.281))
			var d:=Vector2(-9. if z==0 else 9.,0.)
			draw_polyline(PackedVector2Array([pos-d*.62+Vector2.UP*13.,pos+d*.62,pos-d*.62+Vector2.DOWN*13.]),hue if active else PALE,2.,true)
	if solved:return
	badge_button("back",Rect2(65,813,162,49),("B" if g.pad_active else "Esc")+"  离开",PALE,19)
	keyhint("← →" if g.pad_active else "A D","选灯",323.,823.)
	keyhint("↑ ↓" if g.pad_active else "W S","移动影子",512.,823.)
	keyhint("A" if g.pad_active else "E","开关灯",753.,823.)
	if not g.pad_active:txt("也可点击面板",963.,825.,19,PALE)
	reset_hint(Vector2(1236.,815.))

func lightbox(p:Vector2,dims:Vector2)->void:
	var r:=Rect2(p-dims*.5,dims)
	draw_rect(r.grow(11.),OIL)
	draw_rect(r.grow(12.),palette(GOLD,.46),false,1.3)
	draw_rect(r,Color("c6b894"))
	for top in [true,false]:
		var y:=r.position.y-6. if top else r.end.y+4.
		for i in int(dims.x/20.):
			var x:=r.position.x+7.+20.*i
			fill(x-2.,y,8.,3.,palette(PALE,.41))

func plate_pins(rect:Rect2,upper:bool,good:bool,alpha:float)->void:
	var hue:=JADE if good else (SIGNAL if upper else COLD)
	for point_px in [Vector2(491.,647.),Vector2(1037.,473.)]:
		var at:Vector2=rect.position+point_px/Vector2(1280.,960.)*rect.size
		var rad:=18. if upper else 12.
		draw_arc(at,rad,0.,TAU,46,palette(BLACK,.737*alpha),6.,true)
		draw_arc(at,rad,0.,TAU,46,palette(hue,alpha),3.,true)
		for i in 4:
			var d:=Vector2.RIGHT.rotated(PI*.5*i)
			draw_line(at+d*rad,at+d*(rad+10.),palette(hue,alpha),2.,true)

func pair_board()->void:
	var plate=g.roll.plate
	var good:bool=plate.aligned()
	var flash:float=smoothstep(.0,.55,plate.elapsed)*(1.-smoothstep(.6,1.31,plate.elapsed)) if plate.printed else .0
	var fade:float=1.-smoothstep(.6,1.17,plate.elapsed) if plate.printed else 1.
	cover(Color("090d0d"))
	gradient(visible_area,palette(Color("5b2218"),.42),palette(BLACK,.06),true)
	lightbox(PLATE_PIVOT,PLATE_SIZE+Vector2(70.,70.))
	var r:=Rect2(PLATE_PIVOT-PLATE_SIZE*.5,PLATE_SIZE)
	crop(asset("r37_desk"),r,Color("8baaa3") if not plate.printed else Color("bbcbc3"))
	var top:=Rect2(r.position+plate.offset,r.size)
	var angle:float=plate.turn*plate.TURN
	rotate_page(top.get_center(),angle)
	draw_rect(top.grow(10.),palette(BLACK,fade*.53))
	crop(asset("r37_timer"),top,palette(Color("ffdac2"),fade*(.81 if good else .61)))
	draw_rect(top,palette(WARM,.76*fade),false,1.6)
	plate_pins(top,true,good,fade)
	restore()
	plate_pins(r,false,good,fade)
	if flash>.001:draw_rect(r.grow(4.),palette(CREAM,flash*(.14 if g.opts.reduced else .65)))
	hit("drag",Rect2(0.,0.,1029.,783.),not plate.printed,false)
	var x:=1084.
	fill(x-49.,.0,visible_area.end.x-x+50.,900.,palette(BLACK,.919))
	letter("REGISTER     /     02",x,92.,17,3.,GOLD)
	letter("暗房叠印",x-3.,137.,42,7.,CREAM,heading)
	var line:="把上片的红圈套上底片的两个青圈。让相纸上的东西回到原处。"
	if g.roll.hint==1:line="先把照片的上下边转平，再移动整张照片。两对圆圈都要同心。"
	if g.roll.hint==2:line="用复位回到起点。顺时针转三格，再向左移八格，向下移五格。"
	if good:line="两个销孔都合上了。现在可以开灯曝光。"
	if plate.printed:line="那枚发条……从底片上掉下去了。"
	paragraph(line,x,235.,388.,24,CREAM if good else PALE,SERIF,1.67)
	rule(x,402.,1493.,402.,palette(CREAM,.33))
	txt("角度",x,433.,21,PALE)
	txt("%+03d°"%(plate.turn*5),1494.,424.,32,GOLD,MONO,RIGHT)
	if plate.printed:return
	soft_button("turn_left","逆时针",Rect2(x,498.,193.,55.),false,true,21)
	soft_button("turn_right","顺时针",Rect2(x+214.,498.,193.,55.),false,true,21)
	soft_button("expose","开灯曝光",Rect2(x,624.,407.,67.),true,true,24)
	if plate.error>.0:
		txt("未对准。检查两枚定位销。",x,718.,21,SIGNAL,medium)
	else:txt("已对准" if good else "等候对位",x,718.,21,JADE if good else GOLD,medium)
	rail(784.)
	badge_button("back",Rect2(60.,813.,161.,48.),("B" if g.pad_active else "Esc")+"  离开",PALE,19)
	keyhint("方向键" if g.pad_active else "WASD","平移" if g.pad_active else "平移或鼠标拖动",275.,823.)
	keyhint("LB RB" if g.pad_active else "Q R","旋转" if g.pad_active else "旋转或滚轮",612.,823.)
	keyhint("A" if g.pad_active else "E","曝光",933.,823.)
	reset_hint(Vector2(1236.,815.))

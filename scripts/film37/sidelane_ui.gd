extends "res://scripts/film37/prints_ui.gd"
## Ning's mnemonic is drawn in the same order on the laundry slip and at
## the payphone. The marks on the map are made only after looking through.
const CRAYON=[Color("973a24"),Color("655340"),Color("b96827"),Color("336348")]
const SHAPES=["风车","鸟笼","金鱼","绿上衣"]

func workshop()->void:
	match g.roll.work:
		"slip37","slots37":drawing_lesson()
		"rope37":laundry_line()
		_:super.workshop()

func speech_text(row:Array,seconds:float)->String:
	if g.roll.story() and row.size()>3 and row[3]=="lanelate" and seconds<2.06:
		return "〔　远处传来两声汽笛　〕" if g.opts.captions else "……"
	return super.speech_text(row,seconds)

func sketch(which:int,p:Vector2,s:float=1.)->void:
	var basis:=Transform2D(-.043+.027*which,Vector2.ONE*s,.0,p)
	draw_set_transform_matrix(original*basis)
	var ink:Color=CRAYON[which]
	match which:
		0:
			draw_line(Vector2(-2.,-2.),Vector2(9.,43.),FIBRE,3.6,true)
			for j in 4:
				var a:=Vector2.UP.rotated(.071+j*TAU*.25)
				var b:=a.orthogonal()
				var sheet:=PackedVector2Array([Vector2.ZERO,a*39.,a*33.+b*23.,b*8.])
				draw_colored_polygon(sheet,palette(ink,.91))
				draw_line(a*39.,b*7.,palette(CARD,.58),2.,true)
			draw_circle(Vector2.ZERO,5.,FIBRE)
		1:
			draw_arc(Vector2(0.,1.),29.,PI,TAU,29,ink,3.4,true)
			draw_arc(Vector2(0.,-34.),5.,-.71,4.687,17,ink,2.7,true)
			for k in range(-3,4):
				var x:=9.54*k
				draw_line(Vector2(x,1.-sqrt(841.-x*x)),Vector2(x,32.),ink,2.2,true)
			rule(-31.,3.,30.,3.,ink,3.)
			rule(-31.,31.,31.,31.,ink,7.)
			draw_circle(Vector2(-6.,7.),7.,ink)
			draw_colored_polygon(PackedVector2Array([Vector2(-14.,9.),Vector2(21.,17.),Vector2(1.,22.)]),ink)
		2:
			draw_arc(Vector2.ZERO,36.,-.752,PI+.752,39,DEEP_BLUE,2.7,true)
			rule(-28.,-25.,28.,-25.,DEEP_BLUE,3.)
			rule(-33.,-9.,33.,-9.,palette(DEEP_BLUE,.61),1.9)
			draw_circle(Vector2(-6.,9.),12.,ink)
			draw_colored_polygon(PackedVector2Array([Vector2(-5.,10.),Vector2(22.,-4.),Vector2(17.,8.),Vector2(23.,19.)]),ink)
			draw_circle(Vector2(-11.,6.),2.6,INK)
			draw_arc(Vector2(-22.,-8.),3.,.0,TAU,13,ink,1.7)
		3:
			var fabric:=PackedVector2Array([Vector2(-12.,-32.),Vector2(1.,-25.),Vector2(10.,-32.),Vector2(26.,-27.),Vector2(43.,-2.),Vector2(28.,6.),Vector2(21.,-6.),Vector2(22.,32.),Vector2(-21.,31.),Vector2(-19.,-8.),Vector2(-28.,6.),Vector2(-43.,-4.),Vector2(-27.,-26.)])
			draw_colored_polygon(fabric,ink)
			draw_line(Vector2(.0,-26.),Vector2(1.5,30.),palette(CARD,.66),1.5,true)
			for j in 4:draw_circle(Vector2(4.,j*11.-14.),1.9,CARD)
	restore()

func lesson_strip(p:Vector2,spacing:float,scale_factor:float)->void:
	for i in 4:
		var at:=p+Vector2.RIGHT*i*spacing
		sketch(i,at,scale_factor)
		centered(SHAPES[i],at.x,at.y+65.*scale_factor,roundi(24*scale_factor),FIBRE,HAND)

func drawing_lesson()->void:
	var slots:bool=g.roll.work=="slots37"
	cover(palette(BLACK,.849))
	var rect:=Rect2(303.,123.,992.,598.)
	rotate_page(rect.get_center(),-.027 if slots else .0)
	paper(rect,Color("ddd0ac"))
	var lines:=palette(DEEP_BLUE,.203)
	for i in 12:rule(346.,209.+i*43.,1244.,209.+i*43.,lines,1.)
	rule(404.,157.,404.,678.,palette(OXIDE,.51),1.4)
	letter("北 桥 小 学     /     一 年 级",446.,157.,20,4.,OXIDE,heading)
	letter("周　宁",1208.,154.,25,5.,DEEP_BLUE,HAND,RIGHT)
	if slots:
		txt("我家的电话",461.,247.,43,FIBRE,HAND)
		paragraph("妈说，院里这栋小楼是个大电话。窗户就是按键，跟信箱排得一样。",465.,351.,368.,31,DEEP_BLUE,HAND,1.67)
		paragraph("先拨七、一。\n剩下的照着画儿拨。",465.,522.,362.,29,OXIDE,HAND,1.68)
		for i in 9:
			var p:=Vector2(862.+111.*(i%3),274.+109.*(i/3))
			var panel:=Rect2(p,Vector2(103.,97.))
			draw_rect(panel,FIBRE,false,2.)
			rule(p.x+3.,p.y+16.,p.x+99.,p.y+17.,FIBRE,2.)
			centered(str(i+1),panel.get_center().x,panel.get_center().y+5.,36,OXIDE if i==4 else DEEP_BLUE,HAND)
		txt("中间留给爸爸",900.,620.,26,OXIDE,HAND)
	else:
		txt("永安照相馆",456.,244.,44,FIBRE,HAND)
		letter("71",473.,386.,68,9.,OXIDE,HAND)
		lesson_strip(Vector2(671.,419.),152.,1.09)
		paragraph("宁宁，忘了就去摇摇晾衣绳。\n把床单拉开，看看哪家的窗户亮着。",461.,535.,738.,28,DEEP_BLUE,HAND,1.66)
		txt("妈",1113.,619.,32,OXIDE,HAND)
	restore()
	soft_button("take","记在手册里",Rect2(661.,766.,286.,61.),true)
	keyhint("A" if g.pad_active else "E","收好",127.,795.,CREAM)

func laundry_line()->void:
	var r=g.roll
	gradient(Rect2(visible_area.position.x,visible_area.position.y,visible_area.size.x,188.-visible_area.position.y),palette(BLACK,.91),palette(BLACK,.0))
	letter("晾 衣 院",82.,55.,32,5.,CREAM,heading)
	txt("惠民洗染店",84.,114.,19,GOLD,SERIF)
	var pad:bool=g.pad_active
	var message:="风车　　鸟笼　　金鱼　　绿上衣"
	if r.answering>.0:message="二楼中间，刚才是黑的。"
	elif r.columns()==7:
		if not r.journal.has("loose37") and not r.journal.has("bridge37"):message="都记下了。中间那扇窗，好像有什么东西。"
		else:message="四扇窗都记下了。去平安小食堂门前的电话亭。"
	if r.hint==1:message="把九扇窗当成电话按键。摇到左、中、右，看看各家窗里有什么。"
	elif r.hint==2:message="上排中间是 2，左边中间是 4，下排中间是 8，右边中间是 6。"
	if r.answering>.0 and g.opts.captions and r.hint==0:message="〔 对面的空屋里响起电话铃 〕"
	for i in 3:
		var p:=Vector2(748.+52.*i,71.)
		draw_circle(p,6.,GOLD if r.columns()&(1<<i) else palette(CREAM,.36))
		if r.line_index==i-1:draw_arc(p,13.,.0,TAU,32,CREAM,1.8,true)
	gradient(Rect2(visible_area.position.x,688.,visible_area.size.x,visible_area.end.y-688.),palette(BLACK,.0),palette(BLACK,.961))
	fill(321.,756.,958.,49.,palette(BLACK,.651))
	centered(message,800.,780.,24,CREAM,HAND)
	badge_button("line_left",Rect2(65.,401.,156.,67.),"← 左摇",CREAM,22)
	badge_button("line_right",Rect2(1379.,401.,156.,67.),"右摇 →",CREAM,22)
	paper_key("← →" if pad else "A D","摇动",96.,816.)
	paper_key("A" if pad else "E","松手",726.,816.)
	badge_button("hint37",Rect2(1303.,814.,202.,52.),"X　提示" if pad else "H　提示",GOLD,20)
	if hit("back",Rect2(688.,806.,224.,63.)):corners(Rect2(688.,806.,224.,63.),11.,GOLD)

func lane_map()->void:
	var r=g.roll
	if not r.inside_yard:
		super.lane_map()
		return
	paper(Rect2(110.,181.,1381.,557.),Color("e7d7ba"))
	var origin:=Vector2(536.,201.)
	var scale_map:=Vector2(53.,44.)
	var yard:Rect2=r.Yard.MAIN
	var link:Rect2=r.Yard.LINK
	var hall:Rect2=r.Yard.HALL
	var outline:=PackedVector2Array()
	for p in [yard.position,Vector2(yard.end.x,yard.position.y),yard.end,
		Vector2(link.end.x,yard.end.y),Vector2(link.end.x,hall.position.y),
		Vector2(hall.end.x,hall.position.y),hall.end,Vector2(hall.position.x,hall.end.y),
		hall.position,Vector2(link.position.x,hall.position.y),
		Vector2(link.position.x,yard.end.y),Vector2(yard.position.x,yard.end.y)]:
		outline.append(origin+p*scale_map)
	draw_colored_polygon(outline,palette(DEEP_BLUE,.083))
	for obstacle in r.yard.plan.obstacles:
		for floor_rect in r.yard.plan.floors:
			var clipped:Rect2=obstacle.intersection(floor_rect)
			if not clipped.has_area():continue
			var top_left:Vector2=origin+(clipped.position-r.Yard.Plan.xz(r.Yard.ROOT))*scale_map
			draw_rect(Rect2(top_left,clipped.size*scale_map),palette(DEEP_BLUE,.263))
	outline.append(outline[0])
	draw_polyline(outline,DEEP_BLUE,2.,true)
	rule(252.,241.,827.,241.,FIBRE,2.)
	centered("水槽　　　晾衣绳　　　水槽",540.,270.,22,FIBRE,HAND)
	centered("摇轮",526.,332.,20,FIBRE,HAND)
	centered("纸条",635.,339.,20,FIBRE,HAND)
	centered("信箱",304.,573.,21,FIBRE,HAND)
	centered("回北桥巷",457.,642.,21,OXIDE,HAND)
	var player:Vector2=origin+r.Yard.Plan.xz(g.player.position-r.Yard.ROOT)*scale_map
	var target:Vector2=origin+r.Yard.Plan.xz(r.goal_point()-r.Yard.ROOT)*scale_map
	var f:Vector2=r.Yard.Plan.xz(g.player.forward()).normalized()
	var side:=f.orthogonal()
	if r.map_trace:
		var path:=PackedVector2Array([player])
		for step in r.pencilled:path.append(origin+r.Yard.Plan.xz(step-r.Yard.ROOT)*scale_map)
		if path.size()>1:
			draw_polyline(path,DEEP_BLUE,3.,true)
			draw_dashed_line(path[-1],target,OXIDE,1.7,5.,true,true)
	draw_circle(target,5.,RUST)
	draw_arc(target,15.,.0,TAU,28,RUST,2.,true)
	draw_colored_polygon(PackedVector2Array([player+f*17.,player-side*11.-f*10.,player-f*3.,player+side*11.-f*10.]),DEEP_BLUE)
	letter("惠 民 洗 染 店   /   后 院",931.,233.,22,3.,OXIDE,heading)
	paragraph(g.goal_text(),932.,301.,461.,28,FIBRE,HAND,1.5)
	if r.columns():
		lesson_strip(Vector2(972.,451.),119.,.791)
		txt("完整看过的窗户会记进手册。",931.,555.,21,DEEP_BLUE,HAND)
	else:paragraph("拐角的门有灯。沿着信箱往回走，能回到照相馆对面的北桥巷。",933.,412.,432.,24,DEEP_BLUE,HAND,1.64)
	soft_button("trace","收起路线" if r.map_trace else "画出路线",Rect2(930.,623.,205.,54.),true,true,20)
	txt("蓝色箭头是你，红圈是目标。",233.,673.,21,FIBRE,HAND)

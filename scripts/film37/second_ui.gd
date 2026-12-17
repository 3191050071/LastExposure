extends "res://scripts/film37/sidelane_ui.gd"
## The same three physical props stay visible while the photographer composes.
const METAL=Color("805b39")
const BOARD=Color("352e25")
const SCRATCH=Color("c2915d")
const WIRE_COLORS=[Color("da7a48"),Color("d2a758"),Color("69ae9e")]
const CLUES=["r37_corner","r37_party","r37_floor"]
const CAPTIONS=["红披肩的椅子靠近左边幕布。妈妈说，要挨着爸爸坐。","给爸爸留的位置紧挨着妈。两个人的椅脚踩着同一条青线。","当时我只够得着前排那张小桌。桌脚压住了金色的线。"]
const ROWS=["金　·　前","青　·　中","红　·　后"]
const COLUMNS=["左","中","右"]

func workshop()->void:
	match g.roll.work:
		"arrange":layout_camera()
		"switchboard":operator()
		"directory","roster","bedcard":file_card()
		_:super.workshop()

func layout_camera()->void:
	var r=g.roll
	var set37=r.party
	var p:int=set37.active_piece
	gradient(Rect2(visible_area.position.x,visible_area.position.y,visible_area.size.x,265.-visible_area.position.y),palette(BLACK,.887),palette(BLACK,.0))
	letter("布置合影",74.,57.,34,5.,CREAM,heading)
	txt("十二岁　 /　 试拍  0%d"%[p+1],78.,126.,20,GOLD,medium,LEFT,-1.,2)
	gradient(Rect2(visible_area.position.x,535.,visible_area.size.x,280.),palette(BLACK,.0),palette(BLACK,.921))
	fill(1100.,visible_area.position.y,visible_area.end.x-1099.,visible_area.size.y,Color("111511"))
	var rect:=Rect2(1141.,72.,392.,296.)
	rotate_page(rect.get_center(),.026)
	photo_print(rect,asset(CLUES[p]),11.,39.,Color("ffebc7"))
	txt("九月十七  /  %d"%[p+1],1168.,334.,18,FIBRE,HAND)
	restore()
	var msg:String=CAPTIONS[p]
	if r.hint==1:msg="先看三张小样的左右关系，再比对地上的胶带。横向移动会互换位置。"
	if r.hint==2:msg="从左往右排红披肩、空椅、蛋糕桌。两把椅子都在中排青线上，蛋糕桌放前排金线上。"
	paragraph(msg,1144.,402.,389.,22,CREAM,SERIF,1.51)
	var pos:=Vector2(1144.,544.)
	var labels:=["← 左移","右移 →","↓ 前排","↑ 后排"]
	var names:=["lay_left","lay_right","lay_near","lay_far"]
	for k in 4:
		badge_button(names[k],Rect2(pos+Vector2(199.*(k%2),58.*(k/2)),Vector2(188.,48.)),labels[k],PALE,20)
	soft_button("layout37","按下快门",Rect2(1143.,684.,392.,63.),true)
	for i in 3:
		var card:=Rect2(74.+i*327.,657.,305.,89.)
		var hover:=hit("piece"+str(i),card)
		var sel:bool=p==i
		var hue:Color=set37.LINE_COLORS[set37.row[i]]
		draw_rect(card,palette(BLACK,.807))
		draw_rect(card,palette(GOLD if sel else CREAM,.91 if sel or hover else .279),false,1.37)
		if sel:corners(card.grow(6.),17.,GOLD,2.)
		txt(set37.LABELS[i],card.position.x+23.,card.position.y+25.,25,CREAM if sel else PALE,heading)
		txt(COLUMNS[set37.order.find(i)]+"   "+ROWS[set37.row[i]],card.end.x-17.,card.position.y+31.,19,hue,medium,RIGHT)
	if r.warning_time>0.:
		centered(r.warning,548.,584.,22,GOLD,medium,3)
	else:
		centered("横向换位　 /　 纵向换排",551.,604.,20,CREAM,medium,2)
	station_foot([["Q R","LB RB","换物件"],["WASD","方向键","移动"],["E","A","拍照"]])

func jack(at:Vector2,on:bool,hue:Color,lit:bool)->void:
	for row in [[21.,Color("15100c")],[19.,METAL],[16.,SCRATCH],[13.,BOARD],[8.,BLACK]]:
		draw_circle(at,row[0],row[1])
	draw_arc(at,18.,3.44,5.55,18,GOLD,1.75,true)
	if on:
		draw_circle(at,15.,hue)
		draw_circle(at,11.,BOARD)
		draw_circle(at,8.,hue.lightened(.2))
	if lit:
		draw_circle(at+Vector2(45.,0.),11.,palette(hue,.218))
		draw_circle(at+Vector2(45.,0.),5.,hue.lightened(.42))

func cable(a:Vector2,b:Vector2,hue:Color)->void:
	var points:=PackedVector2Array()
	for i in 37:
		points.append(a.bezier_interpolate(a+Vector2(-19.,68.),b+Vector2(-101.,114.),b,i/36.))
	for pair in [[14.,Color("18130f")],[10.,hue.darkened(.36)],[4.,hue]]:
		draw_polyline(points,pair[1],pair[0],true)
	draw_circle(a,13.,hue.darkened(.127))
	draw_circle(a,6.,hue)
	draw_circle(b,16.,Color("15110c"))
	draw_circle(b,11.,hue.darkened(.23))

func operator()->void:
	var r=g.roll
	cover(palette(BLACK,.913))
	var plate_bounds:=Rect2(91.,113.,881.,572.)
	draw_rect(plate_bounds.grow(14.),Color("2f2117"))
	draw_rect(plate_bounds.grow(7.),METAL,false,2.)
	draw_rect(plate_bounds,BOARD)
	draw_texture_rect(PAPER,plate_bounds,false,Color(1.,.85,.63,.094))
	letter("县人民医院    /    电话转接台",102.,52.,23,4.,CREAM,heading)
	txt("SD - 4    1982",952.,55.,18,GOLD,MONO,RIGHT)
	for x in [114.,949.]:
		for y in [136.,662.]:
			draw_circle(Vector2(x,y),7.,METAL)
			rule(x-4.,y+4.,x+4.,y-4.,BLACK,1.6)
	var fitting:bool=r.timeout>0.
	for col in 3:
		var x:=241.+291.*col
		var c:Color=WIRE_COLORS[col]
		if r.line_select==col:
			draw_rect(Rect2(x-117.,146.,231.,402.),palette(c,.069))
			corners(Rect2(x-119.,144.,235.,406.),16.,c,2.)
		var word:String=["病　区","床　位","外　线"][col]
		centered(word,x,186.,23,c,medium)
		rule(x-77.,226.,x+77.,226.,palette(c,.76),1.32)
		for k in 4:
			var y:=282.+k*72.
			var sel:bool=r.wires[col]==k
			var button:=Rect2(x-99.,y-27.,199.,54.)
			var active:=hit("plug"+str(4*col+k),button)
			if active:draw_rect(button,palette(c,.125))
			var label:String=r.PLUGS[col][k]
			centered(label,x-46.,y,24,c if sel else CREAM,medium if col==0 else MONO)
			jack(Vector2(x+21.,y),sel,c,sel and fitting and r.timeout>.21*col)
		cable(Vector2(x+21.,282.+72.*r.wires[col]),Vector2(x+63.,590.),c)
		if r.warning_time>.0 and r.last_warning-1==col:
			centered("断线",x-50.,605.,21,SIGNAL,medium)
	var words:="按床头卡接通病区和床位，再按值班簿接到一位家属的工作单位。"
	if not "directory" in r.journal:words="还没查外线。翻开手边的值班簿，找一找爸爸的单位。"
	if r.hint==1:words="林海棠的家属是周建国。把病床这头接到他工作的永安照相馆。"
	if r.hint==2:words="病区接三，床位接 17，外线尾号接 86。然后按下接通。"
	station_title("SWITCHBOARD   /    17","夜班电话",words)
	txt("床头卡　/　三病区　17 床",1107.,407.,21,JADE,medium)
	txt("林海棠　　家属  周建国",1107.,455.,20,PALE,SERIF)
	soft_button("check37","翻看值班簿",Rect2(1106.,513.,382.,57.),false,true,22)
	soft_button("connect37","正在接通 …" if fitting else "接　通",Rect2(1106.,595.,382.,62.),true,not fitting)
	station_foot([["A D","← →","选择列"],["W S","↑ ↓","插线"],["R","RB","查簿"],["E","A","接通"]])

func file_card()->void:
	var r=g.roll
	var id:String=r.work
	cover(palette(BLACK,.88))
	var p:=Rect2(174.,133.,804.,628.)
	var rows:=[]
	var cols:=[0.,161.,326.]
	var header:=[]
	var title_text:=""
	var memo:=""
	var caption:=""
	var sub:=""
	var accession:=""
	match id:
		"directory":
			title_text="夜班转接登记"
			sub="九月十七日　/　外线登记"
			caption="爸把这台电话搬到相馆时，教我记过最后两位。"
			memo="永安那头，八点来过两次电话。都没接。"
			header=["时刻","尾号","单位"]
			for i in 4:rows.append([["18.05","19.10","19.34","20.07"][i],r.PLUGS[2][i],r.UNITS[i]])
			accession="03 / 04"
		"roster":
			title_text="住院登记"
			sub="县医院　/　九月十七日"
			caption="这是十年前的县医院。妈妈的床在长廊左边。"
			memo="家属请在晚八点前离开病房。"
			header=["病区","床位","姓名"]
			for i in 3:rows.append(["三",str(16+i),r.PATIENTS[i]])
			accession="03 / 17"
		"bedcard":
			title_text="林海棠"
			sub="三病区　/　十七床"
			caption="枕头上那朵白花跟生日照里一样。第五片花瓣特别小。"
			memo="给宁宁。先别告诉她，等她闭上眼许愿。"
			header=["关系","姓名","工作单位"]
			rows=[["配偶","周建国","永安照相馆"],["女儿","周宁","北桥小学"]]
			accession="17 / 96"
	rotate_page(p.get_center(),-.029)
	paper(p,CARD)
	letter("县 人 民 医 院    /    住 院 部",249.,186.,21,2.,FIBRE,heading)
	txt(accession,902.,187.,20,FIBRE,MONO,RIGHT)
	rule(247.,231.,907.,231.,palette(INK,.67),2.)
	letter(title_text,249.,258.,37,5.,INK,heading)
	txt("1996.09.17",893.,271.,22,OXIDE,MONO,RIGHT)
	for n in 3:txt(header[n],254.+cols[n],344.,22,DEEP_BLUE,medium)
	rule(245.,385.,913.,385.,FIBRE)
	for i in rows.size():
		for j in 3:txt(rows[i][j],251.+cols[j],407.+i*54.,25,FIBRE,HAND)
		rule(245.,444.+i*54.,913.,444.+i*54.,palette(INK,.27))
	txt(memo,245.,655.,24,OXIDE,HAND)
	restore()
	var photo_rect:=Rect2(1058.,139.,389.,285.)
	rotate_page(photo_rect.get_center(),.049)
	photo_print(photo_rect,asset(Guide.RECORDS[id][2]),10.,26.)
	restore()
	txt(sub,1050.,478.,21,GOLD,medium)
	paragraph(caption,1051.,530.,401.,23,CREAM,SERIF,1.51)
	soft_button("take","收好" if id!="directory" else "合上值班簿",Rect2(1051.,678.,403.,56.),true)

func album_map()->void:
	if not g.roll.in_hospital():
		super.album_map()
		return
	var r=g.roll
	var origin:=Vector2(607.,469.)
	var ratio:=Vector2(46.,21.7)
	var wall:=Color("315b5a")
	paper(Rect2(108.,181.,1383.,560.),Color("dfddc6"))
	for row in [[r.Ward.CORRIDOR,""],[r.Ward.ROOM,"三号病房"],[r.Ward.NURSE,"护士站"]]:
		var room:Rect2=row[0]
		var rect:=Rect2(origin+room.position*ratio,room.size*ratio)
		draw_rect(rect,palette(wall,.12))
		draw_rect(rect,wall,false,2.)
		if row[1]!="":centered(row[1],rect.get_center().x+(51. if row[1]=="三号病房" else .0),rect.position.y+37.,22,INK,HAND)
	for p in [Vector2(-1.86,-.21),Vector2(1.78,-6.98)]:
		var center:Vector2=origin+p*ratio
		draw_rect(Rect2(center-Vector2(9.,21.),Vector2(18.,42.)),Color("d5d4bf"))
	for i in 3:
		var loc:=origin+Vector2(-6.14,.085-i*2.31)*ratio
		draw_rect(Rect2(loc-Vector2(50.,12.),Vector2(100.,24.)),palette(wall,.4))
		centered(str(16+i),loc.x,loc.y,17,CREAM,MONO)
	var me3:Vector3=g.player.position-r.Ward.ROOT
	var player:=origin+Vector2(me3.x,me3.z)*ratio
	var goal3:Vector3=r.goal_point()-r.Ward.ROOT
	var marker:=origin+Vector2(goal3.x,goal3.z)*ratio
	var ray:Vector3=g.player.forward()
	var f:=(Vector2(ray.x,ray.z)*ratio).normalized()
	if r.map_trace:
		var path:=PackedVector2Array([player])
		if me3.x< -1.8:path.append(origin+Vector2(-3.,-.46)*ratio)
		if me3.x>1.8:path.append(origin+Vector2(2.7,-6.82)*ratio)
		if me3.x< -1.8 or me3.x>1.8:path.append(Vector2(origin.x,path[path.size()-1].y))
		path.append(Vector2(origin.x,origin.y+ratio.y*(-6.92 if goal3.x>1.8 else (-.49 if goal3.x< -1.8 else goal3.z))))
		if goal3.x< -1.8:path.append(origin+Vector2(-3.43,-.49)*ratio)
		path.append(marker)
		draw_polyline(path,OXIDE,2.5,true)
	if r.stage!="bed":draw_circle(marker,6.,RUST)
	draw_arc(marker,16.,.0,TAU,32,RUST,2.)
	draw_colored_polygon(PackedVector2Array([player+f*19.,player-f.orthogonal()*11.-f*10.,player-f*4.,player+f.orthogonal()*11.-f*10.]),DEEP_BLUE)
	letter("县医院",1053.,266.,33,6.,INK,heading)
	txt("住院部    /    三病区",1056.,342.,22,FIBRE,HAND)
	paragraph(g.goal_text(),1055.,429.,357.,23,OXIDE,SERIF,1.5)
	txt("蓝色为当前位置，红圈是目标。",1055.,545.,20,FIBRE,HAND)
	soft_button("trace","收起路线" if r.map_trace else "显示路线",Rect2(1056.,604.,287.,53.),true,true,20)


func death_pad_nav()->bool:
	return not g.roll.story() and super.death_pad_nav()

func death_screen()->void:
	if not g.roll.story():
		super.death_screen()
		return
	var shot=g.roll.retouch
	var t:float=shot.elapsed
	var lid:float=smoothstep(.066,.227,t)*(1.-smoothstep(.316,.82,t))
	if g.opts.reduced:lid=maxf(lid,1.-smoothstep(.32,.97,t))
	if t<shot.PLATE:
		var f:float=smoothstep(shot.CLICK,shot.PLATE-.041,t)
		var amount:=maxf(lid,f)
		var half:=visible_area.size.y*.5
		var l:float=visible_area.position.x
		var w:float=visible_area.size.x
		for side:float in [-1.,1.]:
			var y:=450.+side*half*(1.-amount)
			fill(l,visible_area.position.y if side<.0 else y,w,half*amount+1.,BLACK)
			var top:=y if side<.0 else y-59.
			gradient(Rect2(l,top,w,59.),palette(BLACK,.953 if side<0 else .0),palette(BLACK,.0 if side<0 else .953))
		if t>.88 and t<shot.CLICK and g.opts.captions:
			var words:float=smoothstep(.883,1.2,t)*(1.-smoothstep(3.832,4.244,t))
			fill(557.,749.,486.,63.,palette(BLACK,.72*words))
			centered("别动。这次，一定给你修漂亮。",800.,791.,26,palette(CREAM,words),SERIF,3)
		if shot.can_retry():
			txt("A  重试" if g.pad_active else "E  重试",1512.,821.,19,PALE,medium,RIGHT,-1.,2)
		return
	var a:=smoothstep(shot.PLATE,shot.READ,t)
	var start:=840.+(1.-a)*136.
	gradient(Rect2(start-162.,visible_area.position.y,226.,visible_area.size.y),palette(BLACK,.0),palette(BLACK,.934*a),true)
	fill(start+63.,visible_area.position.y,visible_area.end.x-start-63.,visible_area.size.y,palette(BLACK,.934*a))
	if t<shot.READ:
		if t>4.951 and g.opts.captions:
			fill(596.,763.,408.,62.,palette(BLACK,.72))
			centered("这下，就跟以前一样了。",800.,804.,25,CREAM,SERIF,3)
		return
	letter("重  新  定  影",974.,167.,20,3.,SIGNAL,medium)
	letter("周宁，十二岁",970.,236.,48,3.,CREAM,heading)
	rule(975.,335.,1482.,335.,palette(GOLD,.41))
	paragraph("「这下，就跟以前一样了。」",970.,388.,537.,29,GOLD,HAND,1.53)
	var hint_text:="朝红灯跑。回身对准它的脸闪光，能让它停下几秒。"
	if g.roll.death_stage!="flight":hint_text=g.roll.objective()[1]
	paragraph(hint_text,976.,477.,499.,21,PALE,medium,1.52)
	var retry_text:="从躲藏前重来" if g.roll.in_vault() else "从追逐前重来"
	soft_button("retry_now",retry_text,Rect2(976.,609.,493.,65.),true)
	badge_button("assist_retry",Rect2(976.,695.,493.,53.),"返回标题" if g.opts.assist else "开启舒缓追逐并重试",PALE,20)
	txt("A   确认　　　　B   标题" if g.pad_active else "Esc   标题",1494.,819.,18,PALE,medium,RIGHT)

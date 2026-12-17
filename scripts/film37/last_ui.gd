extends "res://scripts/film37/flat_ui.gd"
## Final enlarger and comparison tools. Reference crosses are measured from
## the two copper fittings projected into the 1440 x 960 studio prints.
const LEFT_PIN=Vector2(.0739,.662)
const RIGHT_PIN=Vector2(.911,.594)
const FINAL_RECT=Rect2(127.,154.,798.,532.)
const OLD_RED=Color("ac4526")

func workshop()->void:
	match g.roll.work:
		"rewind37":rewind_prompt()
		"tail":last_frame()
		"proofs":marks()
		"basket":basket()
		"zero":trial_print()
		"bind":registration()
		"branch":warning37()
		"transfer":rescue()
		"interrupted":slipped()
		_:super.workshop()

func rewind_prompt()->void:
	cover(palette(BLACK,.945))
	centered("要回到第 37 张，重新选择吗？",800.,285.,41,CREAM,heading)
	centered("只替换上次的重访进度。调查进度和已冲印的结局都会保留。",800.,392.,24,PALE)
	soft_button("back","保留重访进度",Rect2(492.,528.,280.,63.))
	soft_button("confirm_visit","回到第 37 张",Rect2(830.,528.,280.,63.),false,true,23)

func reel_entry()->void:
	super.reel_entry()
	var r=g.roll
	if not r.visit_save.is_empty():
		badge_button("visit37",Rect2(397.,579.,276.,57.),"继续重访",JADE,20)
	if r.medals>0 and not r.fork.is_empty():
		badge_button("return_fork",Rect2(397.,666.,276.,57.),"回到第 37 张",JADE,20)
	if r.medals>0:
		badge_button("album37",Rect2(397.,737.,276.,52.),"结局底片   %d / 3"%[(r.medals&1)+((r.medals>>1)&1)+((r.medals>>2)&1)],GOLD,20)

func perf(rect:Rect2,tone:Color,amount:int=15)->void:
	var w:float=(rect.size.x-15.)/amount
	for j in amount:
		for y:float in [rect.position.y+7.,rect.end.y-15.]:
			fill(rect.position.x+13.+w*j,y,w*.484,8.,tone)

func last_frame()->void:
	var r=g.roll
	var n=r.negatives
	var last:bool=n.frame==37
	var missing:bool=n.removed or last
	var t:float=n.developed
	bed_of_light("父亲的胶卷","YONG AN   /   135  ·  36 EXP.")
	var p:=Rect2(201.,137.,649.,432.)
	lightbox(p.get_center(),p.size+Vector2(63.,58.))
	draw_rect(p,Color("e9d5af"))
	if n.loaded:
		var alpha:=t if not n.removed else 1.
		crop(asset(n.PLATE_IDS[n.frame-32]),p,palette(Color("ffecce"),alpha))
		if last:
			draw_rect(p,palette(Color("465559"),.082))
			var film:=.036 if g.opts.reduced else .064+.026*cos(animation_time*8.2)
			crop(PAPER,p,palette(WARM,film))
	else:
		crop(PAPER,p,Color("dbc7a6"))
		centered("请 装 片",p.get_center().x,p.get_center().y,35,FIBRE,HAND)
	var y:=627.
	fill(82.,y,887.,126.,Color("a59269"))
	fill(82.,y,887.,126.,palette(Color("f9fae1"),.213))
	for j in 5:
		var id:int=n.frame+j-2
		var x:=98.+j*171.
		if id>=37 or n.removed or not n.loaded:continue
		var frame_rect:=Rect2(x,y,172.,126.)
		draw_rect(frame_rect,Color("331e18"))
		perf(frame_rect,Color("caa47d"),8)
		var tex=asset(n.PLATE_IDS[clampi(id-32,0,4)])
		crop(tex,Rect2(x+12.,y+21.,145.,76.),Color("aa7358"))
		txt("%02d  ▸"%id,x+126.,y+92.,13,WARM,MONO)
	draw_rect(Rect2(435.,y-6.,181.,138.),SIGNAL if missing else COLD,false,3.)
	draw_colored_polygon(PackedVector2Array([Vector2(503.,y-28.),Vector2(547.,y-28.),Vector2(525.,y-4.)]),GOLD)
	var line:="相框夹层里有一卷已经冲好的胶片。放大机上的计数器停在 32。"
	var action_text:="穿入胶卷"
	if n.loaded:
		line="转动右边的齿轮，看一看这一卷最后的几张。"
		action_text="卷进一格"
	if n.frame==36:
		line="胶片到头了。还有一格的空隙。"
		action_text="再转一格"
	if last:
		line="下方压片框里已经没有胶片。把整卷抽走，看看上面的投影。"
		action_text="抽走整卷"
	if n.removed:
		line="胶卷已经拿在手上了。相纸上的人却还在等着。"
		action_text="听听爸爸说什么" if r.stage=="film37" else "放回原处"
	if r.hint>0 and not n.removed:line="计数器数到 36 后，再转一下。观察投影和压片框的区别。"
	station_title("05    /    过 片","最后一格",line)
	rule(1108.,392.,1483.,392.,palette(GOLD,.366))
	txt("过片计数",1108.,438.,21,PALE,medium)
	txt("%02d"%n.frame,1484.,409.,54,SIGNAL if last else CREAM,MONO,RIGHT)
	var able:bool=n.loaded and not n.removed
	soft_button("less37","‹   回一格",Rect2(1108.,504.,181.,52.),false,able and n.frame>32,20)
	soft_button("more37","进一格   ›",Rect2(1302.,504.,181.,52.),false,able and not last,20)
	soft_button("advance37",action_text,Rect2(1108.,595.,375.,67.),true,not n.removed or n.developed>.871,23)
	station_foot([["Q R","LB RB","过片"],["E","A","继续"]])

func detail_face(rect:Rect2,index:int,original:bool)->void:
	var source:Rect2=[Rect2(245.,232.,97.,118.),Rect2(209.,281.,106.,129.)][mini(index,1)]
	var portrait:=asset("family")
	var ratio:=portrait.get_size()/Vector2(900.,600.)
	draw_texture_rect_region(portrait,rect,Rect2(source.position*ratio,source.size*ratio),Color("faefd8"))
	if not original:return
	var p:=rect.position
	var size:=rect.size
	if index==0:
		for k in 3:
			var q:=p+size*Vector2(.515,.389+.014*k)
			var tip:=q+size*Vector2(.156-.015*k,(k-1)*.057)
			var prev:=q
			for j in range(1,24):
				var weight:=j/23.
				var way:=q.lerp(tip,weight)+Vector2(.0,sin(weight*PI)*(3.+k*1.8)+.584*sin(j*.634+k))
				var opacity:=.418*sin(weight*PI)
				draw_line(prev,way,palette(INK,opacity),2.16,true)
				draw_line(prev+Vector2.UP*2.,way+Vector2.UP*2.,palette(CREAM,opacity*.5),1.28,true)
				prev=way
	else:
		var stroke1:=PackedVector2Array()
		for k in 19:
			var a:=float(k)/18.
			stroke1.append(p+size*Vector2(.727+.116*a+.003*sin(37.*a),.16+.216*a))
		draw_polyline(stroke1,palette(Color("70301f"),.532),3.4,true)
		for i in stroke1.size():stroke1[i]+=Vector2(-2.6,.0)
		draw_polyline(stroke1,palette(CREAM,.581),2.5,true)

func fabric_flower(p:Vector2,uneven:bool)->void:
	for k in 5:
		var direction:=Vector2.UP.rotated(.051-TAU*k/5.)
		var scale_petal:=.61 if uneven and k==1 else 1.
		var petals:=PackedVector2Array()
		for i in 53:
			var a:=TAU*i/52.
			petals.append(p+scale_petal*(direction*(71.+65.*cos(a))+direction.orthogonal()*46.*sin(a)))
		draw_colored_polygon(petals,Color("ead5b4"))
		draw_polyline(petals,Color("a98e6f"),2.2,true)
		for s:float in [-1.,1.]:
			var thread:=PackedVector2Array()
			for j in 27:
				var f:=j/26.
				thread.append(p+(direction*(24.+99.*f)+direction.orthogonal()*(11.*s+4.12*sin(f*4.3)))*scale_petal)
			draw_polyline(thread,Color("bf9476"),1.26,true)
	draw_circle(p,27.,Color("9b6642"))
	draw_circle(p,21.,Color("c69e5a"))
	for i in 9:draw_circle(p+Vector2.RIGHT.rotated(i*TAU/9.)*15.,4.,Color("f6e1bb"))

func marks()->void:
	var r=g.roll
	var n=r.negatives
	var which:int=n.level
	bed_of_light("退掉修片笔","%02d    /    03"%[which+1])
	for i in 2:
		var x:=101.+i*442.
		var rect:=Rect2(x,157.,407.,501.)
		var on:bool=n.sample==i
		paper(rect,Color("e9d5af"))
		var image:=Rect2(x+26.,181.,355.,431.)
		var real:bool=n.CHOICES[which]==i
		if which!=2:detail_face(image,which,real)
		else:
			draw_rect(image,Color("394342"))
			crop(PAPER,image,palette(Color("f2b183"),.112))
			fabric_flower(image.get_center(),real)
		draw_rect(image,palette(INK,.56),false,1.)
		txt("试 印     "+("甲" if i==0 else "乙"),x+31.,621.,19,FIBRE,HAND)
		txt("96     /     03",x+371.,624.,14,FIBRE,MONO,RIGHT)
		if on:
			draw_rect(rect.grow(6.),GOLD,false,3.)
			corners(rect.grow(13.),33.,GOLD,2.)
		var over:=hit("card"+str(i),rect.grow(4.))
		if over:corners(rect.grow(8.),24.,CREAM,2.)
	centered("「"+n.SHORT[which]+"」",529.,718.,24,WARM,HAND)
	var question:="两张试印里，哪张更像真实的妈妈？选出那张没被爸爸修掉细节的。"
	if r.hint==1:question=["笑起来眼角会留下什么？","树枝划过的地方会留下一道细线。","找找不一样大的那一瓣。"][which]
	if r.hint==2:question=["看眼角外侧。第二张有三道浅浅的笑纹。","第一张有疤。","第二张有一片短花瓣。"][which]
	station_title("录音带     /     B 面",n.LABELS[which],question)
	for j in 3:
		var at:=Vector2(1122.+j*126.,436.)
		draw_circle(at,8.,JADE if j<which else (GOLD if j==which else FRAME))
		txt(n.LABELS[j],at.x+21.,at.y-14.,20,CREAM if j==which else PALE)
	badge_button("replay37",Rect2(1108.,499.,379.,52.),"再听一次录音",PALE,20)
	soft_button("identify37","留下试印"+("甲" if n.sample==0 else "乙"),Rect2(1108.,598.,379.,65.),true,true,23)
	station_foot([["A D","← →","选择"],["E","A","留下"]])

func basket()->void:
	var r=g.roll
	var n=r.negatives
	bed_of_light("打了叉的试片","03    /    1996")
	var space:=Rect2(132.,137.,786.,405.)
	paper(space,Color("d7c29d"))
	var slip:Array=n.SLIPS[n.date]
	if not n.inspected:
		txt("永安照相馆",189.,179.,31,FIBRE,HAND)
		for j in 5:rule(177.,260.+j*51.,856.,260.+j*51.,palette(FIBRE,.43))
		txt("拍摄日期       1996   /   "+slip[0],196.,278.,26,INK,MONO)
		txt("试印备注       "+slip[3],196.,346.,29,INK,HAND)
		txt("作废       周建国",548.,438.,28,FIBRE,HAND)
		stamp(Vector2(769.,161.),"废片",59.,102.,OLD_RED)
	else:
		var rect:=Rect2(235.,151.,569.,375.)
		draw_rect(rect.grow(9.),Color("352118"))
		crop(asset(slip[2]),rect,Color("bc9c76"))
		if n.date==3:
			fill(245.,162.,270.,77.,palette(Color("65483b"),.84))
			txt("焦点　偏",264.,178.,33,CREAM,HAND)
		for i in 2:
			var a:=rect.position+Vector2(rect.size.x*(.36+.31*i),72.)
			var b:=rect.position+Vector2(rect.size.x*(.612-.327*i),rect.size.y-39.)
			draw_line(a,b,palette(OLD_RED,.84),8.,true)
		txt("№  %02d"%slip[1],774.,176.,28,GOLD,MONO,RIGHT,127.,2)
		for s:float in [-1.,1.]:
			for j in 11:
				fill(rect.get_center().x+s*316.-9.,166.+j*33.,16.,19.,INK)
	for i in 5:
		var x:=104.+i*174.
		var box:=Rect2(x,601.,155.,120.)
		var pick:bool=i==n.date
		paper(box,Color("efe2bd") if pick else Color("a49880"))
		var spec:Array=n.SLIPS[i]
		txt(spec[0],x+18.,616.,21,INK,MONO)
		rule(x+13.,654.,x+141.,654.,INK)
		txt("№  %02d"%spec[1],x+17.,665.,25,INK,MONO)
		if hit("strip37_"+str(i),box) or pick:corners(box.grow(6.),22.,GOLD,2.6)
	var note:="编号从 01 开始。妈妈生病之前，他们在影棚试过一次延时快门。"
	if r.hint>0:note="影棚有两把空椅和一幅山水画。找早春的第 00 张。" if r.hint==1 else "选从左数第四张，三月七日，00 号。翻过来后按 E。"
	station_title("废片桶   /   甲","第一张以前",note)
	txt("日期",1108.,422.,21,PALE)
	txt(slip[0],1481.,412.,30,GOLD,MONO,RIGHT)
	soft_button("less37","‹   上一袋",Rect2(1108.,499.,181.,53.),false,true,21)
	soft_button("more37","下一袋   ›",Rect2(1302.,499.,181.,53.),false,true,21)
	soft_button("inspect37","取出底片" if n.inspected else "翻到正面",Rect2(1108.,595.,375.,67.),true,true,23)
	station_foot([["A D","← →","选择"],["E","A","查看 / 取出"]])

func trial_print()->void:
	var r=g.roll
	var n=r.negatives
	bed_of_light("印相笔记","00    /    1 3 5")
	var center:=Vector2(526.,386.)
	var q:float=n.drying
	var lit:float=smoothstep(.0,1.7,q)
	var angle:float=PI*.5*n.turn
	var portrait:bool=(n.turn%2)==1
	var dims:=Vector2(522.,347.) if portrait else Vector2(787.,525.)
	var rect:=Rect2(center-dims*.5,dims)
	draw_rect(Rect2(103.,114.,850.,542.),Color("080c0c"))
	rotate_page(center,angle+.016*lit)
	draw_rect(rect.grow(11.),Color("311e13").lerp(CREAM,lit))
	var tex:=asset("r37_zero")
	var scale_factor:float=1./(1.+.267*n.crop)
	var area:=Rect2((Vector2.ONE-Vector2.ONE*scale_factor)*.5*tex.get_size(),tex.get_size()*scale_factor)
	draw_texture_rect_region(tex,rect,area,Color("e6854c").lerp(Color("ffebc7"),lit))
	if n.stops<6:draw_rect(rect,palette(Color("ffedcb"),.152*(6-n.stops)))
	if n.stops>6:draw_rect(rect,palette(BLACK,.223*(n.stops-6)))
	if not n.exposed:
		fill(rect.end.x-134.,rect.position.y+3.,131.,41.,palette(INK,.861))
		txt("00   ▲",rect.end.x-114.,rect.position.y+6.,23,GOLD,MONO)
	if r.ink_time>.0:draw_rect(rect,palette(Color("fff3cd"),r.ink_time*(.167 if g.opts.reduced else .419)))
	restore()
	txt("三月七日   ·   片号朝右上，灯开六秒，四边留黑。",127.,706.,25,WARM,HAND)
	var note:="试印一次。爸爸嫌这张糊，把相纸裁得只剩宁宁一个人。"
	if r.hint>0:note="按印相笔记做。把片号移到右上，再让两边的铜十字都出现。" if r.hint==1 else "复位后，第一行向右两次，第二行向右四次，最后一行向左两次。"
	if n.exposed:note="我的手，刚好能碰到他。"
	station_title("放大机   /   试机","没有看镜头",note)
	for i in 3:
		var y:=379.+i*66.
		var rect_dial:=Rect2(1108.,y,381.,55.)
		if n.row==i:draw_rect(rect_dial,palette(GOLD,.154))
		var cap:String=["方向","灯时","裁切"][i]
		txt(cap,1121.,y+12.,21,CREAM)
		hit("set37_"+str(i),Rect2(1108.,y,122.,55.),not n.exposed)
		for side in 2:
			soft_button("dial37_"+str(i)+("m" if side==0 else "p"),"−" if side==0 else "+",Rect2(1232.+side*207.,y+4.,46.,47.),false,not n.exposed,23)
		var row_label:String=[str(n.turn*90)+"°",str(n.stops)+" s",["全幅","一格","两格","三格"][n.crop]][i]
		centered(row_label,1357.,y+27.,23,GOLD if n.row==i else PALE,medium)
	soft_button("print00","收下这张" if n.exposed else "印相",Rect2(1108.,609.,379.,62.),true,not n.exposed or q>=1.286,23)
	station_foot([["W S","↑ ↓","选项"],["A D","← →","调整"],["E","A","印相"]])

func register_pin(rect:Rect2,tone:Color,rad:float)->void:
	for pin:Vector2 in [LEFT_PIN,RIGHT_PIN]:
		var p:=rect.position+rect.size*pin
		draw_arc(p,rad,.0,TAU,48,palette(BLACK,.76),6.6,true)
		draw_arc(p,rad,.0,TAU,48,tone,2.96,true)
		for k in 4:
			var d:=Vector2.RIGHT.rotated(.5*PI*k)
			draw_line(p+d*(rad-4.),p+d*(rad+13.),tone,2.7,true)

func registration()->void:
	var r=g.roll
	var upper=r.plate
	var valid:bool=upper.aligned()
	bed_of_light("双层放大机","00    /    37")
	var p:=FINAL_RECT
	lightbox(p.get_center(),p.size+Vector2(48.,48.))
	crop(asset("r37_zero"),p,Color("86aca7"))
	var top:=Rect2(p.position+upper.offset,p.size)
	rotate_page(top.get_center(),upper.turn*upper.TURN)
	draw_rect(top.grow(10.),palette(BLACK,.379))
	crop(asset("r37_corrected"),top,palette(Color("ffdfc4"),.57))
	draw_rect(top,CREAM,false,1.7)
	register_pin(top,JADE if valid else SIGNAL,24.)
	restore()
	register_pin(p,JADE if valid else COLD,15.)
	hit("drag",Rect2(.0,.0,1038.,779.),true,false)
	var note:="00 在下，37 在上。把铜十字一对一对套上。开灯后用左右键把滑开的底片拨回中线。"
	if r.hint>0:note="把底片旋转到水平，左右两边的红圈都要套在青圈上。" if r.hint==1 else "复位后逆时针转两格，向右六次，向上四次。"
	if valid:note="开灯后保持铜针居中。等秒针走完、快门响了再分离。失手可以重印。"
	station_title("终印     /     双层","最后十秒",note)
	txt("角度",1108.,412.,21,PALE)
	txt("%+03d°"%(upper.turn*5),1485.,398.,33,GOLD,MONO,RIGHT)
	soft_button("turn_left","逆时针",Rect2(1108.,469.,182.,55.),false,true,21)
	soft_button("turn_right","顺时针",Rect2(1301.,469.,182.,55.),false,true,21)
	txt("定位销已合" if valid else "尚未重合",1108.,548.,20,JADE if valid else PALE,medium)
	soft_button("expose","开灯曝光",Rect2(1108.,603.,378.,67.),true,true,24)
	station_foot([["WASD","方向","平移"],["Q R","LB RB","旋转"],["E","A","开灯"]])

func warning37()->void:
	var r=g.roll
	var n=r.negatives
	var light:bool=r.decision==1
	var at:=Rect2(101.,133.,851.,573.)
	var f:float=smoothstep(.0,1.,n.taking)
	bed_of_light("遮光板" if light else "空着的位子","05   :   14")
	draw_rect(at.grow(12.),Color("e1c795"))
	crop(asset("r37_corrected"),at)
	if light:
		crop(asset("r37_emptyroom"),at,palette(CREAM,f*.941))
		gradient(at,palette(Color("ffdfa7"),.373*f),palette(CREAM,.113*f),true)
	else:
		crop(asset("r37_official"),at,palette(CREAM,f))
		var glass:=Rect2(144.,237.,271.,347.)
		draw_rect(glass.grow(5.),palette(Color("d3caab"),1.-f))
		crop(asset("ning"),glass,palette(CREAM,1.-f))
	var label:="日光会毁掉底片。爸爸还在里面。打开遮光板，他也会跟着消失。" if light else "坐好以后，照片里只会留下十二岁的宁宁。长大后的我呢？"
	station_title("05    /    最后的决定","让天亮进来" if light else "补拍全家福",label)
	rule(1108.,432.,1483.,432.,palette(CREAM,.38))
	txt("这一步将结束本次调查",1108.,457.,20,SIGNAL,medium)
	soft_button("back","先离开",Rect2(1108.,529.,373.,56.),not n.agree,true,22)
	soft_button("agree37","拉开遮光板，让日光照入" if light else "坐到她身边，完成合影",Rect2(1108.,608.,373.,66.),n.agree,n.taking>=1.,22)
	if g.opts.captions and r.preview_time>.0:
		var line:Array=r.Dialog.LINES[r.preview_line]
		centered(line[0]+"　"+line[1],800.,752.,24,CREAM,SERIF,2)
	rail(786.)
	keyhint("方向键" if not g.pad_active else "方向","选择",169.,826.)
	keyhint("A" if g.pad_active else "E","确认",501.,826.)
	keyhint("B" if g.pad_active else "Esc","先离开",789.,826.)
	badge_button("replay37",Rect2(1227.,813.,241.,51.),"再听一遍",GOLD,21)

func rescue()->void:
	var r=g.roll
	var n=r.negatives
	var t:float=n.seconds
	var left:float=n.time_left()
	var num:int=n.displace
	var p:=Vector2(800.,724.)
	var good:bool=num==0
	var col:Color=JADE if good else SIGNAL
	gradient(Rect2(visible_area.position,Vector2(visible_area.size.x,239.)),palette(BLACK,.934),palette(BLACK,.0))
	gradient(Rect2(visible_area.position.x,578.,visible_area.size.x,visible_area.end.y-578.),palette(BLACK,.0),palette(BLACK,.983))
	letter("双层曝光    /    00   +   37",111.,64.,19,3.,WARM,medium)
	txt("%02d . %d"%[floori(left),floori(left*10.)%10],1508.,47.,42,CREAM if left>3. else SIGNAL,MONO,RIGHT)
	for i in 10:
		var hot:bool=i<ceilf(left)
		fill(499.+i*61.,77.,54.,8.,GOLD if hot else palette(CREAM,.279))
	var caption:=""
	if t>=1. and t<2.:caption="〔 门外传来敲门声 〕"
	if t>=2. and t<4.37:caption="来给妈妈开开门。"
	if t>=4.37 and t<5.:caption="〔 红灯熄灭 〕"
	if t>=5. and t<7.:caption="妈妈，我在这儿。"
	if t>=7. and t<9.834:caption="别松手。爸爸快跑到了。"
	if g.opts.captions and not caption.is_empty():centered(caption,800.,619.,28,CREAM,SERIF,3)
	var path:=Rect2(p.x-328.,p.y-34.,656.,69.)
	draw_rect(path,palette(BLACK,.86))
	stroke(path.position.x,path.position.y,path.size.x,path.size.y,palette(WARM,.473),1.2)
	rule(p.x-286.,p.y,p.x+286.,p.y,palette(GOLD,.571),1.5)
	for k in 11:
		var at:=p+Vector2((k-5)*54.,.0)
		rule(at.x,at.y-7.,at.x,at.y+7.,GOLD)
	draw_arc(p,17.,.0,TAU,28,COLD,2.71,true)
	var hand:=p.x+num*54.
	rule(hand,p.y-25.,hand,p.y+25.,col,4.)
	rule(hand-18.,p.y,hand+18.,p.y,col,4.)
	badge_button("less37",Rect2(293.,691.,143.,65.),"‹  向左",GOLD,25)
	badge_button("more37",Rect2(1164.,691.,143.,65.),"向右  ›",GOLD,25)
	var label:="守住中线，等快门响"
	if not good:label="向左拨 "+str(num)+" 格" if num>0 else "向右拨 "+str(-num)+" 格"
	if not good and n.assist:label+="　·　计时已暂停"
	if n.allowed:
		soft_button("separate",("A" if g.pad_active else "E")+"     分 离",Rect2(616.,789.,368.,73.),true,true,29)
		var width:float=368.*n.remaining()
		fill(800.-width*.5,868.,width,5.,JADE if width>131. else SIGNAL)
	else:centered(label,800.,813.,26,col,medium,2)
	keyhint("B" if g.pad_active else "Esc","撤回",115.,820.,PALE)
	keyhint("← →" if g.pad_active else "A D","校正",1302.,820.,PALE)

func slipped()->void:
	cover(palette(BLACK,.956))
	letter("EXPOSURE    /    00",176.,144.,17,3.,GOLD)
	letter("底片还在",168.,211.,51,8.,CREAM,heading)
	paragraph(g.roll.attempt_failed,178.,352.,480.,26,PALE,SERIF,1.61)
	txt("两层原片都还完好。",178.,498.,23,GOLD,HAND)
	soft_button("tryagain","回到放大机",Rect2(178.,606.,359.,73.),true,true,25)
	badge_button("back",Rect2(182.,715.,349.,56.),"先离开暗房台",PALE,21)
	var box:=Rect2(816.,192.,642.,471.)
	rotate_page(box.get_center(),.068)
	photo_print(box,asset("r37_missing"),15.,51.)
	txt("差一点。",863.,608.,23,INK,HAND)
	restore()

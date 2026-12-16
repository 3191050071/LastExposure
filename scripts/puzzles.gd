extends "res://scripts/hud.gd"

const BATH=preload("res://shaders/develop.gdshader")
const WASH_RECT=Rect2(212.,203.,639.,426.)
var wash:TextureRect
var chemistry:ShaderMaterial

func make_bath()->void:
	wash=TextureRect.new()
	add_child(wash)
	wash.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	wash.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	wash.mouse_filter=Control.MOUSE_FILTER_IGNORE
	chemistry=ShaderMaterial.new()
	chemistry.shader=BATH
	chemistry.set_shader_parameter("fiber",PAPER)
	wash.material=chemistry
	wash.hide()

func bath_screen()->void:
	cover(Color(.036,.005,.005,.862))
	gradient(Rect2(visible_area.position,visible_area.size),Color(.39,.029,.01,.258),Color(.0,.0,.0,.319))
	var index:int=g.night.number if g.night.active else Story.frame_index(g.phase)
	letter("暗房　/　显影",123.,61.,29,6.,CREAM,heading)
	txt("D – 76     /     20 °C     /     NEG.  0%d"%(index+1),1481.,72.,18,GOLD,MONO,RIGHT)
	rule(124.,126.,1483.,126.,palette(SIGNAL,.454))
	var r=Rect2(132.,158.,802.,554.)
	draw_rect(r.grow(9.),Color("210a09"))
	crop(GRAIN,r,Color("f3947a"))
	draw_rect(r.grow(-9.),Color("8d3829"),false,6.,true)
	draw_rect(r.grow(-17.),Color("3c120e"),false,5.,true)
	draw_rect(r.grow(-20.),Color("2c0906"))
	var bath_color:=Color("74160d")
	gradient(r.grow(-27.),bath_color,Color("320b07"))
	for i in 16:
		var x:=178.+i*46.4
		rule(x,201.,x,670.,palette(SIGNAL,.185),8.8)
		rule(x+2.,201.,x+2.,670.,palette(BLACK,.263),3.1)
	var t:float=g.elapsed
	var dip:float=g.bath_wet
	var amt:float=g.develop_value
	var band:Vector2=g.develop_band()
	var move:=Vector2(sin(t*3.48)*1.61*dip,(1.-dip)*-6.+1.81*sin(t*2.48)*dip)
	var sheet:=Rect2(WASH_RECT.position+move,WASH_RECT.size)
	paper(sheet.grow(18.),Color("f49a79"))
	draw_rect(sheet,Color("52231b"))
	wash.position=original*sheet.position
	wash.size=sheet.size*fit
	wash.texture=g.night.images.back() if g.night.active else photo_texture(g.exposures[index])
	chemistry.set_shader_parameter("moment",t)
	chemistry.set_shader_parameter("wet",dip)
	chemistry.set_shader_parameter("progress",amt)
	chemistry.set_shader_parameter("target",(band.x+band.y)*.5)
	for i in 12:
		var y:=666.+cos(t*1.5+i*.519)*(2.+2.*dip)
		var x:=189.+float(i)*56.
		draw_arc(Vector2(x,y),13.+cos(i*t*.3)*3.,1.3,2.24,9,palette(SIGNAL,.47),1.6,true)
	# A pair of print tongs resting on the rim.
	for signum in [-1,1]:
		var a:=Vector2(864.+signum*4.,623.)
		var b:=Vector2(971.+signum*6.,754.)
		draw_line(a+Vector2(3.,8.),b+Vector2(3.,8.),palette(BLACK,.35),16.,true)
		draw_line(a,b,Color("583025"),13.,true)
		draw_line(a,b,Color("c98862"),10.,true)
		draw_line(a,a.lerp(b,.27),Color("2f211e"),11.,true)
	draw_circle(Vector2(937,714),5.77,INK)
	letter(("加洗单  0%d" if g.night.active else "底片  0%d")%(index+1),1031.,207.,20,4.,GOLD,medium)
	txt("「"+("交片" if g.night.active else Story.PLATES[index].title)+"」",1007.,246.,53,CREAM,heading)
	if g.night.active:
		txt(time_stamp(g.night.remaining),1440.,266.,31,SIGNAL,MONO,RIGHT)
	paragraph(bindings("按住鼠标左键，把相纸浸入药水。指针走到金色区域时松开。"),1030.,363.,404.,23,CREAM,medium,1.73)
	var bar:=Rect2(1033.,501.,402.,24.)
	draw_rect(bar,Color("391b17"))
	draw_rect(bar,palette(SIGNAL,.633),false,1.)
	fill(bar.position.x,bar.position.y,bar.size.x*amt,bar.size.y,palette(SIGNAL,.56))
	fill(bar.position.x+bar.size.x*band.x,bar.position.y,(band.y-band.x)*bar.size.x,bar.size.y,GOLD)
	for j in 11:
		var x:=bar.position.x+bar.size.x*j*.1
		rule(x,533.,x,538.+(5. if j%5==0 else 0.),palette(PALE,.64))
	var pointer_x:=bar.position.x+bar.size.x*amt
	rule(pointer_x,491.,pointer_x,533.,WHITE,3.)
	draw_colored_polygon(PackedVector2Array([Vector2(pointer_x-8.,478.),Vector2(pointer_x+8.,478.),Vector2(pointer_x,489.)]),WHITE)
	var start:=g.bath_hold as bool
	var right_spot:bool=amt>=band.x and amt<=band.y
	var caption:="按住显影" if not start else ("松开！" if right_spot else ("浸泡过久" if amt>band.y else "显影中…"))
	if g.bath_error!="":
		caption=g.bath_error
	centered(caption,1234.,612.,26,GOLD if right_spot or not start else CREAM,heading)
	back_line("取回底片")
	centered("按住  A  也可以显影　·　失败可以重洗" if g.pad_active else "按住  E  或空格也可以显影　·　失败可以重洗",836.,818.,19,PALE,medium)

func exposed(index:int)->Texture2D:
	if index<0 or index>=g.exposures.size():
		return FACE
	return photo_texture(g.exposures[index],FAMILY if index==2 else FACE)

func print_screen()->void:
	cover(palette(BLACK,.843))
	var i:int=g.photo_id
	if g.other.showing and g.other.selected!=null:
		second_print(i)
		return
	var data:Dictionary=Story.PLATES[i]
	var t:float=smoothstep(.0,.549,g.mode_time)
	letter("永安照相馆　/　底片  0%d"%(i+1),128.,76.,20,4.,GOLD,medium)
	letter("DEVELOPED     0%d / 03"%(i+1),1468.,80.,16,2.,PALE,MONO,RIGHT)
	var r:=Rect2(113.,181.+(1.-t)*30.,751.,561.)
	if g.other.selected!=null:
		var under:=Rect2(105.,169.+(1.-t)*24.,733.,543.)
		rotate_page(under.get_center(),.049)
		photo_print(under,g.other.selected,15.,52.,Color("877868"))
		restore()
		second_button(false)
	rotate_page(r.get_center(),-.041-(1.-t)*.032)
	photo_print(r,exposed(i),19.,55.)
	txt(data.place,r.position.x+26.,r.end.y-53.,26,INK,HAND)
	txt("09 • 17",r.end.x-28.,r.end.y-47.,17,RUST,MONO,RIGHT)
	restore()
	r=Rect2(873.,189.+(1.-t)*45.,592.,522.)
	rotate_page(r.get_center(),.036+(1.-t)*.04)
	paper(r)
	var x:=r.position.x+52.
	var y:=r.position.y
	txt("相纸背面",x,y+37.,21,RUST,heading)
	rule(x,y+86.,r.end.x-49.,y+86.,palette(RUST,.56))
	for j in 7:
		rule(x,y+149.+j*43.,r.end.x-49.,y+149.+j*43.,palette(RUST,.233))
	paragraph(data.back,x,y+111.,497.,27,INK,HAND,1.616)
	stamp(r.end-Vector2(91.,112.),"永安",37.,73.)
	restore()
	centered(data.aside,800. if g.other.selected!=null else 720.,817.,23,CREAM,SERIF)
	badge_button("back",Rect2(1223.,784.,258.,67.),"A　收起照片" if g.pad_active else "E　收起照片",GOLD,22)

func second_button(second:bool)->void:
	var rect:=Rect2(91.,782.,328.,70.)
	var over:=hit("second",rect,true,false)
	var edge:=palette(GOLD,.626+.137*sin(animation_time*2.9))
	draw_rect(rect,palette(Color("69291d"),.689 if over else .394))
	draw_rect(rect,GOLD if over else edge,false,1.36)
	keyhint("RB" if g.pad_active else "R","看回原片" if second else "揭开另一张相纸",116.,803.,CREAM)

func second_print(i:int)->void:
	var a:=smoothstep(.0,.443,g.mode_time)
	letter("永安照相馆　/　重叠的相纸",128.,76.,20,4.,GOLD,medium)
	letter("FRAME     0%d B / 03"%(i+1),1468.,80.,16,2.,PALE,MONO,RIGHT)
	var shift:=.0 if g.opts.reduced else 1.-a
	var r:=Rect2(105.-shift*33.,156.+shift*49.,887.,592.)
	rotate_page(r.get_center(),.027+shift*.114,.991-.054*shift)
	photo_print(r,g.other.selected,17.,31.,Color("fff5ec"))
	txt("0%d B"%(i+1),r.position.x+25.,r.end.y-42.,18,RUST,MONO)
	txt("06 • 09 • 17",r.end.x-28.,r.end.y-43.,17,RUST,MONO,RIGHT)
	restore()
	letter("0%d    /    B"%(i+1),1078.,247.,20,2.,SIGNAL,MONO)
	letter("多出来的那张",1075.,302.,36,4.,CREAM,heading)
	rule(1077.,386.,1469.,386.,palette(GOLD,.643),1.3)
	paragraph(g.other.WRITING[i],1078.,431.,394.,25,CREAM,HAND,1.72)
	centered(g.other.LABELS[i],800.,817.,23,CREAM,SERIF)
	second_button(true)
	badge_button("back",Rect2(1223.,784.,258.,67.),"A　收起照片" if g.pad_active else "E　收起照片",GOLD,22)

func record_screen()->void:
	cover(palette(BLACK,.845))
	var id:String=g.info_key
	var data:Array=Story.NOTES[id]
	var source:Texture2D=asset(data[3])
	var is_portrait:bool=data[3] in ["mother","calendar","rules"]
	var r:=Rect2(139.,207.,532.,442.) if not is_portrait else Rect2(206.,132.,429.,559.)
	var t:float=smoothstep(.0,.34,g.mode_time)
	rotate_page(r.get_center(),-.085+(1.-t)*.071,.93+t*.07)
	paper(r,Color("eadbc0"))
	crop(source,r.grow(-14.),Color("f9dcbf"),true)
	restore()
	var card:=Rect2(702.,119.,696.,611.)
	rotate_page(card.get_center(),.014+(1.-t)*.032)
	paper(card)
	letter(data[0],759.,173.,20,4.,RUST,heading)
	txt(data[1],756.,218.,42,INK,heading)
	rule(759.,299.,1335.,299.,palette(RUST,.584),1.5)
	paragraph(bindings(data[2]) if id=="rules" else data[2],759.,342.,579.,26,PAPER_INK,HAND,1.602)
	stamp(Vector2(1303.,616.),"永安",39.,75.)
	restore()
	var newly:bool=not g.from_album
	var collected:String="已记入相册　·　Tab 随时查看" if newly else "已收录"
	if id in Story.KEEPSAKES:
		collected="旧物　　%d / 3"%g.token_count()
	txt(bindings(collected),199.,793.,21,GOLD,medium)
	var action:="A" if g.pad_active else "E"
	badge_button("back",Rect2(1153.,773.,277.,67.),action+("　放回相册" if g.from_album else "　收好"),CREAM,22)

func mechanical()->void:
	if g.phase==P.TUNING:
		tuner()
		return
	var clock:bool=g.phase==P.CLOCK
	var y:=437.
	cover(palette(BLACK,.849))
	letter("双燕牌　/　前厅" if clock else "底片索引　/　档案室",129.,71.,20,4.,GOLD,medium)
	letter("YONG AN   /   1996",1471.,75.,16,2.,PALE,MONO,RIGHT)
	if clock:
		clock_face(Vector2(457.,454.),287.)
	else:
		code_box(Vector2(454.,450.))
	var shake:float=0.
	if g.puzzle_error>.0 and not g.opts.reduced:
		shake=g.puzzle_error*sin(animation_time*61.)*6.1
	var x:=1110.+shake
	var nums:Array=g.dial
	centered("拨动挂钟" if clock else "打开铜锁",x,212.,42,CREAM,heading)
	centered("九月十七，晚八时一刻。" if clock else "先燕子，再茉莉，最后是金鱼。",x,299.,25,GOLD,HAND)
	for j in nums.size():
		var offset:float=(j-.5)*172. if clock else (j-1)*131.
		var xx:=x+offset
		var dim:float=138. if clock else 98.
		var selected:bool=g.wheel_id==j
		var tile:=Rect2(xx-dim*.5,393.,dim,119.)
		var over:=hit("wheel_"+str(j),tile,true,false)
		draw_rect(tile,Color("272823"))
		draw_rect(tile,palette(GOLD if over or selected else FRAME,.791),false,2.)
		for h in [0,1]:
			var center:=Vector2(xx,361.+183.*h)
			var region:=Rect2(center-Vector2(dim*.5,25.),Vector2(dim,50.))
			var hover:=hit(("inc_" if h==0 else "dec_")+str(j),region,true,false)
			if hover:
				draw_rect(region,palette(GOLD,.127))
			var tip:=Vector2(15.,11. if h==0 else -11.)
			var ink:=GOLD if hover or selected else PALE
			draw_line(center+Vector2(-tip.x,tip.y*.5),center-Vector2(0.,tip.y*.5),ink,2.46,true)
			draw_line(center+Vector2(tip.x,tip.y*.5),center-Vector2(0.,tip.y*.5),ink,2.46,true)
		centered("%02d"%nums[j] if clock else str(nums[j]),xx,451.,64,CREAM if selected else PALE,MONO)
	if clock:
		centered(":",x,441.,52,PALE,MONO)
	if g.puzzle_error>0.:
		centered("钟摆没有动。" if clock else "锁舌纹丝不动。",x,609.,21,SIGNAL,medium)
	elif g.show_answer:
		centered("短针 8　　长针 3　　08 : 15" if clock else "燕子 9　　茉莉 6　　金鱼 2",x,609.,21,JADE,medium)
	soft_button("submit","确认",Rect2(x-165.,653.,330.,67.),true)
	back_line()
	centered("左右选择　·　上下调整　·　A 确认" if g.pad_active else "左右选择　·　上下或滚轮调整　·　E 确认",774.,818.,20,PALE,medium)
	badge_button("solution",Rect2(1268.,786.,213.,65.),solution_label(),GOLD)

func solution_label()->String:
	return ("X" if g.pad_active else "H")+("　隐藏解法" if g.show_answer else "　查看解法")

func clock_face(p:Vector2,r:float)->void:
	for entry in [[31.,Color("0a0907")],[26.,Color("693a27")],[20.,Color("341e14")],[13.,Color("856040")],[8.,Color("312215")],[4.,Color("c59f69")]]:
		draw_circle(p,r+entry[0],entry[1],true,-1.,true)
	for i in 2:
		draw_arc(p,r+17.+i*7.,-PI+.44,-.755,83,palette(GOLD,.414),2.,true)
	# A circular set of UVs keeps the square dial artwork inside the brass bezel.
	var poly:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for i in 120:
		var v:=Vector2.RIGHT.rotated(TAU*i/120.)
		poly.append(p+v*r)
		uv.append(Vector2(.5,.5)+v*.5)
	draw_colored_polygon(poly,Color("fbe6ca"),uv,CLOCK)
	for i in 2:
		var a:float=TAU*((g.dial[0]+g.dial[1]/60.)/12. if i==0 else g.dial[1]/60.)
		var unit:=Vector2.UP.rotated(a)
		var offset:=Vector2(3.,4.)
		var delta:=unit*(139. if i==0 else 229.)
		var start:=p-unit*27.
		draw_line(start+offset,p+delta+offset,palette(INK,.33),9.,true)
		draw_line(start,p+delta,Color("231e19"),10. if i==0 else 6.,true)
		draw_circle(p+delta*.79,14. if i==0 else 8.,Color("231e19"),true,-1.,true)
		draw_circle(p+delta*.79,6. if i==0 else 3.,Color("d7c396"))
	draw_circle(p,16.,Color("45311c"),true,-1.,true)
	draw_circle(p,7.,Color("b18242"),true,-1.,true)

func code_box(p:Vector2)->void:
	var r:=Rect2(p-Vector2(317.,265.),Vector2(634.,536.))
	dark_panel(r)
	letter("冲印部　·　索引摘录",p.x,r.position.y+34.,24,4.,CREAM,heading,MID)
	rule(r.position.x+48.,r.position.y+99.,r.end.x-48.,r.position.y+99.,palette(GOLD,.31))
	for i in 3:
		var key:String=Story.INDEX_KEYS[i]
		var seen:bool=g.notes.has(key)
		var y:=r.position.y+122.+i*114.
		var x:=r.position.x+64.
		if seen:
			crop(asset(key),Rect2(x,y,157.,93.),Color("f4d3a9"),true)
		else:
			stroke(x,y,157.,93.,palette(FRAME,.664))
			centered("？",x+78.,y+44.,25,FRAME,medium)
		txt(Story.INDEX_NAMES[i].left(2),x+195.,y+6.,28,CREAM,HAND)
		txt("第 "+Story.INDEX_NAMES[i].right(2)+" 柜" if seen else "尚未记录",x+196.,y+50.,21,GOLD if seen else PALE,medium)
		txt(["前厅货架","影棚门内","影棚小柜"][i],r.end.x-67.,y+31.,19,PALE,SANS,RIGHT)
	centered(bindings("靠近墙上的索引卡，按 E 记录。"),p.x,r.end.y-47.,19,GOLD,medium)

func tuner()->void:
	var x:=1057.
	var col:=Color("071414")
	gradient(Rect2(935.,visible_area.position.y,237.,visible_area.size.y),palette(BLACK,.0),palette(col,.951),true)
	fill(1172.,visible_area.position.y,visible_area.end.x-1171.,visible_area.size.y,palette(col,.951))
	gradient(Rect2(visible_area.position.x,724.,1209.-visible_area.position.x,visible_area.end.y-721.),palette(BLACK,.0),palette(BLACK,.943))
	letter("旧居　/　调台",x,96.,31,4.,CREAM,heading)
	rule(x,160.,1491.,160.,palette(GOLD,.41))
	txt("机壳上的小字",x,187.,18,GOLD,medium)
	paragraph("「拨到九月的台。拧小钮，\n　把两道波纹调成一道。」",x-11.,222.,445.,26,CREAM,HAND,1.564)
	var r:=Rect2(x,329.,433.,104.)
	draw_rect(r,Color("081a17"))
	draw_rect(r,palette(JADE,.413),false,1.32)
	for i in 16:
		rule(x+i*27.,331.,x+i*27.,431.,palette(JADE,.158))
	for i in 3:
		rule(x+1.,355.+i*26.,x+431.,355.+i*26.,palette(JADE,.173))
	var tuned:bool=g.dial[0]==9
	var same:bool=tuned and g.dial[1]==7
	for i in 2:
		var pts:=PackedVector2Array()
		for j in 212:
			var u:=j/211.
			var offset:float=(g.dial[1]-7.)*.447 if i==1 else .0
			var speed:float=g.elapsed*.563 if not g.opts.reduced else 0.
			var v:=sin((u*2.31+speed)*TAU+offset)*.81+sin((u*6.+speed*2.)*TAU+offset)*.19
			if not tuned and i==1:
				v=.418*sin(j*2.711+speed*18.)+.341*cos(j*1.743-speed*16.)+.15*sin(j*5.)
			pts.append(Vector2(x+6.+u*421.,381.-35.*v))
		draw_polyline(pts,JADE if same or i==0 else SIGNAL,2.37 if i==0 else 2.05,true)
	for i in 2:
		var xx:=x+99.+i*233.
		var selected:bool=g.wheel_id==i
		var slot:=Rect2(xx-99.,468.,199.,118.)
		var over:=hit("wheel_"+str(i),slot,true,false)
		draw_rect(slot,palette(Color("112a27") if selected else DARK,.941))
		draw_rect(slot,GOLD if over or selected else FRAME,false,1.37)
		centered("频道" if i==0 else "微调",xx,497.,20,GOLD if selected else PALE,medium)
		centered("%02d"%g.dial[i],xx,546.,43,CREAM,MONO)
		for k in 2:
			var left:=k==0
			var p:=Vector2(xx+(-72. if left else 72.),539.)
			var hit_area:=Rect2(p-Vector2(28.,65.),Vector2(56.,107.))
			var active:=hit(("dec_" if left else "inc_")+str(i),hit_area,true,false)
			var c:=GOLD if active else PALE
			if active:
				draw_rect(hit_area,palette(CREAM,.052))
			var u:=Vector2(6. if left else -6.,10.)
			draw_line(p+u,p-Vector2(u.x,0.),c,2.,true)
			draw_line(p+Vector2(u.x,-u.y),p-Vector2(u.x,0.),c,2.,true)
	var msg:="信号稳定" if same else ("慢慢拧动微调旋钮" if tuned else "寻找有信号的频道")
	if g.puzzle_error>0.:
		msg="重影没有合拢" if tuned else "这个台没有我要找的东西"
	elif g.show_answer:
		msg="频道 09　微调 07"
	centered(msg,1276.,635.,21,SIGNAL if g.puzzle_error>0. else (JADE if same else PALE),medium)
	soft_button("submit","确认",Rect2(x,688.,433.,64.),true)
	back_line()
	centered("左右选择旋钮　·　上下调整　·　A 确认" if g.pad_active else "左右选择旋钮　·　上下或滚轮调整　·　E 确认",686.,817.,19,CREAM,medium,2)
	badge_button("solution",Rect2(1279.,785.,216.,65.),solution_label(),GOLD)

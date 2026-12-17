extends "res://scripts/ui_base.gd"

const GROUPS=[
	[["master","总音量",.0,1.,.05],["score","音乐",.0,1.,.05],["effects","环境与音效",.0,1.,.05],["voices","人声",.0,1.,.05],["speech","电话与录音语音"],["captions","方向与环境字幕"]],
	[["fullscreen","全屏显示"],["quality","画面质量",0,3,1],["resolution","渲染比例",.55,1.,.05],["brightness","亮度",.7,1.48,.04],["fov","视野",53.,83.,2.],["reduced","减弱闪光与干扰"]],
	[["sensitivity","鼠标灵敏度",.2,2.8,.1],["invert","反转垂直视角"],["hold","按住右键取景"],["shake","镜头晃动",.0,1.,.08],["camera","显示手持相机"],["guides","操作提示"],["assist","舒缓追逐"]]
]
const HELP=[
	["W A S D","移动","移动鼠标环顾。按住 Shift 奔跑，力竭时稍作休息。"],
	["E","交互","靠近物品，准星出现提示后按 E。也可以直接点击。"],
	["鼠标右键","取景","举起或放下相机。滚轮可改变视野。"],
	["鼠标左键","拍照与闪光","等对焦框合拢再拍摄。遇险时对准追来的人闪光。"],
	["F","手电","打开随身手电。它能照亮房间，无法阻挡底片人。"],
	["Tab","相册","查看照片和手记。M 打开店内地图，按 H 画出路线。"],
	["H","线索","第一次按下查看目标，再按一次查看提示。"],
	["Esc","暂停或返回","暂停时可以改设置、重试当前节点或返回标题。"]
]
const PAD_HELP=[
	["左 / 右摇杆","移动与环顾","左摇杆移动，按住摇杆奔跑。右摇杆调整视角。"],
	["A","交互与确认","靠近物品，准星出现提示后按 A。显影时按住，入金区松开。"],
	["LT  /  LB","取景","举起或放下相机。方向键上下变焦。"],
	["RT  /  RB","拍照与闪光","对焦框合拢后拍摄。遇险时对准它闪光，不必先举相机。"],
	["X","手电","开关手电。解谜按 X 看提示，在店内地图上按 X 画出路线。"],
	["Y","相册","按 LB 和 RB 翻页。方向键左可直接打开地图。"],
	["方向键右","线索","第一次按下查看目标，再按一次查看解法。"],
	["菜单键 / B","暂停或返回","菜单键暂停。按 B 放下相机、退出当前界面或返回。"]
]

func title_screen()->void:
	var sec:float=g.elapsed
	var unit:float=smoothstep(.0,1.,g.mode_time)
	var glow:float=.77+.22*sin(sec*1.664)
	var left:float=visible_area.position.x
	var right:float=visible_area.end.x
	var top:float=visible_area.position.y
	var bottom:float=visible_area.end.y
	gradient(Rect2(left,top,719.-left,visible_area.size.y),palette(BLACK,.59),palette(BLACK,.0),true)
	gradient(Rect2(left,bottom-163.,visible_area.size.x,165.),palette(BLACK,0.),palette(BLACK,.691))
	# The ruler and exposed leader run down one side only.
	fill(left,top,47.,visible_area.size.y,palette(BLACK,.84))
	rule(left+47.,top,left+47.,bottom,palette(GOLD,.263))
	for i in range(-2,int(visible_area.size.y/42.)+2):
		var y:=top+i*42.+fposmod(sec*.94,42.)
		fill(left+14.,y,18.,22.,palette(Color("9e967e"),.163 if i%4 else .247))
		if i%4==0:
			rule(left+48.,y+12.,left+69.,y+12.,palette(GOLD,.456))
	letter("永安照相馆",141.,93.,23,8.,Color("decfab"),SERIF)
	rule(333.,112.,422.,112.,palette(GOLD,.57))
	letter("卷   09   /   17",445.,99.,16,1.,PALE,MONO)
	if style_title:
		crop(style_title,Rect2(116.,142.,496.,228.),CREAM,true)
	else:
		letter("留影",125.,123.,181,22.,CREAM,HAND)
	rotate_page(Vector2(590.,298.),-.078)
	stamp(Vector2(571.,266.),"永安",41.,77.,Color("a62617"))
	restore()
	letter("LAST EXPOSURE",147.,368.,21,11.3,Color("decdaa"),SERIF)
	var options:=[["new","开始游戏","01"],["settings","设置","02"],["collection","留影簿","03"],["quit","退出","04"]]
	if g.store.has_save():
		options=[["continue","继续游戏","01"],["new","重新开始","02"],["settings","设置","03"],["collection","留影簿","04"],["quit","退出","05"]]
	if g.store.endings.size()>0:
		options.insert(2,["night","午夜加洗","03"])
		for i in options.size():
			options[i][2]="%02d"%(i+1)
	if "roll" in g:
		for row in options:
			if row[0]=="new":row[1]="经典篇新游戏" if g.store.has_save() else "经典篇"
			if row[0]=="continue":row[1]="继续经典篇"
		options.push_front(["roll37","第三十七张底片","01"])
		for j in options.size():options[j][2]="%02d"%(j+1)
	var y:=403. if options.size()>6 else (431. if options.size()==6 else (455. if options.size()==5 else 476.))
	for item in options:
		var id:String=item[0]
		var enabled:=true
		var r:=Rect2(132.,y-1.,387.,56.)
		var over:=hit(id,r,enabled)
		var ink:=CREAM if over else Color("b5b4a5")
		if over:
			gradient(Rect2(136.,y,363.,53.),palette(RED,.23),palette(RED,0.),true)
			fill(134.,y+3.,3.,47.,palette(SIGNAL,.7+glow*.27))
			aperture(Vector2(166.,y+27.),11.,Color("e36e48"),sec*.247)
		else:
			txt(item[2],155.,y+14.,16,palette(PALE,.701),MONO)
		letter(item[1],205. if over else 200.,y+4.,29 if over else 27,5.,ink,heading if over else SERIF)
		if id=="continue":
			var chapter:int=int(g.store.checkpoint.get("phase",0))
			var caption:String="已恢复备份" if g.store.recovered.has("last") else Story.TITLE[chapter]
			if g.store.checkpoint.get("street",0)>0 and not g.store.recovered.has("last"):
				caption="北桥巷"
			txt(caption,411.,y+12.,19,palette(GOLD,.814),SERIF)
		if id=="night":
			txt("挑战",415.,y+12.,18,SIGNAL,heading)
		if id=="roll37":
			txt("新篇",458.,y+13.,18,SIGNAL,heading)
		if id=="collection" and not g.store.endings.is_empty():
			txt("回拨",415.,y+12.,18,GOLD,heading)
		y+=56. if options.size()>6 else (58. if options.size()==6 else 60.)
	var bottom_y:=815.
	rule(142.,bottom_y-17.,533.,bottom_y-17.,palette(CREAM,.211))
	palette_line(146.,bottom_y,1.)
	txt("建议佩戴耳机",200.,bottom_y-3.,18,palette(PALE,.89),SANS)
	txt("含追逐与闪光，可在设置中调低强度",145.,849.,16,palette(PALE,.71),SANS)
	letter("YONG AN   /   PHOTO STUDIO",1488.,816.,14,2.,palette(CREAM,.76),MONO,RIGHT)
	if g.store.endings.size()>0:
		for j in 3:
			var x:=1441.+j*19.
			draw_circle(Vector2(x,856.),4.6,SIGNAL if j in g.store.endings else palette(CREAM,.241))
	else:
		txt("35 mm   /   ROLL 37" if "roll" in g else "35 mm     1.0",1489.,844.,15,palette(CREAM,.52),MONO,RIGHT)

func palette_line(x:float,y:float,opacity:float)->void:
	for i in 9:
		var h:float=4.+11.*absf(sin(i*2.386+animation_time*1.946))
		rule(x+i*4.5,y+10.-h*.5,x+i*4.5,y+10.+h*.5,palette(GOLD,opacity*.728),2.)

func pause_screen()->void:
	cover(palette(BLACK,.739))
	gradient(Rect2(-.0,0.,915.,900.),palette(DARK,.82),palette(DARK,.0),true)
	var tag:String="NIGHT SHIFT" if g.night.active else "PAUSED  /  %02d"%g.phase
	letter("CALL BACK" if g.callback.active else tag,152.,126.,18,3.,GOLD)
	letter("暂停",145.,172.,72,14.,CREAM,heading)
	var retry_caption:="重新抽单" if g.night.active else ("重新回拨" if g.callback.active else "重试当前节点")
	pause_commands(retry_caption)
	letter("永安照相馆",1448.,149.,22,5.,PALE,SERIF,RIGHT)
	rule(932.,219.,1448.,219.,palette(GOLD,.52))
	txt(g.chapter_text(),1448.,245.,45,CREAM,heading,RIGHT)
	paragraph(g.goal_text(),891.,337.,532.,23,CREAM,SANS,1.62,RIGHT)
	txt("游玩时间   "+time_stamp(g.playtime),1448.,684.,21,PALE,medium,RIGHT)
	var save_info:="进度已自动保存" if g.store.can_write else "存档失败，请检查目录权限"
	if not g.store.can_write:
		save_info=g.store.last_io_error
	if g.night.active:
		save_info="挑战中途退出不保留订单，主线进度已保留"
	if g.callback.active and g.store.can_write:
		save_info="短篇按拍摄节点单独保存，主线进度已保留"
	txt(save_info,1448.,731.,19,GOLD if g.store.can_write else SIGNAL,SANS,RIGHT)
	keyhint("B" if g.pad_active else "Esc","继续",154.,796.)

func pause_commands(retry_caption:String)->void:
	var y:=327.
	for row in [["resume","继续游戏"],["retry",retry_caption],["help","操作说明"],["settings","设置"],["title","返回标题"],["quit","退出游戏"]]:
		var selected:=hit(row[0],Rect2(141.,y-5.,431.,57.))
		if selected:
			rule(149.,y+21.,187.,y+21.,SIGNAL,2.1)
		letter(row[1],206. if selected else 176.,y,28,3.,CREAM if selected else PALE,heading if selected else SERIF)
		y+=65.

func option_groups()->Array:
	return GROUPS[g.settings_tab]

func settings_screen()->void:
	section_heading("SETTINGS","设置","01 / 03" if g.settings_tab==0 else ("02 / 03" if g.settings_tab==1 else "03 / 03"))
	for i in 3:
		var pos:=Vector2(131.,235.+i*71.)
		var r:=Rect2(pos,Vector2(282.,60.))
		var here:bool=g.settings_tab==i
		var over:=hit("group_"+str(i),r)
		if here:
			draw_rect(r,palette(RED,.252))
			fill(pos.x,pos.y,3.,60.,SIGNAL)
		elif over:
			draw_rect(r,palette(CREAM,.082))
		letter(["声音","画面","操作与辅助"][i],pos.x+26.,pos.y+10.,25,3.,CREAM if here or over else PALE,heading)
	rule(450,222,450,737,palette(PALE,.25))
	var prefs:Dictionary=g.opts
	var y:=225.
	for line in option_groups():
		var key:String=line[0]
		var rr:=Rect2(496.,y,952.,61.)
		var toggled:bool=line.size()==2
		var state=prefs[key]
		var selected:=hit("opt_"+key,rr)
		if selected:
			draw_rect(rr,palette(CREAM,.077))
			fill(rr.position.x,y+3.,3.,55.,SIGNAL)
		var option:String=line[1]
		if g.pad_active and key=="sensitivity":
			option="摇杆灵敏度"
		if g.pad_active and key=="hold":
			option="按住 LT 取景"
		txt(option,519.,y+12.,23,CREAM if selected else PALE,medium)
		rule(509.,y+61.,1444.,y+61.,palette(PALE,.156))
		var display:=""
		if toggled:
			display="开" if state else "关"
			fill(1162.,y+22.,74.,17.,palette(JADE if state else PALE,.246))
			fill(1216. if state else 1162.,y+17.,21.,27.,JADE if state else PALE)
		elif key=="quality":
			display=["节能","流畅","精细","极高"][int(state)]
			for n in 4:
				fill(1067.+n*44.,y+34.-n*4.,34.,6.+n*4.,GOLD if n<=int(state) else FRAME)
		else:
			var u:=clampf((float(state)-line[2])/(line[3]-line[2]),0.,1.)
			var b:=Rect2(887.,y+9.,352.,43.)
			bar_rects[key]=b
			fill(b.position.x,y+28.,b.size.x,4.,Color("47504a"))
			fill(b.position.x,y+28.,b.size.x*u,4.,CREAM if selected else GOLD)
			fill(b.position.x+b.size.x*u-4.,y+19.,8.,22.,CREAM if selected else GOLD)
			if key=="fov":
				display=str(roundi(state))+"°"
			elif key=="sensitivity":
				display="%.1f"%state
			else:
				display=str(roundi(state*100.))+"%"
		txt(display,1407.,y+12.,22,CREAM if selected else GOLD,medium,RIGHT)
		if selected and not toggled:
			centered("‹",1300.,y+29.,26,SIGNAL,SERIF)
			centered("›",1425.,y+29.,26,SIGNAL,SERIF)
		y+=67.
	var footer:String=["语音与字幕相互独立。即使关闭语音，对话仍会完整显示。","降低渲染比例可减轻显卡负担。节能模式仅在解谜时显示动态倒影。","舒缓追逐会降低追逐速度、延长闪光效果，并放宽显影时间。"][g.settings_tab]
	paragraph(footer,139.,515.,249.,18,PALE,SANS,1.68)
	back_line("保存并返回")
	badge_button("defaults",Rect2(1277.,789.,186.,55.),"恢复默认",PALE)
	centered("LB / RB 切换分类　　方向键调整" if g.pad_active else "单击或用方向键调整",801.,817.,19,PALE,SANS)

func help_screen()->void:
	section_heading("INSTRUCTIONS","操作说明","GAMEPAD" if g.pad_active else "35 mm")
	help_rows(PAD_HELP if g.pad_active else HELP)

func help_rows(rows:Array)->void:
	for i in rows.size():
		var row:Array=rows[i]
		var y:=218.+68.*i
		var key:String=row[0]
		if key.contains("鼠标") or key.contains("摇杆") or key.contains("方向") or key.contains("菜单"):
			txt(key,171.,y+1.,20,GOLD,medium)
		else:
			keycap(key,173.,y+1.,19,CREAM)
		txt(row[1],397.,y-1.,24,GOLD,heading)
		txt(row[2],705.,y+3.,21,CREAM,medium)
		rule(140.,y+48.,1461.,y+48.,palette(PALE,.181))
	back_line()
	txt("按键以 Xbox 布局为准" if g.pad_active else "F11　切换全屏",1458.,804.,18,PALE,SANS,RIGHT)

func confirm_screen()->void:
	cover(palette(BLACK,.803))
	dark_panel(Rect2(399.,249.,802.,407.))
	var label:String={"new":"重新开始","quit":"退出游戏","retry":"重试当前节点","title":"返回标题"}.get(g.confirm_key,"确认")
	var question:String={"new":"当前进度将被新的游戏覆盖。已发现的结局会保留。","quit":"最近一次进度会保留。现在退出吗？","retry":"回到当前节点的安全起点，保留已经获得的线索。","title":"进度将在当前节点保留。现在离开照相馆吗？"}.get(g.confirm_key,"")
	if g.night.active:
		question="本次挑战会结束。主线进度不受影响。"
		if g.confirm_key=="retry":
			label="重新抽单"
			question="本次挑战会结束。重新抽取三张订单吗？"
	if g.callback.active:
		question="短篇进度会保留在最近的节点。现在离开吗？"
		if g.confirm_key=="retry":
			label="重新回拨"
			question="清除本次短篇进度，从第一张照片重新拍起吗？"
	letter("永安照相馆",800.,295.,18,6.,GOLD,SERIF,MID)
	centered(label,800.,383.,38,CREAM,heading)
	centered(confirm_text(question),800.,464.,22,PALE,medium)
	soft_button("cancel","取消",Rect2(534.,537.,241.,62.))
	soft_button("ok","确认",Rect2(825.,537.,241.,62.),true)

func confirm_text(message:String)->String:
	return message

func contact_button(rect:Rect2)->void:
	var over:=hit("contacts",rect)
	var n:int=g.store.contacts.size()
	var hue:=CREAM if over else GOLD
	draw_rect(rect,palette(DARK,.938))
	draw_rect(rect,palette(hue,.787 if over else .386),false,1.261)
	if over:
		corners(rect.grow(4.),8.,hue,1.782)
	var at:=rect.position
	var y:=rect.get_center().y
	aperture(Vector2(at.x+31.,y),10.8,hue,.134)
	txt("漏光底片",at.x+59.,y-15.,21,hue,heading)
	txt("%d / 4"%n,rect.end.x-20.,y-13.,19,SIGNAL if n==4 else hue,MONO,RIGHT)

func gallery_screen()->void:
	var amount:="%d / 03"%g.store.endings.size()
	section_heading("THE PRINTS","留影簿","" if "roll" in g else amount)
	if "roll" in g:txt("经典篇　"+amount,324.,118.,22,GOLD,medium)
	for i in 3:
		var x:=145.+i*450.
		var rect:=Rect2(x,255.,407.,387.)
		var discovered:bool=i in g.store.endings
		var over:=hit("ending_"+str(i),rect.grow(9.),discovered)
		rotate_page(rect.get_center(),[.021,-.014,.017][i],1.02 if over else 1.)
		if discovered:
			var img:Texture2D=FAMILY if i==2 else (asset("ning") if i==0 else asset("lake"))
			photo_print(rect,img,17.,82.,Color("ffdfbc") if i!=0 else Color("908e85"))
			txt(Story.ENDINGS[i][0],x+32.,557.,33,INK,HAND)
			txt("No. 0"+str(i+1),x+372.,578.,15,RUST,MONO,RIGHT)
		else:
			paper(rect,Color("8c846c"))
			fill(x+17.,272.,373.,274.,Color("181917"))
			aperture(Vector2(x+204.,405.),31.,FRAME,-i*.16)
			txt("未显影",x+34.,559.,32,INK,HAND)
			txt("No. 0"+str(i+1),x+372.,578.,15,INK,MONO,RIGHT)
		restore()
		if over:
			corners(rect.grow(16.),18.,GOLD)
	if g.store.endings.is_empty():
		centered("收下第一张经典篇结局相片后，解锁短篇「回拨」。" if "roll" in g else "每个结局都会留下相片。收下第一张后，解锁短篇「回拨」。",800.,725.,21,PALE,SANS)
	else:
		var title:="通关短篇　·　回拨"
		if g.store.interlude.step>0:
			title="继续短篇　·　回拨"
		elif g.store.interlude.finished:
			title="重温短篇　·　回拨"
		soft_button("callback",title,Rect2(582.,702.,435.,67.),true)
		if g.store.interlude.finished:
			badge_button("memory_album",Rect2(1043.,702.,227.,67.),"翻阅附页",GOLD)
	back_line()
	contact_button(Rect2(286.,784.,269.,61.))
	badge_button("deck",Rect2(1038.,780.,204.,74.),"原声带",GOLD)
	badge_button("credits",Rect2(1266.,780.,211.,74.),"制作信息",CREAM)

func credits_screen()->void:
	section_heading("CREDITS","制作信息")
	var method:=RenderingServer.get_current_rendering_method()
	var renderer:String={"gl_compatibility":"OpenGL 兼容模式","forward_plus":"Forward+","mobile":"Mobile"}.get(method,method)
	var info:=[
		["游戏","《留影》   LAST EXPOSURE　　"+("第三十七张底片　·　开发版" if "roll" in g else "1.0")],
		["设计与制作","Codex　·　原创独立游戏"],
		["引擎","Godot Engine 4.8　·　GDScript　·　"+renderer],
		["影像","原创三维场景与程序材质　·　人像及布景由 OpenAI 图像工具生成"],
		["音乐与音效","原创合成音乐、物件拟音、空间混响及磁带效果"],
		["角色语音","Windows 中文离线合成语音后期处理"],
		["字体","思源宋体系列、Noto Sans SC、霞鹜文楷、Source Code Pro"],
		["特别说明","故事、人物与地点均为虚构。开源许可见随附说明。"]
	]
	for i in info.size():
		txt(info[i][0],244.,238.+i*61.,21,GOLD,SERIF)
		txt(info[i][1],489.,235.+i*61.,23,CREAM,medium)
	back_line()

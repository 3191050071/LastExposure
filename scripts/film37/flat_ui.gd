extends "res://scripts/film37/vault_ui.gd"
## Keep an ink copy of both calls. Players can compare their lengths without
## hearing either channel or tapping to a time window.

func workshop()->void:
	if g.roll.work=="rhythm":tapping_board()
	else:super.workshop()

func play_screen()->void:
	super.play_screen()
	var r=g.roll
	if not r.in_flat() or g.player.aiming:return
	if r.stage=="watch37":
		var p:=Vector2(1161.,189.)
		fill(p.x,p.y,365.,56.,palette(BLACK,.826))
		txt("延时快门",p.x+16.,p.y+14.,19,CREAM,medium)
		var left:float=r.watch
		txt("%02d . %d"%[floori(left),floori(left*10.)%10],p.x+343.,p.y+9.,26,SIGNAL if left<3. else GOLD,MONO,RIGHT)
		fill(p.x,p.y+56.,365.*clampf(left/r.watch_span,.0,1.),2.,GOLD)
	elif r.stage=="verify37":
		var p:=Vector2(1185.,197.)
		fill(p.x,p.y,341.,56.,palette(BLACK,.71))
		for k in 2:
			var x:=p.x+19.+k*157.
			var checked:bool=r.one_sided() if k==0 else r.repeating()
			draw_arc(Vector2(x+8.,p.y+28.),8.,.0,TAU,24,GOLD,1.8)
			if checked:draw_circle(Vector2(x+8.,p.y+28.),5.,JADE)
			txt("没有背面" if k==0 else "只能重复",x+29.,p.y+14.,19,JADE if checked else CREAM,medium)

func album_map()->void:
	var r=g.roll
	if not r.in_flat():super.album_map();return
	paper(Rect2(108.,181.,1383.,560.),Color("e9dbbe"))
	var origin:=Vector2(542.,465.)
	var scale_px:=Vector2(48.,34.)
	for n in 22:
		var x:=142.+n*38.
		rule(x,202.,x,709.,palette(DEEP_BLUE,.061))
	var bounds:Rect2=r.Flat.BOUNDS
	draw_rect(Rect2(origin+bounds.position*scale_px,bounds.size*scale_px),DEEP_BLUE,false,2.49)
	for ob in r.apartment.plan.obstacles:
		var local:Vector2=ob.position-Vector2(r.Flat.ROOT.x,r.Flat.ROOT.z)
		var rect:=Rect2(origin+local*scale_px,ob.size*scale_px)
		draw_rect(rect,palette(DEEP_BLUE,.239))
		draw_rect(rect,DEEP_BLUE,false,1.4)
	for spec in [["厨房",-4.821,-4.543],["宁宁的房间",3.348,-5.967],["餐桌",-3.363,1.484],["电视",.631,2.613],["沙发",4.1,1.119],["门厅",.321,5.214]]:
		var p:=origin+Vector2(spec[1],spec[2])*scale_px
		centered(spec[0],p.x,p.y-13.,20,DEEP_BLUE,HAND)
	var start:Vector3=g.player.position-r.Flat.ROOT
	var target:Vector3=r.goal_point()-r.Flat.ROOT
	var label:="房子还是老样子。进门向左是厨房，向右是沙发。"
	if r.stage in ["seat37","watch37","knock37"]:label="相框放在沙发后面的长柜上。绕过扶手，从东边的窄道进去。"
	elif r.stage=="escape37":label="房门不止一扇了。站在屋里，举起相机看门上的圆镜。"
	chart_bottom(start,target,origin,scale_px,r.Flat.ROOT,r.apartment.plan,"三〇一室",label)

func word_row(at:Vector2,word:int,who:int,playing:bool,complete:bool)->void:
	var model=g.roll.taps
	var c:Color=RUST if who==0 else DEEP_BLUE
	txt(model.NAMES[who],at.x,at.y-17.,22,c,HAND)
	rule(at.x+86.,at.y,at.x+509.,at.y,palette(c,.291),1.)
	var code:Array=model.beats(who,maxi(word,0))
	var hitid:Vector2i=model.recent
	for i in code.size():
		var p:=Vector2(at.x+117.+i*109.,at.y)
		var heavy:bool=code[i]>0
		var active:bool=playing and hitid==Vector2i(who,i)
		var recorded:bool=complete or (playing and (hitid.x>who or (hitid.x==who and hitid.y>=i)))
		if not recorded:
			draw_arc(p,6.,.0,TAU,22,palette(c,.36),1.8)
			continue
		if active and model.blink>.0:
			draw_circle(p,22.,palette(c,.174))
			draw_arc(p,26.,.0,TAU,42,palette(c,.6),2.)
		if heavy:
			draw_circle(p,14.,c)
			draw_circle(p,7.,palette(Color("eee1c0"),.94))
			draw_circle(p,4.,c)
		else:draw_circle(p,6.5,c)
		txt("重" if heavy else "轻",p.x+21.,p.y-15.,19,c,medium)

func tapping_board()->void:
	var r=g.roll
	var beat=r.taps
	var playing:bool=not beat.queue.is_empty()
	frame_detail(beat)
	var help:="我敲什么，爸爸就学什么。最后，他总要多敲一下。"
	if r.hint==1:help="让第一拍从重变轻，或从轻变重。听完两次，比较两行回答。"
	if r.hint==2:help="沙发上的人一直在重复第一种敲法。会跟着你换节奏的是相框里的人。"
	station_title("04    /    玻璃后面","谁是爸爸",help)
	paper(Rect2(414.,79.,585.,639.),Color("e7d7b5"))
	letter("宁宁的敲门游戏",449.,118.,32,3.,INK,HAND)
	txt("●  轻      ◎  重",956.,127.,21,RUST,medium,RIGHT)
	rule(448.,181.,962.,181.,palette(INK,.592),1.78)
	for trial in 2:
		var y:=211.+trial*237.
		var active:bool=playing and trial==(1 if beat.first>=0 else 0)
		var word:int=beat.order if active else (beat.first if trial==0 else beat.second)
		txt("第 一 次" if trial==0 else "换 一 种",450.,y,18,RUST,medium)
		rule(542.,y+14.,911.,y+14.,palette(RUST,.287))
		if active:txt("听…",957.,y,19,RUST,HAND,RIGHT)
		for who in 3:
			word_row(Vector2(450.,y+63.+who*57.),word,who,active,word>=0 and not active)
	var y0:=391.
	txt("点一拍切换轻重",1108.,y0-38.,21,GOLD,medium)
	for i in 3:
		var heavy:bool=(beat.selected&(1<<i))!=0
		var rect:=Rect2(1108.+i*128.,y0,119.,62.)
		soft_button("tap"+str(i),"◎  重" if heavy else "●  轻",rect,beat.pin==i,not playing,22)
		if beat.pin==i:draw_rect(rect.grow(3.),GOLD,false,1.6)
	soft_button("tap3","正在回响" if playing else "敲给他们听",Rect2(1108.,466.,375.,63.),beat.pin==3,not playing,23)
	txt("辨认回应     "+str(beat.progress())+"  /  2",1108.,551.,20,GOLD,medium)
	for i in 2:
		var rect:=Rect2(1108.+i*192.,594.,181.,64.)
		soft_button("tap"+str(i+4),"沙发上的" if i==0 else "相框里的",rect,beat.pin==i+4,beat.ready() and not playing,21)
		if beat.pin==i+4:draw_rect(rect.grow(3.),GOLD,false,1.6)
	var shortcuts:=[["方向键","方向","选择"],["E","A","更改 / 确认"]]
	if not g.pad_active:shortcuts.append(["空格","A","敲三下"])
	station_foot(shortcuts)

func frame_detail(beat)->void:
	draw_rect(visible_area,Color("151612"))
	var rect:=Rect2(49.,174.,326.,411.)
	letter("客厅    /    矮柜上",59.,110.,18,3.,GOLD,medium)
	rule(60.,152.,357.,152.,palette(GOLD,.37))
	if not g.headless:
		var view:Texture2D=g.view.get_texture()
		var dim:=view.get_size()
		var src:=rect.size*dim.y/rect.size.y
		draw_texture_rect_region(view,rect,Rect2((dim-src)*.5,src))
	corners(rect.grow(5.),16.,palette(GOLD,.85))
	var active:bool=not beat.queue.is_empty() and beat.recent.x>=0
	var caption:="我还在听。" if beat.first>=0 else "玻璃里面有只手。"
	if active:caption=["我的手…","沙发上…","相框里…"][beat.recent.x]
	if active and beat.blink>.0:
		var hue:Color=GOLD if beat.recent.x==0 else JADE
		rule(96.,633.,328.,633.,palette(hue,beat.blink*3.89),2.)
	centered(caption,212.,676.,22,CREAM,HAND)

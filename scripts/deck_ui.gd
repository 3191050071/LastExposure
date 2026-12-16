extends "res://scripts/night_ui.gd"

func deck_screen()->void:
	var tape=g.deck
	var time:float=tape.position
	var side:bool=tape.index==tape.SECRET
	var gold:=Color("f8b67c") if side else GOLD
	var left:=visible_area.position.x
	var top:=visible_area.position.y
	var bottom:=visible_area.end.y
	var move:float=.0 if g.opts.reduced else 18.*(1.-smoothstep(.0,.585,g.mode_time))
	gradient(Rect2(left,top,visible_area.size.x,270.-top),palette(BLACK,.897),palette(BLACK,.0))
	gradient(Rect2(left,517.,visible_area.size.x,bottom-516.),palette(BLACK,.0),palette(BLACK,.987))
	gradient(Rect2(782.,top,231.,visible_area.size.y),palette(DARK,.0),palette(DARK,.978),true)
	fill(1012.,top,visible_area.end.x-1011.,visible_area.size.y,palette(DARK,.978))
	crop(PAPER,Rect2(1012.,top,visible_area.end.x-1011.,visible_area.size.y),Color(.36,.437,.39,.034))
	rule(1014.,top,1014.,bottom,palette(GOLD,.274))
	var active:bool=not tape.halted
	var icon:=Color("a9d9bf") if active and not side else (SIGNAL if side else GOLD)
	draw_circle(Vector2(130.,104.),5.,icon)
	letter("B    /    九月十六" if side else "A    /    ORIGINAL SCORE",152.,91.,19,2.13,CREAM,medium)
	var energy:Vector2=tape.level
	for channel in 2:
		var power:float=energy[channel]
		for j in 22:
			var col:=icon if j<18 else SIGNAL
			fill(711.+j*10.09,94.+channel*13.,7.37,8.1,palette(col,.947 if power*22.>j else .207))
	letter("原声带",1073.+move,63.,41,8.,CREAM,heading)
	letter("Y A  –  0 9 1 7",1494.+move,91.,16,1.22,gold,MONO,RIGHT)
	rule(1073.,143.,1493.,143.,palette(CREAM,.323))
	for i in 7:
		var y:=169.+i*79.+(29. if i==6 else 0.)
		var allowed:bool=i<tape.count()
		var selected:bool=tape.index==i
		var hot_area:=Rect2(1052.+move,y,464.,76.)
		var hover:=hit("cut_"+str(i),hot_area,allowed,false)
		if i==6:
			rule(1073.,y-16.,1493.,y-16.,palette(CREAM,.281))
		if selected or hover:
			draw_rect(hot_area,palette(Color("714734") if selected else CREAM,.41 if selected else .113))
			fill(1053.+move,y,3.,76.,icon if selected else PALE)
		var color:=CREAM if selected or hover else PALE
		if selected:
			for j in 4:
				var power:float=energy[j%2]
				var bar_height:=4.+power*(13.+7.*sin(animation_time*10.286+j*1.879))
				fill(1074.+move+j*6.,y+38.-bar_height*.5,3.,bar_height,icon)
		else:
			txt("%02d"%(i+1) if i!=6 else "B",1074.+move,y+24.,19,GOLD if allowed else FRAME,MONO)
		letter(tape.TITLES[i] if allowed else "未收录的留言",1133.+move,y+3.,24,2.68,color,heading)
		var label:String=tape.ENGLISH[i] if allowed else "集齐四张漏光底片后播放"
		txt(label,1134.+move,y+41.,16,palette(color,.792),SANS if i==6 else MONO)
		var end_time:String=tape.stamp_time(roundf(tape.lengths[i])) if allowed else "%d / 4"%g.store.contacts.size()
		txt(end_time,1492.+move,y+25.,19,gold if selected else PALE,MONO,RIGHT)
	var cue:String=tape.caption()
	if not cue.is_empty():
		gradient(Rect2(89.,653.,876.,88.),palette(BLACK,.528),palette(BLACK,.0),true)
		txt(cue,128.,676.,24 if side else 23,CREAM,heading if side else SERIF,LEFT,-1.,3)
	var progress:=float(time)/maxf(.001,tape.duration)
	var current:=lerpf(tape.START,tape.END,progress)
	var seek:=hit("drag_deck",Rect2(tape.START-8.,730.,tape.END-tape.START+16.,47.),true,false)
	rule(tape.START,753.,tape.END,753.,palette(PALE,.395),2.34)
	rule(tape.START,753.,current,753.,gold,3.19)
	draw_circle(Vector2(current,753.),8.73 if seek or tape.dragging else 5.69,gold)
	txt(tape.stamp_time(time),127.,784.,21,CREAM,MONO)
	txt("/  "+tape.stamp_time(roundf(tape.duration)),214.,784.,19,PALE,MONO)
	for i in 3:
		var x:=436.+i*90.
		var hover:=hit(["skip_back","toggle","skip_fwd"][i],Rect2(x-38.,765.,76.,72.),true,false)
		var c:=gold if hover or (i==1 and not g.pad_active and keyboard) else CREAM
		if i==1:
			draw_arc(Vector2(x,801.),27.,.0,TAU,52,palette(c,.791),1.71,true)
			if active:
				for s in [-1.,1.]:fill(x+s*5.-2.,792.,4.,18.,c)
			else:
				deck_arrow(x+1.,801.,1.,c)
		else:
			var d:=float(i-1)
			deck_arrow(x-d*3.,801.,d,c)
			fill(x+d*7.-1.,791.,3.,20.,c)
	var msg:="方向键　换曲 / 快进" if g.pad_active else "↑ ↓  换曲　　← →  快进"
	txt(msg,932.,784.,18,PALE,medium,RIGHT)
	var status:="B　返回" if g.pad_active else "Esc　返回"
	badge_button("back",Rect2(1327.,773.,184.,65.),status,PALE,20)
	var label:="重听" if tape.finished else ("播放" if tape.halted else "暂停")
	if (side and (not g.opts.speech or g.opts.voices<.01)) or (not side and g.opts.score<.01) or g.opts.master<.01:
		status="当前已静音"
	else:
		status=("A" if g.pad_active else "空格")+"　"+label
	txt(status,1074.,791.,18,gold,medium)

func deck_arrow(x:float,y:float,k:float,tint:Color)->void:
	draw_colored_polygon(PackedVector2Array([Vector2(x-6.6*k,y-10.),Vector2(x+9.1*k,y),Vector2(x-6.6*k,y+10.)]),tint)

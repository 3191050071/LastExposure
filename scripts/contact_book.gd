extends "res://scripts/puzzles.gd"

func contacts_page()->void:
	var folder=g.echoes
	var idx:int=folder.selected
	var found:bool=g.store.contacts.has(str(idx))
	var done:bool=g.store.contacts.size()==4
	var n:int=g.store.contacts.size()
	var place:String=Story.LOCATION[folder.ZONES[idx]]
	cover(palette(Color("11100e"),.954))
	crop(PAPER,visible_area,Color(.46,.34,.287,.047))
	gradient(visible_area,palette(Color("080f0e"),.784),palette(BLACK,.0),true)
	letter("漏光底片",121.,68.,38,9.,CREAM,heading)
	letter("UNCLAIMED    /    %02d"%n,483.,94.,17,3.,GOLD)
	txt("所有照片均已找齐" if done else "取景器里的其他人　　%02d  /  04"%n,1478.,92.,20,GOLD,medium,RIGHT)
	rule(121.,151.,1480.,151.,palette(CREAM,.265))
	var method:=.0 if g.opts.reduced else 1.-smoothstep(.0,.38,g.mode_time)
	var rect:=Rect2(147.,219.+method*12.,726.,558.)
	rotate_page(rect.get_center(),[-.043,.026,-.033,.041][idx]+.013*method)
	var loaded:Texture2D=g.store.photo(g.store.contacts[str(idx)]) if found else null
	if loaded:
		photo_print(rect,loaded,19.,65.,Color("efdebf"))
	else:
		paper(rect,Color("a1937b"))
		var inner:=Rect2(rect.position+Vector2(17.,17.),Vector2(692.,456.))
		draw_rect(inner,Color("131c1a"))
		crop(GRAIN,inner,Color(.637,.611,.509,.107))
		for i in 5:
			var x:=inner.position.x+72.+fposmod(i*712.81+idx*831.023,566.)
			rule(x,inner.position.y,x-3.,inner.end.y,palette(CREAM,.086))
		var center:=inner.get_center()
		draw_arc(center,102.,.0,TAU,74,palette(GOLD,.318),1.357,true)
		aperture(center,41.,palette(CREAM,.521),animation_time*.074)
		centered("尚未曝光" if not found else "原片已遗失",center.x,center.y+151.,21,PALE,heading)
	txt("北桥巷十七号　·　"+place,rect.position.x+42.,rect.end.y-65.,24,INK,HAND)
	txt("LEAK   %02d"%(idx+1),rect.end.x-45.,rect.end.y-57.,18,RUST,MONO,RIGHT)
	restore()
	letter("附录    %02d   /   04"%(idx+1),976.,211.,18,3.,GOLD,heading)
	letter(folder.CAPTIONS[idx] if found else place,969.,255.,54,8.,CREAM,heading)
	if found:
		stamp(Vector2(1406.,233.),"收存",42.,72.)
	rule(978.,348.,1462.,348.,palette(GOLD,.406))
	paragraph(folder.LETTERS[idx] if found else folder.CLUES[idx],980.,387.,509.,24,CREAM,HAND,1.598)
	for i in 4:
		var x:=976.+i*126.
		var r:=Rect2(x,667.,109.,64.)
		var active:bool=i==idx
		var known:bool=g.store.contacts.has(str(i))
		var warm:=hit("contact_"+str(i),r)
		draw_rect(r,palette(RUST,.511) if active else palette(DARK,.497))
		draw_rect(r,palette(GOLD if warm or active else PALE,.798 if warm or active else .292),false,1.21)
		if warm:
			corners(r.grow(3.),7.,GOLD,1.734)
		draw_circle(Vector2(x+28.,699.),3.43,JADE if known else FRAME)
		centered("%02d"%(i+1),x+65.,697.,21,CREAM if active else PALE,MONO)
	back_line("收起")
	var guide:="LB  /  RB　翻页" if g.pad_active else "方向键  /  滚轮　翻页"
	centered(guide,803.,815.,19,PALE,medium)
	txt("漏光底片会在新游戏中保留" if not done else "留影簿　/　原声带已解锁 B 面录音",1474.,798.,18,GOLD if done else PALE,SERIF,RIGHT)

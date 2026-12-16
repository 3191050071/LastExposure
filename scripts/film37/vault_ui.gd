extends "res://scripts/film37/archives_ui.gd"

func play_screen()->void:
	super.play_screen()
	if not g.roll.story() or not g.roll.in_vault():return
	var r=g.roll
	var guard=r.lookout
	var k:float=guard.alert
	var lit:bool=g.player.lit
	if k>.06 or guard.clear_view or guard.incited:
		var strength:Color=SIGNAL if k>.5 else GOLD
		var f:float=.74+.23*cos(animation_time*5.76)
		draw_arc(CENTER,39.,-PI*.79,-PI*.21,51,palette(BLACK,.72),4.,true)
		draw_arc(CENTER,39.,-PI*.79,-PI*.79+PI*.58*maxf(.057,k),51,palette(strength,f),3.,true)
		var danger:="她在追你" if guard.incited else ("关掉手电" if lit and guard.clear_view else ("她在看你" if guard.clear_view else "她听见了"))
		centered(danger,800.,361.,19,strength,medium,2)
	if g.player.aiming:return
	var line:=""
	var time:float=.0
	var title_text:=""
	if guard.locked:
		title_text="北侧出口"
		line="门锁已开"
	elif guard.ticking>0.:
		title_text="延时快门"
		time=guard.ticking
	elif guard.alarm>0.:
		title_text="值班铃"
		time=guard.alarm
	elif r.stage=="decoy":
		title_text="值班桌"
		line="铃声停了"
	if title_text!="":
		var p:=Vector2(1161.,184.)
		fill(p.x,p.y,365.,53.,palette(BLACK,.782))
		txt(title_text,p.x+16.,p.y+14.,19,CREAM,medium)
		if time>.0:
			txt("%02d . %d"%[floori(time),floori(time*10.)%10],p.x+343.,p.y+9.,26,GOLD,MONO,RIGHT)
			var length:float=10. if guard.ticking>.0 else (31. if g.opts.assist else 18.7)
			fill(p.x,p.y+53.,365.*clampf(time/length,.0,1.),2.,GOLD)
		else:txt(line,p.x+341.,p.y+13.,20,JADE,medium,RIGHT)

func chart_bottom(local_player:Vector3,target:Vector3,origin:Vector2,scale_px:Vector2,world:Vector3,nav,mark_name:String,label:String)->void:
	var r=g.roll
	var f3:Vector3=g.player.forward()
	var f:=(Vector2(f3.x,f3.z)*scale_px).normalized()
	var player:=origin+Vector2(local_player.x,local_player.z)*scale_px
	var marker:=origin+Vector2(target.x,target.z)*scale_px
	if r.map_trace:
		var path:PackedVector3Array=nav.path(local_player+world,target+world)
		var segments:=PackedVector2Array([player])
		for item in path:
			var local:Vector3=item-world
			segments.append(origin+Vector2(local.x,local.z)*scale_px)
		segments.append(marker)
		draw_polyline(segments,OXIDE,2.,true)
	draw_circle(marker,5.,RUST)
	draw_arc(marker,14.,.0,TAU,32,RUST,2.)
	draw_colored_polygon(PackedVector2Array([player+f*17.,player-f.orthogonal()*11.-f*10.,player-f*4.,player+f.orthogonal()*11.-f*10.]),DEEP_BLUE)
	letter(mark_name,1033.,257.,35,5.,INK,heading)
	paragraph(label,1034.,341.,386.,21,FIBRE,HAND,1.5)
	paragraph(g.goal_text(),1036.,466.,376.,22,RUST,SERIF,1.531)
	soft_button("trace","收起路线" if r.map_trace else "显示路线",Rect2(1035.,599.,301.,57.),true,true,21)

func album_map()->void:
	var r=g.roll
	if not r.in_vault():
		super.album_map()
		return
	paper(Rect2(108.,181.,1383.,560.),Color("e9dbbe"))
	var origin:=Vector2(554.,466.)
	var scale_px:=Vector2(43.,27.)
	for n in 20:
		var x:=154.+n*43.
		rule(x,211.,x,701.,palette(DEEP_BLUE,.076))
	var bounds:Rect2=r.Vault.BOUNDS
	draw_rect(Rect2(origin+bounds.position*scale_px,bounds.size*scale_px),DEEP_BLUE,false,2.09)
	var number:=1
	for area in r.cold_store.floors:
		var rect:=Rect2(origin+area.position*scale_px,area.size*scale_px)
		draw_rect(rect,palette(DEEP_BLUE,.167))
		draw_rect(rect,DEEP_BLUE,false,1.7)
		centered("%02d"%number,rect.get_center().x,rect.get_center().y,17,DEEP_BLUE,MONO)
		number+=1
	var wait_area:=Rect2(origin+Vector2(3.157,-5.104)*scale_px,Vector2(1.653,1.337)*scale_px)
	draw_rect(wait_area,palette(REG_JADE,.28))
	draw_rect(wait_area,REG_JADE,false,1.61)
	centered("等候",wait_area.get_center().x,wait_area.get_center().y,17,INK,HAND)
	for landmark in [[r.Vault.ALARM,"闹铃"],[r.Vault.CAMERA,"翻拍台"],[r.Vault.EXIT,"出口"],[r.Vault.START,"入口"]]:
		var p:Vector3=landmark[0]
		var at:=origin+scale_px*Vector2(p.x,p.z)
		draw_circle(at,4.2,INK)
		var offset:=Vector2(-66.,.0) if p.x>3. else Vector2(56.,.0)
		centered(landmark[1],at.x+offset.x,at.y+offset.y+2.,19,INK,HAND)
	chart_bottom(g.player.position-r.Vault.ROOT,r.goal_point()-r.Vault.ROOT,origin,scale_px,r.Vault.ROOT,r.cold_store.plan,"底片库","高柜可以遮挡视线。留意脚步，走路比奔跑安静。蓝色是自己，红圈是目的地。")

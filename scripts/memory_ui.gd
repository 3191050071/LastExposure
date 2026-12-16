extends "res://scripts/menus.gd"
## The same proof, cropped to the same aperture, appears in the notebook and
## in the finder. The red circle is a position, the small diamond a direction.
func old_picture(index:int)->Texture2D:
	return asset("memory"+str(index))

func memory_intro()->void:
	var job=g.callback
	cover(palette(BLACK,.84))
	gradient(visible_area,palette(Color("1e1513"),.547),palette(BLACK,.743),true)
	var drift:float=0. if g.opts.reduced else 1.-smoothstep(.023,.938,g.mode_time)
	for q in 2:
		var idx:int=q if job.stage>0 else (1-q)
		var box:=Rect2(125.+q*135.,118.+q*164.+drift*41.,563.,435.)
		rotate_page(box.get_center(),(-.111 if q==0 else .078)+drift*.077)
		photo_print(box,old_picture(idx),16.,54.,Color("f1e0bc"))
		txt(["橱窗","电话亭"][idx],box.position.x+33.,box.end.y-58.,28,INK,HAND)
		txt("96  09  17",box.end.x-34.,box.end.y-49.,17,RUST,MONO,RIGHT)
		restore()
	letter("CONTACT SHEET   /   02",942.,137.,17,4.,GOLD,MONO)
	letter("回拨",929.,182.,76,14.,CREAM,heading)
	rule(937.,321.,1468.,321.,palette(GOLD,.579))
	paragraph("从爸的相机里又洗出了两张废片。\n背面都写着一个号码。\n\n七一，零九，一七。",941.,359.,535.,27,CREAM,HAND,1.571)
	var guide:="站上地面的白圈。右键举起相机，让街景跟旧照重合，等对焦后按左键重拍。"
	if job.stage>0:
		guide=job.goal()+"。"
	paragraph(bindings(guide),940.,580.,527.,21,PALE,medium,1.597)
	soft_button("memory_start","继续回拨" if job.stage>0 else "回到北桥巷",Rect2(934.,722.,367.,65.),true)
	txt("独立存档",1461.,741.,19,GOLD,medium,RIGHT)
	back_line("回留影簿")

func registration_glass(rect:Rect2,a:float)->void:
	var job=g.callback
	if job.stage>1:
		return
	var faded:float=(.229+.217*job.halo-.272*job.pulse)*a
	var ink:=palette(Color("ffcb87"),faded)
	crop(old_picture(job.stage),rect,ink)
	draw_rect(rect.grow(-11.),palette(GOLD,.58*a),false,1.43)
	var line:=palette(JADE if job.matched else GOLD,.885*a)
	var d:Vector2=job.look_axis if job.valid_pose else job.distance_axis
	var v:=d.normalized()
	var normal:=v.orthogonal()
	var f:float=clampf(d.length()*(1.441 if job.valid_pose else .176),.0,1.)
	if not job.matched and (not job.valid_pose or not job.aligned):
		var spot:=CENTER+v*lerpf(73.,222.,f)
		var cap:=spot+v*9.
		var small:=spot-v*9.
		draw_line(CENTER+v*24.,small,palette(line,.386*a),1.41,true)
		draw_colored_polygon(PackedVector2Array([cap,spot+normal*9.,small,spot-normal*9.]),palette(BLACK,.73*a))
		draw_polyline(PackedVector2Array([cap,spot+normal*9.,small,spot-normal*9.,cap]),line,2.02,true)
		var head:=CENTER+v*244.
		draw_polyline(PackedVector2Array([head-v*11.+normal*10.,head,head-v*11.-normal*10.]),line,2.36,true)
	var names:=["机位","角度","焦距"]
	fill(568.,132.,464.,57.,palette(BLACK,.723*a))
	for i in 3:
		var x:=601.+i*95.
		var ok:bool=[job.valid_pose,job.aligned,job.zoom_diff==0][i]
		draw_circle(Vector2(x,161.),4.91,palette(JADE if ok else FRAME,a))
		txt(names[i],x+13.,146.,19,palette(JADE if ok else CREAM,a),medium)
	rule(887.,144.,887.,178.,palette(PALE,.736*a))
	txt("%03d %%"%roundi(job.score*100.),997.,143.,24,line,MONO,RIGHT)
	fill(568.,187.,464.*job.score,2.,line)

func memory_guide()->void:
	var job=g.callback
	var stage:int=job.stage
	var current:=mini(stage,1)
	var lane=g.street
	cover(palette(BLACK,.871))
	letter("回拨　 /　 北桥巷",111.,78.,28,5.,GOLD,heading)
	txt("重拍　%02d / 02"%mini(2,stage),1473.,87.,21,PALE,heading,RIGHT)
	var rect:=Rect2(119.,213.,677.,526.)
	rotate_page(rect.get_center(),-.043)
	photo_print(rect,old_picture(current),17.,73.,Color("f6e3bd"))
	txt("%02d    "%(current+1)+["橱窗","电话亭"][current],149.,675.,29,INK,HAND)
	txt(["35 mm","45 mm"][current],753.,678.,22,RUST,MONO,RIGHT)
	restore()
	var form:=Rect2(844.,190.,633.,518.)
	rotate_page(form.get_center(),.023)
	paper(form,Color("f9e9c9"))
	var origin:=Vector2(1158.,339.)
	var ratio:=Vector2(21.61,23.791)
	for row in [[-8.28,.0,5.52,"理发"],[.0,.0,10.647,"照相馆"],[8.234,.0,5.54,"车行"],[9.17,8.34,5.991,"小食堂"],[3.09,8.34,5.99,"印务"],[-5.84,8.34,11.777,"洗染店"]]:
		var x:float=origin.x+row[0]*ratio.x
		var y:=295. if row[1]==.0 else 575.
		var w:float=ratio.x*row[2]
		var special:bool=(row[3]=="照相馆" and stage in [0,3]) or (row[3]=="小食堂" and stage in [1,2])
		var hue:=RUST if special else INK
		fill(x-w*.497,y-27.,w*.994,54.,palette(hue,.148 if special else .053))
		stroke(x-w*.497,y-27.,w*.994,54.,palette(hue,.66),1.77)
		centered(row[3],x,y,22,hue,heading)
	for x:float in [892.,1425.]:
		rule(x,334.,x,534.,RUST,3.8)
		for i in 8:
			rule(x-10.,355.+i*24.,x+10.,337.+i*24.,RUST,2.96)
	var pos:Vector3=g.player.position-lane.ROAD_ORIGIN
	var me:=origin+Vector2(pos.x,pos.z)*ratio
	var n:Vector3=-g.player.global_basis.z
	var f:=Vector2(n.x,n.z).normalized()
	var lateral:=f.orthogonal()
	var point:Vector3=job.target()
	var spot:=origin+Vector2(point.x,point.z)*ratio
	if stage<2:
		var aim:Vector3=lane.SUBJECTS[stage]
		var q:=origin+Vector2(aim.x,aim.z)*ratio
		var half:=Vector2(62.,0.)
		var col:=palette(RUST,.525)
		draw_colored_polygon(PackedVector2Array([spot,q-half,q+half]),palette(RUST,.139))
		draw_polyline(PackedVector2Array([q-half,spot,q+half]),col,1.524,true)
		draw_circle(q,4.,col)
	draw_arc(spot,14.7,0.,TAU,31,RUST,3.644,true)
	draw_circle(spot,5.,RUST)
	var blue:=Color("194663")
	draw_colored_polygon(PackedVector2Array([me+f*16.,me+lateral*11.-f*11.,me-f*7.6,me-lateral*11.-f*11.]),blue)
	draw_circle(Vector2(931.,646.),6.77,blue)
	txt("我",951.,629.,22,INK,medium)
	draw_arc(Vector2(1056.,646.),8.11,.0,TAU,29,RUST,2.76,true)
	txt("机位" if stage<2 else job.STATION_NAMES[stage],1076.,629.,22,INK,medium)
	txt("北桥巷",1397.,626.,26,RUST,HAND,RIGHT)
	restore()
	back_line("收起")
	centered(job.goal(),859.,822.,22,CREAM,medium)

func memory_result()->void:
	var job=g.callback
	var t:float=g.mode_time
	cover(palette(Color("1c1914"),.934))
	crop(PAPER,visible_area,Color(.56,.419,.386,.114))
	gradient(visible_area,palette(BLACK,.569),palette(BLACK,.248),true)
	letter("回拨　　/　　留影簿附页",139.,95.,23,4.,GOLD,heading)
	txt("TEL   71 09 17",1462.,105.,20,PALE,MONO,RIGHT)
	var files:Array=job.photos if job.active else g.store.interlude.get("album",[])
	for i in 2:
		var drop:float=.0 if g.opts.reduced else 1.-smoothstep(.0,.817+i*.266,t)
		var box:=Rect2(129.+427.*i,236.+i*97.+drop*43.,481.,381.)
		rotate_page(box.get_center(),[-.068,.074][i]+drop*.047)
		var print_out:Texture2D=g.store.photo(files[i]) if i<files.size() else null
		if not print_out:
			print_out=old_picture(i)
		photo_print(box,print_out,14.,52.,Color("ffe7c7"))
		txt(["九月十七，雨。","凌晨，电话响了。"][i],box.position.x+33.,box.end.y-55.,23,INK,HAND)
		txt("No. 0"+str(i+1),box.end.x-31.,box.end.y-44.,15,RUST,MONO,RIGHT)
		restore()
	letter("雨停了",1102.,218.,51,7.,CREAM,heading)
	rule(1106.,324.,1451.,324.,palette(GOLD,.518))
	paragraph("那件黄衫，早就穿不下了。\n\n我把伞撑开。\n伞骨上还拴着两角钱。\n\n够我再给妈妈\n打三分钟电话。",1107.,374.,357.,25,CREAM,HAND,1.57)
	soft_button("memory_return","回到留影簿",Rect2(1103.,751.,342.,61.),true)
	badge_button("memory_again",Rect2(866.,750.,198.,65.),"继续回拨" if g.store.interlude.step>0 else "再拍一次",PALE)
	txt("已收入留影簿" if g.store.can_write else g.store.last_io_error,143.,768.,20,GOLD if g.store.can_write else SIGNAL,medium)

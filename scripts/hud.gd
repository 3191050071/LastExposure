extends "res://scripts/memory_ui.gd"

func play_screen()->void:
	var aim:float=g.player.aim
	var danger:float=g.entity.fear
	var amt:float=g.focus_level
	var interaction:String=g.interaction
	var can_click:bool=interaction!="" and aim<.18
	var bright:=1.-smoothstep(.05,.54,aim)
	var t:float=animation_time
	if aim>.02:
		finder(aim,amt)
	if bright>.01:
		var r:=3.1 if not can_click else 4.12
		draw_circle(CENTER,r+1.49,palette(BLACK,.557*bright))
		draw_circle(CENTER,r,palette(CREAM,.826*bright))
		if can_click:
			var label:String=g.prompt(interaction)
			draw_arc(CENTER,13.+sin(t*3.27)*.763,0.,TAU,25,palette(CREAM,.698*bright),1.6,true)
			var w:=line_width(label,medium,21)+87.
			var x0:=(1600.-w)*.5
			var y0:=501.
			fill(x0,y0,w,52.,palette(BLACK,.768*bright))
			rule(x0+6.,y0,x0+w-6.,y0,palette(GOLD,.54*bright))
			keycap("A" if g.pad_active else "E",x0+11.,y0+10.,18,palette(GOLD,bright))
			txt(label,x0+56.,y0+10.,21,palette(CREAM,bright),medium)
		# The only persistent elements are the small finder dot and a camera-ready light.
		if g.player.camera_owned:
			var alpha:float=bright*(1. if g.cooldown>0. or danger>.1 or g.new_goal>0. else .612)
			var ratio:float=1.-g.cooldown/g.SHUTTER_DELAY
			var ink:=palette(GOLD if g.cooldown>0. else CREAM,alpha)
			if g.cooldown>0. or danger>.13:
				draw_arc(Vector2(1489.,781.),19.,0.,TAU,38,palette(BLACK,.723),5.)
				draw_arc(Vector2(1489.,781.),19.,-PI*.5,-PI*.5+TAU*ratio,38,ink,2.7,true)
				aperture(Vector2(1489.,781.),11.6,ink,t*.871 if g.cooldown>0. else .0)
				txt("回电中" if g.cooldown>0. else "闪光就绪",1454.,766.,18,ink,medium,RIGHT,-1.,3)
			if g.player.strain>.05:
				var strain:float=g.player.strain
				var al:=smoothstep(.042,.249,strain)*bright
				fill(113.,795.,199.,4.,palette(BLACK,.755*al))
				fill(113.,795.,199.*(1.-strain),4.,palette(SIGNAL if strain>.758 else CREAM,.81*al))
				if g.player.fatigue>0.:
					txt("喘息中",113.,750.,18,palette(CREAM,al),medium,LEFT,-1.,3)
	if danger>.101 and g.opts.captions and g.entity.active():
		danger_arrow(danger)
	if g.night.active:
		night_status(aim)
	elif g.phase==P.TIMER:
		var timer:float=g.countdown
		var good:bool=g.in_place()
		var caption:String="站稳，等快门响" if good else "站到两把椅子之间"
		var ink:Color=JADE if good else (SIGNAL if timer<3 else CREAM)
		fill(616.,58.,368.,123.,palette(BLACK,.836))
		centered("%04.1f"%timer,800.,98.,41,ink,MONO)
		centered(caption,800.,146.,22,ink,medium)
		fill(616.,181.,368.*clampf(timer/10.,0.,1.),4.,ink)
	elif g.new_goal>.0 and aim<.41:
		var fade:=minf(1.,g.new_goal*1.67)*bright
		var goal:String=g.goal_text()
		var width:=clampf(line_width(goal,medium,22)+131.,433.,864.)
		gradient(Rect2(53.,58.,width,98.),palette(BLACK,.786*fade),palette(BLACK,.0),true)
		fill(58.,67.,3.,69.,palette(RED,.96*fade))
		letter(g.chapter_text(),86.,66.,18,5.,palette(GOLD,fade),heading)
		txt(goal,86.,100.,22,palette(CREAM,fade),medium,LEFT,-1.,3)
	if g.hint_time>.0:
		var alfa:=minf(1.,g.hint_time*2.)
		var line_text:String=(g.street.hint() if g.street.active else Story.HINTS[g.phase]) if g.hint_level>0 else g.goal_text()
		if g.callback.active and g.hint_level>0:
			line_text=g.callback.hint()
		var expanded:bool="roll" in g and g.roll.active
		if expanded:line_text=g.roll.hint_text()
		line_text=bindings(line_text)
		var lines:=maxi(1,ceili(line_width(line_text,medium,21)/664.))
		var h:float=maxf(96.,66.+lines*32.)
		var y:=171. if g.new_goal>0. else 72.
		fill(59.,y,778.,h,palette(BLACK,.856*alfa))
		if g.pad_active:
			centered("→",95.,y+35.,27,palette(GOLD,alfa),medium)
		else:
			keycap("H",78.,y+18.,17,palette(GOLD,alfa))
		paragraph(line_text,133.,y+17.,664.,21,palette(CREAM,alfa),medium,1.53)
		var msg:="收起提示" if g.hint_level>0 else "再按一次  H  查看解法"
		if g.pad_active:
			msg="方向键右　收起提示" if g.hint_level>0 else "再按一次方向键右查看解法"
		if expanded:msg=("方向键右" if g.pad_active else "H")+"　"+["查看线索","查看做法","收起提示"][clampi(g.hint_level,0,2)]
		txt(msg,134.,y+h-34.,16,palette(PALE,alfa),medium)
		if g.hint_level>0 and not g.street.active and not expanded:
			txt("方向键左　查看路线" if g.pad_active else "M　查看路线",791.,y+h-34.,16,palette(GOLD,alfa),medium,RIGHT)
	if not g.night.active and g.zone_time>0. and g.new_goal<=0. and g.hint_time<=0. and aim<.31:
		var zone_alpha:=minf(g.zone_time*1.36,1.)*bright
		var label:String=Story.LOCATION[g.current_zone]
		letter(label,102.,94.,25,8.,palette(CREAM,zone_alpha),heading)
		rule(101.,139.,199.,139.,palette(GOLD,.69*zone_alpha))
	if g.save_time>.0:
		var saved:=minf(1.,g.save_time*1.57)*bright
		aperture(Vector2(1514.,88.),13.,palette(CREAM,saved),t*2.03)
		txt("已保存" if g.store.can_write else g.store.last_io_error,1481.,72.,18,palette(CREAM if g.store.can_write else SIGNAL,saved),medium,RIGHT,-1.,3)
	if g.preview_time>.0 and g.preview_tex!=null and aim<.45:
		var k:=smoothstep(0.,.367,g.preview_time)
		rotate_page(Vector2(1365.,217.),.058,k+.0001)
		photo_print(Rect2(1231.,116.,265.,203.),g.preview_tex,10.,24.)
		txt("No. %02d"%g.store.serial,1250.,282.,16,INK,MONO)
		txt(g.preview_label,1476.,282.,17,INK,HAND,RIGHT)
		restore()
	var words:String=g.notice if g.notice_time>.0 else ""
	var spoken:String=g.sound.caption if g.sound.caption_time>0. and g.opts.captions else ""
	if words=="":
		words=spoken
	elif spoken.begins_with("「"):
		var above:=668. if aim<.2 else 643.
		var size_x:=line_width(spoken,medium,22)+57.
		fill(800.-size_x*.5,above,size_x,48.,palette(BLACK,.785))
		centered(spoken,800.,above+23.,22,PALE,medium)
	if words!="":
		var y:=730. if aim<.2 else 656.
		if aim>=.2 and g.notice_time>.0 and spoken.begins_with("「"):
			y=696.
		var span:=minf(line_width(words,medium,23)+73.,1374.)
		var black:=palette(BLACK,.783)
		fill(800.-span*.5,y-2.,span,55.,black)
		centered(words,800.,y+24.,23,g.notice_color if g.notice_time>0. else PALE,medium,2)
	if bright>.0 and g.guide_time>0. and g.opts.guides:
		var info:String=bindings(g.guide)
		if info!="":
			var fade:=minf(1.,g.guide_time*1.4)*bright
			gradient(Rect2(visible_area.position.x,783.,visible_area.size.x,120.+margin.y/fit),palette(BLACK,.0),palette(BLACK,.78*fade))
			centered(info,800.,842.,20,palette(CREAM,fade),medium,3)

func danger_arrow(fear:float)->void:
	var d:Vector3=g.entity.main.position-g.player.position
	d=g.player.global_basis.inverse()*d
	var a:=atan2(d.x,-d.z)-PI*.5
	var pt:=CENTER+Vector2.RIGHT.rotated(a)*Vector2(211.,145.)
	var hot:=palette(SIGNAL,fear*(.61+.25*sin(g.elapsed*13.)))
	var v:=Vector2.RIGHT.rotated(a)
	var n:=v.orthogonal()
	draw_colored_polygon(PackedVector2Array([pt+v*12.,pt+n*9.-v*6.,pt-v*2.,pt-n*9.-v*6.]),hot)

func finder(opacity:float,focus:float)->void:
	var a:=smoothstep(.21,.876,opacity)
	if a<.001:
		return
	var r:=g.finder_rect() as Rect2
	var black:=palette(Color("040506"),a*.926)
	var ink:=palette(CREAM,a*.831)
	var soft:=palette(CREAM,a*.434)
	var amber:=palette(Color("ed9251"),a)
	fill(visible_area.position.x-1.,visible_area.position.y-1.,visible_area.size.x+2.,r.position.y-visible_area.position.y+1.,black)
	fill(visible_area.position.x-1.,r.end.y,visible_area.size.x+2.,visible_area.end.y-r.end.y+1.,black)
	fill(visible_area.position.x-1.,r.position.y,r.position.x-visible_area.position.x+1.,r.size.y,black)
	fill(r.end.x,r.position.y,visible_area.end.x-r.end.x+1.,r.size.y,black)
	if g.callback.active:
		registration_glass(r,a)
	draw_rect(r.grow(1.),palette(BLACK,a),false,4.)
	draw_rect(r.grow(6.),palette(GOLD,.427*a),false,1.)
	corners(r.grow(-27.),38.,ink,1.74)
	var desired:bool=g.focus_data.get("valid",false)
	var too_far:bool=g.focus_data.get("near",false)
	var good:=desired and focus>.93
	var repel:bool=g.entity.can_stun()
	var base:Color=JADE if good else (GOLD if desired else CREAM)
	if repel and not (g.night.active and desired):
		base=SIGNAL
	var hi:=palette(base,a*(1. if desired or repel else .74))
	var dim:=palette(base,.275*a)
	var w:=221.-95.*focus
	var h:=164.-75.*focus
	var shadow:=palette(BLACK,a*.56)
	corners(Rect2(800.-w*.5,450.-h*.5,w,h),19.,shadow,4.9)
	draw_arc(CENTER,94.,-PI*.5,-PI*.5+TAU*focus,76,shadow,4.59,true)
	rule(789.,450.,811.,450.,shadow,3.67)
	rule(800.,439.,800.,461.,shadow,3.67)
	draw_arc(CENTER,147.,0.,TAU,92,soft,1.4,true)
	draw_arc(CENTER,87.,0.,TAU,73,dim,1.37,true)
	draw_arc(CENTER,94.,-PI*.5,-PI*.5+TAU*focus,76,hi,2.2,true)
	rule(718.,450.,769.,450.,soft)
	rule(831.,450.,882.,450.,soft)
	rule(789.,450.,811.,450.,hi,1.67)
	rule(800.,439.,800.,461.,hi,1.67)
	corners(Rect2(800.-w*.5,450.-h*.5,w,h),19.,hi,2.26)
	for j in 9:
		var x:=r.position.x+r.size.x*(j+1)/10.
		var bar:=14. if j==4 else 6.
		rule(x,r.position.y+4.,x,r.position.y+4.+bar,soft)
		rule(x,r.end.y-4.,x,r.end.y-4.-bar,soft)
	var action_text:=""
	if g.cooldown>.0:
		action_text="回电　%.1f"%g.cooldown
	elif repel and not (g.night.active and desired):
		action_text="左键　闪光"
		if g.night.active and g.entity.held_still:
			action_text="它停住了　·　左键闪光"
	elif desired:
		if g.focus_data.has("echo"):
			action_text="漏光　·　左键拍摄" if good else "漏光　·　保持取景"
		else:
			action_text="左键　拍摄" if good else ("保持不动" if g.phase==P.MIRROR else "对焦中")
	elif too_far or g.focus_data.get("wrong",false):
		action_text=g.focus_data.get("message","")
	if not action_text.is_empty():
		action_text=bindings(action_text)
		var label_width:=line_width(action_text,medium,21)+46.
		fill(800.-label_width*.5,588.,label_width,43.,palette(BLACK,a*.804))
		centered(action_text,800.,608.,21,hi,medium)
	var mag:int=35+roundi(g.player.zoom*1.42)
	var total:int=g.exposures.size()
	var pos:=r.position
	var finish:=r.end
	txt("YONG AN   /   135",pos.x+37.,pos.y+34.,18,ink,MONO,LEFT,-1.,2)
	txt("ISO  200",finish.x-39.,pos.y+34.,18,ink,MONO,RIGHT,-1.,2)
	txt("1/60     F 2.8     %d mm"%mag,pos.x+37.,finish.y-63.,20,amber,MONO,LEFT,-1.,2)
	var counter:String="JOB %02d    %d / 2"%[g.night.number+1,g.night.picked.size()] if g.night.active else "NEG.  %02d / 03"%total
	if "roll" in g and g.roll.active:counter="NEG.  %02d / 37"%mini(37,g.roll.prints.size()+1)
	if g.callback.active:
		counter="RETAKE   %02d / 02"%mini(g.callback.stage+1,2)
	txt(counter,finish.x-37.,finish.y-63.,20,amber,MONO,RIGHT,-1.,2)
	var y:=finish.y-46.
	for i in 21:
		var x:=800.+(i-10)*12.
		var len:=11. if i%5==0 else 5.
		rule(x,y,x,y-len,ink,1.66)
	var matching:=800.+clampf((focus-.5)*1.38,-1.,1.)*89.
	draw_circle(Vector2(matching,y+6.),3.18,hi)
	if g.opts.guides:
		var guide:=bindings("左键  拍摄      ·      滚轮  变焦      ·      右键  放下相机")
		if g.opts.hold:
			guide=guide.replace("右键  放下","松开右键  放下").replace("LT  放下","松开 LT  放下")
		centered(guide,800.,minf(visible_area.end.y-24.,finish.y+43.),18,palette(PALE,a),medium)

func intro_screen()->void:
	var e:float=g.mode_time
	var r:float=g.intro_total
	var progress:=e/r
	var matte:=.0
	cover(palette(BLACK,maxf(.0,1.-smoothstep(.52,5.75,e))*.879))
	film_bars(74.)
	letter("二〇〇六年　九月十七日",142.,186.,25,4.,palette(CREAM,smoothstep(.0,.843,e)),heading)
	letter("北桥巷　 十七号",142.,252.,18,5.,palette(GOLD,smoothstep(.621,1.337,e)),SERIF)
	var lines:=["爸走后的第四天，我回来取最后一卷底片。","拆房的人明早就到。","店里的灯，谁开的？"]
	var n:=0 if e<3.66 else (1 if e<6.3 else 2)
	var alpha:float=clampf((e-[.34,3.66,6.3][n])*3.,0.,1.)
	if n==2:
		alpha*=1.-smoothstep(r-.818,r,e)
	var label:String=lines[n]
	centered(label,800.,702.,29,palette(CREAM,alpha),heading,5)
	txt("A　跳过" if g.pad_active else "按  E  或点击跳过",1452.,845.,18,palette(PALE,.813),medium,RIGHT)
	fill(0.,897.,1600.*progress,3.,palette(GOLD,.44))

func film_bars(height:float=81.)->void:
	fill(visible_area.position.x,visible_area.position.y,visible_area.size.x,height-visible_area.position.y,BLACK)
	fill(visible_area.position.x,900.-height,visible_area.size.x,height-visible_area.position.y,BLACK)

func speech_text(row:Array,_seconds:float)->String:
	return row[1]

func speech_screen()->void:
	film_bars(77.)
	var lines:Array=g.lines
	if g.line_index>=lines.size():
		return
	var row:Array=lines[g.line_index]
	var seconds:float=g.line_elapsed
	var alpha:=smoothstep(.0,.17,seconds)
	if g.line_index==0:
		alpha=smoothstep(.0,.39,seconds)
	gradient(Rect2(visible_area.position.x,510.,visible_area.size.x,314.),palette(BLACK,.0),palette(BLACK,.961))
	var point:=Vector2(652.,634.)
	letter(row[0],800.,627.,20,4.,palette(GOLD,alpha),heading,MID)
	var line:String=speech_text(row,seconds)
	if line_width(line,heading,30)>1300.:
		paragraph(line,221.,692.,1142.,28,palette(WHITE,alpha),heading,1.58,MID,3)
	else:
		centered(line,800.,715.,30,palette(WHITE,alpha),heading,3)
	var progress:float=(g.line_index+clampf(seconds/row[2],0.,1.))/lines.size()
	fill(106.,853.,211.,2.,palette(PALE,.247))
	fill(106.,853.,211.*progress,2.,GOLD)
	txt("%02d / %02d"%[g.line_index+1,lines.size()],339.,837.,18,PALE,MONO)
	txt("A  下一句　　 B  跳过" if g.pad_active else "E  下一句　　 Esc  跳过",1489.,838.,18,PALE,medium,RIGHT)

func death_screen()->void:
	if g.night.active:
		if g.mode_time>1.16:
			cover(palette(BLACK,.933))
			centered("底片已曝光",800.,392.,45,CREAM,heading)
			centered("− 18 秒　·　返回暗房",800.,489.,24,SIGNAL,medium)
		return
	if g.mode_time<1.012:
		return
	var f:=smoothstep(1.02,1.64,g.mode_time)
	cover(palette(BLACK,.877*f))
	letter("底片已曝光",800.,239.,66,15.,palette(CREAM,f),heading,MID)
	letter("LOST  FRAME",800.,355.,19,8.,palette(SIGNAL,.828*f),MONO,MID)
	centered(bindings("红灯下是安全的。回身瞄准它，按左键用闪光争取时间。"),800.,475.,23,palette(PALE,f),medium)
	if g.mode_time>1.47:
		soft_button("retry_now","从追逐前重来",Rect2(611.,566.,378.,68.),true)
		badge_button("assist_retry",Rect2(588.,654.,424.,59.),"开启舒缓追逐并重试" if not g.opts.assist else "返回标题",PALE)

func night_status(aim:float)->void:
	var job=g.night
	var safe:bool=g.current_zone==1
	var little:bool=aim>.19
	var hue:Color=SIGNAL if job.remaining<39. else (JADE if safe else GOLD)
	var x:=71.
	var y:=69.
	var txt_time:="%02d:%02d"%[int(job.remaining)/60,int(job.remaining)%60]
	if little:
		fill(690.,8.,220.,49.,palette(BLACK,.648))
		centered(txt_time,800.,30.,25,hue,MONO)
		return
	gradient(Rect2(x-13.,y-11.,479.,160.),palette(BLACK,.82),palette(BLACK,.0),true)
	fill(x-12.,y-4.,3.,137.,palette(hue,.862))
	txt(txt_time,x+16.,y-4.,29,hue,MONO)
	txt("加洗单   0%d / 03"%(job.number+1),x+176.,y+2.,19,CREAM,medium,LEFT,-1.,2)
	if job.ready():
		txt("回暗房交片",x+15.,y+57.,25,JADE,heading,LEFT,-1.,3)
	else:
		for i in 2:
			var key:String=job.current()[i]
			var present:bool=job.picked.has(key)
			var pos:=Vector2(x+29.,y+66.+i*41.)
			draw_arc(pos,7.,.0,TAU,16,JADE if present else PALE,1.45,true)
			if present:
				draw_circle(pos,4.,JADE)
			var label:String=job.title_for(key)
			txt(label,pos.x+23.,pos.y-16.,21,PALE if present else CREAM,medium,LEFT,-1.,3)
			if present:
				rule(pos.x+20.,pos.y,pos.x+31.+line_width(label,medium,21),pos.y,JADE,1.51)
	if job.fly>.0 and job.images.size()>0:
		var photo:Texture2D=job.images.back()
		var pop:=maxf(.01,smoothstep(.0,.34,job.fly))
		rotate_page(Vector2(1378.,156.),.047,pop)
		photo_print(Rect2(1261.,65.,234.,192.),photo,9.,31.)
		txt("已收片",1277.,223.,19,INK,HAND)
		txt("%02d"%job.images.size(),1478.,225.,15,INK,MONO,RIGHT)
		restore()

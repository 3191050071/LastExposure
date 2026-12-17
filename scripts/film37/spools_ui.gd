extends "res://scripts/film37/archives_ui.gd"
## The lower ruler is always the complete physical reel. The two magnified
## strips above it show equal intervals at the same scale.
const Peaks=preload("res://scripts/film37/tape_peaks.gd")
const PHOSPHOR=Color("102322")
const RAIL=651.
const PITCH=21.

func workshop()->void:
	if g.roll.work=="align37":listen_station()
	else:super.workshop()

func deck_key(label:String,words:String,x:float,y:float,ink:Color)->void:
	var size:=keycap(label,x,y,18,ink)
	txt(words,x+size+10.,y,21,CREAM,medium)

func deck37(b)->void:
	var case_rect:=Rect2(93.,143.,472.,565.)
	draw_rect(case_rect.grow(6.),METAL)
	gradient(case_rect,Color("45372a"),Color("241e19"))
	draw_texture_rect(GRAIN,case_rect,false,Color(.929,.825,.76,.19))
	draw_polyline(PackedVector2Array([Vector2(114.,256.),Vector2(206.,382.),Vector2(454.,382.),Vector2(544.,256.)]),BLACK,6.,true)
	var a:float=(b.elapsed+(.0 if b.playing=="tape" else b.head*b.STEP))*1.768
	if g.opts.reduced:a=0.
	spool(Vector2(213.,266.),a)
	spool(Vector2(445.,266.),a*.827)
	fill(284.,366.,90.,29.,FIBRE)
	rule(284.,366.,374.,366.,SCRATCH,3.)
	for x in [266.,392.]:
		draw_circle(Vector2(x,382.),10.,GOLD)
		draw_circle(Vector2(x,382.),6.,BOARD)
	rule(113.,421.,545.,421.,palette(GOLD,.43))
	txt("家用录音",127.,443.,22,CREAM,heading)
	deck_key("LB RB" if g.pad_active else "Q R","换带",385.,441.,GOLD)
	for i in 3:
		var rect:=Rect2(123.,490.+i*67.,411.,54.)
		var hover:=hit("label_"+str(i),rect,true,false)
		var on:bool=i==b.reel
		var ink:=FIBRE if on else PALE
		if on:paper(rect,Color("ecd7ab"))
		else:draw_rect(rect,palette(BLACK,.428))
		if hover:corners(rect.grow(3.),8.,GOLD)
		centered(["A","B","C"][i],155.,rect.get_center().y,19,RUST if on else GOLD,MONO)
		txt(b.TITLES[i],196.,rect.position.y+10.,23,ink,HAND)
		txt(b.SOUNDS[i],511.,rect.position.y+13.,19,ink,medium,RIGHT)

func magnetized(values:String,y:float,tall:float,spacing:float,ink:Color)->void:
	var width:=maxf(1.36,spacing*.58)
	for i in values.length():
		var u:=values.unicode_at(i)
		var v:float=(u-48 if u<=57 else u-55)/35.
		var h:=maxf(1.,v*tall)
		var px:=RAIL+(float(i)+.5)*spacing
		rule(px,y-h,px,y+h,ink,width)

func listen_slice(b,source:bool,y:float)->void:
	var track:String=Peaks.TRACKS[b.reel if source else 3+b.part]
	if source:track=track.substr(b.head*Peaks.BINS,Peaks.WINDOW*Peaks.BINS)
	var ink:=JADE if source else WARM
	var rect:=Rect2(RAIL-6.,y-48.,768.,96.)
	var id:="reset37" if source else "listen_call"
	var active:bool=b.playing==("selection" if source else "call")
	var play:="停止" if active else ("试听选段" if source else "试听来电")
	var hotkey:String=("Y" if g.pad_active else "Space") if source else ("↑" if g.pad_active else "W")
	var btn:=Rect2(1232.,y-103.,186.,46.)
	var hover:=hit(id,btn,true,false)
	if hover or active:draw_rect(btn,palette(ink,.16))
	deck_key(hotkey,play,btn.position.x+9.,btn.position.y+7.,ink)
	if hover:corners(btn,7.,ink)
	letter("原带" if source else "听筒",RAIL,y-95.,24,3.,ink,heading)
	if source:txt("%.1f  –  %.1f  s"%[b.head*b.STEP,b.head*b.STEP+b.SPAN],754.,y-92.,21,PALE,MONO)
	else:txt("“"+b.CALLS[b.part]+"”",742.,y-95.,24,CREAM,HAND)
	draw_rect(rect,PHOSPHOR)
	rule(RAIL,y,1407.,y,palette(ink,.35))
	for i in 13:
		var x:=RAIL+i*63.
		rule(x,y-48.,x,y+48.,palette(ink,.276 if i%3==0 else .102))
	magnetized(track,y,41.,9.,ink)
	if active:
		var x:float=RAIL+756.*b.elapsed/b.SPAN
		rule(x,y-47.,x,y+47.,SIGNAL,3.)

func cutting_rail(b)->void:
	# Clicking a notch places the left edge of the comparison window.
	var y:=568.
	var left:float=RAIL+b.head*PITCH
	var right:float=left+Peaks.WINDOW*PITCH
	draw_colored_polygon(PackedVector2Array([Vector2(RAIL,465.),Vector2(1407.,465.),Vector2(right,520.),Vector2(left,520.)]),palette(JADE,.064))
	rule(RAIL,465.,left,520.,palette(JADE,.42))
	rule(1407.,465.,right,520.,palette(JADE,.42))
	fill(RAIL-6.,520.,768.,86.,Color("111613"))
	fill(left,520.,right-left,86.,Color("21423b"))
	magnetized(Peaks.TRACKS[b.reel],y,30.,3.,palette(JADE,.846))
	for i in Peaks.LENGTH+1:
		var x:=RAIL+PITCH*i
		rule(x,520.,x,530. if i%5==0 else 525.,GOLD,1.5)
		if i%5==0:centered(str(i/5)+"s",x,625.,17,PALE,MONO)
		if i<=b.END:
			var width:=PITCH*(Peaks.WINDOW+.5) if i==b.END else PITCH
			if hit("notch_"+str(i),Rect2(x-PITCH*.5,514.,width,122.),true,false):
				rule(x,516.,x,606.,CREAM,2.)
	for x in [left,right]:
		rule(x,516.,x,606.,SIGNAL,2.8)
		draw_colored_polygon(PackedVector2Array([Vector2(x-8.,512.),Vector2(x+8.,512.),Vector2(x,525.)]),SIGNAL)
	if b.playing=="tape" or b.playing=="selection":
		var cursor:float=(RAIL if b.playing=="tape" else left)+PITCH*b.elapsed/b.STEP
		rule(cursor,519.,cursor,606.,CREAM,3.)
	for i in 2:
		badge_button("slide_left" if i==0 else "slide_right",Rect2(583.+i*844.,534.,52.,68.),"‹" if i==0 else "›",GOLD,39)
	var text:String=b.Lines.LINES[Peaks.REELS[b.reel]][1]
	centered(text,1029.,674.,23,CREAM,HAND)

func listen_station()->void:
	var b=g.roll.splice_box
	bed_of_light("比对柜台来电","SOUND   /   0.2 s")
	for i in 3:
		var at:=Vector2(1247.+i*97.,76.)
		var on:bool=i==b.part
		if i<2:rule(at.x+26.,at.y,at.x+71.,at.y,palette(GOLD,.481))
		draw_circle(at,23.,GOLD if on else BOARD)
		centered("✓" if not on and (b.reviewed or i<b.part) else "%02d"%(i+1),at.x,at.y,21,BOARD if on else CREAM,MONO)
	deck37(b)
	listen_slice(b,false,243.)
	listen_slice(b,true,416.)
	cutting_rail(b)
	txt(b.explanation(),96.,747.,23,WARM if b.info!="" else CREAM,HAND)
	var check:="下一处接缝" if b.reviewed else "对好接缝"
	if soft_button("try37",("A" if g.pad_active else "E")+"　"+check,Rect2(1226.,727.,283.,67.),true):
		corners(Rect2(1222.,723.,291.,75.),9.,GOLD)
	return_from_page("回手册")
	deck_key("← →" if g.pad_active else "A D","挪动选段",397.,815.,CREAM)
	var play:=Rect2(655.,805.,207.,51.)
	if hit("listen_tape",play,true,false) or b.playing=="tape":corners(play,8.,GOLD)
	deck_key("↓" if g.pad_active else "S","听整盘" if b.playing!="tape" else "停止播放",681.,815.,JADE)
	var hint_rect:=Rect2(949.,805.,194.,51.)
	if hit("hint37",hint_rect,true,false):corners(hint_rect,8.,GOLD)
	deck_key("X" if g.pad_active else "H",["提示","做法","收起"][b.help_level],975.,815.,GOLD)

extends "res://scripts/album.gd"

func shift_intro()->void:
	cover(palette(BLACK,.812))
	gradient(visible_area,palette(Color("100f0a"),.855),palette(BLACK,.0),true)
	letter("永安照相馆　 /　 值夜须知",145.,126.,22,4.,GOLD,heading)
	letter("午夜加洗",138.,192.,69,9.,CREAM,heading)
	letter("NIGHT  SHIFT",149.,311.,19,9.,PALE,MONO)
	rule(145.,381.,647.,381.,palette(CREAM,.389))
	paragraph("每天半夜，暗房会收到三张加洗单。\n\n单上没有客人的名字。\n交片之前，别让他们追上你。",148.,433.,502.,26,CREAM,HAND,1.652)
	var spot:=Vector2(705.,158.)
	var card:=Rect2(spot,Vector2(739.,543.))
	rotate_page(card.get_center(),.026)
	paper(card)
	letter("交片期限",770.,211.,24,2.,INK,heading)
	txt(time_stamp(g.night.remaining),1370.,196.,41,RUST,MONO,RIGHT)
	rule(767.,269.,1373.,269.,palette(RUST,.521),1.81)
	var rows:=[
		"每单两张，拍完回暗房显影。取景器中，\n目标旁会浮起白花。交齐三单即可下班。",
		"用取景器盯住它，它就会停下。对准它按\n左键闪光，趁机跑。红灯下仍然安全。",
		"拍空扣 4 秒，被抓扣 18 秒，已拍照片保留。\nTab 看地图。H 可标出目标，放弃无提示加分。"
	]
	if g.pad_active:
		rows[1]="取景器盯住它，它就会停下。对准它按 RT\n闪光，趁机跑。红灯下仍然安全。"
		rows[2]="拍空扣 4 秒，被抓扣 18 秒，已拍照片保留。\nY 看地图，X 标出目标，放弃无提示加分。"
	for i in 3:
		var y:=301.+i*107.
		txt("%02d"%(i+1),768.,y+5.,20,RUST,MONO)
		paragraph(rows[i],819.,y,559.,22,PAPER_INK,HAND,1.61)
	stamp(Vector2(1334.,586.),"夜班",38.,71.)
	txt("接单前和看地图时不计时。",768.,623.,20,RUST,heading)
	restore()
	var score:int=g.store.scores.get("assist" if g.night.helped else "normal",0)
	txt("舒缓纪录" if g.night.helped else "常规纪录",148.,666.,21,GOLD,heading)
	txt("%04d"%score if score>0 else "----",311.,663.,28,PALE,MONO)
	soft_button("begin_shift","抽取加洗单",Rect2(930.,743.,444.,66.),true)
	back_line("返回标题")

func shift_ticket()->void:
	var job=g.night
	cover(palette(BLACK,.761))
	var spring:=1.-smoothstep(.0,.442,g.mode_time)
	var r:=Rect2(404.,107.+spring*29.,792.,633.)
	var x:=r.position.x
	var y:=r.position.y
	rotate_page(r.get_center(),-.022-.04*spring)
	paper(r)
	stroke(x+21.,y+22.,750.,587.,palette(RUST,.487),1.41)
	letter("永安照相馆",800.,y+49.,33,7.,INK,heading,MID)
	letter("加　洗　单",800.,y+117.,22,4.,RUST,heading,MID)
	txt("No. 0%d"%(job.number+1),x+63.,y+66.,20,RUST,MONO)
	stamp(Vector2(r.end.x-111.,y+44.),"夜班",46.,81.)
	rule(x+57.,y+187.,r.end.x-57.,y+187.,palette(RUST,.731),1.5)
	txt("地点",x+104.,y+209.,19,RUST,heading)
	txt("请照下列物件，各一张",x+277.,y+209.,19,RUST,heading)
	for i in 2:
		var key:String=job.current()[i]
		var yy:=y+257.+i*92.
		rule(x+59.,yy,r.end.x-59.,yy,palette(RUST,.491))
		txt(Story.LOCATION[job.JOBS[key][2]],x+87.,yy+24.,28,INK,HAND)
		txt(job.JOBS[key][0],x+273.,yy+24.,29,INK,HAND)
		stroke(r.end.x-111.,yy+34.,21.,21.,RUST,1.48)
	rule(x+59.,y+441.,r.end.x-59.,y+441.,palette(RUST,.641))
	rule(x+212.,y+187.,x+212.,y+441.,palette(RUST,.423))
	txt("剩余时间",x+74.,y+481.,19,RUST,heading)
	txt(time_stamp(job.remaining),x+215.,y+470.,35,INK,MONO)
	txt("第三单　小心，它在找你。" if job.number==2 else "红灯下交片",r.end.x-73.,y+482.,20,RUST,HAND,RIGHT)
	letter("YONG AN    /    EXPRESS PRINTS",800.,y+563.,14,3.,palette(INK,.667),MONO,MID)
	restore()
	soft_button("accept","接单",Rect2(645.,777.,310.,68.),true)

func shift_map()->void:
	cover(palette(BLACK,.919))
	var job=g.night
	letter("午夜加洗　/　0%d"%(job.number+1),122.,81.,25,4.,GOLD,heading)
	txt(time_stamp(job.remaining),121.,119.,23,CREAM,MONO)
	for i in 2:
		var x:=575.+i*449.
		var key:String=job.current()[i]
		var solved:=job.picked.has(key) as bool
		txt(Story.LOCATION[job.JOBS[key][2]],x,61.,19,GOLD,heading)
		txt(job.title_for(key),x,103.,24,PALE if solved else CREAM,HAND)
		if solved:
			rule(x,124.,x+line_width(job.title_for(key),HAND,24),124.,JADE)
			txt("已拍",x+364.,66.,17,JADE,medium,RIGHT)
	album_map()
	back_line("继续")
	centered("看地图时暂停计时　·　盯住它，等闪光灯回电",768.,818.,19,PALE,medium)
	badge_button("clue",Rect2(1227.,786.,247.,65.),("X" if g.pad_active else "H")+("　隐藏提示" if job.hint else "　标出目标"),GOLD)

func shift_results()->void:
	var job=g.night
	cover(palette(BLACK,.896))
	crop(PAPER,visible_area,Color(.414,.384,.341,.052))
	letter("午夜加洗    /    交班记录",134.,90.,21,4.,GOLD,heading)
	var msg:="已交片" if job.success else "天亮了"
	letter(msg,125.,165.,61,9.,CREAM,heading)
	txt("本班得分" if job.success else "未能完成全部订单",136.,302.,21,PALE,medium)
	txt("%04d"%job.score if job.success else "—",131.,347.,58,GOLD,MONO if job.success else SERIF)
	if job.record:
		stamp(Vector2(373.,343.),"新高",38.,71.)
	var stats:=[
		["已交订单","%d / 3"%job.number],
		["用时",time_stamp(job.spent)],
		["扣时",str(job.penalties)+" 秒"],
		["闪光逼退",str(job.flashed)+" 次"],
		["使用提示","是" if job.ever_hint else "否"]
	]
	for j in stats.size():
		var y:=474.+j*51.
		txt(stats[j][0],137.,y,20,PALE,medium)
		txt(stats[j][1],497.,y,21,CREAM,medium,RIGHT)
		rule(134.,y+40.,497.,y+40.,palette(PALE,.172))
	for i in 6:
		var x:=627.+(i%3)*279.
		var y:=189.+floori(i/3.)*252.
		var r:=Rect2(x,y,254.,211.)
		var done:bool=job.images.size()>i
		rotate_page(r.get_center(),sin(i*7.353+.62)*.047)
		if done:
			photo_print(r,job.images[i],10.,39.)
			txt(time_stamp(job.shot_times[i]),x+232.,y+174.,15,INK,MONO,RIGHT)
		else:
			paper(r,Color("6c6657"))
			fill(x+10.,y+10.,234.,153.,Color("181917"))
			aperture(Vector2(x+127.,y+86.),18.,FRAME)
		txt("No. 0%d"%(i+1),x+22.,y+173.,16,INK,MONO)
		restore()
	letter("舒缓" if job.helped else "常规",1447.,90.,19,4.,GOLD,heading,RIGHT)
	soft_button("again","再来一局",Rect2(782.,746.,272.,64.),true)
	soft_button("end_title","返回标题",Rect2(1106.,746.,272.,64.))
	txt("主线存档已保留",137.,766.,18,GOLD,SANS)

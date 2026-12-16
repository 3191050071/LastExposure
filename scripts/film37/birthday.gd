extends "res://scripts/film37/foyer.gd"
## Movable original studio props. A saved pose is the permutation of the
## three objects and their rows. Rebuild both static collisions and AI boxes.
const HOME=[Vector3(1.053,.012,-5.334),Vector3(2.391,.011,-5.462),Vector3(3.364,.013,-4.256)]
const ROW=[1,1,0]
const ANGLES=[.091,-.225,-.067]
const LABELS=["红披肩","空椅","蛋糕桌"]
const ROSEWOOD=Color("813723")
const MARZIPAN=Color("f4d6a4")
const LINE_COLORS=[Color("dfb974"),Color("75b2a6"),Color("a75337")]
const SHADES=[Color("ee7553"),Color("d7b270"),Color("f3d998")]
var room
var pieces:Array=[]
var bodies:Array=[]
var originals:Array=[]
var mounted:=false
var order:=[2,0,1]
var row:=[0,2,2]
var active_piece:=0
var active_clue:=0
var glow:=0.
var changes:=0
var fitted:=false
var burn:=.0
var scene_age:=0.
var target_shadows:=false
var sparkles:Array=[]
const Kits=preload("res://scripts/film37/mount.gd")

func setting(library_ref)->void:
	start(library_ref)
	name="September"
	batch_depth=true
	if Kits.use_model(self,"candles"):
		for i in 12:sparkles.append(groups["Wick"+str(i)])
		return
	tea_table()
	ribbons()
	marks()

func build(level)->void:
	room=level
	setting(level.lib)
	pieces=[level.groups.SeatLeft,level.groups.SeatRight,groups.TeaTable]
	for piece in pieces:
		var shape:CollisionShape3D=piece.get_node("Solid").get_child(0)
		bodies.append(shape)
		originals.append(piece.transform)
	for b in blocks:
		b.node.disabled=true
		level.blocks.append(b)
	hide()

func tea_table()->void:
	begin("TeaTable",HOME[2],ANGLES[2])
	block(Vector3(0.,.346,.0),Vector3(.702,.689,.667))
	shadow(V,.962,.883)
	cylinder("walnut",Y*.163,.096,.285,ROSEWOOD,21)
	for i in 4:
		push(V,TAU_4*i)
		beam("walnut",Y*.22,Y*.052+X*.27,.039,.047,DARK)
		ell("walnut",Y*.047+X*.27,Vector3(.057,.037,.041),WOOD)
		cylinder("brass",Y*.031+X*.27,.039,.046,PATINA)
		tube("walnut",Y*.438,Y*.613+X*.247,.021,DARK)
		pop()
	cylinder("walnut",Y*.446,.059,.435,WOOD)
	for h in [.083,.252,.311,.385,.512,.601]:
		cylinder("walnut",Y*h,.078,.042,ROSEWOOD,22)
		ring("brass",Y*(h+.017),Y,.077,.006,PATINA,24)
	cylinder("walnut",Y*.662,.388,.071,ROSEWOOD,48)
	ring("brass",Y*.648,Y,.388,.005,WARM,52)
	cylinder("linen",Y*.704,.397,.018,Color("ebdbbd"),51)
	for j in 50:
		var a:=j*TAU/50.
		var b:=(j+1)*TAU/50.
		var r0:=X.rotated(Y,a)
		var r1:=X.rotated(Y,b)
		var k0:=r0*(.41+.018*sin(17.*a))+Y*(.565+.044*cos(a*4.))
		var k1:=r1*(.41+.018*sin(17.*b))+Y*(.565+.044*cos(b*4.))
		quad("linen",r0*.394+Y*.706,r1*.394+Y*.706,k1,k0,Color("c4a072"))
		tube("silk",k0,k1,.008,CLOTH,7)
	var cake:=Vector3(.0,.735,.002)
	push(cake)
	cylinder("porcelain",V,.245,.018,WHITE,46)
	ring("brass",Y*.011,Y,.224,.004,WHITE,42)
	cylinder("linen",Y*.064,.188,.113,MARZIPAN,54)
	cylinder("wax",Y*.126,.194,.016,WHITE,54)
	for j in 36:
		var a:=j*TAU/36.
		var d:=X.rotated(Y,a)
		for h in [.021,.137]:
			push(Y*h+d*.182,a+.282)
			ell("wax",V,Vector3(.021,.014,.024),WHITE,12,7)
			pop()
		ell("wax",d*.185+Y*.101,Vector3(.011,.018+.018*sin(a*8.),.011),WHITE)
		if j%3==1:
			ell("paint",Y*.153+d*.17,Vector3(.021,.019,.021),Color("ae2522"))
			tube("jade",Y*.161+d*.17,Y*.18+d*.18,.002,GREEN,5)
	for i in 12:
		var a:=TAU*i/12.
		var d:=X.rotated(Y,a)
		var p:=d*.117+Y*.204
		cylinder("wax",p,.008,.148,Color("f8ac99") if i%2 else WHITE,13)
		for j in 6:
			ring("paint",p+Y*(j-2.7)*.022,Y,.008,.0017,CLOTH if i%2==1 else ROSE,11,4)
		tube("cord",p+Y*.073,p+Y*.082,.002,INK,5)
		var fire:=begin("Wick"+str(i),p+Y*.08)
		sparkles.append(fire)
		ell("bulb",Y*.018,Vector3(.009,.02,.009),Color("ffa64d"),13,9)
		tube("bulb",Y*.024,Y*.052+X*.004,.009,Color("ffc359"),10,.001)
		finish()
	push(Y*.142,Vector3(-PI*.5,.0,.0))
	text3d("宁宁",V,.037,CLOTH)
	pop()
	lamp("cake",Y*.38,Color("ff9b3b"),.0,2.03,false)
	pop()
	finish()

func ribbons()->void:
	begin("Garland",Vector3(1.7,2.93,-6.951))
	for k in 2:
		var span:=2.32
		var start:=-span+span*k
		for j in 16:
			var t0:=j/16.
			var t1:=(j+1)/16.
			var a:=X*(start+span*t0)+Y*(-.332*sin(t0*PI))
			var b:=X*(start+span*t1)+Y*(-.332*sin(t1*PI))
			tube("linen",a,b,.004,INK,5)
			if j%2==1:
				var mid:=(a+b)*.5-Y*.159+Z*.014
				var hue:Color=[CLOTH,WARM,GREEN,ROSE][j/2%4]
				tri("paper",a,mid,b,hue)
				tri("paper",a,b,mid,hue)
	for side:float in [-1.,1.]:
		for k in 3:
			var p:=Vector3(side*(2.19-.157*k),-.51-.165*k,-.094+.027*k)
			ell("silk",p,Vector3(.109,.143,.107),[CLOTH,GREEN,Color("df8528")][k],21,16)
			sag(p-Y*.129,Vector3(side*2.073,-1.59,.0),.146,.002,"linen",WARM)
	finish()

func marks()->void:
	begin("Layout")
	for i in 3:
		var z:float=[-4.26,-5.391,-6.426][i]
		for k in 26:
			brick("paint",.04+k*.143,.026,z,.087,.004,.009,LINE_COLORS[i])
		for k in 3:
			var x:float=HOME[k].x
			for sign_n:float in [-1.,1.]:
				brick("brass",x+sign_n*.302,.029,z,.014,.003,.133,WARM)
	finish()

func refresh_boxes()->void:
	for b in room.blocks:
		var shape:CollisionShape3D=b.node
		if not shape in bodies:continue
		var xf_body:=shape.global_transform
		var axis:=xf_body.basis
		var size:Vector3=shape.shape.size
		var ext:=axis.x.abs()*size.x+axis.y.abs()*size.y+axis.z.abs()*size.z
		var footprint:=Vector2(ext.x,ext.z)
		b.rect=Rect2(Vector2(xf_body.origin.x,xf_body.origin.z)-footprint*.5,footprint)
	room.nav.rebuild(room.blocks)

func sync_layout()->void:
	for i in 3:
		var column:int=order.find(i)
		var anchor:Vector3=HOME[column]
		anchor.z=HOME[i].z+(ROW[i]-row[i])*1.067
		pieces[i].position=anchor
		pieces[i].rotation.y=ANGLES[i]
	room.groups.veil.transform=pieces[0].transform
	refresh_boxes()

func unmount()->void:
	if not mounted:return
	hide()
	for k in 3:pieces[k].transform=originals[k]
	room.groups.veil.transform=originals[0]
	bodies[2].disabled=true
	refresh_boxes()
	mounted=false

func mount(facts:Dictionary,ready:bool)->void:
	mounted=true
	show()
	bodies[2].disabled=false
	scene_age=.0
	glow=.0
	changes=0
	fitted=ready
	burn=.0
	active_piece=0
	active_clue=0
	if ready:
		order=[0,1,2]
		row=ROW.duplicate()
	else:
		order=[2,0,1]
		row=[0,2,2]
		if facts.has("arrangement"):
			var raw:int=int(facts.arrangement)
			var list:Array=[raw%3,(raw/3)%3,(raw/9)%3]
			if list.has(0) and list.has(1) and list.has(2):
				order=list
				row=[(raw/27)%3,(raw/81)%3,(raw/243)%3]
	sync_layout()

func pack()->int:
	return order[0]+3*order[1]+9*order[2]+27*row[0]+81*row[1]+243*row[2]

func adjust(dx:int,dy:int)->void:
	if dx!=0:
		var current:=order.find(active_piece)
		var next:=posmod(current+dx,3)
		order[current]=order[next]
		order[next]=active_piece
	if dy!=0:row[active_piece]=posmod(row[active_piece]-dy,3)
	changes+=1
	sync_layout()

func solved()->bool:return order==[0,1,2] and row==ROW

func point()->Vector3:return pieces[2].position+Y*.93

func live_camera(player)->void:
	var cam:Camera3D=player.head
	cam.global_position=Vector3(2.234,2.608,-2.03)
	cam.look_at(Vector3(2.816,.64,-5.42))
	cam.fov=49.
	player.viewmodel.hide()
	player.fill.hide()
	player.torch.hide()

func tick(dt:float,is_layout:bool,candles:bool,celebrate:bool)->void:
	if not mounted:return
	scene_age+=dt
	groups.Layout.visible=is_layout
	groups.Garland.visible=celebrate
	glow=move_toward(glow,1. if celebrate else .0,dt*.696)
	burn=move_toward(burn,1. if candles else .0,dt*.69 if candles else dt*4.61)
	var flutter:=.083*sin(scene_age*16.27)+.042*cos(scene_age*27.117)
	fixtures.cake.light_energy=burn*(.776+flutter)
	for i in 12:
		var flame:Node3D=sparkles[i]
		flame.visible=i/12.<burn
		if flame.visible:
			flame.scale.y=.923+.137*sin(i*3.18+scene_age*14.73)+flutter
			flame.rotation.z=sin(i*1.27+scene_age*7.09)*.167
	if celebrate:
		room.fixtures.studio_key.light_energy=3.31+1.77*glow
		room.fixtures.studio_top.light_energy=.674+glow*1.4
		room.fixtures.studio_rim.light_energy=1.881
		room.fixtures.studio_fill.light_energy=.955
	if is_layout:
		room.fixtures.studio_key.light_energy=6.11
		room.fixtures.studio_fill.light_energy=1.47
		room.fixtures.studio_top.light_energy=2.847

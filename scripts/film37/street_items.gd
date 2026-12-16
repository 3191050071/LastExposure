extends "res://scripts/props.gd"
## The umbrella clips and wheel bracket are the three registration references.
const MARK=Vector3(4.193,.015,5.619)
const VIEW=Vector3(7.572,2.092,.631)
const HOOK=Vector3(8.064,2.036,.967)
const CENTRE=Vector3(8.064,2.335,.904)
const ANGLE=-.41
const FOV=49.5

func create(library)->void:
	start(library)
	name="WheelShop"
	begin("Sign",CENTRE,ANGLE)
	tube("iron",Vector3(-.234,.738,-.71),Vector3(.0,.65,.0),.033,INK,16)
	tube("iron",Vector3(.0,.66,0.),Vector3(.0,.646,.24),.034,INK,16)
	tube("iron",Vector3(-.267,.12,-.714),Vector3(0.,.654,-.189),.029,DULL,13)
	for side:float in [-1.,1.]:
		sag(Vector3(side*.22,.692,.0),Vector3(side*.214,.296,.004),.073,.008,"chrome",DULL)
		beam("iron",Vector3(0.,.656,.0),Vector3(side*.238,.686,.0),.041,.034,INK)
		ring("brass",Vector3(side*.214,.299,.004),Z,.025,.006,PATINA)
	ring("rubber",V,Z,.373,.028,INK,54,9)
	ring("chrome",V,Z,.351,.014,WHITE,62)
	ring("brass",V,Z,.309,.012,WARM,53)
	for i in 28:
		var axis:=X.rotated(Z,i*TAU/28.)
		tube("chrome",axis*.024+Z*.011,axis*.35,.0045,DULL,7)
	for sign_z in [-1.,1.]:
		push(Vector3(0.,0.,.016*sign_z),PI if sign_z<0. else .0)
		brick("enamel",0.,0.,0.,.868,.216,.028,Color("9e2823"))
		for j in 2:
			brick("brass",0.,.089*(2*j-1),.018,.831,.008,.006,WARM)
			var tyre:=Vector3(.23*(2*j-1),.0,.022)
			ring("paint",tyre,Z,.047,.007,WHITE,20)
		for side:float in [-1.,1.]:
			var a:=X*side*.064+Z*.025
			var b:=X*side*.117+Z*.025
			beam("paint",a-Y*.041,b+Y*.045,.013,.011)
			beam("paint",a+Y*.042,b-Y*.045,.013,.011)
		disc("lamp",Z*.032,Z,.026,Color("ffd686"))
		pop()
	finish()
	begin("Hook",HOOK,-.483)
	sag(Y*.151-Z*.067,V,.0,.008,"cord",CLOTH)
	ring("brass",V,Z,.042,.008,Color("ffc571"),20,6)
	ring("brass",-Y*.05,Z,.029,.009,Color("ffdd81"),18,5)
	brick("brass",.0,-.134,.0,.022,.116,.016,Color("ffbc56"))
	for offset in [Vector3(.016,-.173,.0),Vector3(.016,-.154,.0)]:
		box("brass",offset,Vector3(.053,.013,.013),WARM)
	for i in 2:
		var sign_x:=float(2*i-1)
		beam("silk",Y*.025,Vector3(sign_x*.046,-.188,.016),.017,.006,CLOTH)
	ell("key_glint",Vector3(-.008,-.062,.019),Vector3.ONE*.009)
	finish()
	begin("Footprint",MARK-Vector3.UP*.002)
	# Remnant of a survey mark on the wet road, readable without the HUD.
	for k in 4:
		push(V,TAU_4*k)
		brick("paint",.26,.0,.19,.024,.005,.159,Color("bb8b4a"))
		brick("paint",.19,.0,.26,.159,.005,.024,Color("bb8b4a"))
		pop()
	for d in [X,Z]:
		beam("paint",-d*.142,d*.142,.022,.008,Color("c79352"))
	finish()
	lamp("KeyLamp",HOOK+Vector3(-.3,.53,.567),Color("ffb463"),.47,1.46,false,HOOK,38.)

func past(lib_ref)->void:
	var group=preload("res://scripts/family.gd").new()
	add_child(group)
	group.build(lib_ref)
	group.reach(2.6)
	group.bodies[0].hide()
	group.bodies[2].hide()
	for i in 18:group.groups["Jasmine"+str(i)].hide()
	var child=group.bodies[1]
	var held:Transform3D=child.transform
	for i in 2:
		var dx:=float(2*i-1)
		var start:Vector3=held*Vector3(.164*dx,1.323,0.)
		var elbow:Vector3=start+Vector3(.031*dx,.239 if i==0 else -.243,.121)
		var wrist:Vector3=elbow+Vector3(-.052*dx,.223 if i==0 else -.21,.061)
		group.upper[i].transform=Transform3D(Basis(Quaternion(Y,start.direction_to(elbow))),start)
		group.cuffs[i].transform=Transform3D(Basis(Quaternion(Y,elbow.direction_to(wrist))),elbow)
		group.hands[i].position=wrist
		group.hands[i].rotation.x=-1.4 if i==0 else 1.37
	group.necks[1].rotation.x=-.65
	group.necks[1].rotation.z=.09
	group.transform=Transform3D(Basis(Y,-2.664),Vector3(7.816,.009,1.486))*held.affine_inverse()
	begin("Fete",V)
	poster("alley_store4",Vector3(4.625,1.491,.228),.637,.863)
	poster("alley_store6",Vector3(10.13,1.71,.266),1.418,.93)
	for k in 28:
		var t:=k/27.
		var hue:Color=[Color("a22f1e"),Color("efe4b8"),Color("46827c")][k%3]
		var p:=Vector3(-.4+t*13.9,4.86-1.237*sin(t*PI),1.77+t*.34)
		tube("cord",p,p+Vector3(.518,-.13*cos(PI*t),.013),.009,INK)
		beam("linen",p,p+Vector3(.013,-.237,.072),.149,.005,hue)
	finish()

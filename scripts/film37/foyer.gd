extends "res://scripts/props.gd"
## Hand-stitched flowers, the dance shoes, and the three service switches.
const BOX=Vector3(.728,1.507,7.389)
const SHOES=Vector3(5.12,.38,1.357)
const SATIN=Color("ffc4ab")
const PETALS=[6,5,7]
const CLIPS=[Vector3(5.147,1.886,2.834),Vector3(5.073,1.889,4.046),Vector3(5.143,1.896,4.993)]
const FONT=preload("res://assets/fonts/LXGWWenKai-Regular.ttf")
const SANS=preload("res://assets/fonts/NotoSansSC-VF.ttf")

func create(library)->void:
	start(library)
	name="FamilyThings"
	panel()
	sewing()
	begin("Clips")
	for i in 3:
		push(CLIPS[i],-TAU_4)
		var size:=.091 if i==1 else .083
		beam("chrome",Vector3(-.105,-.021,-.017),Vector3(.09,.029,-.017),.016,.007,DULL)
		flower(PETALS[i],size,i==1)
		pop()
	finish()
	lamp("silk",SHOES+Vector3(-.41,1.433,.015),Color("ffce81"),1.388,2.27,false,SHOES,33.)
	lamp("flower",CLIPS[1]-X*.3,Color("ffb774"),.09,.74,false)

func text3d(msg:String,p:Vector3,sz:float,ink:Color,font:Font=FONT)->void:
	var tag:=Label3D.new()
	tag.font=font
	tag.text=msg
	tag.pixel_size=sz/64.
	tag.font_size=64
	tag.outline_size=0
	tag.modulate=ink
	tag.shaded=true
	tag.double_sided=false
	tag.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent_node.add_child(tag)
	tag.transform=xf*Transform3D(Basis.IDENTITY,p)

func panel()->void:
	begin("FuseBox",BOX,PI)
	roundbox("enamel",V,Vector3(.631,.79,.142),.043,DEEP)
	trim("iron",Z*.08,.589,.75,.017,.019,INK)
	brick("walnut",.0,.0,.084,.52,.685,.019,DARK)
	brick("paper",.0,.247,.097,.428,.108,.004,Color("f9e4bd"))
	text3d("永 安   /   总 闸",Vector3(.0,.246,.101),.048,INK)
	tube("iron",Y*.36,Y*1.57,.03,PATINA,14)
	for i in 3:
		var dx:float=(i-1)*.162
		push(X*dx)
		roundbox("porcelain",Z*.12,Vector3(.125,.288,.091),.017)
		for j in [-1,1]:
			disc("iron",Vector3(.0,j*.095,.17),Z,.017,DULL)
			tube("chrome",Vector3(-.037,.0,.201),Vector3(.037,.0,.201),.014,INK)
			tube("brass",Vector3(.032*j,.0,.183),Vector3(.032*j,.0,.28),.009,PATINA)
		begin("Lever"+str(i),Z*.168)
		for j in [-1,1]:
			beam("brass",Vector3(j*.034,0.,.007),Vector3(j*.034,.0,.133),.014,.016,WARM)
		tube("bakelite",Vector3(-.059,.0,.132),Vector3(.059,.0,.132),.021,INK,17)
		tube("red",Vector3(-.042,.0,.132),Vector3(.042,.0,.132),.023,CLOTH,16)
		finish()
		brick("paper",.0,-.216,.099,.128,.071,.012,WARM)
		text3d(["前厅","暗房","柜台"][i],Vector3(.0,-.214,.107),.038,INK)
		pop()
	for i in [-1.,1.]:
		for j in [-1.,1.]:
			disc("brass",Vector3(i*.267,j*.348,.098),Z,.01,WARM)
	begin("Standby",Vector3(.0,.41,.03))
	ell("red",V,Vector3(.038,.052,.036),CLOTH,18,9)
	disc("lamp",Z*.033,Z,.015,ROSE)
	finish()
	finish()
	lamp("fuses",BOX+Vector3(.0,.51,-.391),Color("ff713d"),.51,1.514,false,BOX,45.)

func set_switches(state:int)->void:
	for i in 3:
		groups["Lever"+str(i)].rotation.x=-.82 if state&(1<<i) else .82

func flower(n:int,size:float,uneven:=false)->void:
	for k in n:
		var short:=uneven and k==1
		var f:=.62 if short else 1.
		var a:=TAU*k/n
		push(V,Vector3(.0,.0,a+.185))
		ell("linen",Vector3(.0,size*.491*f,.003),Vector3(size*.299*f,size*.531*f,size*.19),Color("fff2ce") if k%2==0 else Color("fff9f3"),16,8)
		for d in [-1.,1.]:
			var path:Array[Vector3]=[]
			for j in 9:
				var z:=j/8.
				path.append(Vector3(d*size*.13*sin(z*PI)*f,size*(.057+z*.789)*f,size*(.183-.062*cos(z*TAU))+.002))
			cord("silk",path,.0017,SATIN,4)
		pop()
	ell("brass",Z*(.2*size),Vector3.ONE*size*.201,WARM)
	for j in 5:
		ell("silk",X.rotated(Z,j*TAU/5.)*size*.131+Z*size*.371,Vector3.ONE*size*.047,Color("ffe26c"))

func slipper(p:Vector3,rot:float,cut:bool)->void:
	push(p,rot)
	ell("leather",V,Vector3(.047,.015,.119),Color("c79576"),21,8)
	var rim:Array[Vector3]=[]
	for j in 37:
		var angle:=TAU*j/36.
		var heel:float=pow(.5-.5*cos(angle),2.)
		var edge:=Vector3(.046*sin(angle),.026+heel*.032,.114*cos(angle))
		if cut and cos(angle)>.407:edge.y-=.009+sin(j*1.84)*.003
		rim.append(edge)
		if j>0:
			var prev:Vector3=rim[j-1]
			quad("silk",prev,edge,Vector3(edge.x,0.,edge.z),Vector3(prev.x,0.,prev.z),SATIN)
	cord("linen",rim,.0034,Color("fff2cd"))
	ell("linen",Y*.014,Vector3(.04,.009,.105),Color("b99074"),18,8)
	if not cut:
		ell("silk",Vector3(.0,.026,.068),Vector3(.043,.019,.055),SATIN,23,9)
		for i in [-1.,1.]:
			push(Vector3(i*.016,.043,.065),Vector3(.32,0.,i*.43))
			ring("silk",V,Y,.014,.0028,Color("ffebca"),15,4)
			pop()
	for side:float in [-1.,1.]:
		beam("silk",Vector3(side*.04,.034,-.059),Vector3(-side*.04,.027,.018),.012,.003,SATIN)
	pop()

func sewing()->void:
	begin("Sewing",SHOES,-TAU_4)
	shadow(V,.705,.348)
	roundbox("paper",Y*.037,Vector3(.46,.071,.284),.021,Color("a36542"))
	brick("linen",.0,.074,.0,.455,.012,.276,Color("f6dbc1"))
	slipper(Vector3(-.136,.087,.012),-.178,true)
	slipper(Vector3(-.021,.087,.0),.218,false)
	for i in 2:
		var p:=Vector3(.116+i*.064,.112,-.075)
		cylinder("walnut",p,.022,.065,WOOD)
		cylinder("silk",p,.025,.05,Color("f9e4bc") if i==1 else CLOTH,20)
		ring("walnut",p+Y*.031,Y,.026,.006,WOOD)
	push(Vector3(.121,.096,.061),Vector3(-PI*.5,.0,-.32))
	flower(5,.064,true)
	pop()
	paper_stack(Vector3(-.45,.002,.0),3,.14,.241,.301,"receipt")
	tube("leather",Vector3(-.374,.016,.116),Vector3(-.527,.016,-.084),.009,CLOTH)
	finish()

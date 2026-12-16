extends "res://scripts/props.gd"
## Figures that leave no collision shape. They cannot block the route or the
## regular photographs. The two smaller phenomena use the camera-only layer.
const Figure=preload("res://scripts/figure.gd")
const CROWD=[
	Vector3(2.111,.014,6.413),Vector3(1.341,.016,6.59),
	Vector3(3.24,.015,6.018),Vector3(3.765,.016,5.231),
	Vector3(.691,.015,6.672)
]
const TRAY=Vector3(-4.211,1.018,-3.287)
const SEAT=Vector3(22.729,.009,-5.153)
const SILT=Color("776e5d")
const KNUCKLE=Color("b1a38a")
const NAIL=Color("473931")
var queue_root:Node3D
var crowd:Array[Node3D]=[]
var masks:Array[Node3D]=[]
var grasp:Node3D
var wrist:Node3D
var knuckles:Array[Node3D]=[]
var tips:Array[Node3D]=[]
var drops:Array[Node3D]=[]
var follower
var duplicate_ning
var made:=false

func construct(library)->void:
	if made:
		return
	made=true
	start(library)
	rng.seed=109692
	var stains:ShaderMaterial=lib.printed("portraits")
	stains.set_shader_parameter("contact_sheet",true)
	stains.set_shader_parameter("self_lit",.346)
	stains.set_shader_parameter("ruin",.649)
	lib.cache["lost_faces"]=stains
	queue_root=begin("LateCollection")
	for i in CROWD.size():
		customer(i)
	finish()
	wet_print()
	follower=Figure.new()
	follower.name="TheNextFrame"
	add_child(follower)
	follower.build(library,1)
	follower.plate.set_shader_parameter("print_light",.394)
	duplicate_ning=Figure.new()
	duplicate_ning.name="ReturnAddress"
	add_child(duplicate_ning)
	duplicate_ning.build(library,2,true)
	duplicate_ning.position=SEAT
	duplicate_ning.rotation.y=-2.68
	duplicate_ning.plate.set_shader_parameter("photo",lib.tex("ning"))
	duplicate_ning.plate.set_shader_parameter("face_rect",Vector4(.237,.488,.38,.154))
	duplicate_ning.plate.set_shader_parameter("print_light",.382)
	hide_all()

func hide_all()->void:
	if made:
		queue_root.visible=false
		grasp.visible=false
		follower.visible=false
		duplicate_ning.visible=false

func customer(i:int)->void:
	var person:=begin("LiningUp"+str(i),CROWD[i],PI)
	crowd.append(person)
	person.scale.y=[1.,.911,1.068,1.12,.868][i]
	var suit:Color=[Color("2f3431"),Color("483633"),Color("212329"),Color("4f4232"),Color("252627")][i]
	var edge:=suit.lightened(.092)
	shadow(Y*.006,.962,.729)
	# Sewn paper smocks, with the old wooden mount where a face should be.
	var sizes:=[Vector3(.035,.296,.165),Vector3(.474,.257,.135),Vector3(.929,.178,.109),Vector3(1.261,.222,.129),Vector3(1.382,.253,.097),Vector3(1.461,.077,.063)]
	for k in 28:
		var a:float=TAU*k/28.
		var b:float=TAU*(k+1)/28.
		var one:=Vector3(cos(a),.0,sin(a))*(1.+.041*sin(a*11.))
		var two:=Vector3(cos(b),.0,sin(b))*(1.+.041*sin(b*11.))
		for j in sizes.size()-1:
			var low:Vector3=sizes[j]
			var high:Vector3=sizes[j+1]
			var y0:=Y*low.x
			var y1:=Y*high.x
			var du:=Vector3(low.y,.0,low.z)
			var dv:=Vector3(high.y,.0,high.z)
			quad("silk",one*du+y0,one*dv+y1,two*dv+y1,two*du+y0,suit)
	for s:float in [-1.,1.]:
		var shoulder:=Vector3(s*.219,1.355,.0)
		var elbow:=Vector3(s*.255,1.003,.103)
		var palm:=Vector3(s*.135,.849,.234)
		ell("silk",shoulder,Vector3(.078,.083,.076),suit)
		tube("silk",shoulder,elbow,.075,suit,13,.067)
		tube("silk",elbow,palm,.069,suit,13,.096)
		ring("linen",palm+Y*.016,(palm-elbow).normalized(),.096,.009,edge)
		ell("leather",palm+Z*.02,Vector3(.067,.054,.049),SILT)
		for k in 4:
			var top:=palm+Vector3(-.036*s,.026*k-.039,.043)
			tube("leather",top,top+Vector3(-.047*s,-.008,.016),.011,KNUCKLE,7,.008)
		beam("linen",Vector3(.0,1.196,.146),Vector3(.162*s,1.416,.092),.042,.011,edge)
		for j in 6:
			var pos:=Vector3(s*(.039+j*.027),1.379,.103)
			tube("cord",pos,Vector3(s*chance(.073,.177),chance(1.581,1.74),.002),.005)
	for j in 4:
		ell("brass",Vector3(.0,1.188-.072*j,.132),Vector3(.012,.012,.006),PATINA,8,4)
	var token:=Vector3(.0,.819,.279)
	box("paper",token,Vector3(.184,.112,.003),WARM)
	poster("receipt",token+Z*.003,.171,.102)
	var face:=begin("WoodenFace"+str(i),Y*1.635,0.)
	masks.append(face)
	framed("lost_faces",Vector3(.0,.0,.036),.214,.278,[11,14,3,4,7][i],.023,DARK,.008)
	for k in 13:
		var x:=chance(-.086,.086)
		var yy:=chance(.013,.035)
		beam("inside",Vector3(x-.022,yy,.083),Vector3(x+.021,yy+chance(-.015,.014),.083),.007,.004)
	for k in 7:
		var x:float=chance(-.072,.072)
		beam("inside",Vector3(x,.029,.083),Vector3(x+chance(-.014,.014),chance(-.146,-.067),.083),.0015,.003)
	finish()
	finish()

func wet_print()->void:
	grasp=begin("Unfixed",TRAY,0.,2)
	# Liquid still has a surface. Every bead on the fingers falls back into it.
	for j in 4:
		var c:=ring_position(j)
		push(c)
		ring("chrome",V,Y,.033+j*.015,.0019,DULL,26,4)
		pop()
	wrist=begin("Wrist",V,0.,2)
	tube("silk",Vector3(-.063,-.21,-.034),Vector3(-.017,.164,-.019),.089,Color("33383a"),17,.062)
	tube("linen",Vector3(-.026,.146,-.019),Vector3(-.004,.284,.0),.043,SILT,16,.047)
	for j in 6:
		ring("linen",Vector3(-.026,.137+.007*j,-.019),Y,.059,.006,Color("a9a488"),17,4)
	ell("linen",Vector3(.0,.291,.012),Vector3(.078,.109,.045),KNUCKLE,18,12)
	for j in 5:
		var base:=Vector3((j-2.24)*.036,.361-absf(j-2.)*.009,.026)
		var total:float=[.098,.149,.178,.167,.129][j]
		if j==0:
			base=Vector3(-.069,.279,.021)
		var joint:=begin("Digit"+str(j),base,0.,2)
		knuckles.append(joint)
		var link:=Y*total*.48
		tube("linen",V,link,.021,KNUCKLE,10,.016)
		ell("linen",link,Vector3(.019,.021,.016),SILT,10,6)
		var tip:=begin("Crook"+str(j),link,0.,2)
		tips.append(tip)
		var bend:=Y*total*.294+Z*.019
		var top:=bend+Y*total*.196+Z*.032
		tube("linen",V,bend,.017,KNUCKLE,9,.013)
		ell("linen",bend,Vector3(.015,.014,.016),SILT,11,7)
		tube("linen",bend,top,.014,KNUCKLE,9,.011)
		ell("linen",top,Vector3(.012,.013,.013),KNUCKLE,11,8)
		var nail:=top+Vector3(.0,.012,-.004)
		ell("leather",nail,Vector3(.009,.006,.018),NAIL,8,5)
		beam("leather",nail,nail+Vector3(.0,-.002,.036),.012,.003,NAIL)
		finish()
		finish()
		tube("linen",base,Vector3(base.x*.341,.217,-.012),.006,SILT,7,.003)
	finish()
	for j in 8:
		var node:=begin("Drop"+str(j),V,.0,2)
		drops.append(node)
		ell("chrome",V,Vector3(.004,.014,.004),WHITE,7,5)
		finish()
	finish()

func ring_position(j:int)->Vector3:
	return Vector3(.104*sin(2.113*j),.014,.086*cos(3.01*j))

func animate_wet(t:float,amount:float,still:bool)->void:
	var f:=.324 if still else 1.
	var rise:=smoothstep(.061,.836,amount)
	wrist.position.y=-.419*(1.-rise)
	wrist.rotation=Vector3(.176+.081*sin(t*1.73)*f,.162,.019+.091*cos(t*2.378)*f)
	for j in 5:
		var angle:=.053+f*.523*smoothstep(.1,.98,sin(t*2.118+.583*j))
		knuckles[j].rotation=Vector3(angle,.0,-.193*(j-2.)+(.71 if j==0 else .0))
		tips[j].rotation.x=angle*1.35+.147
	for j in drops.size():
		var a:=fposmod(.76*t+j*.2358,1.)
		var r:=ring_position(j%4)
		r.y+=rise*.319*(1.-a*a)
		drops[j].position=r
		drops[j].visible=rise>.78 and a>.25

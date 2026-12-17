extends "res://scripts/film37/sitting.gd"
## Hand inserts in the mirror and at the retouching desk are seen much
## closer than the wider family group. Keep a continuous wrist silhouette.
const CHILD_SKIN=Color("c88c68")
const DAD_SKIN=Color("cf9b75")
const GRIP=Vector3(.084,.043,-.047)
const MIRROR_PAD=Vector3(-.012,.118,.02)

func digit(points:Array,r:float,hue:Color,nail:=V)->void:
	sweep_digit("paint",hue,points,r,12)
	if nail.is_zero_approx():return
	var tip:Vector3=points[3]
	var axis:Vector3=points[2].direction_to(tip)
	var normal:=nail.slide(axis).normalized()
	if normal.is_zero_approx():return
	push(tip+normal*r*.654-axis*r*.386,Basis(axis,normal,axis.cross(normal)))
	ell("paint",V,Vector3(.96,.158,.54)*r,hue.lerp(Color("eac4a8"),.648),12,6)
	ell("paint",X*.673*r,Vector3(.27,.143,.37)*r,Color("edd1b3"),9,5)
	pop()

# In wrist coordinates the fingers point up +Y, palm facing +Z.
func palm(hue:Color)->void:
	sweep_skin("paint",hue,[Vector3(.002,-.019,-.002),V,Y*.021,Y*.039,Y*.057,Y*.065,Y*.068],
		[.018,.015,.017,.019,.015,.008,.002],[.025,.024,.031,.038,.038,.028,.014],20,Z)
	push(Vector3(.021,.026,.006),Vector3(.0,.0,-.31))
	ell("paint",V,Vector3(.015,.026,.014),hue.lightened(.042),16,8)
	pop()

func reflected_palm()->void:
	var hue:=CHILD_SKIN
	palm(hue)
	var tips:=[Vector3(-.054,.099,.009),Vector3(-.012,.118,.013),Vector3(.011,.13,.01),Vector3(.041,.12,.009)]
	for i in 4:
		var base:=Vector3((i-1.5)*.0174,.049-absf(i-1.76)*.004,.0)
		var tip:Vector3=tips[i]
		var p:=base.lerp(tip,.547)-Z*.006
		var q:=base.lerp(tip,.826)-Z*.002
		digit([base,p,q,tip],.0104 if i>0 else .0089,hue)
		var axis:=p.direction_to(q)
		var crease:=axis.cross(Z)*.0053
		var mid:=p+Z*(.0099 if i>0 else .0085)
		cord("paint",[mid-crease-Z*.001,mid,mid+crease-Z*.001],.00052,hue.darkened(.31),5)
	digit([Vector3(.021,.014,.0),Vector3(.041,.036,.007),Vector3(.058,.05,.008),Vector3(.065,.072,.006)],.013,hue)
	for curve in [
		[Vector3(-.031,.041,.01),Vector3(-.014,.043,.0176),Vector3(.0,.042,.0188),Vector3(.009,.04,.018)],
		[Vector3(-.017,.027,.015),Vector3(-.002,.032,.0185),Vector3(.018,.04,.0167)]]:
		cord("paint",curve,.00057,hue.darkened(.26),5)
	sweep_skin("paint",hue,[Vector3(.019,-.091,-.004),Vector3(.005,-.031,.0),V,Y*.014],
		[.025,.019,.015,.014],[.036,.028,.024,.024],16,Z)
	tube("silk",Vector3(.005,-.046,.0),Vector3(.021,-.183,-.01),.036,Color("493e38"),16,.049)
	ring("silk",Vector3(.006,-.049,.0),Y,.036,.0031,Color("997044"),19,7)

func restraining_hand()->void:
	var hue:=Color("cf9674")
	palm(hue)
	for i in 4:
		var s:=float(i)-1.5
		var depth:=.039-.009*absf(s+.32)
		digit([Vector3(.0177*s,.044,.0),Vector3(.0181*s,.087,.002),
			Vector3(.0192*s,.114-.007*absf(s+.54),.018),
			Vector3(.0188*s,.123-.009*absf(s+.51),depth)],.0104-.00049*absf(s),hue,-Z)
	digit([Vector3(.016,.016,.0),Vector3(.041,.034,.002),Vector3(.057,.047,.008),
			Vector3(.065,.059,.023)],.0129,hue,X)
	sweep_skin("paint",hue,[Vector3(-.014,-.178,-.023),Vector3(-.008,-.129,-.016),Vector3(-.003,-.057,-.005),V,Y*.012],
		[.033,.031,.022,.015,.015],[.038,.036,.031,.024,.023],19,Z)
	var cuff:=Vector3(-.011,-.159,-.021)
	tube("linen",cuff,Vector3(-.087,-.594,-.049),.045,Color("967048"),22,.067)
	ring("linen",cuff-Y*.006,Y+X*.133,.0448,.003,Color("d6a164"),25)
	push(Vector3(-.004,-.068,-.006),Basis.from_scale(Vector3(1.,1.,.83)))
	ring("brass",V,Y-X*.049,.0334,.0021,WARM,29)
	ring("brass",-Y*.005,Y-X*.049,.0332,.0011,WARM,29)
	pop()

func writing_hand()->void:
	var hue:=DAD_SKIN
	var knuckle:=Vector3(.039,.045,.003)
	sweep_skin("paint",hue,[GRIP+Vector3(.011,.001,-.019),GRIP,GRIP.lerp(knuckle,.36),knuckle,
		Vector3(.03,.044,.002),Vector3(.024,.038,.001)],
		[.023,.024,.026,.023,.019,.011],[.028,.032,.041,.039,.031,.014],20)
	for i in 3:
		var reach:=.007*i
		var a:=Vector3(.031+reach,.045,-.007-.014*i)
		digit([a,Vector3(.013+reach,.023,-.007-.014*i),Vector3(.021+reach,.011,-.004-.014*i),
			Vector3(.043+reach,.014,-.005-.014*i)],.0096-i*.00064,hue,-Y)
	digit([Vector3(.039,.053,.021),Vector3(.015,.052,.024),
		Vector3(.002,.034,.017),Vector3(-.003,.018,.012)],.0097,hue,Z)
	digit([Vector3(.064,.049,-.021),Vector3(.032,.063,-.027),
		Vector3(.005,.049,-.022),Vector3(-.007,.026,-.012)],.0129,hue,-X)

func resting_hand()->void:
	var hue:=DAD_SKIN
	palm(hue)
	for j in 4:
		var s:=1.5-float(j)
		var reach:=.149-.013*absf(s-.42)
		var a:=Vector3(s*.018,.042,.0)
		digit([a,Vector3(.021*s,.085,.004),Vector3(.023*s,reach-.019,.019),Vector3(.022*s,reach,.028)],.011-.0007*absf(s),hue,-Z)
		if j==1:ring("brass",Vector3(.009,.072,.003),Y,.011,.00194,WARM,17)
	digit([Vector3(.016,.021,.001),Vector3(.048,.045,.007),Vector3(.061,.064,.019),Vector3(.065,.076,.026)],.013,hue,X)

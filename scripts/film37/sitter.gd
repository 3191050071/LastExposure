extends "res://scripts/film37/relative.gd"
## Studio variant with jointed legs, no kitchen props and separate cameras.
const THIGH=[.437,.357,.476]
const SHIN=[.404,.341,.454]
const PANTS=[Color("364338"),Color("603f2b"),Color("373333")]
var thighs:Array[Node3D]=[]
var shins:Array[Node3D]=[]
var shoes:Array[Node3D]=[]
var hip_y:=.0
var hem:Node3D

func reconnect()->void:
	super.reconnect()
	hem=groups.Hem
	for i in 2:
		thighs.append(groups["Thigh"+str(i)])
		shins.append(groups["Shin"+str(i)])
		shoes.append(groups["Shoe"+str(i)])

func dress(library,index:int)->void:
	domestic=false
	create_person(library,index)
	seat(.667 if person!=1 else .807,Vector3.ZERO,Vector3.ZERO,.0)

func legs()->void:
	var cloth:Color=PANTS[person]
	var top:float=THIGH[person]
	var lower:float=SHIN[person]
	for k in 2:
		thighs.append(begin("Thigh"+str(k)))
		tube("linen",V,-Y*top,(.071 if person==1 else .097)*width,cloth,20,.076*width)
		ell("linen",V,Vector3(.084,.089,.086)*width,cloth,18,11)
		finish()
		shins.append(begin("Shin"+str(k)))
		ell("linen",V,Vector3.ONE*.078*width,cloth)
		tube("linen",V,-Y*lower,.079*width,cloth,16,.059*width)
		ring("linen",-Y*(lower-.021),Y,.061*width,.006,cloth.darkened(.152))
		finish()
		shoes.append(begin("Shoe"+str(k)))
		ell("leather",-Y*.019+Z*.051,Vector3(.064,.058,.139)*width,LACQUER if person!=1 else Color("852d21"),19,9)
		ell("rubber",-Y*.065+Z*.051,Vector3(.065,.019,.147)*width,WHITE,19,8)
		finish()
	hem=begin("Hem")
	if person==1:
		var rows:Array[PackedVector3Array]=[]
		for j in 11:
			var row:=PackedVector3Array()
			for k in 45:
				var a:=TAU*k/44.
				var w:=.166+.009*j+.008*sin(a*16.+j*.621)
				row.append(Vector3(sin(a)*w,.063-.041*j+.014*sin(a*3.),cos(a)*(w-.026)))
			rows.append(row)
		smooth_fabric(rows,STYLES[1],Vector2(.958,.57))
		cord("linen",rows[1],.019,Color("d79947"))
		cord("linen",rows[9],.009,Color("9b3f20"))
		cord("linen",rows[10],.005,SMOKE_DRESS)
	else:
		ell("linen",V,Vector3( .181,.127,.131)*width,cloth,23,13)
		push(Y*.016,Basis.from_scale(Vector3(1.,1.,.724)))
		tube("leather",V,Y*.051,.192*width,LACQUER,31,.188*width)
		brick("brass",.0,.026,.198*width,.078,.047,.013,WARM)
		pop()
	finish()

const SMOKE_DRESS=Color("f7ebc4")

func plant_foot(k:int,foot:Vector3,yaw:float)->void:
	var s:=float(2*k-1)
	var l1:float=THIGH[person]
	var l2:float=SHIN[person]
	var hip:=Vector3(s*.087*width,hip_y-.029,-.007)
	var dir:=hip.direction_to(foot)
	var d:=clampf(hip.distance_to(foot),.131,l1+l2-.0001)
	var length:float=(l1*l1-l2*l2+d*d)/(2.*d)
	var knee:=hip+dir*length+Vector3(s*.128,.0,1.).slide(dir).normalized()*sqrt(maxf(.0,l1*l1-length*length))
	var ankle:=hip+dir*d
	thighs[k].transform=Transform3D(Basis(Quaternion(-Y,hip.direction_to(knee))),hip)
	shins[k].transform=Transform3D(Basis(Quaternion(-Y,knee.direction_to(ankle))),knee)
	shoes[k].position=ankle
	shoes[k].rotation.y=yaw

func seat(height:float,bend:Vector3,angles:Vector3,step:float,walk:=.0,stand:=.0)->void:
	hip_y=height
	hem.position=Y*(hip_y-.023)
	chest.position=Y*hip_y
	chest.rotation=bend
	head.rotation=angles
	for k in 2:
		var s:=float(2*k-1)
		var ahead:float=lerpf(.407*width+.061*s,.056*s,stand)+.291*step*s
		plant_foot(k,Vector3(s*width*.118,.085+walk*maxf(.0,step*s)*.21,ahead),s*.126)

func face_light(amount:float,smile:float,lid:=.0)->void:
	follow_eye(Vector2(.0,.0),lid,amount)
	if person==0:
		var true_print:=smoothstep(.01,.633,smile)*(1.-amount)
		face_mat.set_shader_parameter("remember",true_print)
		groups.Petal37.scale=Vector3.ONE*(1.-.39*true_print)
	face_mat.set_shader_parameter("smile",smile)
	face_mat.set_shader_parameter("print_strength",.056+.097*amount)

func hold(k:int,destination:Vector3,angles:Vector3)->void:
	limbs(k,to_local(destination),angles)

func near_shoulder(k:int)->Vector3:
	return chest.to_global(Vector3(width*.151*(k*2-1),shoulder-SEAT[person]+.039,.021))

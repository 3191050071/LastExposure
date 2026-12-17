extends "res://scripts/props.gd"
## A life-size display behind the original shop front. Everything is in lane
## coordinates, including the sash bars in front of the wet glass.
const Woman=preload("res://scripts/film37/sitter.gd")
const Kits=preload("res://scripts/film37/mount.gd")
const PANE=preload("res://shaders/showcase.gdshader")
const ORIGIN=Vector3(-1.801,.172,-.127)
const GLASS=Vector3(-2.339,1.819,.28)
const BLOUSE=Color("316251")
const HEM=Color("739680")
var pane:ShaderMaterial
var woman
var coat:Node3D
var comb:Node3D
var age:=.0
var attention:=.0
var disappearing:=-1.
var empty:=false
var still:=false
var attached:=false
var observed:=.0

func build(library)->void:
	setting(library)
	woman=Woman.new()
	add_child(woman)
	woman.dress(lib,0)
	woman.position=ORIGIN
	woman.rotation.y=-.411
	woman.seat(.935,V,V,.0,.0,1.)
	woman.face_light(.0,.0)
	# The teeth point inwards. The wooden spine follows her palm.
	comb.reparent(woman.hands[0],false)
	comb.position=Vector3(.0,-.008,.061)

func setting(library)->void:
	start(library)
	name="WindowDisplay"
	pane=ShaderMaterial.new()
	pane.shader=PANE
	pane.set_shader_parameter("grime",preload("res://art/surfaces/iron.png"))
	lib.cache["mist37"]=pane
	if not Kits.use_model(self,"showcase"):
		casework()
		hanger()
		hair_comb()
	coat=groups.Blouse
	comb=groups.Comb

func casework()->void:
	begin("Joinery")
	var wall:=Color("8e9185")
	brick("enamel",-5.18,2.025,-.218,.47,4.347,.422,wall)
	brick("enamel",2.834,2.025,-.218,5.163,4.347,.422,wall)
	brick("enamel",-2.34,3.555,-.218,5.224,1.327,.422,wall)
	brick("enamel",-2.34,.311,-.218,5.224,.836,.422,wall)
	for sign_:float in [-1.,1.]:
		box("walnut",GLASS+Vector3(sign_*2.597,.0,-.59),Vector3(.042,2.29,1.179),DEEP)
		box("walnut",GLASS+Vector3(.0,sign_*1.107,-.59),Vector3(5.218,.048,1.179),DEEP)
		for k in 9:
			var x:=GLASS.x+sign_*(2.55-.066*k)
			var z:=-.483+.073*sin(k*2.369)
			tube("silk",Vector3(x,.73,z),Vector3(x,2.921,z),.081,Color("572b23") if k%2==0 else Color("41201c"),11,.054)
	plane("mist37",GLASS,X*5.212,Y*2.208)
	box("walnut",Vector3(-2.337,.777,-.121),Vector3(5.186,.061,.753),DARK)
	tube("brass",Vector3(-4.799,1.997,-.125),Vector3(.124,1.997,-.125),.014,PATINA,16)
	for j in 6:
		if j==3:continue
		var x:float=-4.428+j*.844
		# Retired frames, leaning at different angles in the case.
		var h:=.47+.019*(j%3)
		push(Vector3(x,.819+h*.5,-.353),Vector3(-.237,.134*cos(j),.0))
		box("walnut",V,Vector3(.382,h,.046),DARK)
		plane("paper",Z*.024,X*.343,Y*(h-.034),Color("988570"))
		plane("crowd",Z*.027,X*.313,Y*(h-.071),Color("746451"),photo_uv([4,6,3,2,7,11][j]))
		pop()
	# A warm backlight catches the edge of her hair, with a cooler reflection
	# from the street on the front of the unoccupied blouse.
	lamp("case_rim",Vector3(-1.55,2.14,-.605),Color("ffc078"),1.4,2.38,false)
	lamp("case_key",Vector3(-2.196,2.24,.109),Color("97e9cb"),.391,1.66,false)
	finish()

func hanger()->void:
	begin("Blouse",Vector3(ORIGIN.x,1.997,ORIGIN.z))
	var hook:=PackedVector3Array()
	for i in 19:
		var a:=lerpf(-.537,4.704,i/18.)
		hook.append(Vector3(.036*cos(a),.036*sin(a),.0))
	hook.append(-Y*.137)
	cord("brass",hook,.004,PATINA)
	var neck:=-Y*.147
	for side:float in [-1.,1.]:
		var seam:=neck+Vector3(.176*side,-.093,.0)
		beam("walnut",neck,seam,.034,.027,WOOD)
		beam("walnut",seam,neck-Y*.13,.014,.01,WOOD)
		# A folded empty sleeve.
		var end:=seam+Vector3(.084*side,-.213,.0)
		var folds:Array[PackedVector3Array]=[]
		for row in 9:
			var t:=row/8.
			var points:=PackedVector3Array()
			var p:=seam.lerp(end,t)
			for i in 21:
				var a:=TAU*i/20.
				var w:=.079-.023*t+.008*sin(a*4.+t*2.17)
				var h:=w*sin(a)*side*(.376*t-.326*(1.-t))
				points.append(p+Vector3(w*sin(a),h,w*cos(a)*.77))
			folds.append(points)
		smooth_fabric(folds,BLOUSE,Vector2(.33,.39))
		cord("linen",folds.back(),.0037,HEM)
		ell("silk",seam-X*side*.028,Vector3(.081,.042,.06),BLOUSE,21,13)
	var fabric:Array[PackedVector3Array]=[]
	for j in 17:
		var ring_row:=PackedVector3Array()
		var t:=j/16.
		for i in 41:
			var a:=TAU*i/40.
			var width:=.073+.14*smoothstep(.0,.093,t)-.033*t
			var fold:=.016*sin(8.*a+.29*j)+.007*cos(15.*a-.231*j)
			var h:=-.027-.682*t-.041*absf(sin(a))*(1.-t)+t*.015*sin(7.*a)
			ring_row.append(neck+Vector3(sin(a)*(width+.42*fold),h,cos(a)*(.054+fold)))
		fabric.append(ring_row)
	smooth_fabric(fabric,BLOUSE,Vector2(1.43,1.3))
	for j in [0,1,16]:cord("linen",fabric[j],.0034,HEM)
	for i in 7:
		var p:Vector3=fabric[2+2*i][0]+Z*.004
		ell("porcelain",p,Vector3(.006,.006,.002),WARM)
	for i in 16:beam("silk",fabric[i][0],fabric[i+1][0],.009,.003,HEM)
	finish()

func hair_comb()->void:
	begin("Comb")
	box("walnut",V,Vector3(.184,.023,.012),Color("c65f35"))
	for j in 22:
		var x:=(j-10.5)*.0079
		if j!=7:tube("walnut",Vector3(x,.0,.0),Vector3(x,-.042,.0),.0029,Color("b66239"),6,.0017)
	ell("brass",X*.071+Z*.007,Vector3(.006,.006,.002),WARM)
	finish()

func install(r)->void:
	var lane=r.g.street
	attached=true
	lane.live_window=true
	lane.shadow_person=.0
	lane.groups.WindowBacking.position.z=-1.139
	age=.0
	attention=.0
	observed=.0
	disappearing=-1.
	still=r.g.opts.reduced
	set_empty(r.facts.get("coat37",false) or r.stage=="gate")
	expose(.0,.0)
	pose(r.g)
	show()

func uninstall(lane)->void:
	if not attached:return
	lane.live_window=false
	lane.groups.WindowBacking.position.z=.0
	attached=false
	hide()

func set_empty(removed:bool)->void:
	empty=removed
	woman.visible=not empty
	coat.visible=empty

func expose(shade:float,bolt:float)->void:
	pane.set_shader_parameter("age",age)
	pane.set_shader_parameter("dim",shade)
	pane.set_shader_parameter("flare",bolt)
	pane.set_shader_parameter("calm",1. if still else .0)
	fixtures.case_key.light_energy=lerpf(.134,1.21,float(empty))*(1.-shade)
	fixtures.case_rim.light_energy=1.4*(1.-shade)

func pose(g)->void:
	var phase:=fposmod(age*(.218 if still else .327)+.217,1.)
	var stroke:=smoothstep(.0,.632,phase)-smoothstep(.694,1.,phase)
	var lift:=sin(PI*smoothstep(.688,.998,phase))
	var gaze:Vector3=woman.to_local(g.player.eye())-Y*1.55
	var yaw:=clampf(atan2(gaze.x,gaze.z),-1.287,1.49)
	var turn:=lerpf(-.238+.072*stroke,yaw,attention)
	var tilt:=lerpf(.129+.078*stroke,.0,attention)
	woman.head.rotation=Vector3(tilt,turn,.104-.117*attention)
	woman.follow_eye(Vector2((yaw-turn)*attention,.0),.0,.19*attention)
	# Keep the short end of the comb against the temple as the head turns.
	# Its teeth lift clear on the upward return.
	var temple:Transform3D=woman.chest.transform*woman.head.transform
	var tip:Vector3=temple*Vector3(-.092-.082*lift,.212-.244*stroke,.006+.031*stroke)
	var hand:=Vector3(-1.156,turn+.08,-.346+stroke*.41)
	var grip:Vector3=tip-Basis.from_euler(hand)*(comb.position+Vector3(.069,-.023,.0))
	woman.limbs(0,grip,hand)
	woman.limbs(1,Vector3(.079,1.302,.125),Vector3(-.973,-.63,-.13))

func vanish(r)->void:
	if empty or disappearing>=.0:return
	disappearing=.0
	r.facts.coat37=true

func tick(r,dt:float)->void:
	if not attached:return
	var g=r.g
	still=g.opts.reduced
	age+=dt
	var eye:Vector3=g.player.eye()-g.street.ROAD_ORIGIN
	var target:=ORIGIN+Y*1.55
	var delta:=target-eye
	var shade:=.0
	if not empty:
		var seen:bool=g.player.forward().dot(delta.normalized())>.904 and not r.use_photo
		if seen and delta.length()<7.81:observed+=dt
		if observed>.738:r.facts.saw_comb=true
		attention=move_toward(attention,smoothstep(-3.778,-1.228,eye.x),dt*(.71 if still else 1.66))
		pose(g)
		if delta.length()<2.351 or eye.x>.948 or r.stage=="gate":vanish(r)
	if disappearing>=.0:
		disappearing+=dt*(.787 if still else 1.)
		shade=smoothstep(.0,.292,disappearing)-smoothstep(.411,.943,disappearing)
		if disappearing>=.327 and not empty:set_empty(true)
		if disappearing>=.943:disappearing=-1.
	if empty:
		var sway:=.083*exp(-2.78*disappearing) if disappearing>=.0 and not still else .0
		coat.rotation=Vector3(.0,-.312+.034*sin(age*1.87),sway*sin(disappearing*8.91))
	expose(shade,g.street.bolt)

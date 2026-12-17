extends "res://scripts/street_props.gd"
const ROAD_ORIGIN=Vector3(-40.,0.,0.)
const KIOSK=Vector3(6.949,.044,7.767)
const RECEIVER=KIOSK+Vector3(.166,1.436,-.403)
const PARASOL=Vector3(-3.032,.578,1.045)
const STATIONS=[Vector3(-1.271,.009,6.43),Vector3(4.002,.009,2.14)]
const SUBJECTS=[Vector3(-.751,2.037,.338),Vector3(6.913,2.035,7.445)]
const FOCAL=[.0,7.]
const DOOR_CENTER=Vector3(2.392,1.329,.326)
const ALLEY_START=Vector3(-7.878,.015,5.616)
const ALLEY_VIEW=Vector3(-.781,1.827,1.124)
const STAGE_LAMP=Color("f4c787")
const TEAL=Color("60756e")
const MASONRY=Color("948a76")
const LIMEWASH=Color("c4b6a0")
const INSET=Color("202322")
var paving:ShaderMaterial
var shopglass:ShaderMaterial
var weather:ShaderMaterial
var hanging_lights:Array[Node3D]=[]
var rain_node:MultiMeshInstance3D
var surface_cam:Camera3D
var water_view:SubViewport
var constructed:=false
var sim:=false
var phone_wire:=ImmediateMesh.new()
var wire_mat:StandardMaterial3D

func create(library,headless:=false)->void:
	if constructed:
		return
	sim=headless
	constructed=true
	position=ROAD_ORIGIN
	start(library)
	rng.seed=1779
	paving=ShaderMaterial.new()
	paving.shader=preload("res://shaders/pavement.gdshader")
	paving.set_shader_parameter("cement",preload("res://art/surfaces/lime.png"))
	paving.set_shader_parameter("grain",preload("res://art/surfaces/leather_n.png"))
	lib.cache["pavement"]=paving
	shopglass=ShaderMaterial.new()
	shopglass.shader=preload("res://shaders/booth.gdshader")
	shopglass.set_shader_parameter("noise_map",preload("res://art/surfaces/iron.png"))
	lib.cache["wet_shop"]=shopglass
	for entry in [["alley_neon",3.4],["alley_address",.24],["alley_barber",2.17],["alley_inn",1.597],["alley_phone",1.18],["alley_front",.278]]:
		var mat:ShaderMaterial=lib.printed(entry[0])
		mat.set_shader_parameter("self_lit",entry[1])
		lib.cache["@"+entry[0]]=mat
	for j in 9:
		var mat:ShaderMaterial=lib.printed("alley_store"+str(j))
		mat.set_shader_parameter("self_lit",.043 if j not in [1,2,3] else .154)
		lib.cache["@alley_store"+str(j)]=mat
	lib.plain("key_glint",Color("fff3b5"),.33,.21,4.57)
	lib.plain("night_window",Color("e8c496"),.0,.43,.381)
	lib.plain("cold_window",Color("79a9a9"),.0,.43,.19)
	lib.plain("lantern",Color("ff4025"),.01,.68,.817)
	lib.plain("skyline",Color("0a1519"),.06,.87,.02)
	# The street is an independent soundstage, with no indoor collision overlap.
	street_floor()
	yongan()
	for item in [[-2,5.86,0],[-1,5.81,1],[1,5.6,2],[2,5.1,6]]:
		var side:=signf(item[0])
		var x:float=(5.4+item[1]*.5+5.755*(absf(item[0])-1.))*side
		building(x,.0,.0,item[1]+.066,item[2])
	for j in 6:
		building(-15.25+j*6.1,8.342,PI,6.132,[3,5,7,4,8,0][j])
	environment_props()
	bicycle()
	telephone_booth()
	register_stations()
	atmosphere()
	if not sim:
		reflection_rig()
		rainfall()

func street_floor()->void:
	begin("BlueHour",V,0.,16)
	plane("pavement",Vector3(.0,.0,4.13),X*72.,-Z*9.357)
	block(Vector3(.0,-.12,4.13),Vector3(39.,.24,8.788),false)
	block(Vector3(0.,1.333,.141),Vector3(38.,2.79,.371),false)
	block(Vector3(.0,1.333,8.249),Vector3(38.,2.79,.36),false)
	for xx:float in [-13.88,12.57]:
		block(Vector3(xx,1.377,4.),Vector3(.482,2.825,8.823),false)
	finish()
	begin("Runoff")
	for z:float in [.689,7.6]:
		for i in 32:
			var x:float=(i-15.5)*.97
			brick("lime",x,.013,z,.962,.061,1.123,Color("4c4f4d"))
			brick("lime",x,.027,z+(.61 if z<4. else -.61),.963,.092,.14,Color("726e63"))
		for i in 12:
			var x:float=(i-5.5)*2.55
			var at:=Vector3(x,.003,z+(.875 if z<4. else -.875))
			box("iron",at,Vector3(.531,.007,.255),INSET)
			for j in 12:
				box("black",at+X*(j-5.5)*.043+Y*.005,Vector3(.023,.009,.21))
	for i in 4:
		var at:=Vector3(-11.13+7.413*i,.006,4.44+.94*sin(i*14.721))
		cylinder("iron",at,.342,.012,GUTTER,25)
		ring("iron",at+Y*.008,Y,.283,.009,INSET,22,4)
		ring("iron",at+Y*.008,Y,.308,.016,GUTTER,31,5)
		for j in 6:
			box("black",at+Z*((j-2.5)*.064)+Y*.008,Vector3(.331,.003,.012))
	for i in 140:
		var p:=Vector3(chance(-14.,14.),.009,chance(1.411,6.958))
		push(p,chance(-PI,PI))
		if i%6==1:
			plane("paper",V,X*chance(.046,.187),-Z*chance(.13,.24),Color("867768"))
		else:
			tri("silk",Z*.072,X*.023,-Z*.04,Color("94673d") if i%3==1 else Color("5f5d37"))
		pop()
	finish()

func windows(width:float,floors:int,tint:Color)->void:
	var start_y:=4.156
	brick("lime",0.,start_y+floors*1.417,-.719,width,floors*2.858,1.44,tint)
	for storey in floors:
		var y:=start_y+storey*2.84
		brick("lime",.0,y,.119,width+.054,.232,.393,OLD_CONCRETE)
		var nc:=maxi(2,roundi(width/2.61))
		for col in nc:
			var x:float=((col+.5)/nc-.5)*width
			var light:=chance()
			var material:="night_window" if light>.8 else ("cold_window" if light>.61 else "glass")
			var nw:=minf(width/nc*.72,1.708)
			var center:=Vector3(x,y+1.46,.079)
			box("walnut",center,Vector3(nw+.155,1.808,.121),DEEP)
			plane(material,center+Z*.066,X*nw,Y*1.66)
			for j in 4:
				box("iron",center+X*((j-1.5)*nw/3.)+Z*.088,Vector3(.059,1.69,.042),GUTTER)
			box("walnut",center+Y*.366+Z*.093,Vector3(nw,.065,.062),INK)
			box("lime",center-Y*.916+Z*.074,Vector3(nw+.316,.103,.411),OLD_CONCRETE)
			if light>.7:
				var a:=chance(.06,.425)
				plane("linen",center+X*nw*(.5-.5*a)+Z*.074,X*nw*a,Y*1.589,Color("715747"))
			if col==0 and storey==0 and chance()>.25:
				air_conditioner(Vector3(x+1.21,y+1.01,.183))
			if storey==0 and chance()>.55:
				brick("lime",x,y+.461,.422,nw+.382,.162,.972,GUTTER)
				for j in 13:
					brick("iron",x+(j-6.)*(nw+.317)/12.,y+.97,.847,.025,.959,.033,GUTTER)
				brick("iron",x,y+1.442,.839,nw+.468,.052,.068,GUTTER)
	brick("lime",.0,start_y+floors*2.84,.079,width+.081,.293,.877,GUTTER)
	drain_pipe(width*.5-.17,4.16+floors*2.813)

func steel_door(w:float,h:float,paint:Color)->void:
	brick("iron",0.,h*.5,0.,w,h,.127,paint)
	for j in roundi(h/.112):
		brick("iron",0.,.068+j*.112,.063,w,.025,.035,paint.lightened(.071))
		brick("iron",0.,.05+j*.112,.065,w,.016,.016,paint.darkened(.25))
	for xx:float in [-.46,.46]:
		brick("iron",xx*w,h*.5,.092,.044,h,.066,GUTTER)
	brick("iron",0.,.103,.117,w,.126,.069,INK)

func marquee(width:float,y:float,d:float,tint:Color,striped:=false)->void:
	push(Vector3(0.,y,.0),Vector3(.171,.0,.0))
	brick("iron",.0,.0,d*.5,width,.061,d,tint)
	brick("iron",.0,-.103,d,width,.215,.073,tint)
	var n:=roundi(width/.22)
	for j in n:
		var x:=((j+.5)/n-.5)*width
		var shade:=tint if not striped or j%2==1 else Color("bea48a")
		if striped:
			brick("linen",x,-.03,d*.5,width/n,.063,d,shade)
			brick("linen",x,-.086,d+.041,width/n,.214,.023,shade)
		else:
			brick("iron",x,.014,d*.5,.024,.063,d,shade)
	for side:float in [-1.,1.]:
		var x:=side*(width*.5-.19)
		beam("iron",Vector3(x,-.491,.097),Vector3(x,-.051,d*.87),.039,.041,GUTTER)
	pop()

func lightbox(key:String,p:Vector3,w:float,h:float,hue:Color,energy:float,id:String)->void:
	push(p)
	for yy:float in [-.38,.38]:
		tube("iron",Vector3(.0,h*yy,-.215),Vector3(.0,h*yy,w*.548),.045,GUTTER)
	push(Z*(w*.61+.184),TAU_4)
	brick("iron",.0,.0,.0,w+.061,h+.101,.172,INK)
	poster(key,Z*.088,w,h)
	poster(key,-Z*.088,w,h,PI)
	for yy:float in [-.39,.39]:
		brick("iron",.0,h*yy,.0,w+.084,.032,.193,GUTTER)
	lamp("box_"+id,Y*.071+Z*.273,hue,energy,3.936,false,null,43.,1.2)
	lamp("back_"+id,-Y*.072-Z*.311,hue,energy*1.37,4.73,false,null,40.,1.37)
	pop()
	pop()

func building(x:float,z:float,rot:float,w:float,index:int)->void:
	begin("Shop"+str(index)+"_"+str(roundi(x+20)),Vector3(x,.0,z),rot)
	var pigment:Color=[MASONRY,LIMEWASH,OLD_CONCRETE,TEAL][index%4]
	windows(w,2+index%2,pigment)
	brick("lime",0.,2.091,-.09,w,4.183,.231,pigment)
	for s:float in [-1.,1.]:
		brick("enamel",s*(w*.5-.183),1.54,.123,.389,3.083,.421,pigment)
		brick("iron",s*(w*.5-.186),.19,.135,.426,.373,.437,GUTTER)
	if index in [1,3,5,8]:
		var n:=4
		var span:=(w-.78)/n
		for j in n:
			var at:=Vector3((j-1.5)*span,1.483,.084)
			box("walnut",at,Vector3(span-.013,2.91,.121),GREEN_PAINT if index==1 else DARK)
			box("iron",at-Y*.735+Z*.071,Vector3(span-.127,1.192,.043),Color("433b32"))
			var mat:="night_window" if j==2 and index==8 else ("cold_window" if index in [1,3] and j%2==0 else "glass")
			plane(mat,at+Y*.393+Z*.065,X*(span-.113),Y*1.368)
			for k in 4:
				box("iron",at+Vector3((k-1.5)*span*.222,.392,.101),Vector3(.026,1.413,.032),BLACK)
			box("iron",at+Y*.727+Z*.091,Vector3(span-.031,.047,.045),INK)
			plane("glass",at+Y*1.251+Z*.061,X*(span-.097),Y*.241)
			if j in [1,2]:
				box("brass",at+Vector3((1.5-j)*.76,.029,.101),Vector3(.031,.327,.147),PATINA)
	else:
		push(Z*.131)
		steel_door(w-.719,2.963,[Color("656b65"),Color("56686c"),Color("637965")][index%3])
		if index in [0,4]:
			poster("alley_mark",Vector3(.613,1.71,.109),.86,.86,Vector3(.0,.0,.096))
			poster("alley_notice",Vector3(-.62,1.418,.14),.561,.76,Vector3(.0,.0,-.052))
		pop()
	brick("walnut",.0,3.57,.13,w-.149,1.097,.281,DARK)
	poster("alley_store"+str(index),Vector3(.0,3.566,.282),w-.223,1.006)
	marquee(w-.022,3.093,1.016 if index%2==0 else .58,Color("384e47") if index%3 else Color("75322b"),index in [1,5,8])
	if index==1:
		lightbox("alley_barber",Vector3(-1.728,3.89,.138),.623,2.32,Color("3effe8"),1.81,"salon")
		var bar:=Vector3(2.088,1.916,.383)
		cylinder("porcelain",bar,.127,.862)
		for j in 9:
			cylinder("paint",bar+Y*((j-4)*.092),.129,.073,Color("a52c22") if j%2 else Color("30465e"))
		for s:float in [-1.,1.]:
			ell("chrome",bar+Y*(s*.451),Vector3(.151,.108,.149))
	elif index==2:
		brick("ice",-1.181,2.758,.742,1.16,.036,.067)
		lamp("bike_light",Vector3(-1.167,2.661,.742),Color("b5f0ea"),3.81,5.87,true,Vector3(-1.247,.53,1.221),57.,1.082)
		poster("alley_notice",Vector3(1.321,1.412,.257),.519,.72,Vector3(0.,0.,.128))
		for k in 3:
			var a:=Vector3(.473+k*.352,1.94-k*.238,.359)
			ring("rubber",a,Z,.341,.027,WHITE,33)
			sag(a+Y*.359,Vector3(.527+k*.35,2.82,.313),.063,.013)
	elif index==3:
		lightbox("alley_inn",Vector3(-1.912,3.49,.233),.693,2.81,Color("ff3c20"),2.31,"inn")
	elif index==8:
		lightbox("alley_phone",Vector3(2.214,3.813,.22),.633,2.334,Color("8ed48a"),1.271,"phone")
	if index in [5,7,4]:
		for j in 4:
			poster("alley_notice",Vector3(-1.243+j*.491,1.522+.131*sin(j),.261),.437,.618,Vector3(.0,.0,.077*cos(j)),Color("b5a389"))
	finish()

func yongan()->void:
	begin("YongAnExterior")
	windows(10.811,2,Color("837c6c"))
	# In the second roll this panel becomes the rear wall of a real display.
	# The pavement's collision plane and the frames stay at the kerb.
	var window:=Vector3(-2.339,1.819,.181)
	begin("WindowBacking")
	brick("enamel",.0,2.025,-.218,10.829,4.347,.422,Color("8e9185"))
	box("walnut",window,Vector3(5.386,2.368,.184),DEEP)
	plane("wet_shop",window+Z*.099,X*5.212,Y*2.208)
	finish()
	brick("tile",.0,.372,.047,10.833,.747,.312,Color("346056"))
	brick("iron",.0,.071,.081,10.83,.162,.382,INSET)
	mark("street_glass",window+Z*.165,1.331,2.334)
	trim("walnut",window+Z*.141,5.298,2.332,.095,.117,Color("54493c"))
	for j in 5:
		box("walnut",window+Vector3((j-2.)*.873,.0,.151),Vector3(.042,2.273,.078),DARK)
	for h in [1.159,2.333]:
		brick("walnut",-2.336,h,.33,5.251,.046,.078,DARK)
	brick("lime",-2.329,.641,.229,5.546,.124,.552,OLD_CONCRETE)
	for j in 6:
		var x:float=-4.491+j*.853
		var p:=Vector3(x,1.509,.371)
		if j==3:
			continue
		var size:=Vector3(.336,.41,.037)
		box("walnut",p,size,DARK)
		plane("crowd",p+Z*.022,X*.294,Y*.36,Color("978973"),photo_uv([1,3,7,5,9,14][j]))
	brick("inside",2.392,1.427,.012,2.421,2.872,.051)
	for x in [.876,3.903]:
		brick("walnut",x,1.491,.132,.736,2.986,.296,GREEN_PAINT)
		brick("glass",x,1.764,.292,.597,2.024,.033)
		for j in 5:
			brick("iron",x+(j-2)*.123,1.774,.332,.021,2.067,.031,BLACK)
		for j in 3:
			brick("iron",x,1.09+j*.667,.337,.624,.033,.032,GUTTER)
	begin("street_shutter",Vector3(2.392,.0,.123))
	steel_door(2.336,2.894,Color("7f857a"))
	brick("iron",0.,1.296,.081,.44,.17,.098,PATINA)
	ring("chrome",Vector3(.043,1.283,.173),Z,.069,.013)
	roundbox("brass",Vector3(.043,1.196,.182),Vector3(.171,.137,.061),.013,WARM)
	disc("black",Vector3(.043,1.196,.218),Z,.016)
	poster("closed",Vector3(.092,1.778,.107),.654,.307,Vector3(.0,.0,-.102))
	finish()
	mark("street_gate",DOOR_CENTER,.978,2.562)
	for x in [1.164,3.616]:
		brick("walnut",x,1.487,.245,.144,3.02,.206,Color("5c3722"))
		brick("brass",x,1.487,.354,.021,3.,.034,PATINA)
	brick("walnut",.0,3.606,.122,10.658,1.273,.345,DARK)
	poster("alley_front",Vector3(.0,3.608,.301),6.461,1.259)
	for signum:float in [-1.,1.]:
		brick("iron",signum*4.296,3.611,.291,1.95,1.23,.109,Color("334942"))
		for j in 5:
			brick("brass",signum*4.296,3.61+(j-2)*.092,.357,1.569,.031,.029,Color("b09362"))
		brick("lamp",signum*1.984,4.132,.644,1.137,.058,.071)
		lamp("front_"+str(int(signum)),Vector3(signum*1.986,4.076,.689),Color("ffd296"),1.399,3.41,false,Vector3(signum*1.45,3.375,.319),61.,.248)
		tube("iron",Vector3(signum*1.975,4.251,.11),Vector3(signum*1.975,4.18,.665),.028,GUTTER)
	marquee(10.79,3.042,1.184,Color("123c35"))
	lightbox("alley_neon",Vector3(-4.851,3.293,.231),.796,2.759,Color("ff3717"),3.739,"studio")
	lightbox("neon2",Vector3(4.883,3.336,.298),.641,1.85,Color("ff7130"),2.276,"copy")
	poster("alley_address",Vector3(4.567,2.294,.184),.472,.359)
	poster("alley_notice",Vector3(4.625,1.491,.181),.563,.767,Vector3(.0,.0,-.04))
	mark("street_notice",Vector3(4.625,1.491,.195),.351,1.938)
	var sign_pos:=Vector3(.834,2.472,.423)
	brick("iron",.834,2.472,.361,.525,.381,.086,INK)
	poster("neon",sign_pos,.354,.863)
	lib.get_mat("@neon").set_shader_parameter("self_lit",2.236)
	brick("ice",2.389,2.839,.749,1.339,.048,.068)
	lamp("front_gate",Vector3(2.491,2.759,.729),Color("e1d4a1"),4.83,5.01,true,Vector3(2.249,.75,.879),51.,.667)
	lamp("display",Vector3(-1.698,1.666,.672),Color("d58645"),1.55,4.096,false)
	lamp("entrance",Vector3(.689,2.361,1.014),Color("ff2b12"),1.874,3.244,false,null,45.,1.021)
	finish()

func environment_props()->void:
	begin("NorthBridge")
	pole(Vector3(-6.01,.0,1.324),1.,true,0)
	pole(Vector3(8.793,.0,1.324),1.,true,1)
	pole(Vector3(1.189,.0,6.789),-1.,true,2)
	pole(Vector3(-12.798,.0,6.864),-1.,false,3)
	for row in [[-18.,-6.01],[-6.01,8.793],[8.793,18.]]:
		for j in 8:
			var z:float=1.324+[-1.,-.56,.56,1.][j%4]
			var height:=5.632 if j<4 else 6.981
			sag(Vector3(row[0],height,z),Vector3(row[1],height,z),.49+.079*(j%4),.016,"rubber",WHITE,18)
	for j in 16:
		var xx:=chance(-14.,15.)
		var yy:=chance(4.36,7.23)
		sag(Vector3(xx,yy,.076),Vector3(xx+chance(-7.,7.),yy+chance(-.26,.18),8.31),chance(.43,1.143),chance(.007,.027),"rubber",WHITE,15)
	for j in 5:
		var y:=chance(4.91,5.33)
		sag(Vector3(-12.798,y,6.864),Vector3(1.189,y,6.796),chance(.478,.916),.009,"rubber")
		sag(Vector3(1.189,y,6.796),Vector3(18.,y,6.591),chance(.749,1.317),.013,"rubber")
	for idx in 2:
		var side:float=1. if idx==0 else -1.
		var xx:=side*12.419
		begin("Detour"+str(idx))
		for j in 3:
			barricade(Vector3(xx+side*.523*(j%2),0.,1.31+j*2.876),-side*TAU_4)
		finish()
		for j in 6:
			var x:float=chance(17.,31.)*side
			var h:=chance(8.,24.)
			var z:=chance(-2.,12.)
			var w:=chance(3.,9.)
			brick("skyline",x,h*.5,z,5.,h,w,TARMAC)
			for level in int(h/2.7):
				for col in 4:
					if chance()>.44:
						plane("cold_window" if chance()>.35 else "night_window",Vector3(x-2.51*side,1.632+2.7*level,z+(col-1.5)*w/4.),Z*side*.581,Y*1.036,Color("8e8176"))
		lamp("endlight"+str(idx),Vector3(14.513*side,4.112,3.257),Color("68b8cb"),7.695,9.143,false,null,45.,1.58)
	begin("Parasol")
	umbrella(PARASOL,-.117)
	finish()
	block(Vector3(-3.043,.369,1.037),Vector3(.796,.741,.726))
	for point in [Vector3(10.,.0,.683),Vector3(-6.65,.0,.877),Vector3(-3.2,.0,7.675),Vector3(2.446,.0,7.714),Vector3(5.23,.0,.711)]:
		begin("Discarded_"+str(roundi(point.x*100.)),point)
		for j in 4:
			var p:=Vector3(chance(-.455,.455),.218,chance(-.178,.178))
			ell("rubber",p,Vector3(.21,.255,.252),Color("babbbb"),11,6)
			ell("rubber",p+Y*.257,Vector3(.074,.087,.071))
		for j in 2:
			push(Vector3(-.176,.268+.416*j,.0),.147*float(j))
			brick("walnut",0.,0.,0.,.612,.417,.401,Color("906341"))
			for k in [-1.,1.]:
				brick("iron",k*.259,.0,.0,.036,.421,.413,OXIDE)
				brick("walnut",0.,k*.164,.0,.617,.071,.437,DARK)
			pop()
		block(Vector3(.0,.384,0.),Vector3(1.201,.767,.763))
		finish()
	for xx:float in [-8.334,-3.811,4.623]:
		var pos:=Vector3(xx,2.329,7.727)
		sag(pos+Y*.297,pos+Y*.594+Z*.46,.134)
		var lantern:=begin("Lantern"+str(hanging_lights.size()),pos+Y*.36)
		ell("lantern",V-Y*.337,Vector3(.268,.35,.267),CLOTH,16,10)
		for k in 9:
			var ang:float=(k-4.)*.26
			ring("iron",V-Y*(.337+.35*sin(ang)),Y,.267*cos(ang),.005,INK,15,4)
		cylinder("brass",Y*-.672,.105,.069,PATINA,12)
		for k in 8:
			tube("silk",Vector3(.02*cos(k),-.681,.02*sin(k)),Vector3(.026*cos(k),-.932,.026*sin(k)),.011,CLOTH,4)
		finish()
		hanging_lights.append(lantern)
		lamp("lantern"+str(hanging_lights.size()),pos-Z*.324,Color("ff4123"),1.673,3.78,false)
	finish()

func telephone_booth()->void:
	begin("StreetPhone",KIOSK,PI)
	var shell:=Color("43716e")
	var lip:=Color("afc2aa")
	var body:=Color("3b7b59")
	# Enamel rain hood, bolted support, a separate lifting handset and metal cord.
	roundbox("iron",Vector3(.0,.041,.015),Vector3(.53,.082,.455),.044,GUTTER)
	brick("iron",.0,.632,.0,.199,1.115,.162,shell)
	for s in [-1.,1.]:
		for z in [-.157,.169]:
			cylinder("chrome",Vector3(s*.212,.089,z),.024,.022,WHITE,6)
	roundbox("iron",Vector3(.0,.948,.128),Vector3(.851,.089,.642),.097,shell)
	brick("enamel",.0,1.581,-.026,.841,1.266,.061,Color("848c80"))
	for side:float in [-1.,1.]:
		var x:=side*.414
		var top:=Vector3(x,2.161,.53)
		var knee:=Vector3(x,1.412,.406)
		var bottom:=Vector3(x,1.,.153)
		brick("iron",x,1.584,.052,.036,1.189,.207,shell)
		quad("iron",bottom,knee,top,Vector3(x,2.161,.153),shell)
		quad("iron",Vector3(x,2.161,.153),top,knee,bottom,shell)
		cord("iron",[bottom,knee,top],.027,lip,9)
		beam("iron",Vector3(side*.076,.619,.03),Vector3(side*.353,.943,.102),.041,.049,TEAL)
	roundbox("iron",Vector3(.0,2.178,.211),Vector3(.913,.072,.693),.063,shell)
	brick("enamel",.0,2.104,.508,.916,.199,.051,shell)
	poster("kiosk_sign",Vector3(.0,2.106,.535),.874,.181)
	lib.get_mat("@kiosk_sign").set_shader_parameter("self_lit",1.16)
	brick("ice",.0,2.113,.259,.588,.026,.065)
	lamp("kiosk",Vector3(.014,1.966,.431),Color("aff8cb"),1.34,2.176,false,Vector3(.0,1.238,.213),53.,.26)
	roundbox("iron",Vector3(.0,1.43,.156),Vector3(.574,.749,.332),.067,body)
	roundbox("iron",Vector3(.0,1.806,.143),Vector3(.586,.037,.349),.051,body.lightened(.11))
	brick("brass",.0,1.083,.149,.477,.062,.306,PATINA)
	brick("iron",.072,1.708,.327,.336,.122,.021,INK)
	brick("enamel",.092,1.896,.227,.239,.181,.026,lip)
	poster("kiosk_card",Vector3(.092,1.896,.242),.232,.17)
	brick("inside",.048,1.715,.339,.223,.019,.011)
	brick("chrome",.054,1.694,.357,.23,.018,.042)
	brick("dot",.213,1.714,.338,.014,.021,.012)
	brick("chrome",.072,1.46,.327,.242,.284,.021)
	poster("kiosk_keys",Vector3(.072,1.46,.339),.229,.267)
	brick("iron",.128,1.212,.336,.183,.116,.056,BLACK)
	brick("chrome",.128,1.233,.364,.159,.071,.035)
	brick("black",.128,1.189,.357,.128,.016,.021)
	for j in 6:
		brick("inside",-.118,1.155+j*.015,.324,.098,.005,.005)
	for y:float in [1.246,1.626]:
		brick("chrome",-.163,y,.371,.08,.045,.141)
		brick("iron",-.163,y+.036,.427,.097,.074,.029,DARK)
	begin("Receiver",Vector3(-.166,1.436,.411))
	for signum:float in [-1.,1.]:
		var cap:=Y*(signum*.196)
		ell("bakelite",cap,Vector3(.076,.077,.062))
		tube("bakelite",cap-Z*.015,cap-Z*.08,.052,WHITE,19,.081)
		ring("rubber",cap-Z*.076,Z,.077,.008,WHITE,23)
		beam("bakelite",cap+Z*.021,cap*.617+Z*.068,.071,.051)
	roundbox("bakelite",Z*.068,Vector3(.069,.273,.063),.026)
	finish()
	begin("PhoneCable",Vector3(-.166,1.436,.411))
	var route:=PackedVector3Array()
	for j in 67:
		var t:=float(j)/66.
		route.append(Vector3(.012+.309*t-.033*sin(t*TAU),-.24-.408*sin(PI*t)-.087*t,.011+.14*sin(t*PI)-.163*smoothstep(.86,1.,t)))
	cord("chrome",route,.011,GUTTER,8)
	for j in range(1,64,2):
		ring("iron",route[j],(route[j]-route[j-1]).normalized(),.011,.002,GUTTER,9,3)
	finish()
	var inst:=MeshInstance3D.new()
	groups.StreetPhone.add_child(inst)
	inst.name="LiftedCord"
	inst.mesh=phone_wire
	inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wire_mat=lib.get_mat("cord").duplicate()
	wire_mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	block(Vector3(.0,1.081,.112),Vector3(.842,2.135,.653))
	mark("payphone",Vector3(.0,1.439,.365),.509,2.116)
	finish()

func rest_phone()->void:
	groups.PhoneCable.visible=true
	groups.Receiver.transform=Transform3D(Basis.IDENTITY,Vector3(-.166,1.436,.411))
	phone_wire.clear_surfaces()

func follow_receiver(cam:Camera3D)->void:
	groups.PhoneCable.visible=false
	var start_at:=Vector3(.152,1.11,.271)
	var end_at:Vector3=groups.Receiver.transform*Vector3(.008,-.233,.011)
	var eye:Vector3=groups.StreetPhone.to_local(cam.global_position)
	var stem:=start_at.direction_to(end_at)
	var lateral:=stem.cross(Y).normalized()
	var sag_len:=clampf(.536-start_at.distance_to(end_at)*.186,.071,.459)
	phone_wire.clear_surfaces()
	phone_wire.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,wire_mat)
	for j in 98:
		var t:=float(j)/97.
		var weight:=sin(t*PI)
		var p:=start_at.lerp(end_at,t)
		p.y-=weight*sag_len
		p.z+=weight*.212
		p+=lateral*.006*weight*sin(t*TAU*15.)
		var normal:=p.direction_to(eye)
		var tangent:=stem+Vector3(.0,-sag_len,.212)*cos(t*PI)*PI
		var side:=normal.cross(tangent).normalized()*.009
		phone_wire.surface_set_normal(normal)
		phone_wire.surface_add_vertex(p-side)
		phone_wire.surface_set_normal(normal)
		phone_wire.surface_add_vertex(p+side)
	phone_wire.surface_end()

func register_stations()->void:
	for i in STATIONS.size():
		var p:Vector3=STATIONS[i]+Y*.013
		var aim:Vector3=(SUBJECTS[i]-p)*Vector3(1.,0.,1.)
		begin("Registration"+str(i),p,atan2(-aim.x,-aim.z),16)
		ring("brass",V,Y,.362,.014,WARM,44)
		ring("lamp",V,Y,.326,.006,WHITE,44)
		for side:float in [-1.,1.]:
			brick("lamp",side*.162,.0,.0,.164,.006,.019)
			brick("lamp",.0,.0,side*.161,.019,.006,.164)
			beam("lamp",-Z*.618,X*side*.162-Z*.448,.021,.011)
		finish().visible=false

func atmosphere()->void:
	begin("Haze")
	lamp("overcast",Vector3(-2.04,9.874,3.73),Color("79b3c1"),5.15,17.3,false,Vector3(.57,.0,2.152),77.,.151)
	lamp("sheetflash",Vector3(.611,6.813,5.76),Color("c6e8ff"),.0,16.13,false,Vector3(-1.1,.0,1.176),78.,1.207)
	lamp("lane_fill",Vector3(-10.363,4.738,4.642),Color("427e9b"),2.97,8.473,false)
	lamp("dawn",Vector3(-6.227,6.428,4.891),Color("ffd1a5"),.0,22.751,false,null,60.,1.7)
	finish()

func rainfall()->void:
	weather=ShaderMaterial.new()
	weather.shader=preload("res://shaders/showers.gdshader")
	var quadmesh:=QuadMesh.new()
	quadmesh.size=Vector2.ONE
	quadmesh.material=weather
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=quadmesh
	batch.instance_count=5500
	batch.custom_aabb=AABB(Vector3(-18.,-1.,-1.),Vector3(36.,13.,12.))
	for j in batch.instance_count:
		batch.set_instance_transform(j,Transform3D(Basis.IDENTITY,Vector3(chance(-15.,15.),0.,chance(.859,7.979))))
		batch.set_instance_custom_data(j,Color(chance(),chance(.312,1.),chance(),chance()))
	rain_node=MultiMeshInstance3D.new()
	rain_node.name="Downpour"
	rain_node.multimesh=batch
	rain_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain_node.layers=16
	add_child(rain_node)

func reflection_rig()->void:
	water_view=SubViewport.new()
	water_view.name="WetPavement"
	water_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	water_view.size=Vector2i(572,322)
	water_view.own_world_3d=false
	water_view.world_3d=get_world_3d()
	water_view.positional_shadow_atlas_size=0
	water_view.gui_disable_input=true
	add_child(water_view)
	surface_cam=Camera3D.new()
	surface_cam.cull_mask=1
	surface_cam.keep_aspect=Camera3D.KEEP_HEIGHT
	water_view.add_child(surface_cam)
	surface_cam.current=true
	surface_cam.far=45.
	surface_cam.near=.047
	paving.set_shader_parameter("reflection",water_view.get_texture())
	paving.set_shader_parameter("planar",1.)

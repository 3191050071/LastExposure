extends "res://scripts/studio.gd"

var album_reels:Array[Node3D]=[]
var hall_faces:Array[Node3D]=[]
var hall_targets:PackedVector3Array=[]
var hall_frames:Array[Node3D]=[]
var hall_bad:Array[Node3D]=[]
var hall_lights:Array[Light3D]=[]
var hall_bulbs:Array[StandardMaterial3D]=[]

func archive() -> void:
	begin("Archive")
	cabinet(Vector3(-7.162,0.,-5.847),3.22,2.382,.581,5,9,TAU_4,Color("805c45"))
	cabinet(Vector3(-3.732,0.,-4.442),3.124,1.199,.571,5,4,PI,Color("836149"))
	cabinet(Vector3(-2.48,0.,-6.987),1.18,1.905,.576,2,6,-TAU_4,Color("8b6245"))
	table(Vector3(-4.597,0.,-7.043),2.272,.853,1.048,0.,Color("ba9568"),true)
	bankers_lamp(Vector3(-5.395,.855,-7.257),.289)
	paper_stack(Vector3(-5.216,.855,-6.763),6,-.274,.189,.277,"receipt")
	bookstack(Vector3(-3.84,.855,-7.266),4,.214)
	reel_deck(Vector3(-4.531,.856,-6.851),-.067)
	mark("recorder",Vector3(-4.527,1.017,-6.847),.447,2.27)
	push(Vector3(-4.599,1.965,-7.696))
	brick("walnut",0.,0.,0.,2.498,1.332,.079,Color("a47a58"))
	trim("walnut",Z*.053,2.568,1.382,.058,.041,DARK)
	plane("paper",Z*.042,X*2.45,Y*1.28,Color("786146"))
	var links:=[Vector2(-.856,.316),Vector2(-.315,-.247),Vector2(.176,.258),Vector2(.53,-.379),Vector2(1.037,.289),Vector2(-.979,-.256),Vector2(.731,.249)]
	for i in links.size():
		var loc:Vector2=links[i]
		var p:=Vector3(loc.x,loc.y,.058+i*.001)
		push(p,Vector3(0,0,chance(-.202,.229)))
		if i in [0,3]:
			poster("receipt",V,.235,.339)
		elif i==1:
			poster("card",V,.305,.358)
		else:
			plane("paper",V,X*.271,Y*.323)
			plane("distant",Z*.003,X*.235,Y*.258,WHITE,photo_uv((i*5+1)%16))
		pop()
		var x:=p+Vector3(0.,.099,.019)
		tube("paint",x,x+Z*.018,.016,Color("bf3921"),8)
		var next:Vector2=links[(i+1)%links.size()]
		if i!=4:
			tube("silk",x,Vector3(next.x,next.y+.103,.086),.005,Color("d63423"),6)
	framed("portrait_main",Vector3(-.343,.293,.074),.284,.349,-1,.019,DARK,.014)
	mark("board",Vector3(-.408,.118,.108),.728,2.967)
	pop()
	for i in 5:
		archive_box(Vector3(-7.162,2.426,-7.044+i*.607),.549,.325,.418,TAU_4)
	for j in 4:
		var at:=Vector3(-2.55-j*.72,1.239,-4.435)
		archive_box(at,.564,.295,.449,PI+chance(-.105,.088))
		if j%2==1:
			archive_box(at+Y*.31,.532,.279,.416,PI+.071)
	for i in 6:
		push(Vector3(-6.086+chance(-.116,.112),i*.264,-7.136+chance(-.148,.067)),chance(-.226,.211))
		archive_box(V,.611,.264,.486,0.)
		pop()
	block(Vector3(-6.105,.772,-7.133),Vector3(.716,1.544,.616))
	push(Vector3(-3.78,2.135,-4.125),PI)
	framed("distant",Vector3(-.283,.15,.041),.498,.66,8,.048,WOOD,.051)
	pinboard_print("calendar",Vector3(.528,-.07,.026),.441,.678,.153)
	pinboard_print("receipt",Vector3(-1.102,.0,.028),.294,.408,.067)
	pop()
	for j in 3:
		var z:=-7.444+j*.465
		paper_stack(Vector3(-6.47,.003,z),3,chance(-.57,.51),.141,.186)
	pipe_run(Vector3(-7.431,2.895,-7.647),Vector3(-2.163,2.895,-7.647),.029)
	pipe_run(Vector3(-7.372,2.982,-4.167),Vector3(-2.163,2.982,-4.167),.016)
	sag(Vector3(-7.33,3.025,-5.768),Vector3(-4.443,3.117,-6.06),.379,.012)
	ceiling_lamp(Vector3(-4.967,2.774,-5.657),.672,false,Color("455541"))
	lamp("tape_light",Vector3(-5.275,1.176,-7.113),Color("ffa247"),1.789,2.494,false,Vector3(-4.513,.797,-6.842),64.,1.061).light_specular=.25
	lamp("records_key",Vector3(-4.873,2.652,-5.796),Color("e4eab6"),1.327,4.992,true,Vector3(-4.617,1.198,-7.026),57.,.884)
	lamp("records_fill",Vector3(-6.732,1.966,-5.648),Color("719d89"),.796,2.994,false).light_specular=.12
	lamp("archive_back",Vector3(-3.63,2.543,-4.83),Color("df8554"),.431,2.767,false)
	brick("rubber",-6.22,2.667,-4.156,.436,.126,.138)
	brick("red",-6.22,2.669,-4.233,.313,.055,.035)
	lamp("secret",Vector3(-6.208,2.546,-4.459),Color("ff2716"),.838,1.799,false)
	finish()

func archive_box(p:Vector3,w:float,h:float,d:float,rot:float) -> void:
	push(p,rot)
	var tint:=Color("ae8d60").lerp(Color("d0be91"),chance())
	brick("paper",0.,h*.5,0.,w,h-.006,d,tint)
	brick("paper",0.,h-.035,0.,w+.018,.069,d+.019,tint.darkened(.118))
	brick("leather",0.,h*.47,d*.5,.23,.105,.014,Color("856544"))
	brick("paper",0.,h*.47,d*.5+.01,.213,.088,.007,Color("e1cfac"))
	for j in 7:
		brick("paint",(j-3)*.021,h*.476,d*.5+.015,.012,chance(.009,.035),.002,INK)
	for s:float in [-1.,1.]:
		brick("linen",w*.381*s,h*.5,0.,.02,h+.006,d+.022,Color("a87754"))
	pop()

func reel_deck(p:Vector3,rot:=0.) -> void:
	push(p,rot)
	roundbox("walnut",Vector3(0.,.072,0.),Vector3(.734,.145,.422),.031,Color("b28862"))
	begin("transport",Vector3(0.,.127,0.),Vector3(.132,0.,0.))
	roundbox("iron",V,Vector3(.693,.059,.391),.024,Color("afa894"))
	roundbox("bakelite",Vector3(0.,.033,.131),Vector3(.65,.018,.111),.01,Color("57514a"))
	var face_up:=Vector3(-TAU_4,0.,0.)
	for j:float in [-1.,1.]:
		for k:float in [-1.,1.]:
			var screw:=Vector3(.312*j,.032,.166*k)
			cylinder("brass",screw,.006,.009,WARM,9)
			beam("black",screw+Vector3(-.004,.005,-.003),screw+Vector3(.004,.005,.003),.001,.001)
	for i in 2:
		var arm:=begin("reel_"+str(i),Vector3((i-.5)*.334,.048,-.055))
		cylinder("bakelite",V,.139,.035,WHITE,57)
		cylinder("iron",Y*.021,.135,.009,Color("e0dbbe"),55)
		ring("chrome",Y*.025,Y,.134,.003,WHITE,57,5)
		ring("chrome",Y*.025,Y,.048,.002,WHITE,41,5)
		cylinder("brass",Y*.029,.045,.012,WARM,32)
		disc("@hub"+str(i),Y*.0355,Y,.043,WHITE,39)
		cylinder("chrome",Y*.049,.016,.027,WHITE,22)
		cylinder("bakelite",Y*.064,.011,.005,WHITE)
		for j in 3:
			push(V,TAU*j/3.)
			roundbox("rubber",Vector3(0.,.028,.086),Vector3(.062,.006,.07),.023,WHITE)
			for k in 5:
				var radius:=.072+k*.0087
				var c:=Color("59412f") if k<3 else Color("483529")
				beam("leather",Vector3(-.023,.031,radius),Vector3(.023,.031,radius),.00183,.0013,c)
			disc("chrome",Vector3(.043,.026,.048),Y,.005,WHITE,8)
			brick("brass",.0,.067,.013,.0044,.003,.017,WARM)
			pop()
		album_reels.append(arm)
		finish()
	# Tape, pinch rollers and interchangeable label on the erase head.
	for s:float in [-1.,1.]:
		var roller:=Vector3(.088*s,.055,.063)
		cylinder("chrome",roller,.016,.044,WHITE)
		cylinder("rubber",roller,.019,.027,WHITE)
		cylinder("brass",roller+Y*.023,.008,.006,WARM)
		beam("leather",Vector3(s*.211,.054,.071),roller+Z*.018,.002,.016,Color("74402a"))
		beam("leather",roller+Z*.019,Vector3(.0,.054,.082),.002,.016,Color("74402a"))
	roundbox("bakelite",Vector3(0.,.065,.036),Vector3(.135,.069,.079),.009)
	poster("tape",Vector3(.001,.101,.035),.11,.059,face_up)
	var reverse_side:=begin("deck_reverse",Vector3(.001,.1017,.035))
	poster("tape_b",V,.11,.059,face_up)
	finish()
	reverse_side.visible=false
	for j in 5:
		begin("deck_key_"+str(j),Vector3(-.207+j*.05,.056,.141))
		roundbox("paint",V,Vector3(.044,.033,.061),.005,Color("a83019") if j==1 else Color("dbc89b"))
		for k in 3:
			brick("bakelite",.0,.016,.008+k*.005,.03,.004,.0018,Color("998771"))
		finish()
	poster("deck_type",Vector3(-.107,.043,.093),.252,.027,face_up)
	var meter:=Vector3(.073,.051,.134)
	roundbox("iron",meter,Vector3(.097,.026,.069),.008,Color("bba689"))
	poster("vumeter",meter+Y*.014,.088,.056,face_up)
	begin("deck_needle",meter+Y*.016+Z*.021)
	beam("wine",V,-Z*.041,.0015,.0017)
	cylinder("bakelite",V,.005,.004)
	finish()
	groups.deck_needle.rotation.y=.82
	for j in 2:
		var knob:=Vector3(.184+j*.088,.062,.133)
		cylinder("bakelite",knob,.032,.052,WHITE,27)
		cylinder("chrome",knob+Y*.029,.029,.008,WHITE,27)
		ring("chrome",knob-Y*.018,Y,.036,.002,WHITE,29,5)
		push(knob,1.03-.54*j)
		brick("black",.0,.033,-.019,.003,.003,.017)
		pop()
		for k in 13:
			push(knob,k*.357-2.143)
			brick("paint",.0,-.018,-.041,.0016,.0013,.005,WARM)
			pop()
	cylinder("brass",Vector3(-.286,.046,.127),.015,.012)
	cylinder("dot",Vector3(-.286,.054,.127),.009,.006)
	finish()
	pop()

func reel_motion(active:bool,level:float,winding:=false)->void:
	var sink:=.011
	for id in [2,3,4]:
		var pressed:bool=id==(4 if winding else (3 if active else 2))
		var button:Node3D=groups["deck_key_"+str(id)]
		var expected:=.056-(sink if pressed else .0)
		if not is_equal_approx(button.position.y,expected):button.position.y=expected
	var reading:=lerpf(.852,-.81,clampf(level,0.,1.))
	if not is_equal_approx(groups.deck_needle.rotation.y,reading):groups.deck_needle.rotation.y=reading

func passage() -> void:
	begin("Passage")
	for i in 4:
		var x:=8.057+i*2.74
		for j in 2:
			var v:=Vector3(x,1.687,-4.79 if j==0 else -2.41)
			var idx:=i*2+j
			push(v,0. if j==0 else PI)
			brick("walnut",0.,0.,.014,1.562,1.735,.048,DARK)
			trim("walnut",Z*.062,1.599,1.779,.063,.108,WOOD)
			trim("brass",Z*.119,1.533,1.708,.019,.012,PATINA)
			framed("distant",Vector3(.49,.453,.059),.219,.264,(idx*6+3)%16,.021,WOOD,.017)
			framed("distant",Vector3(.49,.026,.059),.272,.309,(idx*3+1)%16,.023,WOOD,.016)
			framed("distant",Vector3(.49,-.425,.059),.199,.269,(idx*7+9)%16,.017,DARK,.022)
			var frame:=begin("memory_"+str(idx),Vector3(-.189,.016,.051))
			framed("distant",V,.712,.94,(idx+5)%16,.057,Color("b4835e"),.078)
			hall_frames.append(frame)
			hall_targets.append(frame.to_global(Vector3(0.,.012,.07)))
			finish()
			var bless:=begin("bloom_"+str(idx),Vector3(-.189,.016,.104),0.,2)
			plane("portrait_echo",V,X*.715,Y*.943)
			jasmine(Vector3(.202,.037,.047),.097)
			hall_faces.append(bless)
			finish()
			bless.visible=false
			var imp:=begin("false_"+str(idx),Vector3(-.189,.016,.104),0.,2)
			plane("ghost_face",V,X*.715,Y*.943)
			hall_bad.append(imp)
			finish()
			imp.visible=false
			brick("brass",-.193,-.694,.106,.433,.068,.021,PATINA)
			for k in idx+1:
				brick("paint",-.193+.039*(k-idx*.5),-.694,.119,.011,.033,.006,Color("ded6af"))
			pop()
		var lamp_pos:=Vector3(x,2.683,-3.603)
		# Each filament can cool independently without dimming other rooms.
		var key:="pass_bulb"+str(i)
		var bulb:StandardMaterial3D=lib.cache["bulb" if i%2==0 else "porcelain"].duplicate()
		bulb.resource_name=key
		bulb.set_meta("idle",bulb.albedo_color)
		bulb.set_meta("output",bulb.emission_energy_multiplier if bulb.emission_enabled else .0)
		bulb.set_meta("emitter",bulb.emission)
		lib.cache[key]=bulb
		hall_bulbs.append(bulb)
		ceiling_lamp(lamp_pos,.749,true,Color("393b31"),key)
		var glow:=lamp("pass_"+str(i),lamp_pos-Y*.138,Color("ffc397") if i%2==0 else Color("7fbbbe"),1.519 if i%2==0 else .971,3.882,i%2==0,null,45.,1.706)
		hall_lights.append(glow)
		for k in 4:
			var q:=Vector3(chance(-.507,.51)+x,.007+k*.002,chance(-4.412,-2.598))
			push(q,chance(-.76,.674))
			plane("paper",V,X*.171,-Z*.192,Color("beae8c"))
			plane("distant",Y*.001,X*.148,-Z*.165,WHITE,photo_uv((k*4+i)%16))
			pop()
		sag(Vector3(x-1.22,2.708,-4.654),Vector3(x+1.199,2.708,-4.654),chance(.125,.497),.008)
	lamp("hall_end",Vector3(17.971,2.461,-3.608),Color("e93f23"),1.792,3.331,false,null,45.,1.737)
	lamp("hall_start",Vector3(5.867,2.461,-3.608),Color("87a7ad"),.734,2.868,false)
	push(Vector3(18.6,0.,-3.6),-TAU_4)
	brick("iron",0.,2.615,.148,.493,.119,.151)
	brick("red",0.,2.617,.231,.462,.078,.032)
	pinboard_print("hall",Vector3(-.979,1.608,.122),.251,.754)
	pop()
	finish()

func jasmine(p:Vector3,r:float)->void:
	for j in 2:
		for k in 6:
			var a:=TAU*(k+j*.51)/6.
			var rad:=r*(.615-.264*j)
			push(p+Vector3(rad*cos(a),rad*sin(a),.016*j),Vector3(.096,.174,a))
			ell("jasmine",V,Vector3(.39,.246,.168)*r,WHITE,8,5)
			pop()
	ell("bulb",p+Z*.036,Vector3(r*.177,r*.177,r*.12),WARM,7,4)

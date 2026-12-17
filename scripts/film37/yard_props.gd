extends "res://scripts/film37/ward_props.gd"
## The four objects can be recognised by their outlines in the lit windows.
## The panes are numbered here only to keep the keypad and scenery in sync.
const SPACING=2.911
const STEP_Y=2.516
const FRAME_Z=-5.849
const OBJECTS={2:"风车",4:"鸟笼",8:"金鱼",6:"绿上衣"}
const PINE=Color("436056")
const STEEL=Color("3e4845")
const RUSTED=Color("8c4930")
const SHELL=Color("75786b")
const APPLE=Color("ba261c")

static func pane_center(n:int)->Vector3:
	return Vector3(((n-1)%3-1)*SPACING,1.511+floorf((9-n)/3.)*STEP_Y,FRAME_Z)

func pinwheel()->void:
	beam("walnut",Vector3(.146,-.82,-.041),-Z*.04,.035,.04,WOOD)
	begin("Spinner")
	for i in 4:
		push(V,Vector3(.0,.0,i*TAU_4))
		var s:Color=APPLE if i%2==0 else Color("c9471d")
		# A cut corner is folded back and pinned to the centre. The loose
		# edge curls out towards the camera, continuous even in a close-up.
		var corner:=Vector3(.389,.411,-.022)
		var edge:=Vector3(-.009,.417,.0)
		tri("paint",V,corner,edge,s)
		tri("paint",V,edge,corner,s)
		var anchor:=V
		for j in range(1,17):
			var t:=float(j)/16.
			var fold:=sin(PI*t)
			var next:=Vector3(-.018-.168*fold,.417*(1.-t)+.042*fold,.176*fold+.057*t)
			var root:=Vector3(-.012*fold,.047*fold,.061*t)
			quad("paint",anchor,edge,next,root,s)
			quad("paint",root,next,edge,anchor,s)
			edge=next
			anchor=root
		pop()
	tube("walnut",-Z*.053,Z*.079,.031,WOOD)
	ell("brass",Z*.079,Vector3(.063,.063,.052),WARM,16)
	finish()

func cage()->void:
	tube("iron",Y*.87,Y*.504,.009,INK)
	ring("brass",Y*.473,Z,.058,.011,PATINA)
	cylinder("walnut",-Y*.388,.342,.071,DARK,30)
	for i in 18:
		var axis:=X.rotated(Y,i*TAU/18.)
		var wire:=PackedVector3Array([-Y*.365+axis*.321,Y*.119+axis*.315])
		for j in 9:
			var a:=TAU_4*j/8.
			wire.append(Y*(.119+.298*sin(a))+axis*(.315*cos(a)))
		cord("iron",wire,.008,INK,4)
	for h in [-.31,-.251,.118,.16]:
		ring("brass",Y*h,Y,.321,.011,PATINA,24,5)
	beam("walnut",Vector3(-.317,-.142,.0),Vector3(.317,-.142,.0),.026,.024,DARK)
	for j in 3:
		tube("paint",-Y*.051,Vector3(.262,-.13+.016*j,.0),.033,INK,7,.006)
	ell("silk",V-Y*.022,Vector3(.149,.108,.083),INK,15,10)
	ell("silk",Vector3(-.095,.063,.0),Vector3.ONE*.081,INK,14,10)
	tube("brass",Vector3(-.149,.073,.0),Vector3(-.226,.04,.0),.034,WARM,7,.002)
	ell("porcelain",Vector3(-.119,.091,.067),Vector3.ONE*.012)

func fishbowl()->void:
	cylinder("walnut",-Y*.711,.413,.201,DARK,28)
	var c:=-Y*.221
	for i in 2:
		ring("chrome",c+Y*(.319+.023*i),Y,.379,.015,Color("69a3a3"),38,7)
	for side:float in [-1.,1.]:
		var path:=PackedVector3Array()
		for j in 26:
			var t:=j/25.
			path.append(c+Vector3(side*(.298+.151*sin(PI*t)+.061*t),-.39+.711*t,.0))
		cord("chrome",path,.018,STEEL)
	var glass:=PackedVector3Array()
	for i in 33:
		var a:=TAU*i/32.
		glass.append(c+Vector3(.437*sin(a),.016,.411*cos(a)))
	cord("chrome",glass,.007,Color("257986"))
	ell("bowl37",c,Vector3(.427,.356,.401),WHITE,33,19)
	begin("Swimmer",c+Z*.235)
	ell("goldfish37",V,Vector3(.157,.086,.073),WHITE,23,15)
	for side:float in [-1.,1.]:
		tube("goldfish37",Vector3(.094,.0,.0),Vector3(.282,.137*side,.044),.031,WHITE,11,.061)
	ell("silk",Vector3(-.082,.022,.057),Vector3.ONE*.021,BLACK,12,8)
	ell("porcelain",Vector3(-.088,.029,.071),Vector3.ONE*.007)
	finish()
	for j in 5:
		ring("chrome",c+Vector3(-.232+.05*cos(j*3.),.051+.051*j,.248),Z,.011+.0032*j,.004,WHITE,10,4)

func green_shirt()->void:
	var jade:=Color("1c7c57")
	tube("brass",Y*.879,Y*.601,.013,PATINA)
	ring("chrome",Y*.582,Z,.047,.008,PATINA)
	begin("GreenSleeve",Y*.533)
	for side:float in [-1.,1.]:
		var end:=Vector3(side*.311,-.159,.0)
		beam("walnut",V,end,.036,.047,WOOD)
		beam("silk",end+Y*.009,end+Vector3(.159*side,-.351,.0),.211,.123,jade)
		beam("linen",end+Vector3(.061*side,-.38,.0),end+Vector3(.26*side,-.307,.0),.042,.136,Color("c5ce94"))
	var rows:Array[PackedVector3Array]=[]
	for i in 13:
		var t:=i/12.
		var pts:=PackedVector3Array()
		for j in 33:
			var a:=j*TAU/32.
			var dy:=.023*sin(9.*a+.171*i)
			var w:=.079+.255*smoothstep(.0,.114,t)-.066*t
			pts.append(Vector3(w*sin(a),-.052-1.053*t+dy,cos(a)*(.069+dy)))
		rows.append(pts)
	smooth_fabric(rows,jade,Vector2(1.3,1.43))
	for i in [0,12]:cord("linen",rows[i],.008,Color("b09855"))
	for i in 6:ell("porcelain",rows[2+i*2][0]+Z*.007,Vector3(.014,.014,.009),WARM)
	finish()

func window_unit(n:int)->void:
	begin("LaundryWindow"+str(n),pane_center(n))
	var on:=OBJECTS.has(n)
	box("walnut",V,Vector3(2.154,2.037,.092),DEEP)
	plane("litpane37" if on else "glass",Z*.049,X*2.024,Y*1.891)
	if n==5:
		begin("FifthPane")
		plane("fifth37",Z*.064,X*1.993,Y*1.881)
		begin("LooseReceiver",Vector3(.0,.843,.435))
		for i in 18:
			tube("cord",Vector3(.027*cos(i*2.),-i*.034,.027*sin(i*2.)),Vector3(.027*cos((i+1)*2.),-(i+1)*.034,.027*sin((i+1)*2.)),.012,INK,7)
		push(-Y*.672,Vector3(-.217,.46,.217))
		for side:float in [-1.,1.]:
			var p:=-Y*(.313+.297*side)
			tube("bakelite",p,p+X*.154,.101,WHITE,18,.14)
			ell("bakelite",p,Vector3(.107,.12,.101))
			ring("rubber",p+X*.133,X,.132,.017,WHITE,18)
			beam("bakelite",p,-Y*.313-X*.069,.085,.104)
		pop()
		finish()
		finish()
	for side:float in [-1.,1.]:
		box("walnut",Vector3(side*.986,.0,.319),Vector3(.074,1.96,.552),PINE)
		box("walnut",Vector3(.0,.948*side,.319),Vector3(2.017,.078,.552),PINE)
		box("walnut",Vector3(side*.713,.0,.553),Vector3(.049,1.864,.054),PINE)
		box("iron",Vector3(side*.858,.0,.55),Vector3(.025,1.884,.027),STEEL)
	box("lime",Vector3(.0,-.884,.446),Vector3(2.223,.111,.879),SHELL)
	box("walnut",Vector3(.0,.663,.569),Vector3(2.015,.042,.051),PINE)
	for j in 6:box("iron",Vector3((j-2.5)*.284,.783,.549),Vector3(.018,.229,.025),STEEL)
	if not on and n!=5:
		for k in 12:
			var x:=(k-5.5)*.159
			var tint:=Color("60493b") if n%4==1 else Color("475f57")
			tube("linen",Vector3(x,-.824,.243),Vector3(x,.945,.264),.127,tint,9,.082)
		if n in [3,7]:
			beam("walnut",Vector3(-.88,-.65,.632),Vector3(.96,.612,.602),.137,.043,DARK)
			beam("walnut",Vector3(.971,-.734,.639),Vector3(-.87,.52,.626),.136,.038,DARK)
	push(Z*.435)
	match n:
		2:pinwheel()
		4:cage()
		8:fishbowl()
		6:green_shirt()
	pop()
	if on:
		lamp("shade"+str(n),Vector3(.119,.17,.931),Color("ffe1b2"),.657,1.738,false,null,42.,.29)
	finish()

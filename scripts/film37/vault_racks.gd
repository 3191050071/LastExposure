extends "res://scripts/film37/ward_props.gd"
## Painted mobile shelving, drawer wheels, film cans and the watchman's desk.
const FILE_COLORS=[Color("8b673e"),Color("b48852"),Color("a46b42"),Color("654c33"),Color("887344"),Color("3e534d"),Color("654132")]
const STEEL=Color("445755")
const PUTTY=Color("84836b")
const ENDS=Color("303b36")
const SEAL=Color("7e251c")
const BUFF=Color("ccb780")

func rack(num:int,origin:Vector3,width:float,height:float,depth:float,angle:float)->void:
	begin("Bank"+str(num),origin,angle)
	var w:=width*.5
	var z:=depth*.5
	shadow(V,width+.282,depth+.21,.92)
	block(Y*(height*.5),Vector3(width,height,depth))
	brick("iron",.0,.095,.0,width+.023,.184,depth+.021,ENDS)
	brick("iron",.0,height*.5,.0,width-.036,height-.054,.066,STEEL)
	brick("enamel",.0,height,.0,width+.038,.063,depth+.04,PUTTY)
	for sign_x:float in [-1.,1.]:
		var x:=sign_x*(w-.042)
		brick("iron",x,height*.5,.0,.084,height,depth,PUTTY)
		push(Vector3(x+sign_x*.048,.0,.0),sign_x*TAU_4)
		brick("enamel",.0,height*.5,.0,depth-.066,height-.162,.024,STEEL)
		trim("chrome",Y*(height*.5)+Z*.015,depth-.131,height-.246,.017,.018,DULL)
		panel_sign(Vector3(.0,height-.434,.041),0.,"%02d"%num,depth*.671,.317,MILK,DEEP)
		text3d("%d — %d"%[1971+num*3,1973+num*3],Vector3(.0,height-.715,.023),.064,BUFF)
		var axle:=Vector3(0.,1.066,.05)
		disc("iron",axle,Z,.231,ENDS,24)
		ring("chrome",axle+Z*.016,Z,.187,.014,DULL,24,5)
		for i in 3:
			var v:=Vector3.UP.rotated(Z,(num*.712)+i*TAU/3.)
			tube("chrome",axle+Z*.031,axle+v*.192+Z*.017,.013,DULL)
			if i==0:
				tube("bakelite",axle+v*.18,axle+v*.18+Z*.111,.027)
		disc("brass",axle+Z*.033,Z,.058,PATINA)
		for i in 5:
			brick("inside",.0,.372+.041*i,.021,depth*.467,.012,.007)
		pop()
	var count:=6
	var pitch:=(height-.189)/count
	for row in count+1:
		var y:=.185+pitch*row
		brick("iron",.0,y,.0,width,.031,depth,PUTTY)
		if row==count:continue
		for side:float in [-1.,1.]:
			var pos:=-w+.096
			var j:=0
			while pos<w-.28:
				var a:=minf(chance(.181,.471),w-.086-pos)
				if a<.096:break
				var h:=pitch*chance(.684,.922)
				var d:=z*chance(.54,.838)
				var x:=pos+a*.5
				var c:Color=FILE_COLORS[rng.randi_range(0,FILE_COLORS.size()-1)]
				if rng.randf()>.06:
					var at:=Vector3(x,y+.019,side*(z-.037-.5*d+chance(-.047,.039)))
					push(at,chance(-.081,.081)+(PI if side<0 else .0))
					if (num+row+2*j)%13==0 and a>.235:
						var n:=3 if (num+j)%2==0 else 4
						for k in n:
							var base:=Y*(.036+.07*k)
							cylinder("iron",base,a*.419,.068,STEEL,10)
							cylinder("chrome",base+Y*.026,a*.437,.009,DULL,10)
					else:
						brick("paper",.0,h*.5,.0,a-.014,h,d,c)
						brick("paper",.0,h-.043,d*.5,a-.012,.074,.009,c.lightened(.076))
						brick("paper",.0,h*.478,d*.5+.001,a*.653,.087,.005,BUFF)
						brick("paint",-.016,h*.526,d*.5+.004,a*.379,.009,.003,INK)
						if (j+row+num)%4==0:
							brick("paint",.0,h*.32,d*.5+.006,a*.86,.021,.004,SEAL)
						if (row+j+num)%3==0:disc("inside",Y*(h*.188)+Z*(d*.5+.006),Z,.018,WHITE,7)
					pop()
				j+=1
				pos+=a+.009
	for j in 3:
		var x:=lerpf(-w+.061,w-.061,j*.5)
		for s:float in [-1.,1.]:
			brick("iron",x,height*.50,s*z,.052,height,.058,PUTTY)
			for m in 12:
				brick("black",x,.292+.18*m,s*(z+.03),.021,.028,.006)
	finish()

func locker(x:float,z:float,angle:float,n:int)->void:
	push(Vector3(x,.0,z),angle)
	brick("iron",.0,1.113,.0,.682,2.211,.522,PUTTY,true)
	brick("enamel",.0,1.124,.273,.627,2.107,.027,STEEL)
	for j in 6:brick("inside",.0,1.714+j*.06,.291,.433,.019,.012)
	brick("paper",.0,1.528,.292,.214,.092,.003,BUFF)
	text3d("乙  %02d"%n,Vector3(.0,1.525,.299),.057,INK)
	brick("iron",-.187,1.041,.324,.053,.199,.06,DEEP)
	disc("brass",Vector3(-.191,1.264,.332),Z,.037,WARM)
	pop()

func film_chain(a:Vector3,b:Vector3,n:int)->void:
	sag(a,b,.186,.007,"cord",DARK,24)
	for j in n:
		var r:=.058+.884*(j/float(n-1))
		var p:=a.lerp(b,r)-Y*.186*sin(r*PI)
		push(p,Vector3(.048,chance(-.387,.382),chance(-.091,.091)))
		brick("walnut",.0,.0,.0,.027,.089,.026,WOOD)
		var amount:=rng.randi_range(2,5)
		for k in amount:
			var y:=-.113-.177*k
			brick("inside",.0,y,.0,.159,.185,.005)
			for s:float in [-1.,1.]:
				push(Vector3(.0,y,.0),PI if s<0 else .0)
				plane("distant",Z*.004,X*.128,Y*.151,Color("c2af94"),photo_uv((j*2+k)%16))
				pop()
				for y2 in 4:
					brick("paint",s*.073,y-.062+.042*y2,.004,.009,.014,.003,BUFF)
		pop()

func ring_clock(p:Vector3)->void:
	push(p,Vector3(-.096,-.123,.0))
	var pigment:=Color("a42518")
	var glass:=Color("e3d2ae")
	tube("enamel",Z*(-.075),Z*.072,.179,pigment,36)
	disc("paint",Z*.073,Z,.163,glass,40)
	ring("brass",Z*.074,Z,.16,.013,WARM,36,6)
	for i in 60:
		var radius:=Y.rotated(Z,i*TAU/60.)
		beam("paint",Z*.074+radius*.141,Z*.074+radius*(.123 if i%5==0 else .134),.004,.004,INK)
	for hand in [[-PI*.5,.128],[PI*.624,.085]]:
		beam("paint",Z*.077,Y.rotated(Z,hand[0])*hand[1]+Z*.077,.007,.005,DEEP)
	disc("brass",Z*.081,Z,.013,PATINA)
	for s:float in [-1.,1.]:
		var arm:=Vector3(s*.112,.153,.0)
		tube("chrome",arm*.654,arm*1.214,.008,DULL)
		tube("chrome",Y*-.103+X*.064*s,Y*(-.213)+X*.123*s,.01,DULL)
		ell("enamel",arm*1.17,Vector3(.078,.058,.065),pigment)
		ell("brass",arm*1.507,Vector3.ONE*.017,WARM,8,5)
	ring("brass",Y*.212,Z,.059,.006,WARM)
	tube("brass",Y*.17,Y*.239,.007,WARM)
	brick("chrome",.0,.234,.0,.085,.037,.045)
	pop()

func tripod(p:Vector3,dir:float)->void:
	push(p,dir)
	for j in 3:
		var axis:=Z.rotated(Y,j*TAU/3.)
		var end:=axis*.344+Y*.022
		tube("chrome",Y*1.062,end,.033,DULL,9,.022)
		beam("walnut",Y*1.071,end.lerp(Y*1.071,.314),.079,.058,WOOD)
		tube("chrome",Y*.48,end.lerp(Y*1.071,.337),.014,DULL)
		ell("rubber",end,Vector3(.044,.025,.044))
	cylinder("iron",Y*.728,.046,.855,DEEP)
	cylinder("chrome",Y*1.141,.147,.057,DULL)
	brick("walnut",.0,1.231,.0,.411,.142,.293,WOOD)
	camera_prop(Y*1.415,0.,"TimerBody",2.24)
	brick("iron",.0,1.623,.0,.057,.199,.047,DEEP)
	var head:=Vector3(.0,1.746,.0)
	ell("iron",head,Vector3(.171,.171,.103),DULL)
	disc("chrome",head+Z*.072,Z,.148,WHITE,32)
	ell("ice",head+Z*.081,Vector3(.042,.042,.033))
	brick("red",.0,1.468,-.084,.037,.021,.014)
	block(Y*.766,Vector3(.611,1.562,.596))
	pop()

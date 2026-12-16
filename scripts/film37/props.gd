extends "res://scripts/props.gd"
## Threaded shutter release and the two registration pins on the print easel.
const TABLE=Vector3(-2.877,.981,-3.385)
const TIMER=Vector3(-2.861,.984,-3.306)

func release_unit()->void:
	begin("timer",TIMER,.283)
	cylinder("brass",Y*.056,.063,.11,PATINA,36)
	cylinder("bakelite",Y*.055,.064,.078,WHITE,36)
	for row in [.009,.105]:
		ring("brass",Y*row,Y,.062,.006,WARM,42)
		for j in 72:
			push(Y*row,TAU*j/72.)
			brick("brass",0.,0.,.065,.0022,.014,.003,PATINA)
			pop()
	for j in 60:
		push(Y*.1114,TAU*j/60.)
		brick("paint",0.,0.,.05,.0011,.001,.011 if j%5==0 else .005,INK)
		if j%15==0:
			disc("paint",Z*.039+Y*.0006,Y,.0027,CLOTH,7)
		pop()
	for j in range(-8,9):
		push(Y*.064,TAU*j/26.)
		brick("brass",0.,0.,.064,.0015,.042,.0015,PATINA)
		pop()
	disc("brass",Vector3(0.,.058,.063),Z,.024,WARM,28)
	disc("paint",Vector3(0.,.058,.064),Z,.020,Color("2a211b"),28)
	for i in range(12):
		var axis:=Y.rotated(Z,TAU*i/12.)
		beam("paint",Vector3(0.,.058,.0645)+axis*.014,Vector3(0.,.058,.0645)+axis*.018,.0012,.0008,WARM)
	beam("red",Vector3(0.,.058,.065),Vector3(.007,.069,.065),.0016,.0011)
	cylinder("brass",Y*.125,.022,.033,WARM,24)
	cylinder("iron",Y*.144,.011,.012,DULL,20)
	cylinder("brass",Y*.156,.028,.016,PATINA,36)
	ring("brass",Y*.161,Y,.027,.002,WARM,32)
	beam("brass",Y*.17-X*.023,Y*.17+X*.023,.012,.016,WARM)
	tube("chrome",Vector3(.041,.045,.036),Vector3(.078,.045,.066),.01,DULL)
	sag(Vector3(.078,.045,.066),Vector3(.126,.021,.027),.019,.004,"rubber",INK,10)
	finish()

func pins()->void:
	begin("pins",TABLE)
	for side in [-1.,1.]:
		push(Vector3(.155*side,0.,.135 if side<0. else .092),.0)
		cylinder("brass",Y*.008,.014,.02,PATINA,16)
		cylinder("chrome",Y*.021,.006,.009,DULL)
		disc("paint",Y*.026,Y,.002,CLOTH,8)
		pop()
	for j in 21:
		brick("paint",-.176+.004*(j%2),.0007,-.159+j*.015,.012 if j%5==0 else .005,.001,.0014,INK)
	brick("paint",-.121,.0007,-.128,.064,.001,.002,CLOTH)
	brick("paint",-.152,.0007,-.112,.002,.001,.034,CLOTH)
	finish()

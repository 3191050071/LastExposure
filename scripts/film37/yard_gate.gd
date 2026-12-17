extends "res://scripts/film37/ward_props.gd"
## Recessed door in the surviving shutter of Hui Min laundry.
const DOOR=Vector3(-1.418,.0,8.061)
const BACK=Vector3(-1.418,.029,6.868)
const KEY=Vector3(-1.418,1.29,7.885)
const LOOK=Vector3(3.997,1.553,5.819)

func frame(library)->void:
	start(library)
	name="LaundryGate"
	begin("Painted",DOOR,PI)
	box("walnut",Y*1.316,Vector3(1.793,2.624,.163),DEEP)
	brick("inside",.0,1.244,.092,1.57,2.487,.041)
	for k in 2:
		var x:=.393*(2*k-1)
		var angle:=.038 if k==0 else -.092
		push(Vector3(x,1.241,.141),angle)
		box("planks",V,Vector3(.742,2.355,.077),Color("345649"))
		box("glass",Y*.439+Z*.053,Vector3(.625,.852,.044))
		for j in 4:
			box("iron",Vector3((j-1.5)*.133,.439,.097),Vector3(.026,.882,.035),Color("263c36"))
		brick("brass",-.641*x,-.117,.086,.043,.363,.044,PATINA)
		for h in [1.044,-.38,-1.054]:brick("walnut",.0,h,.047,.727,.098,.064,DEEP)
		pop()
	brick("lamp",.0,1.287,.102,.028,2.374,.033)
	brick("lamp",.0,.051,.133,1.57,.016,.052)
	panel_sign(Vector3(.0,2.61,.184),.0,"晾 衣 院",1.399,.324,MILK,Color("244b45"))
	poster("alley_notice",Vector3(.419,.849,.274),.382,.506,Vector3(.0,-.092,-.129))
	ceiling_lamp(Vector3(-.043,3.16,.374),.181,true,DEEP)
	lamp("gate37",Vector3(-.037,2.734,.462),Color("ffdb8c"),2.482,4.046,false,Vector3(.0,.916,.314),64.)
	mark("yard37",Vector3(.0,1.319,.212),.847,2.279)
	finish()

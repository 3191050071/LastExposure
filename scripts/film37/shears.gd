extends "res://scripts/props.gd"
## A pair of photo shears with a live hinge and a hand curled around both
## loops. It replaces only the open right palm for the duration of a chase.
const RIVET=Vector3(.0,.161,.039)
const BONE=Color("b7a486")
const BRIGHT=Color("d7d8ce")
var original:MeshInstance3D
var spread:=.0
var accent:OmniLight3D

func make(g)->void:
	name="CuttingHand"
	original=get_parent().get_node("Geometry")
	start(g.room.lib)
	begin("Grip")
	ell("linen",Vector3(.0,.059,-.003),Vector3(.049,.076,.038),BONE,14,8)
	tube("linen",Vector3(.0,-.022,.0),Vector3(.0,.051,-.007),.032,BONE,13,.044)
	for i in 4:
		var y:=.049+i*.016
		var d:float=.109-absf(i-2.)*.017
		var base:=Vector3(-.021,y,.003)
		var joint1:=Vector3(-d*.556,y+.01,.036)
		var joint2:=Vector3(-d*.367,y+.005,.069)
		var tip:=Vector3(-.004,y+.006,.047)
		crooked_finger(base,joint1,joint2,tip)
	crooked_finger(Vector3(.034,.032,.002),Vector3(.058,.068,.029),Vector3(.047,.098,.051),Vector3(.016,.094,.059))
	tube("brass",RIVET-Z*.012,RIVET+Z*.012,.014,WARM,18)
	disc("paint",RIVET+Z*.0123,Z,.009,Color("59402a"),13)
	beam("chrome",RIVET+Vector3(-.007,-.003,.013),RIVET+Vector3(.007,.003,.013),.0026,.003)
	finish()
	for i in 2:
		var side:=float(i*2-1)
		begin("Jaw"+str(i),RIVET+Z*.003*side)
		var root:=Vector3(-side*.026,-.083,.0)
		ring("brass",root,Z,.028,.006,WARM,24,7)
		ring("chrome",root,Z,.022,.0024,WHITE,24,5)
		beam("chrome",root+Y*.025,Y*.007,.016,.008)
		# The bevel is thin and pale. A broader dark spine remains legible
		# against both the lighted backdrop and the unlit hallway.
		var tip:=Vector3(side*.004,.198,.0)
		for sign_:float in [-1.,1.]:
			var a:=Vector3(.0,.0,.003*sign_)
			var b:=Vector3(side*.023,.018,.003*sign_)
			var c:=Vector3(side*.016,.14,.003*sign_)
			var d:=Vector3(.0,.154,.003*sign_)
			if sign_*side>0.:
				quad("paint",d,c,b,a,Color("89969b"))
				tri("chrome",tip,c,d,WHITE)
			else:
				quad("paint",c,d,a,b,Color("89969b"))
				tri("chrome",tip,d,c,WHITE)
		beam("jasmine",Y*.011,tip,.0027,.006,BRIGHT)
		beam("chrome",Vector3(side*.021,.016,.0),Vector3(side*.015,.138,.0),.005,.007)
		beam("chrome",Vector3(side*.015,.138,.0),tip,.004,.006)
		finish()
	accent=lamp("glint",Vector3(.062,.208,.133),Color("c7e8e9"),.0,.706,false)
	accent.light_specular=.163
	accent.light_volumetric_fog_energy=.0
	hide()

func crooked_finger(a:Vector3,b:Vector3,c:Vector3,d:Vector3)->void:
	tube("linen",a,b,.014,BONE,9,.012)
	ell("linen",b,Vector3.ONE*.012,BONE,8,4)
	tube("linen",b,c,.012,BONE,9,.01)
	ell("linen",c,Vector3.ONE*.011,BONE,8,4)
	tube("linen",c,d,.011,BONE,9,.007)
	tube("leather",d.lerp(c,.334),d,.008,Color("453536"),8,.0014)

func put_away()->void:
	hide()
	if is_instance_valid(original):original.show()
	spread=.0

func animate(g)->void:
	var actor=g.entity.main
	var audio=g.sound.pursuit
	if not audio.running or not actor.visible:
		put_away()
		return
	show()
	original.hide()
	var t:float=(g.entity.clock-audio.snip_time)*audio.blades.pitch_scale+audio.snip_at
	var stagger:float=actor.stagger
	var raise_arm:float=smoothstep(.0,.411 if g.opts.reduced else .32,t)*(1.-smoothstep(1.098,1.769,t))*(1.-stagger)
	var shut:=smoothstep(.756,.896,t)
	spread=(.054+.403*smoothstep(.049,.433,t))*(1.-shut)*(1.-stagger)
	if audio.snip_at>.0 or g.entity.stun>.0:
		raise_arm=.0
		spread=.0 if g.entity.stun>.0 else spread*.56
	groups.Jaw0.rotation.z=spread
	groups.Jaw1.rotation.z=-spread
	var sway:=sin(actor.age*5.73)
	var rest:=Vector3(-.378,1.008+.047*sway,.208+.077*sway)
	var at:=rest.lerp(Vector3(-.302,1.454-.023*shut,.394),raise_arm)
	var tilt:=Vector3(.186-.119*raise_arm,-.23+.372*raise_arm,2.916-2.697*raise_arm+.063*sway)
	var base:Basis=actor.global_basis
	actor.reach_hand(0,actor.to_global(at),base*Vector3(-.873,-.842,-.037),base*Basis.from_euler(tilt))
	accent.light_energy=.012+raise_arm*.049
	if not audio.indirect and audio.blades.playing:
		audio.blades.global_position=to_global(RIVET)

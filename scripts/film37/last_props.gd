extends "res://scripts/film37/foyer.gd"
## Three objects belonging to the last night. The bin is tucked against the
## recorder cabinet and can be found by the red pencil mark on its lid.
const TIN=Vector3(-6.052,.0,-6.413)
const SLATS=Vector3(-2.191,1.407,-1.112)
const CORNER=Vector3(-3.107,1.076,-3.106)
const BASKET=Vector3(-6.087,.687,-6.292)
const HANDLE=Vector3(-2.503,1.378,-1.095)
const BRICK=Color("973425")
const VARNISH=Color("cb9b64")
const SILVER=Color("a5bac0")
const Kits=preload("res://scripts/film37/mount.gd")

func prepare(level)->void:
	setting(level.lib)

func setting(library_ref)->void:
	name="LastNegative"
	start(library_ref)
	batch_depth=true
	if Kits.use_model(self,"enlarger"):return
	begin("Pail",TIN)
	shadow(V,.863,.773)
	tube("iron",Y*.021,Y*.693,.217,DEEP,31,.298,false)
	tube("iron",Y*.693,Y*.03,.29,INK,31,.213,false)
	disc("inside",Y*.411,Y,.251,WHITE,31)
	for y in [.059,.102,.627,.685]:
		ring("iron",Y*y,Y,.217+.118*y,.011,SILVER,31)
	for k in 16:
		var v:=Z.rotated(Y,TAU*k/16.)
		tube("iron",v*.226+Y*.109,v*.29+Y*.624,.007,LEAF_TINT,6)
	for k in 19:
		push(Vector3(chance(-.126,.126),chance(.472,.616),chance(-.131,.131)),Vector3(chance(-.916,1.),chance(-2.,2.),chance(-1.,1.)))
		var width:=chance(.092,.167)
		var height:=chance(.143,.255)
		brick("paper",.0,.0,.0,width,height,.002,WARM)
		poster("r37_emptyroom",Z*.0016,width-.012,height-.024,.0,Color("706858"))
		pop()
	begin("Marked",Vector3(.01,.631,.111),Vector3(-.163,.234,.16))
	brick("paper",.0,.0,.0,.245,.309,.003,Color("d0c2a3"))
	poster("r37_emptyroom",Z*.002,.214,.168)
	for i in 2:
		push(Z*.004,Vector3(.0,.0,.797 if i else -.803))
		brick("paint",.0,.011,.0,.013,.276,.004,BRICK)
		pop()
	text3d("0 0",Vector3(.0,.12,.003),.037,INK)
	finish()
	push(Y*.371+Z*.279,Vector3(.13,.0,.0))
	brick("paper",.0,.0,.0,.286,.164,.013,Color("dac997"))
	text3d("废 片",Z*.009,.077,BRICK)
	pop()
	mark("basket37",BASKET-TIN,.411,2.473)
	finish()
	begin("Shade",SLATS,-TAU_4)
	brick("walnut",.0,.0,.042,.842,.413,.101,DEEP)
	trim("brass",Z*.098,.811,.404,.027,.026,WARM)
	brick("paper",.0,.102,.118,.71,.113,.008,Color("e5d1a8"))
	text3d("遮 光 板     禁 止 开 启",Vector3(.0,.103,.123),.053,BRICK)
	begin("Handle",Vector3(.0,-.058,.116))
	for s:float in [-1.,1.]:tube("brass",X*s*.193,X*s*.193+Z*.132,.031,WARM)
	tube("walnut",Vector3(-.206,.0,.146),Vector3(.206,.0,.146),.036,BRICK,16)
	finish()
	mark("shade37",Z*.294,.496,2.411)
	finish()
	begin("Cartridge",CORNER,.12)
	cylinder("iron",Y*.014,.088,.034,INK,34)
	cylinder("iron",Y*.069,.055,.145,WARM,26)
	cylinder("rubber",Y*.148,.063,.023,WHITE,26)
	cylinder("brass",Y*.164,.024,.031,WARM)
	brick("paper",.0,.072,.053,.095,.084,.004,WARM)
	text3d("36",Vector3(.0,.073,.056),.047,INK)
	sag(Vector3(.01,.031,.0),Vector3(.245,.037,.101),.037,.011,"leather",INK)
	finish()
	lamp("scrap37",TIN+Vector3(.106,1.337,.348),Color("ffd995"),.527,2.313,true,BASKET,47.)
	lamp("fan37",SLATS+Vector3(-.682,.082,.0),Color("72b5da"),.423,1.986)
	lamp("sun37",SLATS+Vector3(-.163,.62,.0),Color("ffddb6"),.0,7.324,false,Vector3(-4.226,.93,-2.837),31.,1.239)
	lamp("dust37",Vector3(-4.079,1.967,-1.02),Color("d9ddbb"),.0,8.413)
	lamp("film37",CORNER+Vector3(.14,.243,.047),Color("ffbc75"),.34,1.04)
	lamp("red37",Vector3(1.706,1.631,-4.355),Color("ff8e71"),.0,3.769)

const LEAF_TINT=Color("587569")

func update(stage:String,seconds:float,branch:int,open:float)->void:
	groups.Cartridge.visible=stage=="film37"
	groups.Marked.visible=stage not in ["proof00","join37"]
	var can_choose:bool=stage!="film37"
	var pulse:=.5+.5*sin(2.671*seconds)
	fixtures.film37.light_energy=.318+.231*pulse if stage=="film37" else .0
	fixtures.red37.light_energy=.663+.103*pulse if can_choose else .031
	fixtures.scrap37.light_energy=1.614+.642*pulse if stage=="refuse37" else .27
	fixtures.fan37.light_energy=.463+.12*pulse if can_choose else .037
	fixtures.sun37.light_energy=open*6.745 if branch==1 else .0
	fixtures.dust37.light_energy=open*3.072 if branch==1 else .0
	groups.Handle.rotation.x=open*.327 if branch==1 else .0

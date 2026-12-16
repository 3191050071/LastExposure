extends "res://tests/moments.gd"
var tests:=0
func expect(ok:bool,caption:String)->void:
	tests+=1
	if not ok:
		fail+=1
		push_error("PHYSICAL "+caption)
func go()->void:
	targets=OS.get_cmdline_user_args()
	g=Game.new()
	g.testing=true
	g.sandbox="the_wall"
	root.add_child(g)
	g.opts.quality=0 if "lite" in targets else 2
	g.opts.reduced="calm" in targets
	g.apply_settings()
	g.new_session()
	g.enter_shop()
	var target:Vector3=S.TARGETS[0]
	await init(P.PORTRAIT,Vector3(1.111,.01,3.806),target)
	g.aim(true)
	await wait_for(.91)
	expect(g.focus_level>.96,"front")
	g.shutter()
	await snap("hinged",.847)
	await snap("warning",1.271)
	await wait_for(.527)
	expect(g.pieces.fired==4,"turns")
	for panel in g.room.hinges:
		expect(panel.global_basis.z.dot(Vector3.RIGHT)>.62,"back facing")
	g.player.place(Vector3(1.137,.02,5.734),target)
	await snap("turned",1.143)
	g.restore_session()
	await wait_for(.965)
	expect(g.phase==P.FIRST_BATH and g.pieces.fired==4,"restore frames")
	await snap("again")
	g.advance(P.CLOCK)
	await wait_for(.441)
	for panel in g.room.hinges:
		expect(panel.global_basis.z.dot(Vector3.RIGHT)<-.84,"return front")
	await snap("gone")
	await init(P.MIRROR,Vector3(3.084,.013,-3.637),S.HAND_PRINT)
	g.aim(true)
	await wait_for(2.721)
	g.shutter()
	await snap("glass",.306)
	expect(g.phase==P.HALL and g.pieces.bins[1].size()>6,"glass particles")
	await snap("fallen",.961)
	for bit in g.pieces.bins[1]:
		expect(bit.point.y>=bit.ground-.0001 and bit.point.y<.172,"settled")
	await init(P.SECOND_BATH,Vector3(1.617,.013,-2.063),Vector3(1.053,1.396,-4.887))
	await wait_for(1.364)
	g.cooldown=.0
	g.shutter()
	await snap("stun",.249)
	expect(g.pieces.bins[2].size()>0,"stun papers")
	g.entity.release()
	await snap("flight",.164)
	await snap("scraps",.441)
	expect(not g.entity.main.visible and not g.entity.active(),"gone")
	await wait_for(5.01)
	expect(g.pieces.asleep,"pools off")
	g.title()
	expect(g.pieces.bins.all(func(b):return b.is_empty()),"reset")
	print("PHYSICAL ",tests," checks / ",fail," failures")
	g.leave(1 if fail>0 else 0)

extends "res://scripts/film37/archives.gd"
const Vault=preload("res://scripts/film37/vault_set.gd")
const Lookout=preload("res://scripts/film37/lookout.gd")
const VAULT_OBJS={"alarm37":"拨响红闹钟","tripod37":"安装十秒发条","escape37":"推开铁门","vaultphone":"拿起值班电话"}
var cold_store
var lookout=Lookout.new()
var prep_timer:=.0
var was_cold:=false

func offsite_zone()->int:
	if in_hospital():return 0
	if in_vault():return 3
	return -1

func in_vault()->bool:return story() and stage in ["bell37","decoy","evade"]

func prepare_vault()->void:
	if not is_instance_valid(cold_store):
		cold_store=Vault.new()
		g.view.add_child(cold_store)
		cold_store.hide()

func before_start(data:Dictionary,retry:bool)->void:
	super.before_start(data,retry)
	was_cold=false
	prep_timer=.0
	if story() and in_vault():
		prepare_vault()
		prepare_sitting()
		if retry:facts.fired=false

func stop()->void:
	if is_instance_valid(cold_store):cold_store.hide()
	was_cold=false
	super.stop()

func anchor()->Array:
	match stage:
		"bell37":return [Vault.ROOT+Vault.START,Vault.ROOT+Vault.VIEW]
		"decoy":return [Vault.ROOT+Vault.DESK_STEP,Vault.ROOT+Vector3(4.18,1.469,6.224)]
		"evade":
			if facts.get("fired",false):return [Vault.ROOT+Vector3(4.177,.015,-2.363),Vault.ROOT+Vault.EXIT]
			return [Vault.ROOT+Vault.BEHIND,Vault.ROOT+Vault.CAMERA]
	return super.anchor()

func valid_place(values:Array)->bool:
	if in_vault():
		var p:=Vector3(values[0],values[1],values[2])
		if not cold_store.plan.clear(p,.21):return false
		if p.distance_to(lookout.actor.global_position)<2.47:return false
		if stage=="bell37" and p.z<Vault.ROOT.z+3.:return false
		return true
	return super.valid_place(values)

func apply_stage(instant:bool)->void:
	super.apply_stage(instant)
	if not story():return
	if in_vault():
		prepare_vault()
		cold_store.construct(g.room.lib,g.opts.quality)
		cold_store.show()
		g.room.hide()
		g.current_zone=3
		g.zone_time=.0
		if instant or not was_cold:lookout.reset(cold_store,stage,facts.get("fired",false),g.opts.assist)
		was_cold=true
	else:
		if is_instance_valid(cold_store):cold_store.hide()
		was_cold=false
	if stage=="dryrun":prepare_vault()
	if stage=="glass37":
		prepare_vault()
		cold_store.construct(g.room.lib,g.opts.quality)

func vault_unsafe()->bool:
	return in_vault() and (lookout.incited or lookout.alert>.65)

func save(feedback:=true)->void:
	if vault_unsafe():return
	super.save(feedback)

func task_targets()->Dictionary:
	if not in_vault():return super.task_targets()
	var out:Dictionary=VAULT_OBJS.duplicate()
	if stage=="evade":
		out.erase("alarm37")
		out.erase("vaultphone")
		out["tripod37"]="听听发条的声音" if not lookout.locked else "查看用过的发条"
	if not lookout.locked:out["escape37"]="检查铁门"
	return out

func goal_point()->Vector3:
	if in_vault():
		if stage=="evade" and not lookout.locked:return Vault.ROOT+Vault.BEHIND
		return Vault.ROOT+({"bell37":Vault.ALARM,"decoy":Vault.CAMERA,"evade":Vault.EXIT}[stage] as Vector3)
	return super.goal_point()

func point(id:String)->Dictionary:
	if in_vault():return cold_store.interactive.get(id,{})
	return super.point(id)

func activate(id:String)->void:
	if stage=="glass37" and id=="mirror":
		g.player.place(Vault.ROOT+Vault.START,Vault.ROOT+Vault.VIEW)
		g.player.lit=false
		g.transition=.972
		g.sound.fx("creak",-6.94,.638)
		advance("bell37")
		g.teach("隔着铁柜走，别让她看见光。　　　　M　地图",6.77)
		return
	if not in_vault():super.activate(id);return
	if not task_targets().has(id):return
	match id:
		"alarm37","vaultphone":
			if id=="vaultphone" and stage=="bell37":g.say_notice("电话没有拨盘。旁边的红闹钟还走着。",2.96);return
			lookout.ring_clock(g.opts.assist)
			g.sound.at("clockbell",Vault.ROOT+Vault.ALARM,-7.,1.121,5.)
			if stage=="bell37":advance("decoy")
			g.say_notice("她去听电话了。",2.644)
			g.sound.describe("〔 闹铃响起，脚步声往左边去了 〕",2.954)
		"tripod37":
			if stage=="bell37":
				g.say_notice("先把她引到值班桌边。我记得爸爸说过，红闹钟……",3.96)
			elif stage=="decoy":
				lookout.count_down()
				g.sound.fx("r37_brass",-9.,1.174)
				advance("evade")
				g.teach("往出口方向走，在 03、04 号柜之间的等候线内躲好。",7.26)
			else:g.say_notice("快门已经释放。" if lookout.locked else "听着秒针。",2.3)
		"escape37":
			if not lookout.locked:
				g.sound.fx("lockstep",-11.,.654)
				g.say_notice("门上压着一张纸。拍照后自动放行。",3.294)
				return
			depart_vault()

func depart_vault()->void:
	facts.trick=true
	g.entity.fear=.0
	g.player.lit=false
	g.player.strain=.0
	g.player.fatigue=.0
	g.sound.fx("unlock",-9.,.658)
	g.player.place(Vector3(6.29,.014,-3.6),point_shop("home"))
	g.transition=1.
	g.current_zone=4
	g.zone_time=.0
	advance("passage37")
	play_event("return37","in_passage")

func point_shop(id:String)->Vector3:return g.room.interactive[id].pos

func after_words(id:String)->void:
	if id=="in_passage":
		g.teach("沿镜廊向有电视声的地方走。",5.34)
		return
	super.after_words(id)

func gameplay(dt:float)->void:
	super.gameplay(dt)
	if in_vault():lookout.step(self,dt)

func shot()->void:
	if not in_vault():super.shot();return
	if g.mode!="play" or g.cooldown>0.:return
	lookout.manual_flash(self)

func light_tick(dt:float)->void:
	super.light_tick(dt)
	if not story():return
	if stage=="dryrun" and is_instance_valid(cold_store) and not cold_store.generated:
		prep_timer+=dt if dt>.0 else .016
		if prep_timer>.079:
			prep_timer=.0
			cold_store.generate_part(g.room.lib,g.opts.quality)
	if in_vault():
		if g.mode=="death":
			if retouch.elapsed>.307:cold_store.hide()
			return
		cold_store.update_room(dt if g.mode=="play" else .0,g,lookout.alarm,lookout.ticking,lookout.flash,lookout.locked)
	if stage=="glass37":
		g.room.fixtures.mirror_glow.light_energy=1.31+.351*cos(sim_time*3.31)

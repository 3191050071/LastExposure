extends RefCounted
## Two reference prints made at the tray, and the loose copy in the sleeve.
## Only a deliberate look after finding evidence can change that third view.
const FRAMES=["r37_extra","r37_approach0","r37_approach1","r37_approach2"]
const LABELS=["第一印","第二印","手册夹页"]
const NOTES=[
	"我在椅脚下画了个圈。下次拿出来，看看还对不对得上。",
	"椅脚还在圈里。她站起来了。",
	"我把两张纸叠起来。窗帘和远处的桥，都还对得上。",
	"我把手指按在纸背上。另一面，也有一根手指。"]
var selected:=1
var step:=0
var changed:=false

func available(r)->bool:
	return r.section==0 and r.journal.has("repeat")

func limit(r)->int:
	if r.journal.has("tape37"):return 3
	if r.journal.has("shape"):return 2
	if r.journal.has("loss"):return 1
	return 0

func pending(r)->bool:
	if not available(r) or r.g.entity.active():return false
	if r.stage in ["flight","bell37","decoy","evade","watch37","corridor37"]:return false
	if r.journal.has("candid37"):return false
	return int(r.facts.get("visit_step",0))<limit(r) and int(r.facts.get("visit_count",-1))<r.journal.size()

func open(r,restore:=false)->void:
	step=clampi(int(r.facts.get("visit_step",0)),0,limit(r))
	changed=not restore and pending(r)
	if changed:
		step=mini(3,step+1)
		r.facts.visit_step=step
		r.facts.visit_count=r.journal.size()
	selected=clampi(int(r.facts.get("visit_page",1)),0,2) if restore else 2
	r.panel("sleeve37","impression"+str(selected))
	if changed:
		r.g.sound.fx(["","creak","drag1","breath1"][step],-22. if r.g.opts.reduced else -15.,.78)
		r.save(false)

func select(r,index:int)->void:
	selected=posmod(index,3)
	r.g.ui.chosen="impression"+str(selected)
	r.g.sound.paper()

func texture_key()->String:
	if selected==0:return "r37_empty"
	if selected==1:return "r37_extra"
	return FRAMES[step]

func note()->String:
	if selected==0:return "九月十七日。两把椅子，左边是妈妈的位置。"
	if selected==1:return "我只换了张相纸。原底抽出来对着灯看，两把椅子都是空的。"
	return NOTES[step]

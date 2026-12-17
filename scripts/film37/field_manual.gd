extends RefCounted
## Only describe the checkpoint that can actually be restored. Dangers and
## timed scenes deliberately use safe positions independent of pause time.
static func saved_at(r)->String:
	if r.stage in ["flight","corridor37"]:return "追逐起点"
	if r.stage=="watch37":return "餐桌的相机旁"
	if r.vault_unsafe():return "上一个安全位置"
	return ""

static func progress(g)->String:
	if not g.store.can_write:return g.store.last_io_error
	var r=g.roll
	var where:=saved_at(r)
	if not where.is_empty():return "离开后，下次从"+where+"继续。"
	if r.in_vault():return "进度已保存。读档时会避开她。"
	if r.revisiting():return "重访已单独保存。调查进度不变。"
	if not r.story():return "独立试片已保存，新篇进度不变。"
	return "调查进度已保存。经典篇单独存档。"

static func reminder(g)->String:
	var r=g.roll
	if r.stage in ["flight","corridor37"]:
		return "右下角显示「闪光就绪」时，可以再闪一次。"
	if r.inside_yard:return "拿不准时，回到信箱旁看看。绿门通向北桥巷。"
	if g.street.active:
		if r.journal.has("panes37") and not r.journal.has("bridge37"):
			return "电话亭在平安小食堂门口，进店之前还来得及。"
		if not r.journal.has("slip37") and not r.journal.has("bridge37"):
			return "进店之前，也可以去对街的惠民洗染店看看。"
	if r.journal.has("repeat") and r.sleeve.pending(r):
		return "手册的现场记录里，按 X 翻开空椅夹页。"
	if r.stage=="watch37":return "倒计时已经暂停。继续游戏时，剩余时间不变。"
	if r.splice_box.pending(r) and not r.vault_unsafe():
		return "手册的声音回放里，按 X 比对柜台来电和旧磁带。"
	return "在声音回放里，可以重听记录过的对话。"

static func confirm(g,message:String)->String:
	if not g.roll.active:return message
	var r=g.roll
	var place:=saved_at(r)
	if g.confirm_key=="retry":
		if not g.store.can_write:return "存档写入失败。仍要从可读取的进度重试吗？"
		if not place.is_empty():return "回到"+place+"，重试这一段吗？"
		if r.inside_yard:return "回到晾衣院的门口吗？已记下的窗户会保留。"
		if r.stage in ["power","crop","double","birthday","exchange","lights37","lamps","pair"]:
			return "回到本段起点，重新解谜吗？已收集的线索会保留。"
		return "从当前节点的起点重试吗？已收集的线索会保留。"
	if g.confirm_key in ["title","quit"]:
		var question:="现在返回标题吗？" if g.confirm_key=="title" else "现在退出游戏吗？"
		if not g.store.can_write:return "存档写入失败，最新进度可能丢失。"+question
		if not place.is_empty():return "下次从"+place+"继续。"+question
		if r.revisiting():return "重访已保存，之后可选「继续重访」。"+question
		return ("本篇进度已保存。" if r.story() else "独立试片已保存。")+question
	return message

static func instructions(g)->Array:
	var r=g.roll
	var pad:bool=g.pad_active
	var guide:="方向键右" if pad else "H"
	var camera:="LT / LB" if pad else "右键 / Q"
	var snap:="RT / RB" if pad else "鼠标左键"
	var press:="按住" if g.opts.hold else "按一下"
	var rows:Array=[
		["左 / 右摇杆","移动与环顾","左摇杆移动，按住左摇杆奔跑。右摇杆环顾。"] if pad else ["W A S D","移动与环顾","鼠标环顾。放下相机，按住 Shift 奔跑。"],
		["A","交互与确认","靠近并对准物品。按 A 调查，按 B 返回。"] if pad else ["E","交互与确认","对准物品，按 E 或点击。Esc 返回，P 可直接暂停。"]]
	if r.inside_yard:
		rows.append(["方向键" if pad else "A / D","摇动晾衣绳","握住摇轮后，向左或向右摇。停稳再看窗里有什么。"])
		rows.append(["X" if pad else "H","解谜提示","操作摇轮时，按一次看线索，再按一次看做法。"])
	elif g.street.active:
		rows.append([camera,"举起旧照",press+"举起旧照，再挪动脚步，对照街景。"] if r.stage=="rain" else ["X" if pad else "F","手电","按一下开关手电，照亮招牌下和门边。"])
		rows.append(["方向键" if pad else "0 – 9","公用电话","方向键选数字，A 按下，Y 退一位。拨满六位接通。" if pad else "在电话亭可直接拨号，退格键删一位，六位自动接通。"])
	else:
		rows.append([camera,"取景",press+"举起相机。"+("方向键上下变焦，X 开关手电。" if pad else "滚轮变焦，F 开关手电。")])
		if r.story():
			rows.append([snap,"拍照与闪光","等对焦框合拢再拍。追逐中对准她的脸闪光，无需先取景。"])
		else:
			rows.append([snap,"拍照","用取景器检查幕布前的影子。等对焦框合拢再拍照。"])
	if r.story():
		rows.append(["Y" if pad else "Tab","调查手册","左右切换分类，LB / RB 翻页。声音回放中按 A 重听。" if pad else "A / D 切换分类，Q / R 翻页。声音回放中按 E 重听。"])
		var directions:="打开地图后按 X 画出路线，再按一次收起。" if pad else "在地图上按 H 画出路线，再按一次收起。"
		if g.street.active and not r.inside_yard:
			directions="按 X 画出或收起路线。LB / RB 切换巷内目的地。" if pad else "按 H 画出或收起路线。Q / R 切换巷内目的地。"
		rows.append(["方向键左" if pad else "M","地图",directions])
	else:
		rows.append(["方向键" if pad else "W A S D","独立试片","试灯时左右选择，上下调整。叠印时移动底片。"])
		rows.append(["LB / RB" if pad else "Q / R","旋转底片","叠印时转动底片。按 Y 重置。" if pad else "叠印时转动底片。按退格键重置。"])
	rows.append([guide,"调查提示","行走时依次查看目标、线索、做法。暂停后按 X 慢慢看。" if pad else "行走时依次查看目标、线索、做法。暂停后也能按 H 查看。"])
	rows.append(["菜单键 / B" if pad else "Esc","暂停与设置","可调整闪光、镜头晃动、方向字幕和追逐难度。"])
	return rows

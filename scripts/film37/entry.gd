extends "res://scripts/game.gd"
## The original campaign uses its own chapter and interaction tables.
## Only route actions to the new roll while it owns the scene.
const Roll=preload("res://scripts/film37/roll.gd")
const Frame=preload("res://scripts/film37/frame.gd")
var roll=Roll.new()

func _init()->void:
	ui.free()
	ui=Frame.new()
	store=Roll.Storage.new()
	roll.g=self

func clean_transients()->void:
	if roll.active:roll.stop()
	roll.work=""
	super.clean_transients()

func _process(dt:float)->void:
	if ready_for_input and not frozen and not stop_requested and mode=="work":
		roll.work_tick(minf(dt,.1))
	super._process(dt)
	if roll.active and not frozen and not stop_requested:
		roll.light_tick(minf(dt,.1) if mode in ["work","play"] else .0)

func anchor()->Array:
	return roll.anchor() if roll.active else super.anchor()

func checkpoint(feedback:=true)->void:
	if roll.active:roll.save(feedback)
	else:super.checkpoint(feedback)

func restore_session(restart_node:=false,from_ending:=false)->void:
	if roll.active:roll.restart(restart_node)
	else:super.restore_session(restart_node,from_ending)

func goal_text()->String:
	return roll.objective()[0] if roll.active else super.goal_text()

func chapter_text()->String:
	return roll.chapter() if roll.active else super.chapter_text()

func prompt_hint()->void:
	if roll.active:roll.prompt_hint()
	else:super.prompt_hint()

func prompt(id:String)->String:
	if roll.active:return roll.task_targets().get(id,"")
	return super.prompt(id)

func activate(id:String)->void:
	if roll.active:roll.activate(id)
	else:super.activate(id)

func focus_tick(dt:float)->void:
	if roll.active:roll.focus_tick(dt)
	else:super.focus_tick(dt)

func direct_haunting(dt:float)->void:
	if roll.active:roll.gameplay(dt)
	else:super.direct_haunting(dt)

func shutter()->void:
	if roll.active:roll.shot()
	else:super.shutter()

func open_album(tab:int=-1)->void:
	if roll.active:
		roll.prompt_hint()
		return
	super.open_album(tab)

func execute(id:String)->void:
	if mode=="title" and id=="roll37":roll.load_menu()
	elif mode=="work":roll.action(id)
	else:super.execute(id)

func back()->void:
	if mode=="work":roll.action("back")
	else:super.back()

func primary(source:String)->void:
	if mode=="work" and roll.primary():return
	super.primary(source)

func lift(source:String)->void:
	if mode=="work" and source=="mouse":roll.plate.release()
	super.lift(source)

func _input(event:InputEvent)->void:
	super._input(event)
	if not ready_for_input or frozen or stop_requested or mode!="work":return
	if event is InputEventMouseMotion and roll.plate.slip:
		roll.plate.drag(ui.point(event.position))

func key_event(event:InputEventKey)->void:
	if event.pressed and mode=="work" and not event.echo and event.keycode==KEY_BACKSPACE and roll.work in ["pair","lamps"]:
		roll.action("reset37")
		return
	super.key_event(event)

func pad_button(event:InputEventJoypadButton)->void:
	if event.pressed and mode=="work" and roll.active:
		if event.button_index==JOY_BUTTON_X:
			roll.prompt_hint()
			return
		if event.button_index==JOY_BUTTON_Y:
			roll.action("reset37")
			return
	super.pad_button(event)

func menu_direction(delta:Vector2i)->void:
	if mode=="work" and roll.adjust(delta):return
	super.menu_direction(delta)

func menu_scroll(step:int,p:Vector2)->void:
	if mode=="work" and roll.turn(-step):return
	super.menu_scroll(step,p)

func sheet(direction:int)->void:
	if mode=="work" and roll.turn(direction):return
	super.sheet(direction)

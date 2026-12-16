extends RefCounted
## Movable negative, independent of screen resolution. Positions are design pixels.
## A tick of the vernier advances the top plate by one graduation.
const STEP=12.
const TURN=PI/36.
const LIMIT=Vector2(172.,116.)
var offset=Vector2.ZERO
var turn:=0
var slip:=false
var drag_origin:=Vector2.ZERO
var key:=""
var printed:=false
var elapsed:=0.
var error:=.0

func open(id:String)->void:
	key=id
	reset()

func reset()->void:
	slip=false
	offset=Vector2(96.,-60.)
	turn=-3
	printed=false
	elapsed=.0
	error=.0

func rotate(k:int)->void:
	if printed:return
	turn=wrapi(turn+k,-36,36)
	error=0.

func move(p:Vector2)->void:
	if printed:return
	offset=(offset+p).clamp(-LIMIT,LIMIT)
	error=.0

func lift(p:Vector2)->void:
	slip=true
	drag_origin=p-offset

func drag(p:Vector2)->void:
	if slip and not printed:
		offset=(p-drag_origin).clamp(-LIMIT,LIMIT)
		error=.0

func aligned()->bool:
	return offset.length()<9. and turn==0

func release()->void:
	slip=false
	if aligned():offset=Vector2.ZERO

func expose()->bool:
	release()
	if not aligned() or printed:
		error=1.7
		return false
	printed=true
	elapsed=.0
	return true

func tick(dt:float)->void:
	elapsed+=dt
	error=maxf(0.,error-dt)

func snapshot()->Array:
	return [offset.x,offset.y,turn]

func restore(values:Array)->void:
	if values.size()==3:
		offset=Vector2(values[0],values[1]).clamp(-LIMIT,LIMIT)
		turn=clampi(int(values[2]),-36,35)
		release()

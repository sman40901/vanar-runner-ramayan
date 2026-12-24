## A level item while it is being played. It knows its rules, not how it looks.
class_name LevelElement
extends RefCounted

var run: RunSimulation
var distance := 0.0
var x := 0.0
## Metres of road it covers. It keeps acting until the army has passed all of it.
var length := 0.0
## False once it has been used, beaten or cleared.
var active := true


func _init(item: LevelItem, simulation: RunSimulation) -> void:
	run = simulation
	distance = item.distance


## Called every frame while the army is near. `ahead` is the distance still to go.
func step(_dt: float, _ahead: float) -> void:
	pass


## True for things that Hanuman may sweep away.
func can_be_cleared() -> bool:
	return false


func clear() -> void:
	active = false
	run.report(RunEvent.TRAP_CLEARED, position(0.6))


func position(height := 0.0) -> Vector3:
	return Vector3(x, height, -distance)

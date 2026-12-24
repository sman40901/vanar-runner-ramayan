## A row of two or three number gates.
class_name GateItem
extends LevelItem

## From left to right, for example "+5", "-8" or "x2".
## Keep it without "= []": Godot 4.8 then drops the saved lanes when it exports the game.
@export var lanes: PackedStringArray
## Magic gates: the first and last lane keep changing places until the army is close.
@export var swaps_sides := false

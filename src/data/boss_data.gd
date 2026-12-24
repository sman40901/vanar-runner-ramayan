## A boss at the end of a level.
class_name BossData
extends Resource

@export var display_name := ""
@export var body: PackedScene
@export var arm: PackedScene
## Every n-th blow hits both sides at once. 0 never does.
@export var double_strike_every := 0

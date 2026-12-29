## A boss at the end of a level.
class_name BossData
extends Resource

## Who appears to end the fight when the boss is worn down.
enum Hero { RAM, LAKSHMAN, HANUMAN }

@export var display_name := ""
@export var body: PackedScene
@export var arm: PackedScene
## Every n-th blow hits both sides at once. 0 never does.
@export var double_strike_every := 0
## Seconds of peace between two blows.
@export var rest := 1.5
## How long he stands. 1.0 is a normal boss.
@export var toughness := 1.0
## Unseen between his blows, like Indrajit.
@export var hides := false
@export var hero := Hero.RAM
## Shown when the fight begins and when the hero appears.
@export var warning := "Stay out of the red until Ram arrives!"
@export var victory_cry := "Jai Shri Ram!"

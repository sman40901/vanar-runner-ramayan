## A boss at the end of a level.
class_name BossData
extends Resource

## Who appears to end the fight when the boss is worn down.
enum Hero { RAM, LAKSHMAN, HANUMAN }

@export var display_name := ""
## A rigged character from assets/models/cast.
@export var model: PackedScene
@export var height := 8.0
@export var blow := &"attack_1"
@export var double_blow := &"attack_2"
## The part of the movement, from 0 to 1, at which the blow lands.
@export var blow_lands_at := 0.5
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

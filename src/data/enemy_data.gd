## What one kind of enemy is like.
class_name EnemyData
extends Resource

@export var display_name := ""
## A crowd model from assets/models/crowds. Doors have none.
@export var model: Mesh
## Vanaras that one of them takes down.
@export var strength := 1
@export var size := 1.0
## Room between them, in metres.
@export var spacing := 0.42
## Metres per second towards the army. 0 stands still.
@export var charge_speed := 0.0
@export var shoots_arrows := false
## A door blocks the whole road and stands as one piece.
@export var is_door := false

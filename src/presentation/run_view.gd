## Base for everything that shows a part of the run. A view reads the simulation and never changes it.
class_name RunView
extends Node3D

var run: RunSimulation


## Called once, before the first frame of a run.
func bind(simulation: RunSimulation) -> void:
	run = simulation


## Called every frame, after the simulation has moved.
func refresh(_dt: float) -> void:
	pass

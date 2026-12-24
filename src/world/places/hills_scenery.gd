## Rishyamukha: dry hills, cliffs and hilltop shrines.
class_name HillsScenery
extends Scenery


func build() -> void:
	scatter.add_model("props/temple", scatter.row(40.0, 70.0, 9.4, 3.6, 0.85, 0.15))
	flags(20.0)
	scatter.add_model("nature/cliff", scatter.band(42, 13.0, 27.0, 0.7, 1.7, 1.3))
	scatter.add_model("nature/rock", scatter.band(120, 4.8, 15.0, 0.5, 2.0, 0.15))
	scatter.add_model("nature/banyan", scatter.band(30, 7.4, 20.0, 0.65, 1.2, 0.1))
	scatter.add_model("nature/bush", scatter.band(90, 4.8, 14.0, 0.6, 1.2))
	scatter.add_model("props/cairn", scatter.band(24, 4.8, 7.0, 0.8, 1.4))
	grass(1000)
	flowers(["flower_violet", "flower_white"], 120)
	valley_mist(34.0, 0.35, Color("fbeeda"))

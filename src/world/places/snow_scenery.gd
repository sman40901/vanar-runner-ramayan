## The herb mountain in the Himalaya: snowy pines, ice, and healing herbs that glow.
class_name SnowScenery
extends Scenery


func build() -> void:
	scatter.add_model("props/temple", scatter.row(60.0, 120.0, 9.6, 3.6, 0.8, 0.15))
	flags(34.0)
	scatter.add_model("nature/cliff", scatter.band(46, 13.0, 28.0, 0.8, 1.9, 1.3))
	scatter.add_model("props/snow_pine", scatter.band(150, 6.6, 26.0, 0.8, 1.7, 0.1))
	scatter.add_model("nature/rock", scatter.band(110, 4.8, 15.0, 0.5, 1.8, 0.15))
	scatter.add_model("nature/stalagmite", scatter.band(40, 5.4, 14.0, 0.4, 1.0, 0.1))
	scatter.add_model("props/cairn", scatter.band(20, 4.8, 7.0, 0.8, 1.3))
	scatter.add_model("props/herb", scatter.band(230, 4.5, 9.5, 0.8, 1.7, 0.02), false)
	scatter.add_model("props/crystal_teal", scatter.band(20, 5.0, 11.0, 0.4, 1.0, 0.05), false)
	valley_mist(24.0, 0.5, Color("f4f8ff"))

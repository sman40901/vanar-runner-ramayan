class_name CageView
extends ElementView


func build() -> void:
	add_child(Shapes.model("props/cage"))
	# The captured vanaras look out between the bars.
	for i in 3:
		var angle := i * TAU / 3.0 + 0.5
		var vanara := Shapes.instance(ModelLibrary.crowd("vanara_far"), null, false)
		vanara.scale = Vector3.ONE * 0.5
		vanara.position = Vector3(cos(angle) * 0.36, 0.14, sin(angle) * 0.36)
		vanara.rotation.y = PI + (i - 1) * 0.5
		add_child(vanara)
	var tag := Shapes.text("+%d" % (element as CageElement).count, 0.85, Color("3f7d2c"), true)
	tag.position.y = 2.95
	add_child(tag)

class_name SpikedRocksView
extends ElementView


func build() -> void:
	var width := (element as TrapElement).width
	var x := -width / 2.0 + 0.35
	var i := 0
	while x <= width / 2.0 - 0.2:
		var rock := Shapes.model("nature/rock")
		rock.position = Vector3(x, 0.0, 0.18 if i % 2 else -0.15)
		rock.scale = Vector3(0.75, 0.95 + 0.2 * (i % 3), 0.75)
		rock.rotation.y = i * 2.1
		add_child(rock)
		x += 0.55
		i += 1
	x = -width / 2.0 + 0.25
	while x <= width / 2.0:
		var stake := Shapes.model("props/stake")
		stake.position = Vector3(x, 0.05, 0.42)
		stake.rotation.z = sin(x * 9.0) * 0.15
		add_child(stake)
		x += 0.42

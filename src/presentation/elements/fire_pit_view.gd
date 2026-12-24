class_name FirePitView
extends ElementView

const FLAME_STEP := 0.42

var _flames: Flames


func build() -> void:
	var trap: FireTrap = element
	var coals := StandardMaterial3D.new()
	coals.albedo_color = Color("1a0a08")
	coals.albedo_texture = load("res://assets/textures/soil.png")
	coals.emission_enabled = true
	coals.emission = Color("ff4a10")
	coals.emission_energy_multiplier = 0.35
	var bed := Shapes.decal(coals, Vector2(trap.width, 1.7))
	bed.position.y = 0.02
	add_child(bed)
	for side in [-1.0, 1.0]:
		var i := 0.0
		while i < trap.width - 0.4:
			var stone := Shapes.model("nature/rock")
			stone.scale = Vector3.ONE * 0.3
			stone.position = Vector3(-trap.width / 2.0 + 0.3 + i, 0.0, side * 0.9)
			stone.rotation.y = i * 5.0
			add_child(stone)
			i += 0.38
	var places: Array[Vector3] = []
	var x := -trap.width / 2.0 + 0.3
	while x < trap.width / 2.0:
		places.append(Vector3(x, 0.02, 0.35))
		places.append(Vector3(x + 0.2, 0.02, -0.35))
		x += FLAME_STEP
	_flames = Flames.new(places, Vector2(1.15, 2.3))
	add_child(_flames)


func refresh(dt: float) -> void:
	super(dt)
	var height := (element as FireTrap).flame_height()
	_flames.visible = height > 0.0
	_flames.scale.y = lerpf(_flames.scale.y, maxf(height, 0.05), minf(1.0, dt * 14.0))

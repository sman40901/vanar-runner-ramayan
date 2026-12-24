class_name GateView
extends ElementView

const GOOD := Color(1.0, 0.56, 0.08, 0.62)
const BAD := Color(0.42, 0.10, 0.28, 0.8)
const PANEL_HEIGHT := 2.6

var _panels: Array[MeshInstance3D] = []
var _labels: Array[Label3D] = []


func build() -> void:
	var gate: GateElement = element
	var width := gate.lane_width()
	add_child(Shapes.model("props/gate_beam"))
	for i in gate.lanes.size() + 1:
		var post := Shapes.model("props/gate_post")
		post.position.x = -RunRules.ROAD_HALF_WIDTH + width * i
		add_child(post)
	for i in gate.lanes.size():
		var panel := Shapes.instance(Shapes.card(Vector2(width - 0.25, PANEL_HEIGHT)), ModelLibrary.material("gate_panel"), false)
		panel.position = Vector3(gate.lane_center(i), 0.1, 0)
		add_child(panel)
		_panels.append(panel)
		var label := Shapes.text("", 1.1 if gate.lanes.size() > 2 else 1.3, Color(0.15, 0.04, 0.02, 0.75))
		label.position = Vector3(gate.lane_center(i), 1.42, 0.06)
		add_child(label)
		_labels.append(label)
	if gate.swaps_sides:
		for side in [-1.0, 1.0]:
			var gem := Shapes.model("props/crystal_violet", false)
			gem.position = Vector3(side * RunRules.ROAD_HALF_WIDTH, 3.2, 0)
			gem.scale = Vector3.ONE * 0.8
			add_child(gem)


func refresh(_dt: float) -> void:
	var gate: GateElement = element
	visible = gate.distance > gate.run.distance - 4.0
	for i in gate.lanes.size():
		_panels[i].visible = i != gate.taken
		_labels[i].visible = i != gate.taken
		var rule := GateRule.label(gate.lanes[i])
		if _labels[i].text != rule:
			_labels[i].text = rule
			_panels[i].set_instance_shader_parameter(&"panel_color", GOOD if GateRule.is_good(gate.lanes[i]) else BAD)

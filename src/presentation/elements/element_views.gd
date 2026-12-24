## Creates one view for each element that is not drawn as part of a crowd, and hides those far away.
class_name ElementViews
extends RunView

const SEE_AHEAD := 120.0
const SEE_BEHIND := 14.0

var _views: Array[ElementView] = []


func bind(simulation: RunSimulation) -> void:
	super(simulation)
	for element in run.elements:
		var view := _create(element)
		if view:
			_views.append(view)
			add_child(view)


func refresh(dt: float) -> void:
	for view in _views:
		var ahead := view.element.distance - run.distance
		if ahead > SEE_AHEAD or ahead < -view.element.length - SEE_BEHIND:
			view.visible = false
		else:
			view.refresh(dt)


func _create(element: LevelElement) -> ElementView:
	if element is GateElement: return GateView.new(element)
	if element is CageElement: return CageView.new(element)
	if element is LotusElement: return LotusView.new(element)
	if element is GapElement: return GapView.new(element)
	if element is EnemyElement: return DoorView.new(element) if element.data.is_door else null
	if element is FlyerTrap: return null
	if element is FireTrap: return FirePitView.new(element)
	if element is SwingingTrap: return LogView.new(element)
	if element is BoulderTrap: return BoulderView.new(element)
	if element is FallingRockTrap: return FallingRockView.new(element)
	if element is TrapElement: return SpikedRocksView.new(element)
	return null

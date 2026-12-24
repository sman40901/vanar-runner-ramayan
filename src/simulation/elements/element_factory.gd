## Turns the items saved in a level into the elements that play it.
class_name ElementFactory
extends RefCounted


static func create(item: LevelItem, run: RunSimulation) -> LevelElement:
	if item is GateItem: return GateElement.new(item, run)
	if item is CageItem: return CageElement.new(item, run)
	if item is EnemyItem: return EnemyElement.new(item, run)
	if item is TrapItem: return _create_trap(item, run)
	if item is GapItem: return GapElement.new(item, run)
	if item is LotusItem: return LotusElement.new(item, run)
	if item is StormItem: return StormElement.new(item, run)
	if item is TipItem: return TipElement.new(item, run)
	push_error("No rules for %s" % item)
	return null


static func _create_trap(item: TrapItem, run: RunSimulation) -> TrapElement:
	match item.kind:
		TrapItem.Kind.ROLLING_LOG: return SwingingTrap.new(item, run, 0.6)
		TrapItem.Kind.FLYERS: return FlyerTrap.new(item, run)
		TrapItem.Kind.FIRE_PIT: return FireTrap.new(item, run, 0.9)
		TrapItem.Kind.BOULDER: return BoulderTrap.new(item, run, 0.95)
		TrapItem.Kind.FALLING_ROCK: return FallingRockTrap.new(item, run, 0.9)
	return TrapElement.new(item, run, 0.7)

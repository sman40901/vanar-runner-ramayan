class_name StormElement
extends LevelElement

const STRIKE_EVERY := 1.25

var _rains_arrows: bool
var _until_strike := 0.0


func _init(item: StormItem, simulation: RunSimulation) -> void:
	super(item, simulation)
	length = item.length
	_rains_arrows = item.rains_arrows


func step(dt: float, ahead: float) -> void:
	if ahead >= 0.0 or -ahead >= length or run.gap_at(run.distance, 3.0):
		return
	_until_strike -= dt
	if _until_strike <= 0.0:
		_until_strike = STRIKE_EVERY
		var strike := Strike.new(run.leader_x)
		strike.from_sky = _rains_arrows
		run.strikes.append(strike)
		if _rains_arrows:
			run.report(RunEvent.ARROWS_FIRED, Vector3(run.leader_x, 9.0, -run.distance - 6.0))

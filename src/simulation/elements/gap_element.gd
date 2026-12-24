## Open sea to bridge. Each row costs one vanara, who stays behind and holds the stones.
class_name GapElement
extends LevelElement

class Row:
	var x := 0.0
	var distance := 0.0
	var laid_at := 0.0
	var phase := 0.0
	var tint := 1.0
	## Which side the vanara who holds it stands on.
	var side := 1

## Rows appear this far in front of the army.
const BUILD_AHEAD := 2.6

var title: String
var rows: int
var islands: Array[IslandData]
var laid: Array[Row] = []
var next_row := 0


func _init(item: GapItem, simulation: RunSimulation) -> void:
	super(item, simulation)
	title = item.title if item.title else "Gap %d" % item.rows
	rows = item.rows
	length = item.rows
	islands = item.islands


func step(_dt: float, _ahead: float) -> void:
	while next_row < rows and run.distance + BUILD_AHEAD >= distance + next_row:
		if not _is_on_island(next_row + 0.5):
			if run.army.size() <= 1:
				run.fail("The bridge fell short", "It needed %d more rows. Bring a bigger army or cross the rocks." % (rows - next_row))
				return
			_lay_row()
		next_row += 1


func _is_on_island(along: float) -> bool:
	for island in islands:
		if along > island.start and along < island.start + island.length and absf(run.leader_x - island.x) < island.width / 2.0 + 0.3:
			return true
	return false


func _lay_row() -> void:
	var worker := run.army.remove_at(run.army.size() - 1)
	var row := Row.new()
	row.x = run.leader_x
	row.distance = distance + next_row + 0.5
	row.laid_at = run.time
	row.phase = worker.phase
	row.tint = worker.tint
	row.side = 1 if next_row % 2 else -1
	laid.append(row)
	run.report(RunEvent.ROW_LAID, Vector3(row.x, 0.0, -row.distance))

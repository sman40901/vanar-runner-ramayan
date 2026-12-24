## Numbers that shape how a run plays.
class_name RunRules
extends RefCounted

const ROAD_HALF_WIDTH := 3.5
const STEER_LIMIT := ROAD_HALF_WIDTH - 0.55
## How quickly the army slides sideways, on the road and on a bridge.
const STEER_SPEED := 16.0
const STEER_SPEED_ON_BRIDGE := 7.0
## Items this far ahead start to act. They stop this far behind.
const WAKE_AHEAD := 40.0
const SLEEP_BEHIND := 12.0
## One trap never takes more than this share of the army, plus a few.
const TRAP_SHARE := 0.35
const FLYER_SHARE := 0.2
const FINISH_MARGIN := 7.0

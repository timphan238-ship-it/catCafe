class_name LevelRequirements
extends RefCounted

const REQUIREMENTS_BY_TARGET_LEVEL := {
	2: {"cost": 20, "cats_owned": 2},
	3: {"cost": 60, "cats_owned": 3},
	4: {"cost": 150, "cats_owned": 4},
	5: {"cost": 400, "cats_owned": 5},
	6: {"cost": 1000, "cats_owned": 6},
	7: {"cost": 2500, "cats_owned": 7},
	8: {"cost": 6000, "cats_owned": 8},
}

## Requirements needed to go from current_level to the next level.
## Returns {} when there is no next level defined (max level).
static func for_next_level(current_level: int) -> Dictionary:
	return REQUIREMENTS_BY_TARGET_LEVEL.get(current_level + 1, {})

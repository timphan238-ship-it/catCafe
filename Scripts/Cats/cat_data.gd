class_name CatData
extends Resource
## Cat rarity tiers and weights live in Scripts/Cats/cat_rarity.gd

## key used to refer to this cat from code and save data
@export var id: String = ""

@export var display_name: String = ""
## Currency this cat earns every second while the player owns it
@export var money_per_second: float = 0.0

@export var rarity: CatRarity.Tier = CatRarity.Tier.COMMON


## readable rarity for UI and debug output
func rarity_name() -> String:
	return CatRarity.label(rarity)

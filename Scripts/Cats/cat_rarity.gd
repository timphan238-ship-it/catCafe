class_name CatRarity
extends RefCounted
## Rarity tiers and spawn weights for CATS only
## Note: Tiers are stored as ints (0-4) in .tres data files

enum Tier { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }

# weights for each cat type
const WEIGHTS := {
	Tier.COMMON: 82.5,
	Tier.UNCOMMON: 10,
	Tier.RARE: 5,
	Tier.EPIC: 2,
	Tier.LEGENDARY: 0.5,
}


## Readable names
static func label(tier: Tier) -> String:
	return Tier.keys()[tier].capitalize()


## Relative probability weight for a tier
static func weight(tier: Tier) -> float:
	return WEIGHTS.get(tier, 0.0)

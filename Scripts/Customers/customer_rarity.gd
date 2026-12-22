class_name CustomerRarity
extends RefCounted
## Rarity tiers and spawn weights for CUSTOMERS only.
## Cats have their own separate rarity in Scripts/Cats/cat_rarity.gd
## Tiers are stored as ints (0-4) in .tres data files
##
## The five weights always add up to TOTAL_WEIGHT (100). Every level the player
## gains raises the rarer tiers by LEVEL_UP_BONUS and Common takes whatever is
## left so the total stays 100

enum Tier { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }

## spawn weights per tier at player level 1
const BASE_WEIGHTS := {
	Tier.COMMON: 82.5,
	Tier.UNCOMMON: 10.0,
	Tier.RARE: 5.0,
	Tier.EPIC: 2.0,
	Tier.LEGENDARY: 0.5,
}

## Added to each tier for every player level gained
const LEVEL_UP_BONUS := {
	Tier.UNCOMMON: 5.0,
	Tier.RARE: 2.0,
	Tier.EPIC: 1.0,
	Tier.LEGENDARY: 0.4,
}

## Every tier's weight at any level adds up to this
const TOTAL_WEIGHT := 100.0


## Readable names
static func label(tier: Tier) -> String:
	return Tier.keys()[tier].capitalize()


## Spawn weight of one tier at the given player level.
static func weight(tier: Tier, player_level: int) -> float:
	return weights_for_level(player_level).get(tier, 0.0)


## Spawn weight of every tier at the given player level. Always sums to 100.
## Level 1 = BASE_WEIGHTS. each level up adds LEVEL_UP_BONUS to the rarer tiers.
static func weights_for_level(player_level: int) -> Dictionary:
	var level_ups := maxi(player_level - 1, 0)

	# The dictionary we are filling: { Tier: weight }.
	# non_common_total is a running sum of the four non-Common weights, so that
	# Common can be given whatever is left over at the bottom.
	var weights := {}
	var non_common_total := 0.0

	for tier in Tier.values(): # Calculate each weight for all the available tiers
		if tier == Tier.COMMON: #skip common tier
			continue
		# weight = level 1 base + (bonus per level * number of level-ups)
		var value: float = BASE_WEIGHTS[tier] + LEVEL_UP_BONUS[tier] * level_ups
		weights[tier] = value
		non_common_total += value

	# Common = whatever is left of 100. 
	weights[Tier.COMMON] = TOTAL_WEIGHT - non_common_total
	return weights

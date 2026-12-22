class_name CustomerData
extends Resource
## Definition of one customer type. 
## Customer rarity tiers and weights live in Scripts/Customers/customer_rarity.gd.

## key used to refer to this customer from code and save data
@export var id: String = ""
## Name shown to the player
@export var display_name: String = ""
## Money added to the player's wallet when this customer leaves the cafe
@export var money_given: int = 0
## How rare this customer is. Affects the chance of them showing up
## (see CustomerRarity.weight - the weights grow with the player's level).
@export var rarity: CustomerRarity.Tier = CustomerRarity.Tier.COMMON
## Minimum player level before this customer can show up
@export var level_requirement: int = 1


## readable rarity for UI and debug output
func rarity_name() -> String:
	return CustomerRarity.label(rarity)

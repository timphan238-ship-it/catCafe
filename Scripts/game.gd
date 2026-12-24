extends Node
## global game state, registered as the "Game" autoload in Project Settings

signal currency_changed(amount: float)
signal level_changed(new_level: int)

## Ids of the cats the player starts with.
const STARTING_CAT_IDS := ["tabby", "calico"]
## Level a new player starts at.
const STARTING_LEVEL := 1
## How many customers can be in the cafe at once at level 1 (+1 each level up).
const STARTING_CUSTOMER_LIMIT := 2

# --- (loaded from disk at startup, not part of a save) 

## All available cat definitions, keyed by CatData.id.
var catalog: Dictionary[String, CatData] = {}
## All available customer definitions, keyed by CustomerData.id.
var customer_catalog: Dictionary[String, CustomerData] = {}

# --- PLAYER STATE (this is what a save file will store/load) ---

## The player's current money
var currency: float = 0.0
## The player's level. Customers have a level_requirement they check against this.
var level: int = STARTING_LEVEL
## How many customers can be in the cafe at once. Goes up by 1 every level.
var customer_limit: int = STARTING_CUSTOMER_LIMIT
## The cats the player owns.
## DUPES ARE POSSIBLE FOR NOW
var owned_cats: Array[CatData] = []

##cat gacha lists
var common_drop_list = []
var uncommon_drop_list = []
var rare_drop_list = []
var epic_drop_list = []
var legendary_drop_list = []

func _ready() -> void:
	catalog = CatCatalog.load_all()
	customer_catalog = CustomerCatalog.load_all()
	for cat_name in catalog:
		print(catalog[cat_name].rarity_name())
		if catalog[cat_name].rarity_name() == "Common":
			common_drop_list.append(cat_name)
		elif catalog[cat_name].rarity_name() == "Uncommon":
			uncommon_drop_list.append(cat_name)
		elif catalog[cat_name].rarity_name() == "Rare":
			rare_drop_list.append(cat_name)
		elif catalog[cat_name].rarity_name() == "Epic":
			epic_drop_list.append(cat_name)
		elif catalog[cat_name].rarity_name() == "Legendary":
			legendary_drop_list.append(cat_name)
		else:
			pass
	print("common: " + str(common_drop_list))
	print("uncommon: " + str(uncommon_drop_list))
	print("rare: " + str(rare_drop_list))
	print("epic: " + str(epic_drop_list))
	print("legendary: " + str(legendary_drop_list))

	for cat_id in STARTING_CAT_IDS:
		add_cat(cat_id)


func _process(delta: float) -> void:
	if owned_cats.is_empty():
		return
	currency += income_per_second() * delta
	currency_changed.emit(currency)


## Total money per second earned by all owned cats.
func income_per_second() -> float:
	var total := 0.0
	for cat in owned_cats:
		total += cat.money_per_second
	return total


## Called to add a cat to owned_cats by id. 
func add_cat(cat_id: String) -> bool:
	if not catalog.has(cat_id):
		push_error("Game.add_cat: unknown cat id '%s'" % cat_id)
		return false # return false if invalid cat id
	owned_cats.append(catalog[cat_id])
	currency_changed.emit(currency)
	return true


## Adds money to the player
func add_currency(amount: float) -> void:
	currency += amount
	currency_changed.emit(currency)
	
## Subtracts money from the player
func subtract_currency(amount: float) -> void:
	currency -= amount
	currency_changed.emit(currency)

# requirements for leveling live in Scripts/Progression/level_requirements.gd

## Requirements needed to reach the next level. Empty when at max level.
func next_level_requirements() -> Dictionary:
	return LevelRequirements.for_next_level(level)

## Whether one requirement is currently satisfied.
func meets_requirement(requirement: String, needed: int) -> bool:
	match requirement:
		"cost":
			return currency >= float(needed)
		"cats_owned":
			return owned_cats.size() >= needed
	push_error("Game.meets_requirement: unknown requirement '%s'" % requirement)
	return false


## Checks level requirements and returns a boolean
func can_level_up() -> bool:
	var requirements := next_level_requirements()
	if requirements.is_empty():
		return false # max level
	for requirement in requirements:
		if not meets_requirement(requirement, requirements[requirement]):
			return false
	return true


## spends the cost and raises the level if every requirement is met
## returns false (changes nothing) otherwise
func level_up() -> bool:
	if not can_level_up():
		return false
	var cost: int = next_level_requirements().get("cost", 0)
	currency -= cost
	level += 1
	customer_limit += 1
	level_changed.emit(level)
	currency_changed.emit(currency)
	return true

func get_current_currency() -> float:
	return currency

##Debug Funcs
func get_current_cats_own() -> void:
	print(owned_cats)

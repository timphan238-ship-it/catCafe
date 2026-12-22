class_name CustomerSpawner
extends Node


class Visit:
	var customer: CustomerData
	var time_left: float
	
## Spawns customers over time. Up to Game.customer_limit can be in the cafe at
## once (+1 limit per level)

signal customer_arrived(customer: CustomerData)
signal customer_left(customer: CustomerData, money_given: int)

## emitted after any arrival or departure, for UI that lists the visitors
signal visitors_changed

@export var min_wait := 6.0
@export var max_wait := 12.0
@export var visit_duration := 8.0



var active_customers: Array[Visit] = []
## Seconds until the next spawn attempt.
var spawn_timer: float = 0.0


func _ready() -> void:
	spawn_timer = randf_range(min_wait, max_wait)


func _process(delta: float) -> void:
	_tick_visits(delta)
	_tick_spawning(delta)


## Counts down each visitor's stay and pays them when their time is up.
func _tick_visits(delta: float) -> void:
	var left_anyone := false
	# Walk backwards so removing an entry does not shift the ones still to check.
	for i in range(active_customers.size() - 1, -1, -1):
		var entry: Visit = active_customers[i]
		entry.time_left -= delta
		if entry.time_left <= 0.0:
			var leaving: CustomerData = entry.customer
			active_customers.remove_at(i)
			Game.add_currency(leaving.money_given) # HUD + level panel update via currency_changed
			customer_left.emit(leaving, leaving.money_given)
			left_anyone = true
	if left_anyone:
		visitors_changed.emit()


## Every few seconds, lets one more customer in if there is room in the cafe.
func _tick_spawning(delta: float) -> void:
	spawn_timer -= delta
	if spawn_timer > 0.0:
		return
	spawn_timer = randf_range(min_wait, max_wait)
	if active_customers.size() >= Game.customer_limit:
		return # cafe is full; try again after the next wait
	_spawn()


func _spawn() -> void:
	var pool := _eligible_customers()
	if pool.is_empty():
		return # nobody can visit yet; try again after the next wait
	var customer := _pick_weighted(pool)
	
	var visit := Visit.new() # Add a new active customer
	visit.customer = customer
	visit.time_left = visit_duration
	active_customers.append(visit)

	customer_arrived.emit(customer)
	visitors_changed.emit()


## Every customer whose level requirement the player meets right now.
func _eligible_customers() -> Array[CustomerData]:
	var pool: Array[CustomerData] = []
	for customer in Game.customer_catalog.values():
		if customer.level_requirement <= Game.level:
			pool.append(customer)
	return pool


## Weighted random pick: each customer's CustomerRarity weight at the current
## level decides how likely they are to be chosen.
func _pick_weighted(pool: Array[CustomerData]) -> CustomerData:
	var weights := CustomerRarity.weights_for_level(Game.level)
	var total := 0.0
	for customer in pool:
		total += weights.get(customer.rarity, 0.0)
	var roll := randf() * total
	for customer in pool:
		var weight: float = weights.get(customer.rarity, 0.0)
		roll -= weight
		if roll < 0.0:
			return customer
	return pool.back()

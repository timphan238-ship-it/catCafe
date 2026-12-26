extends Node

@export var roll_cost: float = 0
@export var gacha_pity: int = 100
@export var gacha_pity_counter: int = 0

func roll() -> void:
	gacha_pity_counter += 1
	$Pity.text = "Pity: %d / 100" % gacha_pity_counter
	if gacha_pity_counter == gacha_pity:
		if(Game.legendary_drop_list.is_empty()):
			print("legendary drop list is empty")
		else:
			print(Game.legendary_drop_list[randi_range(0, Game.legendary_drop_list.size() - 1)])
			Game.add_cat(Game.legendary_drop_list[randi_range(0, Game.legendary_drop_list.size() - 1)])
		gacha_pity_counter = 0
		$Pity.text = "Pity: %d / 100" % gacha_pity_counter
		return
	#if(randf_range(0.0000, 1) < 0.0001):
	#	if(Game.secret_drop_list.is_empty()):
	#		print("secret drop list is empty")
	#	else:
	#		print(Game.secret_drop_list[randi_range(0, Game.secret_drop_list.size() - 1)])
	#elif(randf_range(0.0000, 1) < 0.005):
	#	if(Game.mythic_drop_list.is_empty()):
	#		print("mythic drop list is empty")
	#	else:
	#		print(Game.mythic_drop_list[randi_range(0, Game.mythic_drop_list.size() - 1)])
	if(randf_range(0.0000, 1) < 0.005):
		if(Game.legendary_drop_list.is_empty()):
			print("legendary drop list is empty")
		else:
			print(Game.legendary_drop_list[randi_range(0, Game.legendary_drop_list.size() - 1)])
			Game.add_cat(Game.legendary_drop_list[randi_range(0, Game.legendary_drop_list.size() - 1)])
			gacha_pity_counter = 0
			#Game.get_current_cats_own()
	elif(randf_range(0.0000, 1) < 0.01):
		if(Game.epic_drop_list.is_empty()):
			print("epic drop list is empty")
		else:
			print(Game.epic_drop_list[randi_range(0, Game.epic_drop_list.size() - 1)])
			Game.add_cat(Game.epic_drop_list[randi_range(0, Game.epic_drop_list.size() - 1)])
			#Game.get_current_cats_own()
	elif(randf_range(0.0000, 1) < 0.3):
		if(Game.rare_drop_list.is_empty()):
			print("rare drop list is empty")
		else:
			print(Game.rare_drop_list[randi_range(0, Game.rare_drop_list.size() - 1)])
			Game.add_cat(Game.rare_drop_list[randi_range(0, Game.rare_drop_list.size() - 1)])
			#Game.get_current_cats_own()
	elif(randf_range(0.0000, 1) < 0.4):
		if(Game.uncommon_drop_list.is_empty()):
			print("uncommon drop list is empty")
		else:
			print(Game.uncommon_drop_list[randi_range(0, Game.rare_drop_list.size() - 1)])
			Game.add_cat(Game.uncommon_drop_list[randi_range(0, Game.rare_drop_list.size() - 1)])
			#Game.get_current_cats_own()
	else:
		if(Game.common_drop_list.is_empty()):
			print("common drop list is empty")
		else:
			print(Game.common_drop_list[randi_range(0, Game.common_drop_list.size() - 1)])
			Game.add_cat(Game.common_drop_list[randi_range(0, Game.common_drop_list.size() - 1)])
			#Game.get_current_cats_own()
	

func _on_roll_1_pressed() -> void:
	if Game.get_current_currency() < roll_cost:
		print("not enough money 1x")
		return
	roll()
	Game.subtract_currency(roll_cost)

func _on_roll_10_pressed() -> void:
	var roll_cost_ten: float = roll_cost * 10
	if Game.get_current_currency() < roll_cost_ten:
		print("not enough money for 10x")
		return
	for i in range(10):
		roll()
	Game.subtract_currency(roll_cost_ten)

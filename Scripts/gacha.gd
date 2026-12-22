extends Node

func roll() -> void:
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
	elif(randf_range(0.0000, 1) < 0.01):
		if(Game.epic_drop_list.is_empty()):
			print("epic drop list is empty")
		else:
			print(Game.epic_drop_list[randi_range(0, Game.epic_drop_list.size() - 1)])
	elif(randf_range(0.0000, 1) < 0.3):
		if(Game.rare_drop_list.is_empty()):
			print("rare drop list is empty")
		else:
			print(Game.rare_drop_list[randi_range(0, Game.rare_drop_list.size() - 1)])
	elif(randf_range(0.0000, 1) < 0.4):
		if(Game.uncommon_drop_list.is_empty()):
			print("uncommon drop list is empty")
		else:
			print(Game.uncommon_drop_list[randi_range(0, Game.rare_drop_list.size() - 1)])
	else:
		if(Game.common_drop_list.is_empty()):
			print("common drop list is empty")
		else:
			print(Game.common_drop_list[randi_range(0, Game.common_drop_list.size() - 1)])
	


func _on_roll_pressed() -> void:
	roll()

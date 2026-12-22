extends CanvasLayer

## Row color when the player currently meets that requirement.
const MET_COLOR := Color(0.55, 0.9, 0.55)
## Row color when the requirement is not met yet.
const UNMET_COLOR := Color(1.0, 0.62, 0.55)

@onready var level_button: Button = $LevelButton
@onready var level_panel: PanelContainer = $LevelPanel
@onready var title_label: Label = $LevelPanel/Margin/VBox/TitleLabel
@onready var requirements_list: VBoxContainer = $LevelPanel/Margin/VBox/RequirementsList
@onready var upgrade_button: Button = $LevelPanel/Margin/VBox/UpgradeButton
@onready var visitor_label: Label = $VisitorLabel
# The spawner is a sibling of GameUI under Main.
@onready var customer_spawner: Node = $"../CustomerSpawner" # reference to the spawner class so we can get the active customers and their count
# One Label per requirement currently listed, keyed by requirement name
# (e.g. "cost", "cats_owned"). Rebuilt whenever the level changes.
var requirement_rows: Dictionary[String, Label] = {}


func _ready() -> void:
	level_panel.visible = false
	level_button.pressed.connect(_on_level_button_pressed)
	upgrade_button.pressed.connect(_on_upgrade_button_pressed)
	Game.level_changed.connect(_on_level_changed)
	Game.currency_changed.connect(_on_currency_changed)
	customer_spawner.visitors_changed.connect(_refresh_visitors)
	_refresh_level_button()
	_rebuild_panel()
	_refresh_visitors()


## Rebuilds the top-right visitor list from the spawner's active customers:
##   Visitors 1/2
func _refresh_visitors() -> void:
	var visitors: Array = customer_spawner.active_customers
	var lines: Array[String] = ["Visitors %d/%d" % [visitors.size(), Game.customer_limit]]
	if visitors.is_empty():
		lines.append("Waiting for a customer...")
	else:
		for entry: CustomerSpawner.Visit in visitors:
			var customer: CustomerData = entry.customer
			lines.append("%s (%s) - pays $%d" % [customer.display_name, customer.rarity_name(), customer.money_given])
	visitor_label.text = "\n".join(lines)

# updates the level button with the player level
func _refresh_level_button() -> void:
	level_button.text = "Level %d" % Game.level


## Clicking the Level button opens/closes the requirements panel
func _on_level_button_pressed() -> void:
	level_panel.visible = not level_panel.visible
	if level_panel.visible:
		_update_requirements()


## Clicking Upgrade asks Game to do the level up. If it worked, Game emits
## level_changed, which rebuilds the button and panel with the new numbers.
func _on_upgrade_button_pressed() -> void:
	Game.level_up()


func _on_level_changed(_new_level: int) -> void:
	_refresh_level_button()
	_rebuild_panel()
	_refresh_visitors() # the visitor limit goes up with the level


func _on_currency_changed(_amount: float) -> void:
	# Money ticks up every frame, so only bother updating while the panel is open.
	if level_panel.visible:
		_update_requirements()



func _rebuild_panel() -> void:
	for child in requirements_list.get_children():
		requirements_list.remove_child(child)
		child.queue_free()
	requirement_rows.clear()

	var requirements := Game.next_level_requirements()
	if requirements.is_empty():
		title_label.text = "Max level reached"
		upgrade_button.visible = false
		level_panel.reset_size.call_deferred()
		return

	var target_level := Game.level + 1
	title_label.text = "Requirements for Level %d" % target_level
	upgrade_button.visible = true
	upgrade_button.text = "Upgrade to Level %d" % target_level

	for requirement in requirements:
		var row := Label.new()
		row.add_theme_font_size_override("font_size", 20)
		requirements_list.add_child(row)
		requirement_rows[requirement] = row

	_update_requirements()
	# Shrink/grow the panel to fit however many rows were added.
	level_panel.reset_size.call_deferred()


## Refreshes each row's text and color, and enables Upgrade only when every
## requirement is met.
func _update_requirements() -> void:
	var requirements := Game.next_level_requirements()
	for requirement in requirements:
		if not requirement_rows.has(requirement):
			continue
		var needed: int = requirements[requirement]
		var met := Game.meets_requirement(requirement, needed)
		var row: Label = requirement_rows[requirement]
		row.text = _describe_requirement(requirement, needed)
		row.add_theme_color_override("font_color", MET_COLOR if met else UNMET_COLOR)
	upgrade_button.disabled = not Game.can_level_up()


## Player-facing text for one requirement, showing current vs needed
func _describe_requirement(requirement: String, needed: int) -> String:
	match requirement:
		"cost":
			return "Money:  $%d / $%d" % [int(floor(Game.currency)), needed]
		"cats_owned":
			return "Cats owned:  %d / %d" % [Game.owned_cats.size(), needed]
	push_error("GameUI: no description for requirement '%s'" % requirement)
	return requirement

class_name InteractableBase
extends Node3D
## Base class for all interactable objects in the game
## Handles proximity detection and highlight state

@export var interaction_prompt: String = "Examine"  ## Text shown in UI
@export var interact_distance: float = 2.0  ## Max distance to interact
@export var one_shot: bool = false  ## Can only be interacted with once
@export var requires_item: String = ""  ## Item ID required to interact
@export var requires_flag: String = ""  ## Flag required to interact

var _has_been_used: bool = false
var _highlighted: bool = false
var _original_material: Material = null

signal interacted


func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 4  # Interactable layer


func interact() -> void:
	if _has_been_used and one_shot:
		return

	if requires_item != "" and not Inventory.has_item(requires_item):
		_on_missing_requirement()
		return

	if requires_flag != "" and not GameManager.has_flag(requires_flag):
		_on_missing_requirement()
		return

	_on_interact()
	interacted.emit()

	if one_shot:
		_has_been_used = true


func _on_interact() -> void:
	# Override in subclasses
	pass


func _on_missing_requirement() -> void:
	# Override in subclasses for custom "you need X" messages
	pass


func set_highlighted(value: bool) -> void:
	_highlighted = value
	_on_highlight_changed(value)


func _on_highlight_changed(_is_highlighted: bool) -> void:
	# Override for visual feedback
	pass

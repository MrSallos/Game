class_name Door
extends InteractableBase
## A door that transitions to another scene or connects areas

@export var target_scene: String = ""  ## Scene path to load
@export var target_spawn_id: String = ""  ## Spawn point ID in target scene
@export var door_id: String = ""  ## Unique ID for lock state persistence
@export var is_locked: bool = false
@export var key_item_id: String = ""  ## Key item needed to unlock
@export var locked_message: String = "It's locked."
@export var unlock_message: String = "Used the key. The door is now unlocked."
@export var jammed_message: String = "It won't budge."
@export var is_jammed: bool = false  ## Permanently locked (story gate)

@export_group("Scene Door")
@export var is_scene_door: bool = true  ## Changes scene vs just opens

@export_group("Local Door")
@export var door_mesh_path: NodePath
@export var open_rotation: float = 90.0
@export var open_speed: float = 2.0

var _is_open: bool = false


func _ready() -> void:
	super._ready()
	interaction_prompt = "Open"

	# Check if door was already unlocked
	if door_id != "" and GameManager.is_door_unlocked(door_id):
		is_locked = false


func _on_interact() -> void:
	if is_jammed:
		_show_message(jammed_message)
		return

	if is_locked:
		# Try to use key
		if key_item_id != "" and Inventory.has_item(key_item_id):
			is_locked = false
			if door_id != "":
				GameManager.unlock_door(door_id)
			Inventory.remove_item(key_item_id)
			_show_message(unlock_message)
			return
		else:
			_show_message(locked_message)
			return

	# Door is unlocked - proceed
	if is_scene_door and target_scene != "":
		GameManager.set_flag("spawn_point", target_spawn_id)
		SceneTransition.fade_to_scene(target_scene)
	else:
		_toggle_door()


func _toggle_door() -> void:
	if door_mesh_path == NodePath(""):
		return

	var door_mesh := get_node_or_null(door_mesh_path)
	if door_mesh == null:
		return

	_is_open = !_is_open
	var target_rot := deg_to_rad(open_rotation) if _is_open else 0.0

	var tween := create_tween()
	tween.tween_property(door_mesh, "rotation:y", target_rot, 1.0 / open_speed)


func _show_message(msg: String) -> void:
	var huds := get_tree().get_nodes_in_group("hud")
	if huds.size() > 0:
		huds[0].show_dialogue(msg)

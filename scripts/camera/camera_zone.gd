@tool
class_name CameraZone
extends Area3D
## CameraZone - Defines a region where a specific fixed camera becomes active
## When the player enters this zone, the associated camera activates

@export var camera_path: NodePath  ## Path to the Camera3D node
@export var camera_name: String = "Camera"  ## Display name for debug
@export var transition_speed: float = 0.0  ## 0 = instant cut, >0 = blend duration
@export var priority: int = 0  ## Higher priority zones override lower ones

var camera: Camera3D = null
var _is_active: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	collision_layer = 0
	collision_mask = 2  # Player layer

	if camera_path:
		camera = get_node_or_null(camera_path)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		activate(body)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_is_active = false


func activate(player: Node3D) -> void:
	if camera == null:
		push_warning("CameraZone '%s' has no camera assigned!" % name)
		return

	_is_active = true

	# Find the camera manager and request camera switch
	var cam_manager := _find_camera_manager()
	if cam_manager:
		cam_manager.switch_camera(self)

	# Set player's active camera reference for camera-relative movement
	if player.has_method("set_active_camera"):
		player.set_active_camera(camera)

	DebugOverlay.set_active_camera(camera_name)


func _find_camera_manager() -> Node:
	# Look for FixedCameraManager in the scene
	var managers := get_tree().get_nodes_in_group("camera_manager")
	if managers.size() > 0:
		return managers[0]
	return null

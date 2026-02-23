class_name FixedCameraManager
extends Node3D
## FixedCameraManager - Manages switching between fixed cameras
## Handles instant cuts and optional smooth blending

signal camera_changed(new_camera: Camera3D, zone_name: String)

var current_zone: CameraZone = null
var current_camera: Camera3D = null
var _transitioning: bool = false


func _ready() -> void:
	add_to_group("camera_manager")


func switch_camera(zone: CameraZone) -> void:
	if zone == current_zone:
		return

	if zone.camera == null:
		return

	var old_camera := current_camera
	current_zone = zone
	current_camera = zone.camera

	if zone.transition_speed > 0 and old_camera:
		_blend_cameras(old_camera, current_camera, zone.transition_speed)
	else:
		# Instant cut
		if old_camera:
			old_camera.current = false
		current_camera.current = true

	camera_changed.emit(current_camera, zone.camera_name)


func _blend_cameras(from: Camera3D, to: Camera3D, duration: float) -> void:
	if _transitioning:
		return
	_transitioning = true

	# For a simple blend, we interpolate a helper camera
	# For now, do an instant cut (proper blending requires a viewport setup)
	from.current = false
	to.current = true

	_transitioning = false


func get_active_camera() -> Camera3D:
	return current_camera

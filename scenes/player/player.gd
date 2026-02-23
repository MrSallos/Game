extends CharacterBody3D
## Player controller with camera-relative movement (Silent Hill 2 style)
## Movement direction is relative to the currently active fixed camera

const WALK_SPEED := 2.5
const RUN_SPEED := 4.5
const ROTATION_SPEED := 8.0
const GRAVITY := 15.0

# Reference to the current active camera for camera-relative movement
var active_camera: Camera3D = null

# Flashlight
@onready var flashlight: SpotLight3D = $FlashlightPivot/Flashlight
@onready var flashlight_pivot: Node3D = $FlashlightPivot

# Interaction
@onready var interaction_area: Area3D = $InteractionArea
var nearby_interactables: Array[Node3D] = []
var closest_interactable: Node3D = null

# Model
@onready var model: Node3D = $Model

# Footstep sounds
var _footstep_timer: float = 0.0
var _footstep_interval: float = 0.5

# HUD reference
var _hud: Node = null


func _ready() -> void:
	add_to_group("player")

	# Start with flashlight off
	if flashlight:
		flashlight.visible = GameManager.flashlight_on

	# Connect interaction area signals
	if interaction_area:
		interaction_area.area_entered.connect(_on_interaction_area_entered)
		interaction_area.area_exited.connect(_on_interaction_area_exited)

	DebugOverlay.notify_player_spawned()

	# Find HUD
	await get_tree().process_frame
	var huds := get_tree().get_nodes_in_group("hud")
	if huds.size() > 0:
		_hud = huds[0]


func _physics_process(delta: float) -> void:
	if !GameManager.can_player_move:
		velocity = Vector3.ZERO
		move_and_slide()
		return

	# Apply gravity
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	# Get input
	var input_dir := Vector2.ZERO
	input_dir.y = Input.get_axis("move_forward", "move_backward")
	input_dir.x = Input.get_axis("move_left", "move_right")

	var is_running := Input.is_action_pressed("run")
	var speed := RUN_SPEED if is_running else WALK_SPEED

	# Calculate camera-relative movement direction
	var move_dir := Vector3.ZERO
	if input_dir.length() > 0.1 and active_camera:
		move_dir = _get_camera_relative_direction(input_dir)
	elif input_dir.length() > 0.1:
		# Fallback: world-relative if no camera assigned
		move_dir = Vector3(input_dir.x, 0, input_dir.y).normalized()

	# Apply movement
	if move_dir.length() > 0.1:
		velocity.x = move_dir.x * speed
		velocity.z = move_dir.z * speed

		# Rotate player to face movement direction (smooth)
		var target_rotation := atan2(move_dir.x, move_dir.z)
		rotation.y = lerp_angle(rotation.y, target_rotation, ROTATION_SPEED * delta)

		# Footstep timing
		_footstep_timer += delta
		var interval := _footstep_interval * (0.65 if is_running else 1.0)
		if _footstep_timer >= interval:
			_footstep_timer = 0.0
			_play_footstep()
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * 10.0 * delta)
		_footstep_timer = 0.0

	move_and_slide()

	# Update flashlight pivot to face player's forward direction
	if flashlight_pivot:
		flashlight_pivot.rotation.y = 0

	# Handle other inputs
	_handle_inputs()

	# Update closest interactable
	_update_closest_interactable()


func _get_camera_relative_direction(input: Vector2) -> Vector3:
	## Calculate movement direction relative to the active camera
	if active_camera == null:
		return Vector3(input.x, 0, input.y).normalized()

	# Get camera's forward and right vectors projected onto XZ plane
	var cam_transform := active_camera.global_transform
	var cam_forward := -cam_transform.basis.z
	var cam_right := cam_transform.basis.x

	# Project onto XZ plane
	cam_forward.y = 0
	cam_right.y = 0
	cam_forward = cam_forward.normalized()
	cam_right = cam_right.normalized()

	# input.y: negative = forward (W), positive = backward (S)
	# input.x: negative = left (A), positive = right (D)
	var direction := cam_forward * (-input.y) + cam_right * input.x
	if direction.length() > 0.01:
		direction = direction.normalized()

	return direction


func _handle_inputs() -> void:
	# Flashlight toggle
	if Input.is_action_just_pressed("flashlight_toggle"):
		GameManager.flashlight_on = !GameManager.flashlight_on
		if flashlight:
			flashlight.visible = GameManager.flashlight_on

	# Interact
	if Input.is_action_just_pressed("interact"):
		_try_interact()


func _try_interact() -> void:
	if closest_interactable and closest_interactable.has_method("interact"):
		closest_interactable.interact()


func _on_interaction_area_entered(area: Area3D) -> void:
	if area.is_in_group("interactable") or area.collision_layer & 4:
		register_interactable(area)


func _on_interaction_area_exited(area: Area3D) -> void:
	unregister_interactable(area)


func _update_closest_interactable() -> void:
	# Clean up invalid references
	nearby_interactables = nearby_interactables.filter(func(n): return is_instance_valid(n))

	var min_dist := 999.0
	var closest: Node3D = null
	for interactable in nearby_interactables:
		var dist := global_position.distance_to(interactable.global_position)
		if dist < min_dist:
			min_dist = dist
			closest = interactable

	if closest != closest_interactable:
		# Unhighlight old
		if is_instance_valid(closest_interactable) and closest_interactable.has_method("set_highlighted"):
			closest_interactable.set_highlighted(false)
		# Highlight new
		if closest and closest.has_method("set_highlighted"):
			closest.set_highlighted(true)
		closest_interactable = closest

	# Update interaction prompt in HUD
	if _hud:
		if closest_interactable and closest_interactable.get("interaction_prompt"):
			_hud.show_interact_prompt(closest_interactable.interaction_prompt)
		else:
			_hud.hide_interact_prompt()


func register_interactable(node: Node3D) -> void:
	if node not in nearby_interactables:
		nearby_interactables.append(node)


func unregister_interactable(node: Node3D) -> void:
	nearby_interactables.erase(node)


func _play_footstep() -> void:
	# Placeholder - will add audio later
	pass


func set_active_camera(camera: Camera3D) -> void:
	active_camera = camera

extends CanvasLayer
## DebugOverlay - Toggleable debug information overlay
## Shows player position, current camera, FPS, and other debug info

var _label: RichTextLabel
var _visible: bool = false
var _player: CharacterBody3D = null
var _active_camera_name: String = "None"


func _ready() -> void:
	layer = 99
	_label = RichTextLabel.new()
	_label.bbcode_enabled = true
	_label.fit_content = true
	_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_label.offset_right = 450
	_label.offset_bottom = 400
	_label.add_theme_font_size_override("normal_font_size", 14)
	_label.add_theme_color_override("default_color", Color.GREEN)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.visible = false
	add_child(_label)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("debug_toggle"):
		_visible = !_visible
		_label.visible = _visible

		# Toggle debug grids in the scene
		get_tree().call_group("debug_grid", "set_visible", _visible)

	if !_visible:
		return

	_update_debug_text()


func _update_debug_text() -> void:
	if _player == null:
		_player = _find_player()

	var text := "[b][color=lime]DEBUG INFO (F3 to toggle)[/color][/b]\n"
	text += "[color=yellow]FPS:[/color] %d\n" % Engine.get_frames_per_second()

	if _player:
		var pos := _player.global_position
		text += "[color=yellow]Player Pos:[/color] (%.2f, %.2f, %.2f)\n" % [pos.x, pos.y, pos.z]
		var rot := _player.global_rotation_degrees
		text += "[color=yellow]Player Rot:[/color] (%.1f, %.1f, %.1f)\n" % [rot.x, rot.y, rot.z]

	text += "[color=yellow]Camera:[/color] %s\n" % _active_camera_name
	text += "[color=yellow]Horror Level:[/color] %d\n" % GameManager.horror_level
	text += "[color=yellow]Evidence:[/color] %d/%d\n" % [
		GameManager.get_evidence_count(), GameManager.total_evidence_count
	]
	text += "[color=yellow]Items:[/color] %d\n" % Inventory.get_item_count()

	_label.text = text


func set_active_camera(cam_name: String) -> void:
	_active_camera_name = cam_name


func _find_player() -> CharacterBody3D:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0] as CharacterBody3D
	return null


func notify_player_spawned() -> void:
	_player = _find_player()

extends CanvasLayer
## SceneTransition - Handles scene changes with fade effects

signal transition_started
signal transition_midpoint  # Fired when screen is fully black
signal transition_finished

var _color_rect: ColorRect
var _tween: Tween
var is_transitioning: bool = false


func _ready() -> void:
	layer = 100
	_color_rect = ColorRect.new()
	_color_rect.color = Color(0, 0, 0, 0)
	_color_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_color_rect)


func fade_to_scene(scene_path: String, duration: float = 1.0,
		hold_time: float = 0.5) -> void:
	if is_transitioning:
		return

	is_transitioning = true
	transition_started.emit()
	GameManager.lock_player()

	# Fade to black
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_color_rect, "color:a", 1.0, duration * 0.5)
	await _tween.finished

	transition_midpoint.emit()

	# Hold on black
	await get_tree().create_timer(hold_time).timeout

	# Change scene
	get_tree().change_scene_to_file(scene_path)

	# Wait a frame for scene to load
	await get_tree().process_frame
	await get_tree().process_frame

	# Fade from black
	_tween = create_tween()
	_tween.tween_property(_color_rect, "color:a", 0.0, duration * 0.5)
	await _tween.finished

	is_transitioning = false
	GameManager.unlock_player()
	transition_finished.emit()


func fade_to_black(duration: float = 0.5) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_color_rect, "color:a", 1.0, duration)
	await _tween.finished


func fade_from_black(duration: float = 0.5) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_color_rect, "color:a", 0.0, duration)
	await _tween.finished


func flash_white(duration: float = 0.2) -> void:
	_color_rect.color = Color(1, 1, 1, 1)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_color_rect, "color", Color(0, 0, 0, 0), duration)
	await _tween.finished

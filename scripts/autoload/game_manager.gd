extends Node
## GameManager - Global game state management
## Tracks story progress, evidence collection, and game flags

# Evidence items needed for good ending
const EVIDENCE_REQUIRED_FOR_GOOD_ENDING := 7

# Game state
var current_scene: String = ""
var evidence_collected: Array[String] = []
var flags: Dictionary = {}  # Generic story flags
var documents_read: Array[String] = []
var doors_unlocked: Array[String] = []
var puzzles_solved: Array[String] = []
var total_evidence_count: int = 10  # Total findable evidence in the game

# Player state
var player_position: Vector3 = Vector3.ZERO
var player_rotation: float = 0.0
var flashlight_on: bool = false
var can_player_move: bool = true

# Horror intensity (increases as player progresses)
var horror_level: int = 0  # 0-4, increases through acts

# Signals
signal evidence_collected_signal(evidence_id: String)
signal flag_changed(flag_name: String, value: Variant)
signal horror_level_changed(level: int)
signal game_over(ending: String)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func collect_evidence(evidence_id: String) -> void:
	if evidence_id not in evidence_collected:
		evidence_collected.append(evidence_id)
		evidence_collected_signal.emit(evidence_id)
		print("[GameManager] Evidence collected: %s (%d/%d)" % [
			evidence_id, evidence_collected.size(), total_evidence_count
		])


func has_evidence(evidence_id: String) -> bool:
	return evidence_id in evidence_collected


func get_evidence_count() -> int:
	return evidence_collected.size()


func can_get_good_ending() -> bool:
	return evidence_collected.size() >= EVIDENCE_REQUIRED_FOR_GOOD_ENDING


func set_flag(flag_name: String, value: Variant = true) -> void:
	flags[flag_name] = value
	flag_changed.emit(flag_name, value)


func get_flag(flag_name: String, default: Variant = null) -> Variant:
	return flags.get(flag_name, default)


func has_flag(flag_name: String) -> bool:
	return flags.has(flag_name)


func mark_document_read(doc_id: String) -> void:
	if doc_id not in documents_read:
		documents_read.append(doc_id)


func has_read_document(doc_id: String) -> bool:
	return doc_id in documents_read


func unlock_door(door_id: String) -> void:
	if door_id not in doors_unlocked:
		doors_unlocked.append(door_id)


func is_door_unlocked(door_id: String) -> bool:
	return door_id in doors_unlocked


func solve_puzzle(puzzle_id: String) -> void:
	if puzzle_id not in puzzles_solved:
		puzzles_solved.append(puzzle_id)


func is_puzzle_solved(puzzle_id: String) -> bool:
	return puzzle_id in puzzles_solved


func set_horror_level(level: int) -> void:
	horror_level = clampi(level, 0, 4)
	horror_level_changed.emit(horror_level)
	print("[GameManager] Horror level: %d" % horror_level)


func trigger_ending() -> void:
	if can_get_good_ending():
		game_over.emit("good")
	else:
		game_over.emit("bad")


func lock_player() -> void:
	can_player_move = false


func unlock_player() -> void:
	can_player_move = true


func reset_game() -> void:
	evidence_collected.clear()
	flags.clear()
	documents_read.clear()
	doors_unlocked.clear()
	puzzles_solved.clear()
	horror_level = 0
	flashlight_on = false
	can_player_move = true

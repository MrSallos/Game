extends CanvasLayer
## HUD - Main UI layer for dialogue, prompts, inventory, and documents

@onready var dialogue_panel: PanelContainer = $DialoguePanel
@onready var dialogue_label: RichTextLabel = $DialoguePanel/MarginContainer/DialogueLabel
@onready var interact_prompt: Label = $InteractPrompt
@onready var document_panel: PanelContainer = $DocumentPanel
@onready var document_title: Label = $DocumentPanel/VBoxContainer/DocumentTitle
@onready var document_text: RichTextLabel = $DocumentPanel/VBoxContainer/DocumentText
@onready var inventory_panel: PanelContainer = $InventoryPanel
@onready var inventory_list: VBoxContainer = $InventoryPanel/VBoxContainer/ScrollContainer/ItemList
@onready var evidence_counter: Label = $EvidenceCounter

var _dialogue_queue: Array[String] = []
var _is_showing_dialogue: bool = false
var _is_showing_document: bool = false
var _is_showing_inventory: bool = false


func _ready() -> void:
	add_to_group("hud")
	layer = 10

	dialogue_panel.visible = false
	document_panel.visible = false
	inventory_panel.visible = false
	interact_prompt.visible = false

	_update_evidence_counter()
	GameManager.evidence_collected_signal.connect(_on_evidence_collected)


func _process(_delta: float) -> void:
	# Handle input for closing panels
	if _is_showing_dialogue and Input.is_action_just_pressed("interact"):
		_advance_dialogue()

	if _is_showing_document and (Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("cancel")):
		_close_document()

	if Input.is_action_just_pressed("inventory"):
		if _is_showing_inventory:
			_close_inventory()
		elif not _is_showing_dialogue and not _is_showing_document:
			_open_inventory()

	if _is_showing_inventory and Input.is_action_just_pressed("cancel"):
		_close_inventory()


func show_dialogue(text: String) -> void:
	_dialogue_queue.append(text)
	if not _is_showing_dialogue:
		_show_next_dialogue()


func _show_next_dialogue() -> void:
	if _dialogue_queue.size() == 0:
		dialogue_panel.visible = false
		_is_showing_dialogue = false
		GameManager.unlock_player()
		return

	_is_showing_dialogue = true
	GameManager.lock_player()
	var text: String = _dialogue_queue.pop_front()
	dialogue_label.text = text
	dialogue_panel.visible = true


func _advance_dialogue() -> void:
	_show_next_dialogue()


func show_document(title: String, text: String) -> void:
	_is_showing_document = true
	GameManager.lock_player()
	document_title.text = title
	document_text.text = text
	document_panel.visible = true


func _close_document() -> void:
	document_panel.visible = false
	_is_showing_document = false
	GameManager.unlock_player()


func show_interact_prompt(text: String) -> void:
	interact_prompt.text = "[E] " + text
	interact_prompt.visible = true


func hide_interact_prompt() -> void:
	interact_prompt.visible = false


func _open_inventory() -> void:
	_is_showing_inventory = true
	GameManager.lock_player()
	_populate_inventory()
	inventory_panel.visible = true


func _close_inventory() -> void:
	inventory_panel.visible = false
	_is_showing_inventory = false
	GameManager.unlock_player()


func _populate_inventory() -> void:
	# Clear existing items
	for child in inventory_list.get_children():
		child.queue_free()

	var items := Inventory.get_all_items()
	if items.size() == 0:
		var empty_label := Label.new()
		empty_label.text = "No items."
		empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		inventory_list.add_child(empty_label)
		return

	for item in items:
		var item_button := Button.new()
		item_button.text = item.display_name
		item_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		item_button.add_theme_color_override("font_color", Color.WHITE)

		# Show document when clicked
		if item.is_document:
			item_button.pressed.connect(func():
				_close_inventory()
				show_document(item.display_name, item.document_text)
			)
		else:
			item_button.pressed.connect(func():
				show_dialogue(item.description)
			)

		inventory_list.add_child(item_button)


func _update_evidence_counter() -> void:
	if evidence_counter:
		evidence_counter.text = "Evidence: %d/%d" % [
			GameManager.get_evidence_count(), GameManager.total_evidence_count
		]


func _on_evidence_collected(_evidence_id: String) -> void:
	_update_evidence_counter()

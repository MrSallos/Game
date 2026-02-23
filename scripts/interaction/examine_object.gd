class_name ExamineObject
extends InteractableBase
## An object that shows text/description when examined

@export_multiline var examine_text: String = "Nothing interesting."
@export var examine_title: String = ""
@export var document_id: String = ""  ## If set, marks document as read
@export var gives_item: String = ""  ## If set, adds item to inventory on examine
@export var sets_flag: String = ""  ## If set, sets a game flag on examine
@export var evidence_id: String = ""  ## If set, collects evidence on examine


func _on_interact() -> void:
	# Show the examine text via dialogue system
	var hud := _get_hud()
	if hud:
		if examine_title != "":
			hud.show_document(examine_title, examine_text)
		else:
			hud.show_dialogue(examine_text)

	# Mark document as read
	if document_id != "":
		GameManager.mark_document_read(document_id)

	# Give item
	if gives_item != "":
		Inventory.add_item(gives_item)

	# Set flag
	if sets_flag != "":
		GameManager.set_flag(sets_flag)

	# Collect evidence
	if evidence_id != "":
		GameManager.collect_evidence(evidence_id)


func _on_missing_requirement() -> void:
	var hud := _get_hud()
	if hud:
		if requires_item != "":
			hud.show_dialogue("I need something to interact with this.")
		elif requires_flag != "":
			hud.show_dialogue("I can't do anything with this right now.")


func _get_hud() -> Node:
	var huds := get_tree().get_nodes_in_group("hud")
	if huds.size() > 0:
		return huds[0]
	return null

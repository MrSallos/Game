class_name PickupItem
extends InteractableBase
## An item that can be picked up and added to inventory

@export var item_id: String = ""  ## ID from Inventory item_database
@export var pickup_message: String = ""  ## Optional message when picked up
@export var pickup_sound: AudioStream = null

@onready var _mesh: MeshInstance3D = get_node_or_null("Mesh")


func _ready() -> void:
	super._ready()
	one_shot = true

	# Check if this item was already collected
	if item_id != "" and Inventory.has_item(item_id):
		queue_free()


func _on_interact() -> void:
	if item_id == "":
		push_warning("PickupItem '%s' has no item_id set!" % name)
		return

	var success := Inventory.add_item(item_id)
	if success:
		var hud := _get_hud()
		if hud:
			var item_data := Inventory.get_item(item_id)
			if pickup_message != "":
				hud.show_dialogue(pickup_message)
			elif item_data:
				hud.show_dialogue("Obtained: %s" % item_data.display_name)

		# Play pickup sound if available
		if pickup_sound:
			var player := AudioStreamPlayer.new()
			player.stream = pickup_sound
			player.bus = "SFX"
			get_parent().add_child(player)
			player.play()
			player.finished.connect(player.queue_free)

		# Remove from scene
		if _mesh:
			_mesh.visible = false
		# Disable collision
		set_deferred("monitoring", false)
		set_deferred("monitorable", false)

		# Fade out and remove after a short delay
		var tween := create_tween()
		tween.tween_callback(queue_free).set_delay(0.5)


func _on_highlight_changed(is_highlighted: bool) -> void:
	if _mesh and _mesh.material_override:
		if is_highlighted:
			_mesh.material_override.emission_enabled = true
			_mesh.material_override.emission = Color(0.3, 0.3, 0.3)
		else:
			_mesh.material_override.emission_enabled = false


func _get_hud() -> Node:
	var huds := get_tree().get_nodes_in_group("hud")
	if huds.size() > 0:
		return huds[0]
	return null

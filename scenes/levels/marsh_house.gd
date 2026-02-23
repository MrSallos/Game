extends Node3D
## Marsh House - Starting area of The Grieving
## David returns to his childhood home after his father's death
##
## Layout (top-down, North = -Z):
##  ┌──────────────────────────────────┐
##  │           STUDY (North)          │
##  │  [Bookshelf]        [Desk]       │
##  │                     [Journal]    │
##  │         [Photo]                  │
##  ├──────────┐   ┌───────────────────┤
##  │ HALLWAY  │   │                   │
##  │          │   │   LIVING ROOM     │
##  │[Basement]│   │                   │
##  │  Door    │   │  [Table]          │
##  ├──────────┘   └───────────────────┤
##  │         ENTRY (South)            │
##  │  [Flashlight]   [Window]         │
##  │         [Front Door]             │
##  └──────────────────────────────────┘
##
## Coordinates: Origin is center of house. X+ = East, Z+ = South, Y+ = Up
## House dimensions: ~12m wide (X), ~14m deep (Z), 3m tall walls

# Colors - 1970s home palette
const COLOR_FLOOR := Color(0.22, 0.15, 0.08)  # Dark hardwood
const COLOR_FLOOR_KITCHEN := Color(0.28, 0.22, 0.15)  # Lighter wood
const COLOR_WALL := Color(0.35, 0.30, 0.22)  # Aged wallpaper
const COLOR_WALL_DARK := Color(0.20, 0.17, 0.12)  # Darker walls
const COLOR_CEILING := Color(0.25, 0.22, 0.18)  # Stained ceiling
const COLOR_FURNITURE := Color(0.30, 0.18, 0.08)  # Dark wood furniture
const COLOR_FURNITURE_LIGHT := Color(0.40, 0.28, 0.15)  # Lighter furniture
const COLOR_DOOR := Color(0.25, 0.15, 0.05)  # Door wood

const WALL_HEIGHT := 3.0
const WALL_THICKNESS := 0.2

@onready var player: CharacterBody3D = $Player
@onready var hud = $HUD

var _intro_played: bool = false


func _ready() -> void:
	_build_geometry()
	_build_furniture()
	_build_lighting()
	_build_cameras()
	_build_interactables()

	# Play intro after a short delay
	if not _intro_played:
		_play_intro()

	# Check for spawn point
	var spawn_id = GameManager.get_flag("spawn_point")
	if spawn_id:
		var spawn := get_node_or_null("SpawnPoints/" + str(spawn_id))
		if spawn:
			player.global_position = spawn.global_position
			player.global_rotation = spawn.global_rotation
		GameManager.set_flag("spawn_point", null)


func _build_geometry() -> void:
	var geo := Node3D.new()
	geo.name = "Geometry"
	add_child(geo)

	# === FLOOR ===
	# Main floor
	GeometryBuilder.create_floor(geo, Vector3(0, -0.05, 0), 12, 14, COLOR_FLOOR, "MainFloor")

	# === OUTER WALLS ===
	# North wall (Z = -7)
	GeometryBuilder.create_wall(geo,
		Vector3(-6, 0, -7), Vector3(6, 0, -7),
		WALL_HEIGHT, WALL_THICKNESS, COLOR_WALL, "WallNorth")

	# South wall (Z = 7)
	GeometryBuilder.create_wall(geo,
		Vector3(-6, 0, 7), Vector3(6, 0, 7),
		WALL_HEIGHT, WALL_THICKNESS, COLOR_WALL, "WallSouth")

	# East wall (X = 6)
	GeometryBuilder.create_wall(geo,
		Vector3(6, 0, -7), Vector3(6, 0, 7),
		WALL_HEIGHT, WALL_THICKNESS, COLOR_WALL, "WallEast")

	# West wall (X = -6)
	GeometryBuilder.create_wall(geo,
		Vector3(-6, 0, -7), Vector3(-6, 0, 7),
		WALL_HEIGHT, WALL_THICKNESS, COLOR_WALL_DARK, "WallWest")

	# === INNER WALLS (dividing rooms) ===
	# Horizontal divider between study and lower rooms (Z = -2)
	# With gap in middle for doorway
	GeometryBuilder.create_wall(geo,
		Vector3(-6, 0, -2), Vector3(-1.0, 0, -2),
		WALL_HEIGHT, WALL_THICKNESS, COLOR_WALL, "InnerWall_StudyW")
	GeometryBuilder.create_wall(geo,
		Vector3(1.0, 0, -2), Vector3(6, 0, -2),
		WALL_HEIGHT, WALL_THICKNESS, COLOR_WALL, "InnerWall_StudyE")

	# Vertical divider between hallway and living room (X = -2)
	# From inner wall to south wall, with gap for doorway
	GeometryBuilder.create_wall(geo,
		Vector3(-2, 0, -2), Vector3(-2, 0, 1.0),
		WALL_HEIGHT, WALL_THICKNESS, COLOR_WALL, "InnerWall_HallN")
	GeometryBuilder.create_wall(geo,
		Vector3(-2, 0, 3.0), Vector3(-2, 0, 7),
		WALL_HEIGHT, WALL_THICKNESS, COLOR_WALL, "InnerWall_HallS")

	# Horizontal divider between living room / entry (Z = 4)
	# East side only (living room to entry)
	GeometryBuilder.create_wall(geo,
		Vector3(-2, 0, 4), Vector3(6, 0, 4),
		WALL_HEIGHT, WALL_THICKNESS, COLOR_WALL, "InnerWall_EntryE")

	# === CEILING ===
	GeometryBuilder.create_box(geo, Vector3(0, WALL_HEIGHT, 0),
		Vector3(12, 0.1, 14), COLOR_CEILING, "Ceiling", false)


func _build_furniture() -> void:
	var furn := Node3D.new()
	furn.name = "Furniture"
	add_child(furn)

	# === STUDY (North room, Z -7 to -2) ===
	# Father's desk (large, near north wall)
	GeometryBuilder.create_box(furn, Vector3(3, 0.4, -5.5),
		Vector3(2.0, 0.8, 1.0), COLOR_FURNITURE, "Desk")

	# Chair behind desk
	GeometryBuilder.create_box(furn, Vector3(3, 0.3, -4.2),
		Vector3(0.6, 0.6, 0.6), COLOR_FURNITURE_LIGHT, "Chair")

	# Bookshelf against east wall
	GeometryBuilder.create_box(furn, Vector3(5.5, 1.2, -4.5),
		Vector3(0.8, 2.4, 2.0), COLOR_FURNITURE, "Bookshelf")

	# Small cabinet
	GeometryBuilder.create_box(furn, Vector3(-4.5, 0.4, -5),
		Vector3(1.5, 0.8, 0.8), COLOR_FURNITURE, "Cabinet")

	# Rug (flat, no collision)
	GeometryBuilder.create_box(furn, Vector3(1, 0.01, -4.5),
		Vector3(4, 0.02, 3), Color(0.3, 0.12, 0.08), "StudyRug", false)

	# === LIVING ROOM (East side, Z -2 to 4, X -2 to 6) ===
	# Couch
	GeometryBuilder.create_box(furn, Vector3(4, 0.35, 1),
		Vector3(2.5, 0.7, 1.0), Color(0.25, 0.15, 0.1), "Couch")

	# Coffee table
	GeometryBuilder.create_box(furn, Vector3(2.5, 0.25, 1),
		Vector3(1.2, 0.5, 0.6), COLOR_FURNITURE_LIGHT, "CoffeeTable")

	# TV cabinet (1970s tube TV)
	GeometryBuilder.create_box(furn, Vector3(0, 0.5, -1.5),
		Vector3(1.5, 1.0, 0.8), COLOR_FURNITURE, "TVCabinet")

	# === HALLWAY (West side, Z -2 to 7, X -6 to -2) ===
	# Hall table
	GeometryBuilder.create_box(furn, Vector3(-4, 0.35, 0),
		Vector3(1.0, 0.7, 0.5), COLOR_FURNITURE_LIGHT, "HallTable")

	# Coat rack (thin, tall)
	GeometryBuilder.create_box(furn, Vector3(-5.5, 0.8, 1.5),
		Vector3(0.3, 1.6, 0.3), COLOR_FURNITURE, "CoatRack")

	# === ENTRY (South, Z 4 to 7) ===
	# Entry table with flashlight
	GeometryBuilder.create_box(furn, Vector3(3, 0.35, 5.5),
		Vector3(1.2, 0.7, 0.6), COLOR_FURNITURE_LIGHT, "EntryTable")

	# Shoe rack
	GeometryBuilder.create_box(furn, Vector3(-0.5, 0.2, 6.5),
		Vector3(1.5, 0.4, 0.5), COLOR_FURNITURE, "ShoeRack")


func _build_lighting() -> void:
	var lights := Node3D.new()
	lights.name = "Lighting"
	add_child(lights)

	# Study - dim overhead (flickering effect can be added)
	GeometryBuilder.create_light(lights, Vector3(2, 2.7, -4.5),
		Color(1.0, 0.85, 0.6), 0.6, 6.0)

	# Living room - slightly warmer
	GeometryBuilder.create_light(lights, Vector3(2, 2.7, 1),
		Color(1.0, 0.9, 0.7), 0.4, 5.0)

	# Hallway - cold, dim
	GeometryBuilder.create_light(lights, Vector3(-4, 2.7, 0),
		Color(0.7, 0.75, 0.9), 0.25, 4.0)

	# Entry - very dim
	GeometryBuilder.create_light(lights, Vector3(0, 2.7, 5.5),
		Color(0.8, 0.75, 0.65), 0.2, 4.0)


func _build_cameras() -> void:
	var cam_mgr := FixedCameraManager.new()
	cam_mgr.name = "FixedCameraManager"
	add_child(cam_mgr)

	var cameras := Node3D.new()
	cameras.name = "Cameras"
	add_child(cameras)

	var zones := Node3D.new()
	zones.name = "CameraZones"
	add_child(zones)

	# --- CAMERA 1: Entry overview ---
	# Looking north from south wall corner, shows entry area
	var cam1 := Camera3D.new()
	cam1.name = "Cam_Entry"
	cam1.fov = 55.0
	cam1.position = Vector3(4.5, 2.8, 6.5)
	cam1.rotation_degrees = Vector3(-20, -160, 0)
	cam1.current = true
	cameras.add_child(cam1)

	_create_camera_zone(zones, "Zone_Entry", Vector3(1, 1.5, 5.5),
		Vector3(8, 3, 4), cam1, "Entry")

	# --- CAMERA 2: Living room ---
	# High angle from east wall
	var cam2 := Camera3D.new()
	cam2.name = "Cam_LivingRoom"
	cam2.fov = 60.0
	cam2.position = Vector3(5.5, 2.5, -0.5)
	cam2.rotation_degrees = Vector3(-15, -130, 0)
	cameras.add_child(cam2)

	_create_camera_zone(zones, "Zone_LivingRoom", Vector3(2, 1.5, 1),
		Vector3(7, 3, 5), cam2, "Living Room")

	# --- CAMERA 3: Study (wide) ---
	# From southwest corner of study, looking northeast
	var cam3 := Camera3D.new()
	cam3.name = "Cam_Study"
	cam3.fov = 65.0
	cam3.position = Vector3(-5, 2.4, -2.5)
	cam3.rotation_degrees = Vector3(-10, 35, 0)
	cameras.add_child(cam3)

	_create_camera_zone(zones, "Zone_Study", Vector3(0, 1.5, -4.5),
		Vector3(10, 3, 4), cam3, "Study")

	# --- CAMERA 4: Study desk close-up ---
	# Overhead angle focused on the desk
	var cam4 := Camera3D.new()
	cam4.name = "Cam_StudyDesk"
	cam4.fov = 50.0
	cam4.position = Vector3(3, 2.8, -3.5)
	cam4.rotation_degrees = Vector3(-35, 180, 0)
	cameras.add_child(cam4)

	_create_camera_zone(zones, "Zone_StudyDesk", Vector3(3, 1.5, -5),
		Vector3(3, 3, 2.5), cam4, "Study Desk")

	# --- CAMERA 5: Hallway ---
	# Looking down the hallway from north end
	var cam5 := Camera3D.new()
	cam5.name = "Cam_Hallway"
	cam5.fov = 60.0
	cam5.position = Vector3(-4, 2.2, -1.5)
	cam5.rotation_degrees = Vector3(-8, 0, 0)
	cameras.add_child(cam5)

	_create_camera_zone(zones, "Zone_Hallway", Vector3(-4, 1.5, 1.5),
		Vector3(3.5, 3, 6), cam5, "Hallway")


func _create_camera_zone(parent: Node3D, zone_name: String, pos: Vector3,
		size: Vector3, camera: Camera3D, display_name: String) -> void:
	var zone := Area3D.new()
	zone.name = zone_name
	zone.position = pos
	zone.collision_layer = 0
	zone.collision_mask = 2  # Player
	zone.set_script(load("res://scripts/camera/camera_zone.gd"))
	zone.set("camera_name", display_name)

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	zone.add_child(shape)
	parent.add_child(zone)

	# Set camera path after adding to tree
	zone.camera = camera


func _build_interactables() -> void:
	var inter := Node3D.new()
	inter.name = "Interactables"
	add_child(inter)

	# Father's journal on the desk
	_create_examine(inter, "FatherJournal", Vector3(3.5, 0.9, -5.5),
		Vector3(0.4, 0.08, 0.3), COLOR_FURNITURE,
		"Read journal",
		"Father's Journal (Early)",
		"March 14, 1971\n\nThe others have agreed. We will meet at the old mill every third night. What we seek cannot be found in scripture alone. There are older texts, older truths. Harold brought the book from his trip east - leather-bound, pages thin as insect wings. The language is unlike anything I've studied.\n\nWe are seven now. That feels right. Seven pillars.\n\n- E.M.",
		"father_journal_1", "father_journal_1", true)

	# Family photograph on the wall
	_create_examine(inter, "FamilyPhoto", Vector3(5.5, 1.6, -3),
		Vector3(0.05, 0.4, 0.3), COLOR_FURNITURE_LIGHT,
		"Look at photo",
		"",
		"A family photograph. Father, mother, and a young boy - me. We look happy. Mother's smile doesn't reach her eyes.",
		"", "")

	# Bookshelf
	_create_examine(inter, "BookshelfExamine", Vector3(5.0, 1.2, -4.5),
		Vector3(0.5, 0.5, 0.5), COLOR_FURNITURE,
		"Examine bookshelf",
		"",
		"Religious texts, mostly. But some of these titles... 'The Ember Doctrine.' 'Rites of the Threshold.' These aren't any theology I recognize. One book is missing from the shelf - there's a gap with dust around it.",
		"", "")

	# Window in living room
	_create_examine(inter, "WindowExamine", Vector3(5.8, 1.5, 2),
		Vector3(0.1, 0.8, 1.0), Color(0.1, 0.1, 0.15, 0.5),
		"Look outside",
		"",
		"The fog is impenetrable. I can barely see the front yard. Something about the way it moves... it almost looks deliberate. Like it's breathing.",
		"", "")

	# TV
	_create_examine(inter, "TVExamine", Vector3(0, 0.7, -1.5),
		Vector3(0.6, 0.5, 0.5), Color(0.15, 0.15, 0.15),
		"Examine TV",
		"",
		"An old Zenith television. The screen shows nothing but static. I don't remember turning it on.",
		"", "")

	# Flashlight on entry table
	_create_pickup(inter, "FlashlightPickup", Vector3(3, 0.8, 5.5),
		Vector3(0.3, 0.1, 0.1), Color(0.5, 0.5, 0.4),
		"flashlight",
		"Found a flashlight. Press F to toggle it on and off.")

	# Locked basement door
	_create_door(inter, "BasementDoor", Vector3(-5.8, 1.0, -0.5),
		"marsh_basement", true, "house_key",
		"The basement door is locked. A heavy padlock holds it shut. What was father keeping down there?",
		"The key turns with a grinding sound. The padlock falls away.")

	# Front door (to main street)
	_create_door(inter, "FrontDoor", Vector3(0, 1.0, 6.8),
		"", false, "",
		"", "",
		"res://scenes/levels/main_street.tscn", "from_marsh_house")

	# Mysterious scratch marks on hallway wall
	_create_examine(inter, "ScratchMarks", Vector3(-5.5, 0.8, 3),
		Vector3(0.1, 0.6, 0.8), COLOR_WALL_DARK,
		"Examine wall",
		"",
		"Scratch marks on the wall, near the floor. Like something was dragged. Or someone was trying to hold on.",
		"", "")

	# Hall table drawer
	_create_examine(inter, "HallDrawer", Vector3(-4, 0.35, 0),
		Vector3(0.5, 0.3, 0.3), COLOR_FURNITURE_LIGHT,
		"Open drawer",
		"",
		"Inside the drawer: a set of house keys on a brass ring, and a faded note reading 'Do not go to the mill after dark.' The handwriting is mother's.",
		"", "house_key", true)

	# Coat rack
	_create_examine(inter, "CoatRack", Vector3(-5.5, 0.8, 1.5),
		Vector3(0.3, 0.3, 0.3), COLOR_FURNITURE,
		"Check coat",
		"",
		"Father's old coat. It smells like pipe tobacco and something else... something earthy and sour. There's ash in the pockets. Not cigarette ash. Something darker.",
		"", "")


func _create_examine(parent: Node3D, obj_name: String, pos: Vector3,
		visual_size: Vector3, color: Color, prompt: String,
		title: String, text: String, doc_id: String = "",
		gives_item_id: String = "", is_one_shot: bool = false) -> void:
	var area := Area3D.new()
	area.name = obj_name
	area.position = pos
	area.collision_layer = 4
	area.collision_mask = 0
	area.set_script(load("res://scripts/interaction/examine_object.gd"))
	area.set("interaction_prompt", prompt)
	area.set("examine_title", title)
	area.set("examine_text", text)
	area.set("document_id", doc_id)
	area.set("gives_item", gives_item_id)
	area.set("one_shot", is_one_shot)

	# Visual mesh
	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "Mesh"
	var mesh := BoxMesh.new()
	mesh.size = visual_size
	mesh_inst.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_inst.material_override = mat
	area.add_child(mesh_inst)

	# Interaction collision (larger than visual for easy targeting)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(maxf(visual_size.x, 1.0), maxf(visual_size.y, 1.0), maxf(visual_size.z, 1.0))
	shape.shape = box
	area.add_child(shape)

	parent.add_child(area)


func _create_pickup(parent: Node3D, obj_name: String, pos: Vector3,
		visual_size: Vector3, color: Color, item_id: String,
		message: String) -> void:
	var area := Area3D.new()
	area.name = obj_name
	area.position = pos
	area.collision_layer = 4
	area.collision_mask = 0
	area.set_script(load("res://scripts/interaction/pickup_item.gd"))
	area.set("item_id", item_id)
	area.set("pickup_message", message)
	area.set("interaction_prompt", "Pick up")

	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "Mesh"
	var mesh := BoxMesh.new()
	mesh.size = visual_size
	mesh_inst.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_inst.material_override = mat
	area.add_child(mesh_inst)

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, 1.0, 1.0)
	shape.shape = box
	area.add_child(shape)

	parent.add_child(area)


func _create_door(parent: Node3D, obj_name: String, pos: Vector3,
		door_id: String, is_locked: bool, key_item: String,
		locked_msg: String, unlock_msg: String,
		target_scene: String = "", spawn_id: String = "") -> void:
	var area := Area3D.new()
	area.name = obj_name
	area.position = pos
	area.collision_layer = 4
	area.collision_mask = 0
	area.set_script(load("res://scripts/interaction/door.gd"))
	area.set("door_id", door_id)
	area.set("is_locked", is_locked)
	area.set("key_item_id", key_item)
	area.set("locked_message", locked_msg)
	area.set("unlock_message", unlock_msg)
	area.set("interaction_prompt", "Door")

	if target_scene != "":
		area.set("is_scene_door", true)
		area.set("target_scene", target_scene)
		area.set("target_spawn_id", spawn_id)

	# Door visual
	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "Mesh"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.0, 2.2, 0.1)
	mesh_inst.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = COLOR_DOOR
	mesh_inst.material_override = mat
	area.add_child(mesh_inst)

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.5, 2.5, 1.0)
	shape.shape = box
	area.add_child(shape)

	parent.add_child(area)


func _play_intro() -> void:
	_intro_played = true
	await get_tree().create_timer(1.5).timeout
	if hud:
		hud.show_dialogue("The letter said father had passed. After twenty years, I never thought I'd come back to Greywater Falls.")
		await get_tree().create_timer(0.5).timeout
		hud.show_dialogue("The fog was already here when I arrived. It hadn't lifted in days, the attorney told me.")

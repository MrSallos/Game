class_name GeometryBuilder
extends RefCounted
## Utility for building simple 3D geometry programmatically
## Used for level construction with precise dimensions

static func create_box(parent: Node3D, pos: Vector3, size: Vector3,
		color: Color, name_hint: String = "Box",
		is_static: bool = true) -> Node3D:
	var node: Node3D

	if is_static:
		var body := StaticBody3D.new()
		body.name = name_hint
		body.collision_layer = 1  # Environment
		body.collision_mask = 0
		body.position = pos

		var mesh_inst := MeshInstance3D.new()
		mesh_inst.name = "Mesh"
		var mesh := BoxMesh.new()
		mesh.size = size
		mesh_inst.mesh = mesh

		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mesh_inst.material_override = mat

		var shape := CollisionShape3D.new()
		shape.name = "Collision"
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape

		body.add_child(mesh_inst)
		body.add_child(shape)
		parent.add_child(body)
		node = body
	else:
		var mesh_inst := MeshInstance3D.new()
		mesh_inst.name = name_hint
		mesh_inst.position = pos
		var mesh := BoxMesh.new()
		mesh.size = size
		mesh_inst.mesh = mesh

		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mesh_inst.material_override = mat

		parent.add_child(mesh_inst)
		node = mesh_inst

	return node


static func create_floor(parent: Node3D, pos: Vector3, width: float, depth: float,
		color: Color, name_hint: String = "Floor") -> StaticBody3D:
	return create_box(parent, pos, Vector3(width, 0.1, depth), color, name_hint) as StaticBody3D


static func create_wall(parent: Node3D, start: Vector3, end: Vector3,
		height: float, thickness: float, color: Color,
		name_hint: String = "Wall") -> StaticBody3D:
	var center := (start + end) * 0.5
	center.y = height * 0.5
	var length := start.distance_to(end)
	var direction := (end - start).normalized()
	var angle := atan2(direction.x, direction.z)

	var body := StaticBody3D.new()
	body.name = name_hint
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = center
	body.rotation.y = angle

	var mesh_inst := MeshInstance3D.new()
	mesh_inst.name = "Mesh"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(thickness, height, length)
	mesh_inst.mesh = mesh

	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_inst.material_override = mat

	var shape := CollisionShape3D.new()
	shape.name = "Collision"
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(thickness, height, length)
	shape.shape = box_shape

	body.add_child(mesh_inst)
	body.add_child(shape)
	parent.add_child(body)
	return body


static func create_light(parent: Node3D, pos: Vector3, color: Color,
		energy: float, range_val: float, shadows: bool = true) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = "Light"
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = range_val
	light.omni_attenuation = 1.5
	light.shadow_enabled = shadows
	parent.add_child(light)
	return light

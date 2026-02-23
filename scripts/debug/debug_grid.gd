@tool
class_name DebugGrid
extends Node3D
## DebugGrid - Visual coordinate grid for development
## Renders a floor grid with coordinate labels at regular intervals
## Toggle visibility with F3 key. Remove from scenes for final build.

@export var grid_size: float = 50.0  ## Total grid extent in each direction
@export var cell_size: float = 1.0  ## Distance between minor grid lines
@export var major_every: int = 5  ## Major line every N cells
@export var label_every: int = 5  ## Coordinate label every N cells
@export var grid_height: float = 0.01  ## Y offset to prevent z-fighting
@export var show_axis_pillars: bool = true  ## Show vertical pillars at axes
@export var show_coordinate_labels: bool = true

var _grid_mesh: MeshInstance3D
var _labels: Array[Node3D] = []
var _axis_pillars: Array[MeshInstance3D] = []


func _ready() -> void:
	add_to_group("debug_grid")

	_create_grid_mesh()
	if show_coordinate_labels:
		_create_coordinate_labels()
	if show_axis_pillars:
		_create_axis_pillars()

	# Start hidden unless in editor
	if not Engine.is_editor_hint():
		visible = false


func _create_grid_mesh() -> void:
	_grid_mesh = MeshInstance3D.new()
	add_child(_grid_mesh)

	var mesh := PlaneMesh.new()
	mesh.size = Vector2(grid_size * 2, grid_size * 2)
	mesh.subdivide_width = 0
	mesh.subdivide_depth = 0
	_grid_mesh.mesh = mesh
	_grid_mesh.position.y = grid_height

	# Apply debug grid shader
	var mat := ShaderMaterial.new()
	var shader := load("res://assets/shaders/debug_grid.gdshader") as Shader
	if shader:
		mat.shader = shader
		mat.set_shader_parameter("grid_spacing", cell_size)
		mat.set_shader_parameter("major_grid_every", float(major_every))
		mat.set_shader_parameter("grid_color", Color(0, 1, 0, 0.3))
		mat.set_shader_parameter("major_grid_color", Color(0, 1, 0, 0.6))
		mat.set_shader_parameter("x_axis_color", Color(1, 0.2, 0.2, 0.9))
		mat.set_shader_parameter("z_axis_color", Color(0.2, 0.2, 1, 0.9))
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_grid_mesh.material_override = mat
	else:
		# Fallback: simple transparent material
		var simple_mat := StandardMaterial3D.new()
		simple_mat.albedo_color = Color(0, 1, 0, 0.2)
		simple_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		simple_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_grid_mesh.material_override = simple_mat


func _create_coordinate_labels() -> void:
	var extent := int(grid_size)

	# X-axis labels (along X, at Z=0)
	for x in range(-extent, extent + 1, label_every):
		if x == 0:
			continue
		_add_label(Vector3(x, grid_height + 0.15, 0.3), str(x), Color.RED)

	# Z-axis labels (along Z, at X=0)
	for z in range(-extent, extent + 1, label_every):
		if z == 0:
			continue
		_add_label(Vector3(0.3, grid_height + 0.15, z), str(z), Color.CORNFLOWER_BLUE)

	# Origin label
	_add_label(Vector3(0.3, grid_height + 0.15, 0.3), "0,0", Color.WHITE)

	# Axis name labels
	_add_label(Vector3(extent * 0.9, grid_height + 0.5, 0), "X+", Color.RED, 24)
	_add_label(Vector3(-extent * 0.9, grid_height + 0.5, 0), "X-", Color.RED, 24)
	_add_label(Vector3(0, grid_height + 0.5, extent * 0.9), "Z+", Color.CORNFLOWER_BLUE, 24)
	_add_label(Vector3(0, grid_height + 0.5, -extent * 0.9), "Z-", Color.CORNFLOWER_BLUE, 24)


func _add_label(pos: Vector3, text: String, color: Color, font_size: int = 16) -> void:
	var label3d := Label3D.new()
	label3d.text = text
	label3d.font_size = font_size
	label3d.modulate = color
	label3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label3d.no_depth_test = true
	label3d.position = pos
	label3d.pixel_size = 0.005
	add_child(label3d)
	_labels.append(label3d)


func _create_axis_pillars() -> void:
	# Vertical pillars at axis intersections for height reference
	var pillar_height := 3.0

	# Y-axis pillar at origin
	var y_pillar := _make_pillar(Vector3(0, pillar_height * 0.5, 0),
		Vector3(0.03, pillar_height, 0.03), Color.GREEN)
	add_child(y_pillar)
	_axis_pillars.append(y_pillar)

	# Y+ label
	var y_label := Label3D.new()
	y_label.text = "Y+"
	y_label.font_size = 24
	y_label.modulate = Color.GREEN
	y_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	y_label.no_depth_test = true
	y_label.position = Vector3(0, pillar_height + 0.3, 0)
	y_label.pixel_size = 0.005
	add_child(y_label)
	_labels.append(y_label)

	# Height markers every 1 unit
	for y in range(1, int(pillar_height) + 1):
		_add_label(Vector3(0.2, float(y), 0.0), "y=%d" % y, Color.GREEN, 12)


func _make_pillar(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos

	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = mat

	return mi

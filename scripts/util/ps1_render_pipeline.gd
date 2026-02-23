class_name PS1RenderPipeline
extends SubViewportContainer
## PS1 rendering pipeline
## Renders the scene at low resolution, then upscales with post-processing
## Add this as a parent of a SubViewport in your scene to enable PS1 rendering

@export var render_width: int = 320  ## Internal render width (PS1 = 320)
@export var render_height: int = 240  ## Internal render height (PS1 = 240)
@export var enable_post_processing: bool = true

var _post_process_material: ShaderMaterial


func _ready() -> void:
	# Set up the SubViewport rendering
	stretch = true
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var viewport := get_child(0) as SubViewport
	if viewport:
		viewport.size = Vector2i(render_width, render_height)
		viewport.canvas_cull_mask = 1
		viewport.scaling_3d_mode = SubViewport.SCALING_3D_MODE_BILINEAR
		viewport.msaa_3d = SubViewport.MSAA_DISABLED

	# Apply post-processing shader
	if enable_post_processing:
		var shader := load("res://assets/shaders/ps1_post_process.gdshader") as Shader
		if shader:
			_post_process_material = ShaderMaterial.new()
			_post_process_material.shader = shader
			material = _post_process_material


func set_resolution(width: int, height: int) -> void:
	render_width = width
	render_height = height
	var viewport := get_child(0) as SubViewport
	if viewport:
		viewport.size = Vector2i(width, height)

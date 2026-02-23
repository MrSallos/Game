shader_type spatial;
render_mode unshaded, cull_disabled;

// Debug coordinate grid shader - renders grid lines with coordinate labels
uniform vec4 grid_color : source_color = vec4(0.0, 1.0, 0.0, 0.4);
uniform vec4 major_grid_color : source_color = vec4(0.0, 1.0, 0.0, 0.7);
uniform vec4 x_axis_color : source_color = vec4(1.0, 0.0, 0.0, 0.9);
uniform vec4 z_axis_color : source_color = vec4(0.0, 0.0, 1.0, 0.9);
uniform float grid_spacing = 1.0;
uniform float major_grid_every = 5.0;
uniform float line_width = 0.02;
uniform float major_line_width = 0.04;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Calculate grid lines
	vec2 grid_uv = world_pos.xz / grid_spacing;
	vec2 major_uv = world_pos.xz / (grid_spacing * major_grid_every);

	vec2 grid_fract = abs(fract(grid_uv - 0.5) - 0.5);
	vec2 major_fract = abs(fract(major_uv - 0.5) - 0.5);

	float minor_line = min(grid_fract.x, grid_fract.y);
	float major_line = min(major_fract.x, major_fract.y);

	// Axis lines
	float x_axis = abs(world_pos.z);
	float z_axis = abs(world_pos.x);

	vec4 final_color = vec4(0.0);

	// Layer: minor grid
	float minor_mask = 1.0 - smoothstep(line_width * 0.5, line_width, minor_line * grid_spacing);
	final_color = mix(final_color, grid_color, minor_mask * grid_color.a);

	// Layer: major grid
	float major_mask = 1.0 - smoothstep(major_line_width * 0.5, major_line_width, major_line * grid_spacing * major_grid_every);
	final_color = mix(final_color, major_grid_color, major_mask * major_grid_color.a);

	// Layer: X axis (red line along X where Z ~= 0)
	float x_axis_mask = 1.0 - smoothstep(major_line_width, major_line_width * 2.0, x_axis);
	final_color = mix(final_color, x_axis_color, x_axis_mask * x_axis_color.a);

	// Layer: Z axis (blue line along Z where X ~= 0)
	float z_axis_mask = 1.0 - smoothstep(major_line_width, major_line_width * 2.0, z_axis);
	final_color = mix(final_color, z_axis_color, z_axis_mask * z_axis_color.a);

	ALBEDO = final_color.rgb;
	ALPHA = final_color.a;
}

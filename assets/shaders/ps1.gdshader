shader_type spatial;
render_mode unshaded, fog_disabled;

// PS1-style vertex snapping and affine texture mapping shader
uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_enable;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform float vertex_snap_intensity : hint_range(0.0, 1.0) = 0.5;
uniform float snap_resolution : hint_range(32.0, 320.0) = 160.0;
uniform float affine_intensity : hint_range(0.0, 1.0) = 0.5;
uniform float color_depth : hint_range(2.0, 32.0) = 16.0;
uniform float darkness_multiplier : hint_range(0.0, 2.0) = 1.0;
uniform bool receive_fog = true;
uniform vec4 fog_color : source_color = vec4(0.05, 0.05, 0.07, 1.0);
uniform float fog_start = 2.0;
uniform float fog_end = 20.0;
uniform float fog_density : hint_range(0.0, 1.0) = 0.8;

varying float vertex_distance;
varying vec3 vertex_world_pos;

void vertex() {
	// Transform to clip space
	vec4 clip_pos = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);

	// Vertex snapping (PS1 jitter effect)
	if (vertex_snap_intensity > 0.0) {
		float snap = snap_resolution;
		vec4 snapped = clip_pos;
		snapped.xyz = clip_pos.xyz / clip_pos.w;
		snapped.x = floor(snapped.x * snap + 0.5) / snap;
		snapped.y = floor(snapped.y * snap + 0.5) / snap;
		snapped.xyz *= clip_pos.w;
		clip_pos = mix(clip_pos, snapped, vertex_snap_intensity);
	}

	POSITION = clip_pos;

	// Store distance for fog
	vertex_distance = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	vertex_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;

	// Affine texture mapping - divide UVs by W for PS1 warping
	if (affine_intensity > 0.0) {
		UV = mix(UV, UV * clip_pos.w, affine_intensity);
	}
}

void fragment() {
	// Recover affine-mapped UVs
	vec2 uv = UV;

	vec4 tex_color = texture(albedo_texture, uv) * albedo_color;

	// Color depth reduction (posterization)
	vec3 color = tex_color.rgb;
	if (color_depth < 32.0) {
		color = floor(color * color_depth) / color_depth;
	}

	// Apply darkness
	color *= darkness_multiplier;

	// Apply fog
	if (receive_fog) {
		float fog_factor = clamp((vertex_distance - fog_start) / (fog_end - fog_start), 0.0, fog_density);
		color = mix(color, fog_color.rgb, fog_factor);
	}

	ALBEDO = color;
	ALPHA = tex_color.a;
}

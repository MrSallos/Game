shader_type canvas_item;

// PS1 post-processing: resolution reduction, color banding, and dither
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float color_depth : hint_range(2.0, 64.0) = 15.0;
uniform float dither_strength : hint_range(0.0, 1.0) = 0.15;
uniform float darkness : hint_range(0.0, 1.0) = 0.1;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.4;
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.08;
uniform float noise_strength : hint_range(0.0, 0.1) = 0.02;

// 4x4 Bayer dither matrix
float dither_matrix(vec2 pos) {
	int x = int(mod(pos.x, 4.0));
	int y = int(mod(pos.y, 4.0));
	int index = x + y * 4;
	float dither[16] = float[16](
		0.0, 8.0, 2.0, 10.0,
		12.0, 4.0, 14.0, 6.0,
		3.0, 11.0, 1.0, 9.0,
		15.0, 7.0, 13.0, 5.0
	);
	return dither[index] / 16.0 - 0.5;
}

float rand(vec2 co) {
	return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec4 color = texture(screen_texture, SCREEN_UV);

	// Color depth reduction with dithering
	float dither = dither_matrix(FRAGCOORD.xy) * dither_strength;
	color.rgb += dither / color_depth;
	color.rgb = floor(color.rgb * color_depth) / color_depth;

	// Subtle film grain
	float grain = (rand(SCREEN_UV + vec2(TIME * 0.1, 0.0)) - 0.5) * noise_strength;
	color.rgb += vec3(grain);

	// Scanlines
	float scanline = sin(FRAGCOORD.y * 3.14159) * 0.5 + 0.5;
	color.rgb -= scanline * scanline_strength;

	// Vignette
	vec2 center = SCREEN_UV - vec2(0.5);
	float vignette = 1.0 - dot(center, center) * vignette_strength * 2.0;
	color.rgb *= vignette;

	// Overall darkness
	color.rgb *= (1.0 - darkness);

	COLOR = color;
}

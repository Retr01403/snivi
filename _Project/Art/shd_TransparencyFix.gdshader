shader_type canvas_item;

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	
	// If pixel is mostly transparent already, skip
	if (color.a < 0.1) {
		discard;
	}
	
	// Calculate color saturation to distinguish background from subject
	float max_c = max(max(color.r, color.g), color.b);
	float min_c = min(min(color.r, color.g), color.b);
	float diff = max_c - min_c;
	
	// Background is typically gray/white (low saturation, high brightness)
	// Subject has color (higher saturation)
	float brightness = (color.r + color.g + color.b) / 3.0;
	
	// Discard near-white pixels (backgrounds, artifacts)
	if (brightness > 0.85 && diff < 0.15) {
		discard;
	}
	
	// Discard mid-gray checkerboard patterns 
	if (brightness > 0.4 && brightness < 0.95 && diff < 0.12) {
		discard;
	}
	
	COLOR = color;
}

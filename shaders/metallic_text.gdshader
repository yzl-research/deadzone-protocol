shader_type canvas_item;

uniform vec4 top_color : source_color = vec4(0.933, 0.957, 0.980, 1.0);
uniform vec4 mid_color : source_color = vec4(0.776, 0.820, 0.871, 1.0);
uniform vec4 bot_color : source_color = vec4(0.514, 0.565, 0.627, 1.0);
uniform float brush_strength : hint_range(0.0, 0.25) = 0.07;
uniform float rim_strength : hint_range(0.0, 0.5) = 0.24;
uniform float bevel_shadow : hint_range(0.0, 0.4) = 0.14;

void fragment() {
	vec4 base = COLOR;
	float lum = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	// Keep dark comic outlines and etched shadows solid; shade bright glyph fills only
	float fill_mask = smoothstep(0.18, 0.42, lum);
	float v = clamp(fract(SCREEN_UV.y * 22.0), 0.0, 1.0);
	vec3 grad = v < 0.42
		? mix(top_color.rgb, mid_color.rgb, v / 0.42)
		: mix(mid_color.rgb, bot_color.rgb, (v - 0.42) / 0.58);
	// Fine horizontal brushed-steel grain
	float brush = (sin(SCREEN_UV.y * 560.0 + sin(SCREEN_UV.x * 120.0) * 0.4) * 0.5 + 0.5) * brush_strength;
	// Crisp top specular lip + recessed bottom edge (stamped/etched steel look)
	float top_rim = smoothstep(0.20, 0.0, v) * rim_strength;
	float bot_groove = smoothstep(0.76, 1.0, v) * bevel_shadow;
	vec3 metal_rgb = clamp(grad + vec3(top_rim - brush - bot_groove), 0.0, 1.0);
	// Multiply gently with base luminance so tinted rarity labels stay readable while neutral steel pops
	vec3 shaded = mix(metal_rgb * base.rgb, metal_rgb, smoothstep(0.70, 0.92, lum) * 0.35);
	COLOR = vec4(mix(base.rgb, shaded, fill_mask), base.a);
}

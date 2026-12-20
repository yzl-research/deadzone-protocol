shader_type canvas_item;

uniform vec4 rim_color : source_color = vec4(0.86, 0.90, 0.96, 0.92);
uniform float rim_width : hint_range(0.5, 4.0) = 1.6;
uniform float brightness_boost : hint_range(0.0, 0.35) = 0.08;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * rim_width;
	float max_a = 0.0;
	max_a = max(max_a, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
	max_a = max(max_a, texture(TEXTURE, UV + vec2(-px.x, 0.0)).a);
	max_a = max(max_a, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
	max_a = max(max_a, texture(TEXTURE, UV + vec2(0.0, -px.y)).a);
	max_a = max(max_a, texture(TEXTURE, UV + vec2(px.x, px.y)).a);
	max_a = max(max_a, texture(TEXTURE, UV + vec2(-px.x, px.y)).a);
	max_a = max(max_a, texture(TEXTURE, UV + vec2(px.x, -px.y)).a);
	max_a = max(max_a, texture(TEXTURE, UV + vec2(-px.x, -px.y)).a);
	if (tex.a < 0.12 && max_a > 0.20) {
		COLOR = vec4(rim_color.rgb, rim_color.a * max_a);
	} else {
		vec3 boosted = clamp(tex.rgb + vec3(brightness_boost) * tex.a, 0.0, 1.0);
		COLOR = vec4(boosted, tex.a) * COLOR;
	}
}

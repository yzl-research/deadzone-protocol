shader_type canvas_item;

uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.96, 0.92, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rim_color : source_color = vec4(0.62, 0.69, 0.77, 1.0);
uniform float brightness_lift : hint_range(0.8, 1.6) = 1.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 lifted = clamp(tex.rgb * brightness_lift, 0.0, 1.0);
	float alpha = tex.a;
	vec3 out_rgb = lifted;

	if (rim_strength > 0.001) {
		vec2 px = TEXTURE_PIXEL_SIZE * 1.4;
		float a_l = texture(TEXTURE, UV + vec2(-px.x, 0.0)).a;
		float a_r = texture(TEXTURE, UV + vec2(px.x, 0.0)).a;
		float a_u = texture(TEXTURE, UV + vec2(0.0, -px.y)).a;
		float a_d = texture(TEXTURE, UV + vec2(0.0, px.y)).a;
		float neighbor_max = max(max(a_l, a_r), max(a_u, a_d));
		float neighbor_min = min(min(a_l, a_r), min(a_u, a_d));

		if (alpha > 0.15) {
			// Inner subtle rim edge on opaque silhouette
			float inner_edge = clamp((1.0 - neighbor_min) * 0.85, 0.0, 1.0);
			out_rgb = mix(out_rgb, rim_color.rgb, inner_edge * rim_strength * 0.42);
		} else if (neighbor_max > 0.2) {
			// Crisp outer silhouette rim halo for dark wasteland readability
			out_rgb = rim_color.rgb;
			alpha = neighbor_max * rim_strength * 0.55;
		}
	}

	vec3 rgb = mix(out_rgb, flash_color.rgb, flash_amount);
	COLOR = vec4(rgb, alpha) * COLOR;
}

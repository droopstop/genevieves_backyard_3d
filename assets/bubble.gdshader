shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never;

uniform vec4 film_tint : source_color = vec4(0.58, 0.92, 0.96, 1.0);

void fragment() {
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 1.65);
	float sheen = sin(8.0 * (UV.y + 0.15 * UV.x)) * 0.5 + 0.5;
	float glint = pow(max(dot(normalize(NORMAL), normalize(vec3(-0.48, 0.7, 0.6))), 0.0), 28.0);
	vec3 film = mix(film_tint.rgb, vec3(1.0, 0.67, 0.86), sheen * 0.65);
	ALBEDO = mix(film, vec3(1.0), glint);
	ALPHA = min(0.78, 0.085 + 0.67 * rim + glint * 0.77);
}

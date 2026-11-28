shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.68, 0.45, 0.27, 1.0);
uniform vec3 room_origin;
uniform bool woven = false;
uniform vec2 player_floor = vec2(100.0);
varying vec2 room_xz;

void vertex() {
	room_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0) - vec4(room_origin, 0.0)).xz;
}

float board_tint(vec2 board) {
	return fract(sin(dot(board, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 p = room_xz;
	float row = floor(p.y / 0.24);
	vec2 boards = vec2(p.x / 2.15 + row * 0.4142, p.y / 0.24);
	vec2 edges = abs(fract(boards) - 0.5);
	vec2 seam_fade = 1.0 - smoothstep(vec2(0.024), vec2(0.12), fwidth(boards));
	float seam = max(smoothstep(0.474, 0.5, edges.y) * seam_fade.y,
		smoothstep(0.493, 0.5, edges.x) * seam_fade.x);
	float grain = sin(p.y * 79.0 + 1.2 * sin(p.x * 1.36) + 0.32 * sin(p.x * 13.2));
	float grain_fade = 1.0 - smoothstep(0.8, 2.4, fwidth(p.y * 79.0));
	float color_scale = 0.91 + 0.13 * board_tint(floor(boards)) + 0.027 * grain * grain_fade - 0.18 * seam;
	if (woven) {
		vec2 oval = (p - vec2(-1.2, 0.0)) / vec2(1.0, 0.55);
		float ridge = length(oval) * 18.0;
		float ridge_fade = 1.0 - smoothstep(0.25, 0.65, fwidth(ridge));
		float stitches = sin(atan(oval.y, oval.x) * 125.0 + ridge * 1.7);
		float stitch_fade = 1.0 - smoothstep(0.009, 0.025, length(fwidth(p)));
		color_scale = 0.91 + 0.052 * sin(ridge * TAU) * ridge_fade + 0.045 * stitches * stitch_fade;
	}
	vec2 contact = (p - player_floor) / vec2(0.46, 0.29);
	float shadow = 0.43 * (1.0 - smoothstep(0.0, 1.75, length(contact)));
	ALBEDO = base_color.rgb * color_scale * (1.0 - shadow);
	ROUGHNESS = woven ? 0.96 : 0.74;

	// Floor projection of the back window, with softened silhouettes of its muntins.
	float reach = p.y + 4.85;
	float across = p.x + 0.34 - reach * 0.56;
	float window_width = 1.26 + reach * 0.075;
	float panes = smoothstep(0.023, 0.11, abs(across));
	panes *= smoothstep(0.029, 0.088, abs(reach - 2.05));
	panes *= 1.0 - smoothstep(window_width - 0.13, window_width + 0.14, abs(across));
	panes *= smoothstep(0.7, 1.10, reach) * (1.0 - smoothstep(3.25, 3.98, reach));
	EMISSION = ALBEDO * vec3(0.55, 0.4, 0.23) * panes;
}

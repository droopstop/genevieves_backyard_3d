shader_type spatial;
render_mode cull_disabled;

uniform vec4 fabric_color : source_color;
uniform float sway = 0.0;
uniform float flare = 0.0;

void vertex() {
	float hem_weight = UV.y * UV.y;
	float angle = UV.x * TAU;
	VERTEX.xz *= 1.0 + flare * hem_weight * 0.33;
	VERTEX.y += hem_weight * (0.10 * flare + 0.075 * sway * cos(angle + 0.55));
	VERTEX.x += 0.066 * sway * hem_weight;
}

void fragment() {
	vec2 thread = UV * vec2(185.0, 59.0);
	vec2 fade = 1.0 - smoothstep(vec2(0.20), vec2(0.65), fwidth(thread));
	float weave = sin(thread.x * TAU) * fade.x + sin(thread.y * TAU) * fade.y;
	float seam = 1.0 - smoothstep(0.002, 0.010, abs(UV.y - 0.944));
	float folds = cos(UV.x * TAU * 12.0);
	ALBEDO = fabric_color.rgb * (0.94 + 0.033 * weave + 0.11 * folds * UV.y - 0.10 * seam);
	ROUGHNESS = 0.89;
}

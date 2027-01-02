shader_type spatial;
render_mode unshaded, cull_back;

uniform sampler2D galaxy_tex : source_color, filter_linear_mipmap;
uniform float brightness : hint_range(0.1, 1.5) = 0.78;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.76;
uniform vec3 tint_color : source_color = vec3(0.84, 0.78, 1.08);

void fragment() {
	vec2 uv = UV;
	vec3 tex = texture(galaxy_tex, uv).rgb;
	vec3 graded = pow(max(tex, vec3(0.0)), vec3(1.24)) * tint_color * brightness;
	vec2 centered = (uv - vec2(0.5, 0.46)) * vec2(1.0, 1.08);
	float dist = length(centered);
	// Soft luminous core bloom right behind the claw & relics
	float core_glow = exp(-dist * dist * 7.2) * 0.24;
	vec3 core_col = vec3(0.95, 0.85, 1.0) * core_glow;
	float vig = 1.0 - smoothstep(0.26, 0.78, dist) * vignette_strength;
	float edge_x = smoothstep(0.0, 0.14, uv.x) * smoothstep(0.0, 0.14, 1.0 - uv.x);
	float edge_y = smoothstep(0.0, 0.15, uv.y) * smoothstep(0.0, 0.12, 1.0 - uv.y);
	float depth_mask = mix(0.28, 1.0, edge_x * edge_y);
	ALBEDO = (graded + core_col) * vig * depth_mask;
}

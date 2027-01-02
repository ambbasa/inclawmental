shader_type spatial;
render_mode unshaded, cull_back;

uniform sampler2D galaxy_tex : source_color, filter_linear_mipmap;
uniform float brightness : hint_range(0.1, 1.5) = 0.58;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.72;
uniform vec3 tint_color : source_color = vec3(0.76, 0.72, 1.05);

void fragment() {
	vec2 uv = UV;
	vec3 tex = texture(galaxy_tex, uv).rgb;
	// Tame blown-out magenta/white highlights into deep royal violet & midnight indigo
	vec3 graded = pow(max(tex, vec3(0.0)), vec3(1.38)) * tint_color * brightness;
	// Keep luminous core focal glow slightly warmer/brighter near center
	vec2 centered = (uv - vec2(0.5, 0.48)) * vec2(1.0, 1.08);
	float dist = length(centered);
	float vig = 1.0 - smoothstep(0.28, 0.78, dist) * vignette_strength;
	// Edge darkening along top/bottom/left/right cabinet walls for deep 3D recession
	float edge_x = smoothstep(0.0, 0.14, uv.x) * smoothstep(0.0, 0.14, 1.0 - uv.x);
	float edge_y = smoothstep(0.0, 0.16, uv.y) * smoothstep(0.0, 0.12, 1.0 - uv.y);
	float depth_mask = mix(0.32, 1.0, edge_x * edge_y);
	ALBEDO = graded * vig * depth_mask;
}

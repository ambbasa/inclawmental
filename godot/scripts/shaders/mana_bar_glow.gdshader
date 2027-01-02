shader_type canvas_item;

uniform float fill_ratio : hint_range(0.0, 1.0) = 0.25;
uniform float surge_active : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = UV;
	// Deep midnight slate track with subtle vertical bevel
	float track_grad = mix(0.75, 1.15, 1.0 - abs(uv.y - 0.5) * 2.0);
	vec3 track_col = vec3(0.04, 0.06, 0.11) * track_grad;

	// Energy fill mask with smooth anti-aliased edge
	float fill_mask = 1.0 - smoothstep(fill_ratio - 0.008, fill_ratio + 0.006, uv.x);

	// Normal mode: deep sapphire -> glowing cyan -> bright white-cyan leading edge
	float t = clamp(uv.x / max(fill_ratio, 0.001), 0.0, 1.0);
	vec3 mana_base = mix(vec3(0.06, 0.28, 0.62), vec3(0.22, 0.78, 0.98), pow(t, 0.75));
	// Surge mode: rich amber -> molten gold -> radiant cream
	vec3 surge_base = mix(vec3(0.72, 0.34, 0.04), vec3(0.99, 0.84, 0.28), pow(t, 0.75));
	vec3 bar_col = mix(mana_base, surge_base, surge_active);

	// Subtle horizontal energy shimmer + glossy top highlight
	float shimmer = 0.92 + 0.08 * sin(uv.x * 26.0 - TIME * 3.2);
	float top_gloss = smoothstep(0.45, 0.08, uv.y) * 0.28;
	bar_col = bar_col * shimmer + vec3(top_gloss);

	// Bright leading-edge flare at fill tip
	float tip = exp(-pow((uv.x - fill_ratio) * 34.0, 2.0)) * step(0.02, fill_ratio) * step(fill_ratio, 0.995);
	vec3 tip_col = mix(vec3(0.75, 0.96, 1.0), vec3(1.0, 0.96, 0.78), surge_active);

	vec3 final_rgb = mix(track_col, bar_col, fill_mask) + tip_col * tip * 0.85;
	COLOR = vec4(final_rgb, 0.96);
}

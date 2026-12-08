// Papel cuadriculado de cuaderno con grano y viñeta. Se aplica a un ColorRect a pantalla completa.
shader_type canvas_item;

uniform vec4 paper_color : source_color = vec4(0.96, 0.94, 0.86, 1.0);
uniform vec4 line_color : source_color = vec4(0.55, 0.70, 0.88, 1.0);
uniform float cell_size = 32.0;
uniform float line_width = 1.2;
uniform float line_strength = 0.55;
uniform vec2 scroll = vec2(0.0);
uniform vec2 view_size = vec2(1280.0, 720.0);
uniform float vignette_strength = 0.35;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 px = UV * view_size + scroll;
	vec2 cell = mod(px, vec2(cell_size));
	vec2 dist = min(cell, vec2(cell_size) - cell);
	float line = 1.0 - smoothstep(0.0, line_width, min(dist.x, dist.y));
	float grain = (hash(floor(px * 0.5)) - 0.5) * 0.04;
	vec3 col = paper_color.rgb + vec3(grain);
	col = mix(col, line_color.rgb, line * line_strength);
	vec2 centered = UV - vec2(0.5);
	float vig = smoothstep(0.35, 0.85, length(centered * vec2(1.0, 0.9) * 1.4));
	col *= 1.0 - vig * vignette_strength;
	COLOR = vec4(col, 1.0);
}

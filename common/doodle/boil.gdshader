// "Boil": los trazos tiemblan como animación a mano a ~8 fps.
// Desplaza los vértices con un ruido que cambia solo 8 veces por segundo.
shader_type canvas_item;

uniform float amplitude = 1.1;
uniform float fps = 8.0;
uniform float cell = 6.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	float frame = floor(TIME * fps);
	vec2 g = floor(VERTEX / cell);
	vec2 off = vec2(hash(g + vec2(frame * 1.37, 0.0)), hash(g.yx + vec2(frame * 2.11, 5.0))) - vec2(0.5);
	VERTEX += off * 2.0 * amplitude;
}

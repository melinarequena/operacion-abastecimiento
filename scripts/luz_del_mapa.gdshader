shader_type canvas_item;

uniform float noche : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 color_original = COLOR.rgb;
	float luminosidad = dot(color_original, vec3(0.2126, 0.7152, 0.0722));
	vec3 sombra = vec3(0.06, 0.07, 0.15);
	vec3 luz_de_luna = vec3(0.46, 0.52, 0.73);
	vec3 color_nocturno = mix(sombra, luz_de_luna, luminosidad);
	COLOR.rgb = mix(color_original, color_nocturno, noche);
}

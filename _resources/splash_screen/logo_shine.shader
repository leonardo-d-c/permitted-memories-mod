shader_type canvas_item;

//How white the logo is: 1 = fully white, 0 = normal colors
uniform float flash : hint_range(0.0, 1.0) = 0.0;
//Position of the light band that crosses the logo. Out of the logo at -0.3 and at 1.6
uniform float shine = -0.3;

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	float band = 1.0 - smoothstep(0.0, 0.12, abs(UV.x + UV.y * 0.3 - shine));
	color.rgb = mix(color.rgb, vec3(1.0), max(flash, band * 0.65));
	COLOR = color;
}

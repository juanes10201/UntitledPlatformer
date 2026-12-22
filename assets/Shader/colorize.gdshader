shader_type canvas_item;

uniform vec4 color : source_color = vec4(1.0, 0.9, 0.65, 0.8);

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	if(COLOR.a > 0.0){
		COLOR = vec4(color.x, color.y, color.z, color.a*COLOR.a);
	}
}

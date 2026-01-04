shader_type canvas_item;

// Original colors
uniform vec4 light_color : source_color;
uniform vec4 dark_color : source_color;
uniform bool flash;

void fragment() {
    vec4 curr_color = texture(TEXTURE,UV); // Get current color of pixel
	
	if (flash && curr_color.a == 1.0) {
	    if (curr_color == light_color)
	        COLOR = dark_color;
	    else
	        COLOR = light_color;
	} else {
		COLOR = curr_color;
	}
}
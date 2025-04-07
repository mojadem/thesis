shader_type spatial;
render_mode unshaded;

uniform float scale : hint_range(0.5, 1.5) = 1.0;
uniform vec3 color : source_color;

void vertex() {
  vec3 new_pos = VERTEX * scale;
  VERTEX = new_pos;
}

void fragment() { ALBEDO = color; }

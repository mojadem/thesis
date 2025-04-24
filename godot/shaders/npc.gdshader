shader_type spatial;
render_mode unshaded;

uniform float scale : hint_range(0.5, 1.5) = 1.0;
uniform vec3 color : source_color;
uniform float hover_speed = 1.0;
uniform float hover_distance = 0.15;

void vertex() {
  vec3 new_pos = VERTEX * scale;
  float height_offset = sin(TIME * hover_speed);
  height_offset *= hover_distance;
  new_pos.y += height_offset;
  VERTEX = new_pos;
}

void fragment() { ALBEDO = color; }

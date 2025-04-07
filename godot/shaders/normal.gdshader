shader_type spatial;
render_mode unshaded;

uniform vec3 horizontal_color : source_color;
uniform vec3 vertical_color : source_color;

varying vec3 color;

void vertex() {
  vec3 up = vec3(0.0, 1.0, 0.0);
  float dot = dot(NORMAL, up);
  dot = abs(dot);
  color = mix(vertical_color, horizontal_color, dot);
}

void fragment() { ALBEDO = color; }

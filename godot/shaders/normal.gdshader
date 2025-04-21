shader_type spatial;
render_mode unshaded;

uniform vec3 horizontal_color : source_color;
uniform vec3 vertical_color : source_color;

varying vec3 color;

void vertex() {
  vec3 up = vec3(0.0, 1.0, 0.0);
  float dot = dot(NORMAL, up);
  color = vec3(1.0, 0.0, 0.0);

  if (dot < cos(radians(45))) {
    color = horizontal_color;
  } else {
    color = vertical_color;
  }
}

void fragment() { ALBEDO = color; }


shader_type spatial;
render_mode unshaded;

uniform vec3 color1 : source_color;
uniform vec3 color2 : source_color;
uniform vec3 color3 : source_color;

varying vec3 color;

void vertex() {
  if (COLOR.r != .0) {
    color = color1;
  } else if (COLOR.g != .0) {
    color = color2;
  } else if (COLOR.b != .0) {
    color = color3;
  } else {
    color = vec3(1.);
  }
}

void fragment() {
  //
  ALBEDO = color;
}

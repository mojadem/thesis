shader_type spatial;
render_mode unshaded;

uniform vec3 color : source_color;
uniform sampler2D noise_tex;
uniform float wind_speed;
uniform float wind_strength;

// hard-coded from mesh vertex values
uniform float bottom_y = 4.75792;
uniform float top_y = 14.8822;

varying vec4 tex_color;

void vertex() {
  vec3 global_vertex = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;

  float t = (VERTEX.y - bottom_y) / (top_y - bottom_y);

  float offset = TIME * wind_speed;
  vec2 noise_pos = global_vertex.xz + offset;
  float noise = texture(noise_tex, noise_pos).r;
  noise -= .5;

  float wind_amount = noise * wind_strength;

  VERTEX.xz += mix(.0, wind_amount, t);

  tex_color = COLOR;
}

void fragment() {
  //
  ALBEDO = color + vec3(tex_color.a - 0.5);
}

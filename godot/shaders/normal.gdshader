shader_type spatial;
render_mode unshaded;

varying vec3 color;

void vertex() { color = NORMAL.rgb; }

void fragment() { ALBEDO = color; }

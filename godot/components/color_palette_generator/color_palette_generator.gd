@tool
extends Resource
class_name ColorPaletteGenerator

@export_tool_button("Randomize", "Callable") var randomize_action = randomize

@export var sky_color: Color = Color.hex(0x83a598ff)
@export var grass_color: Color = Color.hex(0xb8bb26ff)
@export var stone_color: Color = Color.hex(0x928374ff)
@export var wood_color: Color = Color.hex(0x964b00ff)
@export var leaves_color: Color = Color.hex(0x506e16ff)
@export var flower_colors: Array[Color] = [
	Color.hex(0xcc241dff),
	Color.hex(0xd79921ff),
	Color.hex(0x458588ff),
]


func randomize() -> void:
	sky_color = _random_color()
	grass_color = _random_color()
	stone_color = _random_color()
	wood_color = _random_color()
	leaves_color = _random_color()
	flower_colors = [
		_random_color(),
		_random_color(),
		_random_color(),
	]
	emit_changed()


func _random_color() -> Color:
	return Color(randf(), randf(), randf())

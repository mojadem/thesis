@tool
extends Resource
class_name ColorPaletteGenerator

@export_tool_button("Generate", "Callable") var randomize_action = generate

@export var hue_shift_amount := .1

@export var base_sky_color := Color.hex(0x83a598ff)
@export var base_grass_color := Color.hex(0xb8bb26ff)
@export var base_stone_color := Color.hex(0x928374ff)
@export var base_wood_color := Color.hex(0x964b00ff)
@export var base_leaves_color := Color.hex(0x506e16ff)
@export var base_flower_colors: Array[Color] = [
	Color.hex(0xcc241dff),
	Color.hex(0xd79921ff),
	Color.hex(0x458588ff),
]

@export var generated_color_palette: GeneratedColorPalette


func generate() -> GeneratedColorPalette:
	var palette := GeneratedColorPalette.new()
	palette.sky_color = _random_hue_shift(base_sky_color)
	palette.grass_color = _random_hue_shift(base_grass_color)
	palette.stone_color = _random_hue_shift(base_stone_color)
	palette.wood_color = _random_hue_shift(base_wood_color)
	palette.leaves_color = _random_hue_shift(base_leaves_color)

	for color in base_flower_colors:
		palette.flower_colors.append(_random_hue_shift(color))

	generated_color_palette = palette
	return palette


func _random_color() -> Color:
	return Color(randf(), randf(), randf())


func _random_hue_shift(base_color: Color) -> Color:
	var shift := (randf() - .5) * hue_shift_amount
	base_color.h += shift

	return base_color

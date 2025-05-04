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
	var shift := _get_random_hue_shift()
	palette.sky_color = _apply_hue_shift(base_sky_color, shift)
	palette.grass_color = _apply_hue_shift(base_grass_color, shift)
	palette.stone_color = _apply_hue_shift(base_stone_color, shift)
	palette.wood_color = _apply_hue_shift(base_wood_color, shift)
	palette.leaves_color = _apply_hue_shift(base_leaves_color, shift)

	for color in base_flower_colors:
		palette.flower_colors.append(_apply_hue_shift(color, shift))

	generated_color_palette = palette
	return palette


func _get_random_hue_shift() -> float:
	return (randf() - .5) * hue_shift_amount


func _apply_hue_shift(color: Color, shift: float) -> Color:
	color.h += shift
	return color

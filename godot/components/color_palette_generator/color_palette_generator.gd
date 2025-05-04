@tool
extends Resource
class_name ColorPaletteGenerator

@export var hue_shift_amount := .1

@export var base_sky_color: Color
@export var base_sun_color: Color
@export var base_grass_color: Color
@export var base_stone_color: Color
@export var base_wood_color: Color
@export var base_leaves_color: Color
@export var base_flower_colors: Array[Color]


func generate() -> GeneratedColorPalette:
	var palette := GeneratedColorPalette.new()
	var shift := _get_random_hue_shift()
	palette.sky_color = _apply_hue_shift(base_sky_color, shift)
	palette.sun_color = _apply_hue_shift(base_sun_color, shift)
	palette.grass_color = _apply_hue_shift(base_grass_color, shift)
	palette.stone_color = _apply_hue_shift(base_stone_color, shift)
	palette.wood_color = _apply_hue_shift(base_wood_color, shift)
	palette.leaves_color = _apply_hue_shift(base_leaves_color, shift)

	for color in base_flower_colors:
		palette.flower_colors.append(_apply_hue_shift(color, shift))

	return palette


func _get_random_hue_shift() -> float:
	return (randf() - .5) * hue_shift_amount


func _apply_hue_shift(color: Color, shift: float) -> Color:
	color.h += shift
	return color

@tool
extends Resource
class_name ColorPaletteGenerator

const HUE_SHIFT_AMOUNT := .1

@export_tool_button("Randomize", "Callable") var randomize_action = randomize

var base_sky_color := Color.hex(0x83a598ff)
var base_grass_color := Color.hex(0xb8bb26ff)
var base_stone_color := Color.hex(0x928374ff)
var base_wood_color := Color.hex(0x964b00ff)
var base_leaves_color := Color.hex(0x506e16ff)
var base_flower_colors: Array[Color] = [
	Color.hex(0xcc241dff),
	Color.hex(0xd79921ff),
	Color.hex(0x458588ff),
]

@export var sky_color: Color = base_sky_color
@export var grass_color: Color = base_grass_color
@export var stone_color: Color = base_stone_color
@export var wood_color: Color = base_wood_color
@export var leaves_color: Color = base_leaves_color
@export var flower_colors: Array[Color] = base_flower_colors


func randomize() -> void:
	sky_color = _random_hue_shift(base_sky_color)
	grass_color = _random_hue_shift(base_grass_color)
	stone_color = _random_hue_shift(base_stone_color)
	wood_color = _random_hue_shift(base_wood_color)
	leaves_color = _random_hue_shift(base_leaves_color)

	for i in range(flower_colors.size()):
		flower_colors[i] = _random_hue_shift(base_flower_colors[i])

	emit_changed()


func _random_color() -> Color:
	return Color(randf(), randf(), randf())


func _random_hue_shift(base_color: Color) -> Color:
	var shift := (randf() - .5) * HUE_SHIFT_AMOUNT
	base_color.h += shift

	return base_color

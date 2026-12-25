extends Control

# Draws the gradient fill then the rounded border on top of it in a single
# draw pass, so the border is never obscured by the fill.
#
# The Panel node's own StyleBoxFlat is kept fully transparent -- this script
# owns all visible rendering of the background.

const CORNER_RADIUS: int = 20
const BORDER_WIDTH: int  = 2

var _colour_top: Color    = Color.BLACK
var _colour_bottom: Color = Color.BLACK
var _border_colour: Color = Color(1.0, 1.0, 1.0, 0.25)

# StyleBoxFlat used solely for drawing the rounded border via draw_style_box().
var _border_style := StyleBoxFlat.new()


func _ready() -> void:
	_border_style.bg_color = Color(0, 0, 0, 0)
	_border_style.border_color = _border_colour
	_border_style.border_width_left   = BORDER_WIDTH
	_border_style.border_width_top    = BORDER_WIDTH
	_border_style.border_width_right  = BORDER_WIDTH
	_border_style.border_width_bottom = BORDER_WIDTH
	_border_style.corner_radius_top_left     = CORNER_RADIUS
	_border_style.corner_radius_top_right    = CORNER_RADIUS
	_border_style.corner_radius_bottom_right = CORNER_RADIUS
	_border_style.corner_radius_bottom_left  = CORNER_RADIUS
	_border_style.corner_detail = 8


func set_colours(top: Color, bottom: Color) -> void:
	_colour_top    = top
	_colour_bottom = bottom
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y

	# 1. Gradient fill -- full rect, corner bleed is negligible at this radius.
	draw_polygon(
		PackedVector2Array([
			Vector2(0.0, 0.0),
			Vector2(w,   0.0),
			Vector2(w,   h),
			Vector2(0.0, h),
		]),
		PackedColorArray([
			_colour_top,
			_colour_top,
			_colour_bottom,
			_colour_bottom,
		])
	)

	# 2. Rounded border drawn on top of the gradient.
	draw_style_box(_border_style, Rect2(Vector2.ZERO, size))
